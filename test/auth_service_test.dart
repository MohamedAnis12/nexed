import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/storage/token_storage.dart';
import 'package:nexed/core/utils/validators.dart';
import 'package:nexed/features/auth/data/auth_service.dart';
import 'package:nexed/features/auth/data/sign_up_service.dart';

/// A tiny stand-in for the NexED backend.
class _FakeServer implements HttpClientAdapter {
  _FakeServer({
    this.meStatus = 200,
    this.refreshWorks = true,
    this.role = 'Staff',
  });

  final int meStatus;
  final String role;
  final bool refreshWorks;

  /// The access token /user/me currently accepts.
  String validAccess = 'access-1';
  final requests = <RequestOptions>[];

  int countOf(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    ResponseBody json(int status, Object body, [List<String>? cookies]) =>
        ResponseBody.fromString(
          jsonEncode(body),
          status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
            'set-cookie': ?cookies,
          },
        );

    switch (options.path) {
      case ApiConstants.login:
        return json(
          200,
          {'access_token': validAccess},
          ['refresh_token=refresh-1; Path=/; HttpOnly; Secure'],
        );
      case ApiConstants.refresh:
        final cookie = options.headers['Cookie'];
        if (!refreshWorks || cookie != 'refresh_token=refresh-1') {
          return json(401, {'message': 'Invalid or expired refresh token'});
        }
        validAccess = 'access-2';
        return json(200, {'access_token': 'access-2'});
      case ApiConstants.logout:
        return json(200, {'message': 'Logout successful'});
      default:
        if (meStatus != 200) return json(meStatus, {'message': 'error'});
        if (options.headers['Authorization'] != 'Bearer $validAccess') {
          return json(401, {'message': 'Invalid or expired access token'});
        }
        return json(200, {
          'message': 'ok',
          'userData': {'id': 1, 'name': 'Sara', 'role': role},
        });
    }
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    TokenStorage.resetForTest();
  });

  test('does not stay signed in when the account cannot be loaded', () async {
    final auth = AuthService(
      dio: DioClient.test(_FakeServer(meStatus: 500)).dio,
    );

    await expectLater(
      auth.login(email: 'a@uni.edu', password: 'secret1', rememberMe: true),
      throwsA(isA<ApiException>()),
    );
    expect(await TokenStorage.read(), isNull);
    expect(await TokenStorage.readRole(), isNull);
  });

  test('keeps the refresh cookie and remembers only when asked', () async {
    final client = DioClient.test(_FakeServer());

    final result = await AuthService(dio: client.dio)
        .login(email: 'a@uni.edu', password: 'secret1', rememberMe: true);
    expect(result.user.role, 'staff');
    expect(await TokenStorage.readRefreshToken(), 'refresh-1');
    expect(await TokenStorage.readRole(), 'staff');

    // A new run of the app finds the remembered session.
    TokenStorage.resetForTest();
    expect(await TokenStorage.read(), 'access-1');
    expect(await TokenStorage.readRefreshToken(), 'refresh-1');

    await TokenStorage.clear();
    await AuthService(dio: client.dio)
        .login(email: 'a@uni.edu', password: 'secret1');
    TokenStorage.resetForTest(); // restart: nothing was written to disk
    expect(await TokenStorage.read(), isNull);
  });

  test('renews an expired access token and retries the request', () async {
    final server = _FakeServer();
    final client = DioClient.test(server);
    await AuthService(dio: client.dio)
        .login(email: 'a@uni.edu', password: 'secret1');

    server.validAccess = 'access-expired'; // the 15 minutes are up
    final calls = await Future.wait([
      client.dio.get(ApiConstants.me),
      client.dio.get(ApiConstants.me),
    ]);

    expect(calls.map((r) => r.statusCode), [200, 200]);
    expect(server.countOf(ApiConstants.refresh), 1); // shared by both calls
    expect(await TokenStorage.read(), 'access-2');
  });

  test('signs out when the refresh token is rejected too', () async {
    final server = _FakeServer(refreshWorks: false);
    final client = DioClient.test(server);
    var expired = false;
    DioClient.onSessionExpired = () => expired = true;
    addTearDown(() => DioClient.onSessionExpired = null);
    await AuthService(dio: client.dio)
        .login(email: 'a@uni.edu', password: 'secret1');

    server.validAccess = 'access-expired';
    await expectLater(
      client.dio.get(ApiConstants.me),
      throwsA(isA<DioException>()),
    );
    expect(expired, isTrue);
    expect(await TokenStorage.read(), isNull);
  });

  test('logout tells the server, with the refresh cookie', () async {
    final server = _FakeServer();
    final auth = AuthService(dio: DioClient.test(server).dio);
    await auth.login(email: 'a@uni.edu', password: 'secret1');

    await auth.logout();

    final call = server.requests.last;
    expect(call.path, ApiConstants.logout);
    expect(call.headers['Cookie'], 'refresh_token=refresh-1');
    expect(await TokenStorage.read(), isNull);
  });

  test('app roles are exactly the API roles', () {
    // UserRole enum in https://nexed-backend-six.vercel.app/api-docs
    expect(UserRole.values.map((r) => r.name), [
      'student',
      'staff',
      'employee',
      'admin',
    ]);
    expect(UserRole.tryParse('Employee'), UserRole.employee);
    expect(UserRole.tryParse('doctor'), isNull);
  });

  test('refuses to sign in a role the app does not know', () async {
    final auth = AuthService(
      dio: DioClient.test(_FakeServer(role: 'doctor')).dio,
    );

    await expectLater(
      auth.login(email: 'a@uni.edu', password: 'secret1', rememberMe: true),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('not supported'),
        ),
      ),
    );
    expect(await TokenStorage.read(), isNull);
  });

  test('email validation', () {
    for (final ok in ['name@university.edu', 'a.b+c@mail.example.co']) {
      expect(AppValidators.email(ok), isNull, reason: ok);
    }
    for (final bad in ['@', 'name@', 'name@uni', 'a b@uni.edu', 'a@@uni.edu']) {
      expect(AppValidators.email(bad), isNotNull, reason: bad);
    }
  });
}
