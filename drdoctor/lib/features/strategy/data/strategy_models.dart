import '../../../core/config/app_config.dart';
import '../../auth/data/auth_models.dart';

enum PlanVisibility {
  private,
  public;

  static PlanVisibility fromJson(Object? value) {
    final normalized = value?.toString().trim().toLowerCase();
    return normalized == 'public'
        ? PlanVisibility.public
        : PlanVisibility.private;
  }

  String get label => this == PlanVisibility.public ? 'PUBLIC' : 'PRIVATE';
}

class PlanAuthorDto {
  const PlanAuthorDto({required this.id, this.userName});

  final String id;
  final String? userName;

  String get displayUsername => deriveUsernameFromEmail(userName);

  factory PlanAuthorDto.fromJson(Map<String, dynamic> json) {
    return PlanAuthorDto(
      id: json['id'].toString(),
      userName: json['userName'] as String?,
    );
  }
}

class PlanTagSummaryDto {
  const PlanTagSummaryDto({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;

  factory PlanTagSummaryDto.fromJson(Map<String, dynamic> json) {
    return PlanTagSummaryDto(
      id: json['id'].toString(),
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }
}

class PlanOperatorSummaryDto {
  const PlanOperatorSummaryDto({
    required this.operatorId,
    required this.name,
    required this.rarity,
    this.avatarUrl,
  });

  final String operatorId;
  final String name;
  final int rarity;
  final String? avatarUrl;

  factory PlanOperatorSummaryDto.fromJson(Map<String, dynamic> json) {
    return PlanOperatorSummaryDto(
      operatorId: json['operatorId'] as String,
      name: json['name'] as String,
      rarity: int.tryParse(json['rarity'].toString()) ?? 1,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}

class PlanListItemDto {
  const PlanListItemDto({
    required this.id,
    required this.stageId,
    required this.title,
    this.description,
    this.videoUrl,
    required this.visibility,
    required this.contentVersion,
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
    this.thumbnailUrl,
    required this.author,
    this.operators = const [],
    this.tags = const [],
    required this.starCount,
    required this.commentCount,
    required this.isStarred,
  });

  final String id;
  final String stageId;
  final String title;
  final String? description;
  final String? videoUrl;
  final PlanVisibility visibility;
  final int contentVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;
  final String? thumbnailUrl;
  final PlanAuthorDto author;
  final List<PlanOperatorSummaryDto> operators;
  final List<PlanTagSummaryDto> tags;
  final int starCount;
  final int commentCount;
  final bool isStarred;

  String? get resolvedThumbnailUrl => AppConfig.resolveMediaUrl(thumbnailUrl);

  factory PlanListItemDto.fromJson(Map<String, dynamic> json) {
    return PlanListItemDto(
      id: json['id'].toString(),
      stageId: json['stageId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      videoUrl: json['videoUrl'] as String?,
      visibility: PlanVisibility.fromJson(json['visibility']),
      contentVersion: int.tryParse(json['contentVersion'].toString()) ?? 1,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'] as String)
          : null,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      author: PlanAuthorDto.fromJson(json['author'] as Map<String, dynamic>),
      operators: (json['operators'] as List<dynamic>? ?? const [])
          .map(
            (e) => PlanOperatorSummaryDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => PlanTagSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      starCount: int.tryParse(json['starCount'].toString()) ?? 0,
      commentCount: int.tryParse(json['commentCount'].toString()) ?? 0,
      isStarred: json['isStarred'] as bool? ?? false,
    );
  }
}

class PlanDetailDto {
  const PlanDetailDto({
    required this.id,
    required this.stageId,
    this.parentPlanId,
    required this.title,
    this.description,
    this.videoUrl,
    required this.visibility,
    required this.contentVersion,
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
    this.thumbnailUrl,
    required this.author,
    this.operators = const [],
    this.tags = const [],
    required this.starCount,
    required this.commentCount,
    required this.isStarred,
  });

  final String id;
  final String stageId;
  final String? parentPlanId;
  final String title;
  final String? description;
  final String? videoUrl;
  final PlanVisibility visibility;
  final int contentVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;
  final String? thumbnailUrl;
  final PlanAuthorDto author;
  final List<PlanOperatorSummaryDto> operators;
  final List<PlanTagSummaryDto> tags;
  final int starCount;
  final int commentCount;
  final bool isStarred;

  String? get resolvedThumbnailUrl => AppConfig.resolveMediaUrl(thumbnailUrl);

  PlanDetailDto copyWith({
    int? starCount,
    bool? isStarred,
    int? commentCount,
    PlanVisibility? visibility,
    String? thumbnailUrl,
  }) {
    return PlanDetailDto(
      id: id,
      stageId: stageId,
      parentPlanId: parentPlanId,
      title: title,
      description: description,
      videoUrl: videoUrl,
      visibility: visibility ?? this.visibility,
      contentVersion: contentVersion,
      createdAt: createdAt,
      updatedAt: updatedAt,
      publishedAt: publishedAt,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      author: author,
      operators: operators,
      tags: tags,
      starCount: starCount ?? this.starCount,
      commentCount: commentCount ?? this.commentCount,
      isStarred: isStarred ?? this.isStarred,
    );
  }

  factory PlanDetailDto.fromJson(Map<String, dynamic> json) {
    return PlanDetailDto(
      id: json['id'].toString(),
      stageId: json['stageId'] as String,
      parentPlanId: json['parentPlanId']?.toString(),
      title: json['title'] as String,
      description: json['description'] as String?,
      videoUrl: json['videoUrl'] as String?,
      visibility: PlanVisibility.fromJson(json['visibility']),
      contentVersion: int.tryParse(json['contentVersion'].toString()) ?? 1,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'] as String)
          : null,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      author: PlanAuthorDto.fromJson(json['author'] as Map<String, dynamic>),
      operators: (json['operators'] as List<dynamic>? ?? const [])
          .map(
            (e) => PlanOperatorSummaryDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => PlanTagSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      starCount: int.tryParse(json['starCount'].toString()) ?? 0,
      commentCount: int.tryParse(json['commentCount'].toString()) ?? 0,
      isStarred: json['isStarred'] as bool? ?? false,
    );
  }
}
