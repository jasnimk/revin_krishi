import 'package:dio/dio.dart';
import 'dart:developer' as developer;

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final uri = options.uri;
    print('[HTTP] ${options.method} $uri');
    developer.log(
      '${options.method} ${options.path}',
      name: 'HTTP Request',
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '${response.statusCode} ${response.requestOptions.path}',
      name: 'HTTP Response',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '${err.response?.statusCode} ${err.requestOptions.path}',
      name: 'HTTP Error',
      error: err.message,
    );
    super.onError(err, handler);
  }
}
