class TagDto {
  const TagDto({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.displayOrder,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final int displayOrder;

  factory TagDto.fromJson(Map<String, dynamic> json) {
    return TagDto(
      id: json['id'].toString(),
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      displayOrder: (json['displayOrder'] as num).toInt(),
    );
  }
}
