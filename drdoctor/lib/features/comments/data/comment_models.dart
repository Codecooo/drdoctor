import '../../auth/data/auth_models.dart';

class PlanStarStatusDto {
  const PlanStarStatusDto({required this.isStarred, required this.starCount});

  final bool isStarred;
  final int starCount;

  factory PlanStarStatusDto.fromJson(Map<String, dynamic> json) {
    return PlanStarStatusDto(
      isStarred: json['isStarred'] as bool? ?? false,
      starCount: int.tryParse(json['starCount'].toString()) ?? 0,
    );
  }
}

class PlanCommentAuthorDto {
  const PlanCommentAuthorDto({required this.id, this.userName});

  final String id;
  final String? userName;

  String get displayUsername => deriveUsernameFromEmail(userName);

  factory PlanCommentAuthorDto.fromJson(Map<String, dynamic> json) {
    return PlanCommentAuthorDto(
      id: json['id'].toString(),
      userName: json['userName'] as String?,
    );
  }
}

class PlanCommentDto {
  const PlanCommentDto({
    required this.id,
    required this.planId,
    required this.author,
    required this.content,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String planId;
  final PlanCommentAuthorDto author;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;

  factory PlanCommentDto.fromJson(Map<String, dynamic> json) {
    return PlanCommentDto(
      id: json['id'].toString(),
      planId: json['planId'].toString(),
      author: PlanCommentAuthorDto.fromJson(
        json['author'] as Map<String, dynamic>,
      ),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}
