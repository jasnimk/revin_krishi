import 'package:dio/dio.dart';

sealed class ApiResult<T> {
  const ApiResult();
}

class Success<T> extends ApiResult<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;
  final DioException? exception;

  const Failure({
    required this.message,
    this.statusCode,
    this.exception,
  });

  factory Failure.fromDioException(DioException exception) {
    String message = 'An unexpected error occurred';
    int? statusCode;

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Connection timeout. Please try again.';
        break;
      case DioExceptionType.badResponse:
        statusCode = exception.response?.statusCode;
        final responseData = exception.response?.data;
        if (responseData is Map && responseData['message'] != null) {
          message = responseData['message'].toString();
        } else {
          message = _handleStatusCode(statusCode);
        }
        break;
      case DioExceptionType.cancel:
        message = 'Request cancelled';
        break;
      case DioExceptionType.connectionError:
        message = 'No internet connection';
        break;
      default:
        message = exception.message ?? 'An unexpected error occurred';
    }

    return Failure(
      message: message,
      statusCode: statusCode,
      exception: exception,
    );
  }

  static String _handleStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not found';
      case 500:
        return 'Internal server error';
      case 503:
        return 'Service unavailable';
      default:
        return 'Something went wrong';
    }
  }
}
