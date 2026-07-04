import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../../data/datasource/auth_remote_datasource.dart';
import '../../data/models/auth_response_model.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../shared/models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.read(authRemoteDataSourceProvider);
  final secureStorage = ref.read(secureStorageProvider);
  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    secureStorage: secureStorage,
  );
});

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService secureStorage,
  })  : _remoteDataSource = remoteDataSource,
        _secureStorage = secureStorage;

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await _remoteDataSource.login(email: email, password: password);
    await _persistAuth(response);
    return response.user;
  }

  @override
  Future<UserModel> register(String username, String email, String password) async {
    final response = await _remoteDataSource.register(
      username: username,
      email: email,
      password: password,
    );
    await _persistAuth(response);
    return response.user;
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final userData = await _secureStorage.getUserData();
    if (userData == null) throw Exception('No user data');
    return UserModel.fromJson(jsonDecode(userData) as Map<String, dynamic>);
  }

  @override
  Future<bool> isAuthenticated() async {
    return _secureStorage.hasToken();
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {
      // Proceed with local logout even if API call fails
    }
    await _secureStorage.clearAll();
  }

  @override
  Future<UserModel> refreshSession() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) throw Exception('No refresh token');
    final response = await _remoteDataSource.refreshToken(refreshToken);
    await _persistAuth(response);
    return response.user;
  }

  Future<void> _persistAuth(AuthResponseModel auth) async {
    await Future.wait([
      _secureStorage.saveTokens(
        accessToken: auth.token,
        refreshToken: auth.refreshToken,
      ),
      _secureStorage.saveUserData(jsonEncode(auth.user.toJson())),
    ]);
  }
}
