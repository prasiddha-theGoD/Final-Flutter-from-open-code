import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class ErrorInterceptor extends Interceptor {
  final Logger _logger;

  ErrorInterceptor({required Logger logger}) : _logger = logger;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final errorMessage = _mapErrorToMessage(err);
    _logger.e(
      'API Error: ${err.response?.statusCode} ${err.requestOptions.path}',
      error: err,
      stackTrace: err.stackTrace,
    );

    final enriched = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: errorMessage,
      message: errorMessage,
      stackTrace: err.stackTrace,
    );

    handler.next(enriched);
  }

  String _mapErrorToMessage(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet connection.';
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final data = err.response?.data;
        final serverMessage = data is Map ? data['message'] ?? data['error'] : null;

        switch (statusCode) {
          case 400:
            return serverMessage ?? 'Invalid request. Please check your input.';
          case 401:
            return 'Session expired. Please log in again.';
          case 403:
            return 'You do not have permission to perform this action.';
          case 404:
            return 'The requested resource was not found.';
          case 409:
            return serverMessage ?? 'This resource already exists.';
          case 422:
            return serverMessage ?? 'Validation failed. Please check your input.';
          case 429:
            return 'Too many requests. Please wait a moment.';
          case 500:
          case 502:
          case 503:
            return 'Server error. Please try again later.';
          default:
            return serverMessage ?? 'Something went wrong. Please try again.';
        }
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
