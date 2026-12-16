import 'dart:convert';

import '../../../shared/models/operator_summary.dart';
import '../../stages/data/stage_models.dart';

class ChallengeRule {
  const ChallengeRule({
    required this.name,
    required this.headline,
    required this.description,
  });

  final String name;
  final String headline;
  final String description;
}

const List<ChallengeRule> defaultChallengeRules = [
  ChallengeRule(
    name: 'No Retreat',
    headline: 'Hold Your Ground',
    description: 'Clear the stage without manually retreating any operator. If someone falls, keep going with the remaining squad.',
  ),
  ChallengeRule(
    name: 'No Hit',
    headline: 'Untouchable Line',
    description: 'Finish the stage without letting any enemy leak or deal damage to your operators.',
  ),
  ChallengeRule(
    name: 'Melee Only',
    headline: 'Close Quarters',
    description: 'Deploy only melee-capable operators and hold the front line without ranged support.',
  ),
  ChallengeRule(
    name: '1P Relay',
    headline: 'Single-Operator Relay',
    description:
        'Keep at most one operator deployed on the battlefield at any time.',
  ),
];

class RandomizerConfig {
  const RandomizerConfig({
    this.selectedStage,
    this.squadSize = 6,
    this.selectedRuleNames = const {'No Retreat', 'No Hit'},
    this.allowedRarities = const {5, 4, 3},
    this.allowedClasses = const {
      'GUARD',
      'DEFENDER',
      'SNIPER',
      'MEDIC',
      'CASTER',
    },
    this.excludedOperators = const [],
  });

  final StageListItemDto? selectedStage;
  final int squadSize;
  final Set<String> selectedRuleNames;
  final Set<int> allowedRarities;
  final Set<String> allowedClasses;
  final List<OperatorSummary> excludedOperators;

  RandomizerConfig copyWith({
    StageListItemDto? selectedStage,
    bool clearStage = false,
    int? squadSize,
    Set<String>? selectedRuleNames,
    Set<int>? allowedRarities,
    Set<String>? allowedClasses,
    List<OperatorSummary>? excludedOperators,
  }) {
    return RandomizerConfig(
      selectedStage: clearStage ? null : (selectedStage ?? this.selectedStage),
      squadSize: squadSize ?? this.squadSize,
      selectedRuleNames: selectedRuleNames ?? this.selectedRuleNames,
      allowedRarities: allowedRarities ?? this.allowedRarities,
      allowedClasses: allowedClasses ?? this.allowedClasses,
      excludedOperators: excludedOperators ?? this.excludedOperators,
    );
  }
}

class RolledChallenge {
  const RolledChallenge({
    required this.id,
    required this.stageId,
    required this.stageCode,
    required this.ruleName,
    required this.ruleHeadline,
    required this.ruleDescription,
    required this.squadSize,
    required this.allowedRarities,
    required this.excludedNames,
    required this.rolledSquad,
    required this.createdAt,
  });

  final String id;
  final String stageId;
  final String stageCode;
  final String ruleName;
  final String ruleHeadline;
  final String ruleDescription;
  final int squadSize;
  final List<int> allowedRarities;
  final List<String> excludedNames;
  final List<OperatorSummary> rolledSquad;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'stageId': stageId,
    'stageCode': stageCode,
    'ruleName': ruleName,
    'ruleHeadline': ruleHeadline,
    'ruleDescription': ruleDescription,
    'squadSize': squadSize,
    'allowedRarities': allowedRarities,
    'excludedNames': excludedNames,
    'rolledSquad': rolledSquad
        .map(
          (op) => {
            'operatorId': op.operatorId,
            'name': op.name,
            'rarity': op.rarity,
            'profession': op.operatorClass,
            'subProfessionId': op.archetypeId,
            'avatarUrl': op.avatarUrl,
          },
        )
        .toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory RolledChallenge.fromJson(Map<String, dynamic> json) {
    return RolledChallenge(
      id: json['id'] as String,
      stageId: json['stageId'] as String,
      stageCode: json['stageCode'] as String,
      ruleName: json['ruleName'] as String,
      ruleHeadline: json['ruleHeadline'] as String,
      ruleDescription: json['ruleDescription'] as String,
      squadSize: (json['squadSize'] as num).toInt(),
      allowedRarities: (json['allowedRarities'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      excludedNames: (json['excludedNames'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      rolledSquad: (json['rolledSquad'] as List<dynamic>)
          .map((e) => OperatorSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static String encodeList(List<RolledChallenge> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<RolledChallenge> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => RolledChallenge.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
