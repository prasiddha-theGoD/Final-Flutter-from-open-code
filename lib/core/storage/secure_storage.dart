import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: AppConstants.jwtStorageKey, value: accessToken),
      _storage.write(key: AppConstants.refreshTokenStorageKey, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: AppConstants.jwtStorageKey);
  }

  Future<String?> getRefreshToken() async {
    return _storage.read(key: AppConstants.refreshTokenStorageKey);
  }

  Future<void> saveUserData(String userData) async {
    await _storage.write(key: AppConstants.userStorageKey, value: userData);
  }

  Future<String?> getUserData() async {
    return _storage.read(key: AppConstants.userStorageKey);
  }

  Future<void> clearAll() async {
    await Future.wait([
      _storage.delete(key: AppConstants.jwtStorageKey),
      _storage.delete(key: AppConstants.refreshTokenStorageKey),
      _storage.delete(key: AppConstants.userStorageKey),
    ]);
  }

  Future<bool> hasToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
