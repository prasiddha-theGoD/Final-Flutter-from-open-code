import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class LoggingInterceptor extends Interceptor {
  final Logger _logger;

  LoggingInterceptor({required Logger logger}) : _logger = logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d(
      '--> ${options.method.toUpperCase()} ${options.path}\n'
      'Headers: ${options.headers}\n'
      'Query Params: ${options.queryParameters}\n'
      'Body: ${options.data}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.d(
      '<-- ${response.statusCode} ${response.requestOptions.path}\n'
      'Response: ${response.data}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      '<-- Error ${err.response?.statusCode} ${err.requestOptions.path}\n'
      'Error: ${err.error}\n'
      'Message: ${err.message}',
    );
    handler.next(err);
  }
}
