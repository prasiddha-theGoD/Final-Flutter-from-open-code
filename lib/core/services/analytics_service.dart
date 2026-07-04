import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenName,
    );
  }

  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  Future<void> logLogin({String? method}) async {
    await _analytics.logLogin(method: method);
  }

  Future<void> logSignUp({String? method}) async {
    await _analytics.logSignUp(method: method);
  }

  Future<void> logSearch({required String searchTerm}) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }

  Future<void> logShare({required String contentType, required String itemId}) async {
    await _analytics.logShare(contentType: contentType, itemId: itemId);
  }

  Future<void> logRating({required String itemId, required double rating}) async {
    await _analytics.logEvent(
      name: 'rate_movie',
      parameters: {'item_id': itemId, 'rating': rating},
    );
  }

  Future<void> logAddToWatchlist({required String movieId}) async {
    await _analytics.logEvent(
      name: 'add_to_watchlist',
      parameters: {'movie_id': movieId},
    );
  }

  Future<void> setUserId(String? userId) async {
    await _analytics.setUserId(id: userId);
  }
}
