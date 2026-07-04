import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

class AnalyticsService {
  Future<void> logScreenView(String screenName) async {
    developer.log('Screen: $screenName', name: 'Analytics');
  }

  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    developer.log('Event: $name $parameters', name: 'Analytics');
  }

  Future<void> logLogin({String? method}) async {
    developer.log('Login: $method', name: 'Analytics');
  }

  Future<void> logSignUp({String? method}) async {
    developer.log('SignUp: $method', name: 'Analytics');
  }

  Future<void> logSearch({required String searchTerm}) async {
    developer.log('Search: $searchTerm', name: 'Analytics');
  }

  Future<void> logShare({required String contentType, required String itemId}) async {
    developer.log('Share: $contentType $itemId', name: 'Analytics');
  }

  Future<void> logRating({required String itemId, required double rating}) async {
    developer.log('Rating: $itemId $rating', name: 'Analytics');
  }

  Future<void> logAddToWatchlist({required String movieId}) async {
    developer.log('AddToWatchlist: $movieId', name: 'Analytics');
  }

  Future<void> setUserId(String? userId) async {
    developer.log('SetUser: $userId', name: 'Analytics');
  }
}
