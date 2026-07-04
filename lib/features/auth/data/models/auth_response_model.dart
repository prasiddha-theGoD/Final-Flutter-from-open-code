import 'package:equatable/equatable.dart';
import '../../../../shared/models/user_model.dart';

class AuthResponseModel extends Equatable {
  final String token;
  final String refreshToken;
  final UserModel user;

  const AuthResponseModel({
    required this.token,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      token: json['token'] as String,
      refreshToken: json['refreshToken'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'refreshToken': refreshToken,
      'user': user.toJson(),
    };
  }

  @override
  List<Object?> get props => [token, refreshToken, user];
}

class OAuthUrlsModel extends Equatable {
  final String googleUrl;
  final String githubUrl;

  const OAuthUrlsModel({
    required this.googleUrl,
    required this.githubUrl,
  });

  factory OAuthUrlsModel.fromJson(Map<String, dynamic> json) {
    return OAuthUrlsModel(
      googleUrl: json['googleUrl'] as String,
      githubUrl: json['githubUrl'] as String,
    );
  }

  @override
  List<Object?> get props => [googleUrl, githubUrl];
}
