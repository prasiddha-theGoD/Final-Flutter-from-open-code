import 'package:equatable/equatable.dart';
import '../enums/activity_type.dart';
import 'user_model.dart';

class ActivityModel extends Equatable {
  final String id;
  final int actorId;
  final ActivityType activityType;
  final String targetType;
  final String targetId;
  final Map<String, dynamic>? metadata;
  final UserModel? actor;
  final DateTime createdAt;

  const ActivityModel({
    required this.id,
    required this.actorId,
    required this.activityType,
    required this.targetType,
    required this.targetId,
    this.metadata,
    this.actor,
    required this.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      actorId: json['actorId'] as int,
      activityType: ActivityType.fromString(json['activityType'] as String),
      targetType: json['targetType'] as String,
      targetId: json['targetId'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
      actor: json['actor'] != null
          ? UserModel.fromJson(json['actor'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'actorId': actorId,
      'activityType': activityType.name,
      'targetType': targetType,
      'targetId': targetId,
      'metadata': metadata,
      'actor': actor?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        actorId,
        activityType,
        targetType,
        targetId,
        metadata,
        actor,
        createdAt,
      ];
}
