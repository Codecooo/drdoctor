/// Client model for operator summary/catalog items.
///
/// Explicitly maps backend `profession` -> [operatorClass] and
/// `subProfessionId` / `sub_profession_id` -> [archetypeId] per project rules.
class OperatorSummary {
  const OperatorSummary({
    required this.operatorId,
    required this.name,
    required this.rarity,
    required this.operatorClass,
    required this.archetypeId,
    this.avatarUrl,
  });

  final String operatorId;
  final String name;
  final int rarity;
  final String operatorClass;
  final String archetypeId;
  final String? avatarUrl;

  factory OperatorSummary.fromJson(Map<String, dynamic> json) {
    return OperatorSummary(
      operatorId: json['operatorId'] as String,
      name: json['name'] as String,
      rarity: (json['rarity'] as num).toInt(),
      operatorClass: (json['profession'] ?? '') as String,
      archetypeId:
          (json['subProfessionId'] ?? json['sub_profession_id'] ?? '')
              as String,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}
