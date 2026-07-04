import 'package:equatable/equatable.dart';
import '../enums/list_type.dart';
import 'user_model.dart';

class MovieListModel extends Equatable {
  final String id;
  final int userId;
  final String name;
  final String? description;
  final bool isPrivate;
  final bool isSystem;
  final SystemListType? systemType;
  final int movieCount;
  final UserModel? user;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MovieListModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.isPrivate = false,
    this.isSystem = false,
    this.systemType,
    this.movieCount = 0,
    this.user,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MovieListModel.fromJson(Map<String, dynamic> json) {
    return MovieListModel(
      id: json['id'] as String,
      userId: json['userId'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      isPrivate: json['isPrivate'] as bool? ?? false,
      isSystem: json['isSystem'] as bool? ?? false,
      systemType: json['systemType'] != null
          ? SystemListType.fromString(json['systemType'] as String)
          : null,
      movieCount: json['movieCount'] as int? ?? json['_count']?['movies'] as int? ?? 0,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'isPrivate': isPrivate,
      'isSystem': isSystem,
      'systemType': systemType?.name,
      'movieCount': movieCount,
      'user': user?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        description,
        isPrivate,
        isSystem,
        systemType,
        movieCount,
        user,
        createdAt,
      ];
}
