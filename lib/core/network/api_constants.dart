class ApiEndpoints {
  ApiEndpoints._();

  static const String auth = '/auth';
  static const String movies = '/movies';
  static const String reviews = '/reviews';
  static const String lists = '/lists';
  static const String users = '/users';
  static const String admin = '/admin';

  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String refreshToken = '$auth/refresh-token';
  static const String logout = '$auth/logout';
  static const String profile = '$auth/profile/me';
  static const String oAuthUrls = '$auth/oauth-urls';
  static const String forgotPassword = '$auth/forgot-password';
  static const String resetPassword = '$auth/reset-password';
  static const String verifyEmail = '$auth/verify-email';

  static const String popular = '$movies/popular';
  static const String newReleases = '$movies/new-releases';
  static const String topRated = '$movies/top-rated';
  static const String nepaliTrending = '$movies/nepali/trending';
  static const String movieSearch = '$movies/search';
  static const String recommended = '$movies/recommended';
  static const String movieDetail = '$movies/';
  static const String movieReviews = '/reviews';
  static const String similarMovies = '/similar';
  static const String personDetail = '$movies/person/';

  static const String reviewLike = '/like';
  static const String reviewComments = '/comments';

  static const String userProfile = '$users/';
  static const String userStats = '/stats';
  static const String userDiary = '/diary';
  static const String userReviews = '/reviews';
  static const String userLists = '/lists';
  static const String userFollow = '/follow';
  static const String userFollowers = '/followers';
  static const String userFollowing = '/following';
  static const String feedActivity = '$users/feed/activity';
  static const String updateProfile = '$users/me/profile';
  static const String updateGenres = '$users/me/genres';

  static const String adminStats = '$admin/stats';
  static const String adminUsers = '$admin/users';
  static const String adminReviews = '$admin/reviews';
  static const String adminFlaggedReviews = '$admin/reviews/flagged';
  static const String adminMovies = '$admin/movies';
  static const String adminMovieImport = '$admin/movies/import';
  static const String adminPersons = '$admin/persons';
  static const String adminCast = '$admin/cast';

  static String movieById(String id) => '$movies/$id';
  static String movieReviewsById(String id) => '$movies/$id/reviews';
  static String similarMoviesById(String id) => '$movies/$id/similar';
  static String personById(String id) => '$movies/person/$id';
  static String reviewById(String id) => '$reviews/$id';
  static String reviewLikes(String id) => '$reviews/$id/like';
  static String reviewCommentsGet(String id) => '$reviews/$id/comments';
  static String reviewCommentDelete(String reviewId, String commentId) =>
      '$reviews/$reviewId/comments/$commentId';
  static String listById(String id) => '$lists/$id';
  static String listMovies(String id) => '$lists/$id/movies';
  static String listMovieItem(String listId, String movieId) =>
      '$lists/$listId/movies/$movieId';
  static String userByUsername(String username) => '$users/$username';
  static String userStatsByUsername(String username) =>
      '$users/$username/stats';
  static String userDiaryByUsername(String username) =>
      '$users/$username/diary';
  static String userReviewsByUsername(String username) =>
      '$users/$username/reviews';
  static String userListsByUsername(String username) =>
      '$users/$username/lists';
  static String userFollowByUsername(String username) =>
      '$users/$username/follow';
  static String userFollowersByUsername(String username) =>
      '$users/$username/followers';
  static String userFollowingByUsername(String username) =>
      '$users/$username/following';
  static String adminUserRole(String id) => '$admin/users/$id/role';
  static String adminUserBan(String id) => '$admin/users/$id';
  static String adminUserUnban(String id) => '$admin/users/$id/unban';
  static String adminReviewFlag(String id) => '$admin/reviews/$id/flag';
  static String adminReviewDelete(String id) => '$admin/reviews/$id';
}
