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

/// Answers login with a token and /user/me with [meStatus] and [meBody].
class _FakeServer implements HttpClientAdapter {
  _FakeServer({required this.meStatus, this.meBody = const {}});

  final int meStatus;
  final Map<String, dynamic> meBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) = options.path == ApiConstants.login
        ? (200, {'access_token': 'abc.def.ghi'})
        : (meStatus, meBody);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AuthService _service(_FakeServer server) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = server;
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.read();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
    ),
  );
  return AuthService(dio: dio);
}

void main() {
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStorage.clear();
  });

  test('does not stay signed in when the account cannot be loaded', () async {
    final auth = _service(_FakeServer(meStatus: 500));

    await expectLater(
      auth.login(email: 'a@uni.edu', password: 'secret1', rememberMe: true),
      throwsA(isA<ApiException>()),
    );
    expect(await TokenStorage.read(), isNull);
    expect(await TokenStorage.readRole(), isNull);
  });

  test('remembers token and role only when asked', () async {
    final server = _FakeServer(
      meStatus: 200,
      meBody: {
        'user': {'role': 'Doctor'},
      },
    );

    final result = await _service(server)
        .login(email: 'a@uni.edu', password: 'secret1', rememberMe: true);
    expect(result.user.role, 'doctor');
    expect(await TokenStorage.readRole(), 'doctor');

    await TokenStorage.clear();
    await _service(server)
        .login(email: 'a@uni.edu', password: 'secret1', rememberMe: false);
    expect(await TokenStorage.read(), 'abc.def.ghi'); // in memory
    expect(await TokenStorage.readRole(), isNull); // nothing on disk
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
