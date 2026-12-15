import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/network/network_providers.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/operators/data/operator_repository.dart';
import 'package:drdoctor/features/strategy/data/strategy_repository.dart';
import 'package:drdoctor/features/strategy/presentation/create_strategy_screen.dart';
import 'package:drdoctor/features/strategy/presentation/strategy_detail_screen.dart';
import 'package:drdoctor/features/tags/data/tag_dto.dart';
import 'package:drdoctor/features/tags/data/tag_repository.dart';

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

Map<String, dynamic> _planDetailJson({
  String id = 'plan-created',
  String visibility = 'Private',
  String? parentPlanId,
}) {
  return {
    'id': id,
    'stageId': 'act_ea-ex-8',
    'parentPlanId': parentPlanId,
    'title': 'EA-EX-8 · Relay Practice',
    'description': 'Clear notes',
    'videoUrl': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'visibility': visibility,
    'content': {'version': 1, 'placements': [], 'notes': ''},
    'contentVersion': 1,
    'createdAt': '2026-01-01T00:00:00Z',
    'updatedAt': '2026-01-01T00:00:00Z',
    'publishedAt': visibility == 'Public' ? '2026-01-01T00:00:00Z' : null,
    'thumbnailUrl': null,
    'author': {'id': 'u1', 'userName': 'doctor@rhodes.org'},
    'operators': [],
    'tags': [],
    'starCount': 0,
    'commentCount': 0,
    'isStarred': false,
  };
}

void main() {
  test(
    'StrategyRepository create, thumbnail multipart upload, and publish',
    () async {
      final storage = _MemoryTokenStorage(
        const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
      );
      var createBody = <String, dynamic>{};
      var uploadedFieldIsFile = false;
      var publishCalled = false;

      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.method == 'POST' && options.path == '/api/plans') {
            createBody = options.data as Map<String, dynamic>;
            return _jsonResponse(_planDetailJson(), 201);
          }
          if (options.method == 'PUT' &&
              options.path == '/api/plans/plan-created/thumbnail') {
            final form = options.data as FormData;
            uploadedFieldIsFile = form.files.any(
              (entry) => entry.key == 'file',
            );
            return _jsonResponse({
              'planId': 'plan-created',
              'thumbnailUrl': '/api/plans/plan-created/thumbnail',
              'contentType': 'image/png',
              'updatedAt': '2026-01-01T00:00:00Z',
            }, 200);
          }
          if (options.method == 'PUT' &&
              options.path == '/api/plans/plan-created/publish') {
            publishCalled = true;
            return _jsonResponse(_planDetailJson(visibility: 'Public'), 200);
          }
          return _jsonResponse({}, 404);
        }),
      );

      final repo = StrategyRepository(dio);
      final created = await repo.createPlan(
        stageId: 'act_ea-ex-8',
        title: 'EA-EX-8 · Relay Practice',
        description: 'Clear notes',
        videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        tagIds: const ['t1'],
      );
      expect(created.id, 'plan-created');
      expect(createBody['content'], {
        'version': 1,
        'placements': [],
        'notes': '',
      });
      expect(createBody['tagIds'], ['t1']);

      final thumbUrl = await repo.uploadThumbnail(
        planId: created.id,
        bytes: const [137, 80, 78, 71],
        filename: 'cover.png',
      );
      expect(uploadedFieldIsFile, isTrue);
      expect(thumbUrl, '/api/plans/plan-created/thumbnail');

      final published = await repo.publishPlan(created.id);
      expect(publishCalled, isTrue);
      expect(published.visibility.label, 'PUBLIC');
    },
  );

  testWidgets('CreateStrategyScreen requires auth when unauthenticated', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [tokenStorageProvider.overrideWithValue(storage)],
        child: const MaterialApp(
          home: CreateStrategyScreen(initialStageId: 'act_ea-ex-8'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in to publish'), findsOneWidget);
  });

  testWidgets(
    'CreateStrategyScreen validates inputs and preserves draft on publish failure',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final storage = _MemoryTokenStorage(
        const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
      );
      var createCalls = 0;
      var publishCalls = 0;

      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/auth/manage/info') {
            return _jsonResponse({
              'email': 'doctor@rhodes.org',
              'isEmailConfirmed': true,
            }, 200);
          }
          if (options.method == 'POST' && options.path == '/api/plans') {
            createCalls++;
            return _jsonResponse(_planDetailJson(), 201);
          }
          if (options.method == 'PUT' &&
              options.path == '/api/plans/plan-created/publish') {
            publishCalls++;
            return _jsonResponse({'detail': 'Publish failed temporarily'}, 500);
          }
          return _jsonResponse({}, 404);
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(storage),
            dioProvider.overrideWithValue(dio),
            tagsProvider.overrideWith(
              (ref) async => const [
                TagDto(
                  id: 't1',
                  name: '1P Relay',
                  slug: '1p-relay',
                  displayOrder: 1,
                ),
              ],
            ),
          ],
          child: const MaterialApp(
            home: CreateStrategyScreen(initialStageId: 'act_ea-ex-8'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'EA-EX-8 · Relay Practice'),
        'EA-EX-8 · Relay Practice',
      );
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'https://www.youtube.com/watch?v=...',
        ),
        'not-a-url',
      );

      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publish plan'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid absolute HTTP/HTTPS URL.'),
        findsOneWidget,
      );

      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'https://www.youtube.com/watch?v=...',
        ),
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      );
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publish plan'));
      await tester.pumpAndSettle();

      expect(createCalls, 1);
      expect(publishCalls, 1);
      expect(find.text('Retry Publish'), findsOneWidget);
      expect(find.text('PRIVATE DRAFT'), findsOneWidget);

      await tester.tap(find.text('Retry Publish'));
      await tester.pumpAndSettle();

      // Draft was preserved so POST /api/plans was NOT called a second time.
      expect(createCalls, 1);
      expect(publishCalls, 2);
    },
  );

  testWidgets(
    'StrategyDetailScreen shows FORKED FROM card when parentPlanId set',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final storage = _MemoryTokenStorage();
      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/plans/fork-1') {
            return _jsonResponse(
              _planDetailJson(
                id: 'fork-1',
                visibility: 'Public',
                parentPlanId: 'parent-99',
              ),
              200,
            );
          }
          if (options.path == '/api/plans/public') {
            return _jsonResponse({
              'items': [],
              'page': 1,
              'pageSize': 4,
              'totalCount': 0,
              'totalPages': 0,
            }, 200);
          }
          return _jsonResponse({}, 404);
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(storage),
            dioProvider.overrideWithValue(dio),
          ],
          child: const MaterialApp(
            home: StrategyDetailScreen(planId: 'fork-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FORKED STRATEGY'), findsOneWidget);
      expect(find.text('FORKED FROM'), findsOneWidget);
      expect(find.text('View parent strategy (parent-99)'), findsOneWidget);
    },
  );

  test(
    'OperatorRepository sends profession wire param and maps Class/Archetype',
    () async {
      final dio = createApiDio(
        tokenStorage: _MemoryTokenStorage(),
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          expect(options.path, '/api/operators');
          expect(options.queryParameters['profession'], 'VANGUARD');
          return _jsonResponse({
            'items': [
              {
                'operatorId': 'char_151_myrtle',
                'name': 'Myrtle',
                'appellation': 'Myrtle',
                'rarity': 4,
                'profession': 'VANGUARD',
                'subProfessionId': 'bearer',
                'position': 'MELEE',
                'tags': [],
                'avatarUrl': null,
                'status': 'complete',
                'schemaVersion': 1,
                'sourceRevision': 'rev1',
                'updatedAt': '2026-01-01T00:00:00Z',
              },
            ],
            'page': 1,
            'pageSize': 40,
            'totalCount': 1,
            'totalPages': 1,
          }, 200);
        }),
      );

      final repo = OperatorRepository(dio);
      final res = await repo.fetchOperators(operatorClass: 'VANGUARD');
      expect(res.items, hasLength(1));
      expect(res.items.first.name, 'Myrtle');
      expect(res.items.first.operatorClass, 'VANGUARD');
      expect(res.items.first.archetypeId, 'bearer');
    },
  );

  testWidgets('CreateStrategyScreen picks operators and sends v1 placements', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = _MemoryTokenStorage(
      const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
    );
    Map<String, dynamic>? capturedBody;

    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (options.path == '/api/auth/manage/info') {
          return _jsonResponse({
            'email': 'doctor@rhodes.org',
            'isEmailConfirmed': true,
          }, 200);
        }
        if (options.path == '/api/operators') {
          return _jsonResponse({
            'items': [
              {
                'operatorId': 'char_151_myrtle',
                'name': 'Myrtle',
                'appellation': 'Myrtle',
                'rarity': 4,
                'profession': 'VANGUARD',
                'subProfessionId': 'bearer',
                'position': 'MELEE',
                'tags': [],
                'avatarUrl': null,
                'status': 'complete',
                'schemaVersion': 1,
                'sourceRevision': 'rev1',
                'updatedAt': '2026-01-01T00:00:00Z',
              },
            ],
            'page': 1,
            'pageSize': 40,
            'totalCount': 1,
            'totalPages': 1,
          }, 200);
        }
        if (options.method == 'POST' && options.path == '/api/plans') {
          capturedBody = options.data as Map<String, dynamic>;
          return _jsonResponse(_planDetailJson(), 201);
        }
        return _jsonResponse({}, 404);
      }),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          dioProvider.overrideWithValue(dio),
          tagsProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(
          home: CreateStrategyScreen(initialStageId: 'act_ea-ex-8'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'EA-EX-8 · Relay Practice'),
      'EA-EX-8 · Myrtle Clear',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'https://www.youtube.com/watch?v=...'),
      'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    );

    await tester.tap(find.text('+ Add operator'));
    await tester.pumpAndSettle();
    expect(find.text('Select Operators'), findsOneWidget);
    await tester.tap(find.text('Myrtle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Myrtle  ×'), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();

    final content = capturedBody?['content'] as Map<String, dynamic>?;
    final placements = content?['placements'] as List<dynamic>?;
    expect(placements, hasLength(1));
    expect(
      (placements!.first as Map<String, dynamic>)['operatorId'],
      'char_151_myrtle',
    );
  });
}
