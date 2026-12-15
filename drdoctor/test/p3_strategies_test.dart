import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/core/config/app_config.dart';
import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/network/network_providers.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/search/presentation/search_screen.dart';
import 'package:drdoctor/features/strategy/data/strategy_repository.dart';
import 'package:drdoctor/features/strategy/presentation/all_strategies_screen.dart';
import 'package:drdoctor/features/strategy/presentation/strategy_detail_screen.dart';
import 'package:drdoctor/features/tags/data/tag_dto.dart';
import 'package:drdoctor/features/tags/data/tag_repository.dart';

class _EmptyTokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<AuthTokens?> readTokens() async => null;

  @override
  Future<void> writeTokens(AuthTokens tokens) async {}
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

Map<String, dynamic> _samplePlanJson({
  String id = 'plan-1',
  String title = 'EA-EX-8 · Relay Practice',
}) {
  return {
    'id': id,
    'stageId': 'act_ea-ex-8',
    'title': title,
    'description': 'Start with Myrtle to build DP.',
    'videoUrl': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'visibility': 'Public',
    'contentVersion': 1,
    'createdAt': '2026-01-01T00:00:00Z',
    'updatedAt': '2026-01-02T00:00:00Z',
    'publishedAt': '2026-01-02T00:00:00Z',
    'thumbnailUrl': '/api/plans/$id/thumbnail',
    'author': {'id': 'user-1', 'userName': 'chayoon@rhodes.org'},
    'operators': [],
    'tags': [
      {'id': 't1', 'name': '1P Relay', 'slug': '1p-relay'},
    ],
    'starCount': 24,
    'commentCount': 2,
    'isStarred': false,
  };
}

void main() {
  test(
    'StrategyRepository sends documented filters without invented q param',
    () async {
      final dio = createApiDio(
        tokenStorage: _EmptyTokenStorage(),
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          expect(options.path, '/api/plans/public');
          expect(options.queryParameters.containsKey('q'), isFalse);
          expect(options.queryParameters['sort'], 'popular');
          expect(options.queryParameters['stageId'], 'main_01-07');
          expect(options.uri.queryParametersAll['tag'], ['afk', 'low-rarity']);

          return _jsonResponse({
            'items': [_samplePlanJson()],
            'page': 1,
            'pageSize': 20,
            'totalCount': 1,
            'totalPages': 1,
          }, 200);
        }),
      );

      final repo = StrategyRepository(dio);
      final res = await repo.fetchPublicPlans(
        sort: 'popular',
        stageId: 'main_01-07',
        tagSlugs: const ['afk', 'low-rarity'],
      );

      expect(res.items, hasLength(1));
      expect(res.items.first.author.displayUsername, 'chayoon');
      expect(
        res.items.first.resolvedThumbnailUrl,
        '${AppConfig.apiBaseUrl}/api/plans/plan-1/thumbnail',
      );
    },
  );

  testWidgets(
    'AllStrategiesScreen shows empty state when no strategy present',
    (tester) async {
      final dio = createApiDio(
        tokenStorage: _EmptyTokenStorage(),
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          return _jsonResponse({
            'items': [],
            'page': 1,
            'pageSize': 20,
            'totalCount': 0,
            'totalPages': 0,
          }, 200);
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(_EmptyTokenStorage()),
            dioProvider.overrideWithValue(dio),
          ],
          child: const MaterialApp(home: AllStrategiesScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No strategies present'), findsOneWidget);
    },
  );

  testWidgets('AllStrategiesScreen shows error and retries on failure', (
    tester,
  ) async {
    var shouldFail = true;
    final dio = createApiDio(
      tokenStorage: _EmptyTokenStorage(),
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (shouldFail) {
          return _jsonResponse({'detail': 'Backend offline'}, 503);
        }
        return _jsonResponse({
          'items': [_samplePlanJson()],
          'page': 1,
          'pageSize': 20,
          'totalCount': 1,
          'totalPages': 1,
        }, 200);
      }),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(_EmptyTokenStorage()),
          dioProvider.overrideWithValue(dio),
        ],
        child: const MaterialApp(home: AllStrategiesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Backend offline'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('EA-EX-8 · Relay Practice'), findsOneWidget);
  });

  testWidgets('SearchScreen filters by tag and client-side title', (
    tester,
  ) async {
    final dio = createApiDio(
      tokenStorage: _EmptyTokenStorage(),
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        return _jsonResponse({
          'items': [
            _samplePlanJson(id: 'p1', title: 'EA-EX-8 · Relay Practice'),
            _samplePlanJson(id: 'p2', title: '1-7 · Budget Clear'),
          ],
          'page': 1,
          'pageSize': 40,
          'totalCount': 2,
          'totalPages': 1,
        }, 200);
      }),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(_EmptyTokenStorage()),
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
        child: const MaterialApp(home: SearchScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1P Relay'));
    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search strategies'));
    await tester.pumpAndSettle();

    expect(find.text('EA-EX-8 · Relay Practice'), findsOneWidget);
    expect(find.text('1-7 · Budget Clear'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 250));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter a strategy title'),
      'Budget',
    );
    await tester.pumpAndSettle();

    expect(find.text('EA-EX-8 · Relay Practice'), findsNothing);
    expect(find.text('1-7 · Budget Clear'), findsOneWidget);
  });

  testWidgets(
    'StrategyDetailScreen renders video URL, description, and counts',
    (tester) async {
      final dio = createApiDio(
        tokenStorage: _EmptyTokenStorage(),
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          expect(options.path, '/api/plans/plan-1');
          return _jsonResponse({
            ..._samplePlanJson(),
            'parentPlanId': null,
            'content': {'version': 1, 'placements': [], 'notes': ''},
          }, 200);
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(_EmptyTokenStorage()),
            dioProvider.overrideWithValue(dio),
          ],
          child: const MaterialApp(
            home: StrategyDetailScreen(planId: 'plan-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EA-EX-8 · Relay Practice'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('YOUTUBE'), findsOneWidget);
      expect(find.text('Open Video Showcase'), findsOneWidget);
      expect(find.text('Start with Myrtle to build DP.'), findsOneWidget);
      expect(find.text('24 Stars'), findsOneWidget);
      expect(find.text('2 Comments'), findsOneWidget);
    },
  );
}
