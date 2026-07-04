import 'package:equatable/equatable.dart';
import 'user_model.dart';

class ReviewModel extends Equatable {
  final String id;
  final int userId;
  final String movieId;
  final double rating;
  final String? body;
  final bool containsSpoiler;
  final bool isDeleted;
  final bool isFlagged;
  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final UserModel? user;
  final Map<String, dynamic>? movie;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.movieId,
    required this.rating,
    this.body,
    this.containsSpoiler = false,
    this.isDeleted = false,
    this.isFlagged = false,
    this.isLiked = false,
    this.likeCount = 0,
    this.commentCount = 0,
    this.user,
    this.movie,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      userId: json['userId'] as int,
      movieId: json['movieId'] as String,
      rating: (json['rating'] as num).toDouble(),
      body: json['body'] as String?,
      containsSpoiler: json['containsSpoiler'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool? ?? false,
      isFlagged: json['isFlagged'] as bool? ?? false,
      isLiked: json['isLiked'] as bool? ?? false,
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      movie: json['movie'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'movieId': movieId,
      'rating': rating,
      'body': body,
      'containsSpoiler': containsSpoiler,
      'isDeleted': isDeleted,
      'isFlagged': isFlagged,
      'isLiked': isLiked,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'user': user?.toJson(),
      'movie': movie,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  ReviewModel copyWith({
    String? id,
    int? userId,
    String? movieId,
    double? rating,
    String? body,
    bool? containsSpoiler,
    bool? isDeleted,
    bool? isFlagged,
    bool? isLiked,
    int? likeCount,
    int? commentCount,
    UserModel? user,
    Map<String, dynamic>? movie,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      movieId: movieId ?? this.movieId,
      rating: rating ?? this.rating,
      body: body ?? this.body,
      containsSpoiler: containsSpoiler ?? this.containsSpoiler,
      isDeleted: isDeleted ?? this.isDeleted,
      isFlagged: isFlagged ?? this.isFlagged,
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      user: user ?? this.user,
      movie: movie ?? this.movie,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        movieId,
        rating,
        body,
        containsSpoiler,
        isDeleted,
        isLiked,
        likeCount,
        commentCount,
        user,
        createdAt,
      ];
}

class ReviewComment extends Equatable {
  final String id;
  final String reviewId;
  final int userId;
  final String body;
  final bool isDeleted;
  final String? parentCommentId;
  final UserModel? user;
  final DateTime createdAt;

  const ReviewComment({
    required this.id,
    required this.reviewId,
    required this.userId,
    required this.body,
    this.isDeleted = false,
    this.parentCommentId,
    this.user,
    required this.createdAt,
  });

  factory ReviewComment.fromJson(Map<String, dynamic> json) {
    return ReviewComment(
      id: json['id'] as String,
      reviewId: json['reviewId'] as String,
      userId: json['userId'] as int,
      body: json['body'] as String,
      isDeleted: json['isDeleted'] as bool? ?? false,
      parentCommentId: json['parentCommentId'] as String?,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reviewId': reviewId,
      'userId': userId,
      'body': body,
      'isDeleted': isDeleted,
      'parentCommentId': parentCommentId,
      'user': user?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, reviewId, userId, body, isDeleted, user, createdAt];
}
