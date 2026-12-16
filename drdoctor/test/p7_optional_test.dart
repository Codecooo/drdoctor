import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/randomizer/data/randomizer_models.dart';
import 'package:drdoctor/features/randomizer/data/randomizer_service.dart';
import 'package:drdoctor/features/randomizer/presentation/generated_randomizer_popup.dart';
import 'package:drdoctor/features/randomizer/presentation/saved_randomizers_sheet.dart';
import 'package:drdoctor/features/stages/data/stage_models.dart';
import 'package:drdoctor/features/strategy/data/strategy_repository.dart';
import 'package:drdoctor/shared/models/operator_summary.dart';

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage([this._tokens]);
  AuthTokens? _tokens;

  @override
  Future<void> clearTokens() async => _tokens = null;

  @override
  Future<AuthTokens?> readTokens() async => _tokens;

  @override
  Future<void> writeTokens(AuthTokens tokens) async => _tokens = tokens;
}

class _MemorySavedRandomizerStorage implements SavedRandomizerStorage {
  final List<RolledChallenge> _items = [];

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<RolledChallenge>> readAll() async => List.unmodifiable(_items);

  @override
  Future<void> save(RolledChallenge challenge) async {
    _items.removeWhere((item) => item.id == challenge.id);
    _items.insert(0, challenge);
  }
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);
}

ResponseBody _jsonResponse(Object? body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  final sampleStage = StageListItemDto(
    stageId: 'main_01-07',
    code: '1-7',
    name: 'The Tyrant',
    category: 'MAIN',
    status: 'complete',
    schemaVersion: 3,
    sourceRevision: 'r1',
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  final sampleOperators = [
    const OperatorSummary(
      operatorId: 'char_151_myrtle',
      name: 'Myrtle',
      rarity: 4,
      operatorClass: 'VANGUARD',
      archetypeId: 'bearer',
    ),
    const OperatorSummary(
      operatorId: 'char_102_texas',
      name: 'Texas',
      rarity: 5,
      operatorClass: 'VANGUARD',
      archetypeId: 'pioneer',
    ),
    const OperatorSummary(
      operatorId: 'char_002_amiya',
      name: 'Amiya',
      rarity: 5,
      operatorClass: 'CASTER',
      archetypeId: 'corecaster',
    ),
    const OperatorSummary(
      operatorId: 'char_103_angel',
      name: 'Exusiai',
      rarity: 6,
      operatorClass: 'SNIPER',
      archetypeId: 'fastshot',
    ),
    const OperatorSummary(
      operatorId: 'char_124_kroos',
      name: 'Kroos',
      rarity: 3,
      operatorClass: 'SNIPER',
      archetypeId: 'fastshot',
    ),
    const OperatorSummary(
      operatorId: 'char_208_melan',
      name: 'Melantha',
      rarity: 3,
      operatorClass: 'GUARD',
      archetypeId: 'fearless',
    ),
    const OperatorSummary(
      operatorId: 'char_150_snakek',
      name: 'Cuora',
      rarity: 4,
      operatorClass: 'DEFENDER',
      archetypeId: 'protector',
    ),
    const OperatorSummary(
      operatorId: 'char_181_flower',
      name: 'Perfumer',
      rarity: 4,
      operatorClass: 'MEDIC',
      archetypeId: 'ringhealer',
    ),
    const OperatorSummary(
      operatorId: 'char_140_whitew',
      name: 'Lappland',
      rarity: 5,
      operatorClass: 'GUARD',
      archetypeId: 'lord',
    ),
  ];

  test(
    'RandomizerEngine respects squad size, rarities, classes, and exclusions',
    () {
      final engine = RandomizerEngine(random: Random(42));
      final config = RandomizerConfig(
        selectedStage: sampleStage,
        squadSize: 6,
        selectedRuleNames: const {'No Retreat'},
        allowedRarities: const {5, 4, 3},
        allowedClasses: const {
          'GUARD',
          'DEFENDER',
          'SNIPER',
          'MEDIC',
          'CASTER',
        },
        excludedOperators: [sampleOperators.first], // Exclude Myrtle
      );

      final rolled = engine.roll(
        config: config,
        availableStages: [sampleStage],
        availableOperators: sampleOperators,
      );

      expect(rolled.stageCode, '1-7');
      expect(rolled.ruleName, 'No Retreat');
      expect(rolled.rolledSquad, hasLength(6));
      expect(rolled.rolledSquad.any((op) => op.rarity == 6), isFalse);
      expect(
        rolled.rolledSquad.any((op) => op.operatorId == 'char_151_myrtle'),
        isFalse,
      );
      expect(rolled.excludedNames, ['Myrtle']);
    },
  );

  test(
    'RandomizerEngine throws when eligible pool is smaller than squad size',
    () {
      final engine = RandomizerEngine(random: Random(1));
      final config = const RandomizerConfig(
        squadSize: 10,
        allowedRarities: {3},
        allowedClasses: {'SNIPER'},
      );

      expect(
        () => engine.roll(
          config: config,
          availableStages: [sampleStage],
          availableOperators: sampleOperators,
        ),
        throwsA(isA<RandomizerException>()),
      );
    },
  );

  testWidgets(
    'GeneratedRandomizerPopup saves challenge and SavedRandomizersSheet displays it',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final savedStorage = _MemorySavedRandomizerStorage();
      final rolled = RandomizerEngine(random: Random(7)).roll(
        config: const RandomizerConfig(
          squadSize: 4,
          selectedRuleNames: {'No Retreat'},
          allowedRarities: {5, 4, 3},
          allowedClasses: {'GUARD', 'DEFENDER', 'SNIPER', 'MEDIC', 'CASTER'},
        ),
        availableStages: [sampleStage],
        availableOperators: sampleOperators,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedRandomizerStorageProvider.overrideWithValue(savedStorage),
          ],
          child: MaterialApp(
            home: Scaffold(body: GeneratedRandomizerPopup(challenge: rolled)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Challenge Rolled'), findsOneWidget);
      expect(find.text('Save challenge'), findsOneWidget);

      await tester.tap(find.text('Save challenge'));
      await tester.pumpAndSettle();

      expect(find.text('Saved to device'), findsOneWidget);
      expect(await savedStorage.readAll(), hasLength(1));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            savedRandomizerStorageProvider.overrideWithValue(savedStorage),
          ],
          child: const MaterialApp(
            home: Scaffold(body: SavedRandomizersSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Saved Challenges'), findsOneWidget);
      expect(find.text('1-7  ·  No Retreat'), findsOneWidget);
    },
  );

  test('StrategyRepository.forkPlan calls POST /api/plans/{id}/fork', () async {
    final storage = _MemoryTokenStorage(
      const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
    );
    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        expect(options.method, 'POST');
        expect(options.path, '/api/plans/parent-1/fork');
        return _jsonResponse({
          'id': 'fork-99',
          'stageId': 'act_ea-ex-8',
          'parentPlanId': 'parent-1',
          'title': 'EA-EX-8 · Relay Practice (Fork)',
          'description': 'Desc',
          'videoUrl': null,
          'visibility': 'Private',
          'content': {'version': 1, 'placements': [], 'notes': ''},
          'contentVersion': 1,
          'createdAt': '2026-01-01T00:00:00Z',
          'updatedAt': '2026-01-01T00:00:00Z',
          'publishedAt': null,
          'thumbnailUrl': null,
          'author': {'id': 'u2', 'userName': 'moss@rhodes.org'},
          'operators': [],
          'tags': [],
          'starCount': 0,
          'commentCount': 0,
          'isStarred': false,
        }, 201);
      }),
    );

    final repo = StrategyRepository(dio);
    final fork = await repo.forkPlan('parent-1');
    expect(fork.id, 'fork-99');
    expect(fork.parentPlanId, 'parent-1');
    expect(fork.visibility.label, 'PRIVATE');
  });
}
