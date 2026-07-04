import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

final hiveServiceProvider = Provider<HiveCacheService>((ref) {
  return HiveCacheService();
});

class HiveCacheService {
  static const String _movieBox = 'movie_cache';
  static const String _userBox = 'user_cache';
  static const String _settingsBox = 'settings';

  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(_movieBox),
      Hive.openBox(_userBox),
      Hive.openBox(_settingsBox),
    ]);
  }

  Box get _movies => Hive.box(_movieBox);
  Box get _users => Hive.box(_userBox);
  Box get _settings => Hive.box(_settingsBox);

  Future<void> cacheMovies(String key, List<dynamic> movies) async {
    await _movies.put(key, jsonEncode(movies));
  }

  List<dynamic>? getCachedMovies(String key) {
    final data = _movies.get(key);
    if (data == null) return null;
    return jsonDecode(data as String) as List<dynamic>;
  }

  Future<void> cacheMovieDetail(String id, Map<String, dynamic> movie) async {
    await _movies.put('detail_$id', jsonEncode(movie));
  }

  Map<String, dynamic>? getCachedMovieDetail(String id) {
    final data = _movies.get('detail_$id');
    if (data == null) return null;
    return jsonDecode(data as String) as Map<String, dynamic>;
  }

  Future<void> cacheUserProfile(String username, Map<String, dynamic> user) async {
    await _users.put('profile_$username', jsonEncode(user));
  }

  Map<String, dynamic>? getCachedUserProfile(String username) {
    final data = _users.get('profile_$username');
    if (data == null) return null;
    return jsonDecode(data as String) as Map<String, dynamic>;
  }

  Future<void> setThemeMode(String mode) async {
    await _settings.put('theme_mode', mode);
  }

  String? getThemeMode() => _settings.get('theme_mode');

  Future<void> clearMovieCache() async => await _movies.clear();
  Future<void> clearUserCache() async => await _users.clear();
  Future<void> clearAll() async {
    await Future.wait([
      _movies.clear(),
      _users.clear(),
      _settings.clear(),
    ]);
  }
}
