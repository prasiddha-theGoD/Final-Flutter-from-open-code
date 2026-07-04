class AppConstants {
  AppConstants._();

  static const String appName = 'FilmMosaic';
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  static const int pageSize = 20;
  static const int debounceMilliseconds = 500;
  static const int maxRetries = 3;

  static const String jwtStorageKey = 'film_mosaic_jwt';
  static const String refreshTokenStorageKey = 'film_mosaic_refresh';
  static const String userStorageKey = 'film_mosaic_user';
  static const String themeModeKey = 'film_mosaic_theme';
}
