import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/network/dio_client.dart';

DioException _unauthorized(String path) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: 401),
  );
}

void main() {
  test('401 on login means wrong credentials', () {
    expect(
      ApiException.fromDio(_unauthorized(ApiConstants.login)).message,
      'Wrong email or password.',
    );
  });

  test('401 on any other request means the session expired', () {
    expect(
      ApiException.fromDio(_unauthorized(ApiConstants.me)).message,
      ApiException.sessionExpiredMessage,
    );
  });
}
