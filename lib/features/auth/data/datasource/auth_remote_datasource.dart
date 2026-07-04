import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_constants.dart';
import '../models/auth_response_model.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return AuthRemoteDataSource(dioClient);
});

class AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSource(this._dioClient);

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dioClient.dio.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(response.data);
  }

  Future<AuthResponseModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await _dioClient.dio.post(
      ApiEndpoints.register,
      data: {
        'username': username,
        'email': email,
        'password': password,
      },
    );
    return AuthResponseModel.fromJson(response.data);
  }

  Future<AuthResponseModel> refreshToken(String refreshToken) async {
    final response = await _dioClient.dio.post(
      ApiEndpoints.refreshToken,
      data: {'refreshToken': refreshToken},
    );
    return AuthResponseModel.fromJson(response.data);
  }

  Future<void> logout() async {
    await _dioClient.dio.post(ApiEndpoints.logout);
  }

  Future<OAuthUrlsModel> getOAuthUrls() async {
    final response = await _dioClient.dio.get(ApiEndpoints.oAuthUrls);
    return OAuthUrlsModel.fromJson(response.data);
  }

  Future<void> forgotPassword(String email) async {
    await _dioClient.dio.post(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _dioClient.dio.post(
      ApiEndpoints.resetPassword,
      data: {'token': token, 'password': password},
    );
  }
}
