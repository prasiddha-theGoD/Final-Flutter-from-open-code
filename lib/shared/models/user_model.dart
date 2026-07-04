import 'package:equatable/equatable.dart';
import '../enums/user_role.dart';

class UserModel extends Equatable {
  final int id;
  final String username;
  final String email;
  final String? avatarUrl;
  final String? bio;
  final UserRole role;
  final bool isEmailVerified;
  final bool isActive;
  final bool isBanned;
  final String? authProvider;
  final List<String> genrePreferences;
  final DateTime? lastLoginAt;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.avatarUrl,
    this.bio,
    this.role = UserRole.user,
    this.isEmailVerified = false,
    this.isActive = true,
    this.isBanned = false,
    this.authProvider,
    this.genrePreferences = const [],
    this.lastLoginAt,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      role: UserRole.fromString(json['role'] as String? ?? 'user'),
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      isBanned: json['isBanned'] as bool? ?? false,
      authProvider: json['auth_provider'] as String?,
      genrePreferences: (json['genrePreferences'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatar_url': avatarUrl,
      'bio': bio,
      'role': role.name,
      'is_email_verified': isEmailVerified,
      'is_active': isActive,
      'isBanned': isBanned,
      'auth_provider': authProvider,
      'genrePreferences': genrePreferences,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? avatarUrl,
    String? bio,
    UserRole? role,
    bool? isEmailVerified,
    bool? isActive,
    bool? isBanned,
    String? authProvider,
    List<String>? genrePreferences,
    DateTime? lastLoginAt,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      role: role ?? this.role,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isActive: isActive ?? this.isActive,
      isBanned: isBanned ?? this.isBanned,
      authProvider: authProvider ?? this.authProvider,
      genrePreferences: genrePreferences ?? this.genrePreferences,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        avatarUrl,
        bio,
        role,
        isEmailVerified,
        isActive,
        isBanned,
        authProvider,
        genrePreferences,
        lastLoginAt,
        createdAt,
      ];
}
