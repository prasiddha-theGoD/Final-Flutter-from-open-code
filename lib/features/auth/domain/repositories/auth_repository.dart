import '../../../../shared/models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String username, String email, String password);
  Future<UserModel> getCurrentUser();
  Future<bool> isAuthenticated();
  Future<void> logout();
  Future<UserModel> refreshSession();
}
