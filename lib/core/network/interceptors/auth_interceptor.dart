import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../storage/secure_storage.dart';
import '../api_constants.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;
  final Dio _dio;
  final Logger _logger;

  AuthInterceptor({
    required SecureStorageService secureStorage,
    required Dio dio,
    required Logger logger,
  })  : _secureStorage = secureStorage,
        _dio = dio,
        _logger = logger;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final publicEndpoints = [
      ApiEndpoints.login,
      ApiEndpoints.register,
      ApiEndpoints.refreshToken,
      ApiEndpoints.oAuthUrls,
      ApiEndpoints.forgotPassword,
      ApiEndpoints.resetPassword,
      ApiEndpoints.popular,
      ApiEndpoints.newReleases,
      ApiEndpoints.topRated,
      ApiEndpoints.movieSearch,
    ];

    final isPublic = publicEndpoints.any(
      (endpoint) => options.path.contains(endpoint),
    );

    if (!isPublic) {
      final token = await _secureStorage.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await _secureStorage.getRefreshToken();
        if (refreshToken != null) {
          final response = await _dio.post(
            ApiEndpoints.refreshToken,
            data: {'refreshToken': refreshToken},
          );

          if (response.statusCode == 200) {
            final newToken = response.data['token'] as String;
            final newRefreshToken = response.data['refreshToken'] as String;
            await _secureStorage.saveTokens(
              accessToken: newToken,
              refreshToken: newRefreshToken,
            );

            err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            final retryResponse = await _dio.fetch(err.requestOptions);
            handler.resolve(retryResponse);
            return;
          }
        }
      } catch (e) {
        _logger.e('Token refresh failed', error: e);
        await _secureStorage.clearAll();
      }
    }
    handler.next(err);
  }
}
