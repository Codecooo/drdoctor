import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../shared/models/operator_summary.dart';
import '../../stages/data/stage_models.dart';
import 'randomizer_models.dart';

class RandomizerException implements Exception {
  const RandomizerException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RandomizerEngine {
  RandomizerEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  RolledChallenge roll({
    required RandomizerConfig config,
    required List<StageListItemDto> availableStages,
    required List<OperatorSummary> availableOperators,
  }) {
    final stage =
        config.selectedStage ??
        (availableStages.isNotEmpty
            ? availableStages[_random.nextInt(availableStages.length)]
            : null);
    if (stage == null) {
      throw const RandomizerException(
        'No stages available to roll. Load the stage catalog and try again.',
      );
    }

    if (config.selectedRuleNames.isEmpty) {
      throw const RandomizerException(
        'Select at least one tag in the tag pool.',
      );
    }
    if (config.allowedRarities.isEmpty) {
      throw const RandomizerException('Select at least one allowed rarity.');
    }
    if (config.allowedClasses.isEmpty) {
      throw const RandomizerException('Select at least one allowed class.');
    }

    final excludedIds = config.excludedOperators
        .map((op) => op.operatorId)
        .toSet();
    final allowedUpperClasses = config.allowedClasses
        .map((c) => c.toUpperCase())
        .toSet();

    final eligible = availableOperators.where((op) {
      if (excludedIds.contains(op.operatorId)) return false;
      if (!config.allowedRarities.contains(op.rarity)) return false;
      if (!allowedUpperClasses.contains(op.operatorClass.toUpperCase())) {
        return false;
      }
      return true;
    }).toList();

    if (eligible.length < config.squadSize) {
      throw RandomizerException(
        'Only ${eligible.length} eligible operators match your restrictions, '
        'but squad size is ${config.squadSize}. Relax rarity, class, or exclusions.',
      );
    }

    eligible.shuffle(_random);
    final rolledSquad = eligible.take(config.squadSize).toList();

    final ruleNames = config.selectedRuleNames.toList();
    final chosenRuleName = ruleNames[_random.nextInt(ruleNames.length)];
    final rule = defaultChallengeRules.firstWhere(
      (r) => r.name == chosenRuleName,
      orElse: () => ChallengeRule(
        name: chosenRuleName,
        headline: chosenRuleName,
        description:
            'Clear stage ${stage.displayCode} following the $chosenRuleName rule.',
      ),
    );

    final sortedRarities = config.allowedRarities.toList()
      ..sort((a, b) => b.compareTo(a));

    return RolledChallenge(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      stageId: stage.stageId,
      stageCode: stage.displayCode,
      ruleName: rule.name,
      ruleHeadline: rule.headline,
      ruleDescription: rule.description,
      squadSize: config.squadSize,
      allowedRarities: sortedRarities,
      excludedNames: config.excludedOperators.map((op) => op.name).toList(),
      rolledSquad: rolledSquad,
      createdAt: DateTime.now().toUtc(),
    );
  }
}

abstract interface class SavedRandomizerStorage {
  Future<List<RolledChallenge>> readAll();
  Future<void> save(RolledChallenge challenge);
  Future<void> delete(String id);
}

class LocalSavedRandomizerStorage implements SavedRandomizerStorage {
  LocalSavedRandomizerStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _storageKey = 'drdoctor_saved_randomizers_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<List<RolledChallenge>> readAll() async {
    final raw = await _storage.read(key: _storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return RolledChallenge.decodeList(raw);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(RolledChallenge challenge) async {
    final current = await readAll();
    final updated = [
      challenge,
      ...current.where((item) => item.id != challenge.id),
    ];
    await _storage.write(
      key: _storageKey,
      value: RolledChallenge.encodeList(updated),
    );
  }

  @override
  Future<void> delete(String id) async {
    final current = await readAll();
    final updated = current.where((item) => item.id != id).toList();
    await _storage.write(
      key: _storageKey,
      value: RolledChallenge.encodeList(updated),
    );
  }
}

final savedRandomizerStorageProvider = Provider<SavedRandomizerStorage>((ref) {
  return LocalSavedRandomizerStorage();
});

final savedRandomizersProvider = FutureProvider<List<RolledChallenge>>((ref) {
  return ref.watch(savedRandomizerStorageProvider).readAll();
});
