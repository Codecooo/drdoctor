class StageListItemDto {
  const StageListItemDto({
    required this.stageId,
    required this.code,
    required this.name,
    required this.category,
    required this.status,
    required this.schemaVersion,
    required this.sourceRevision,
    required this.updatedAt,
  });

  final String stageId;
  final String? code;
  final String? name;
  final String? category;
  final String status;
  final int schemaVersion;
  final String sourceRevision;
  final DateTime updatedAt;

  String get displayCode =>
      (code != null && code!.trim().isNotEmpty) ? code!.trim() : stageId;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name!.trim() : displayCode;

  factory StageListItemDto.fromJson(Map<String, dynamic> json) {
    return StageListItemDto(
      stageId: json['stageId'] as String,
      code: json['code'] as String?,
      name: json['name'] as String?,
      category: json['category'] as String?,
      status: json['status'] as String,
      schemaVersion: int.tryParse(json['schemaVersion'].toString()) ?? 1,
      sourceRevision: json['sourceRevision'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
