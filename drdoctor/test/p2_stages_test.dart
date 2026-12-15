import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/app/app.dart';
import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/network/network_providers.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/stages/data/stage_repository.dart';
import 'package:drdoctor/features/strategy/presentation/choose_stage_screen.dart';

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

void main() {
  test(
    'StageRepository sends documented page, pageSize, and category params',
    () async {
      final dio = createApiDio(
        tokenStorage: _EmptyTokenStorage(),
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          expect(options.path, '/api/stages');
          expect(options.queryParameters['page'], 2);
          expect(options.queryParameters['pageSize'], 40);
          expect(options.queryParameters['category'], 'MAIN');
          return _jsonResponse({
            'items': [
              {
                'stageId': 'main_01-07',
                'code': '1-7',
                'name': 'The Tyrant',
                'category': 'MAIN',
                'status': 'complete',
                'schemaVersion': 3,
                'sourceRevision': 'rev1',
                'updatedAt': '2026-01-01T00:00:00Z',
              },
            ],
            'page': 2,
            'pageSize': 40,
            'totalCount': 41,
            'totalPages': 2,
          }, 200);
        }),
      );

      final repo = StageRepository(dio);
      final res = await repo.fetchStages(
        page: 2,
        pageSize: 40,
        category: 'MAIN',
      );
      expect(res.items, hasLength(1));
      expect(res.items.first.displayCode, '1-7');
      expect(res.hasNextPage, isFalse);
    },
  );

  testWidgets('ChooseStageScreen shows error/retry when API fails', (
    tester,
  ) async {
    var shouldFail = true;
    final dio = createApiDio(
      tokenStorage: _EmptyTokenStorage(),
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (shouldFail) {
          return _jsonResponse({'detail': 'Stages unavailable'}, 500);
        }
        return _jsonResponse({
          'items': [
            {
              'stageId': 'main_01-07',
              'code': '1-7',
              'name': 'The Tyrant',
              'category': 'MAIN',
              'status': 'complete',
              'schemaVersion': 3,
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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(_EmptyTokenStorage()),
          dioProvider.overrideWithValue(dio),
        ],
        child: const MaterialApp(home: ChooseStageScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stages unavailable'), findsOneWidget);
    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('1-7'), findsOneWidget);
    expect(find.text('The Tyrant'), findsOneWidget);
  });

  testWidgets(
    'ChooseStageScreen filters stages and carries selection to Create',
    (tester) async {
      final dio = createApiDio(
        tokenStorage: _EmptyTokenStorage(),
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/tags') {
            return _jsonResponse([], 200);
          }
          if (options.path == '/api/stages') {
            return _jsonResponse({
              'items': [
                {
                  'stageId': 'main_01-07',
                  'code': '1-7',
                  'name': 'The Tyrant',
                  'category': 'MAIN',
                  'status': 'complete',
                  'schemaVersion': 3,
                  'sourceRevision': 'rev1',
                  'updatedAt': '2026-01-01T00:00:00Z',
                },
                {
                  'stageId': 'act_ea-ex-8',
                  'code': 'EA-EX-8',
                  'name': 'Relay Practice',
                  'category': 'EVENT',
                  'status': 'complete',
                  'schemaVersion': 3,
                  'sourceRevision': 'rev1',
                  'updatedAt': '2026-01-01T00:00:00Z',
                },
              ],
              'page': 1,
              'pageSize': 40,
              'totalCount': 2,
              'totalPages': 1,
            }, 200);
          }
          return _jsonResponse({}, 404);
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(_EmptyTokenStorage()),
            dioProvider.overrideWithValue(dio),
          ],
          child: const DrDoctorApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Planner'));
      await tester.pumpAndSettle();

      expect(find.text('Choose a Stage'), findsOneWidget);
      expect(find.text('1-7'), findsOneWidget);
      expect(find.text('EA-EX-8'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'EA-EX');
      await tester.pumpAndSettle();

      expect(find.text('1-7'), findsNothing);
      expect(find.text('EA-EX-8'), findsOneWidget);

      await tester.tap(find.text('EA-EX-8'));
      await tester.pumpAndSettle();

      expect(find.text('Create & Publish'), findsOneWidget);
      expect(find.text('New Showcase · EA-EX-8'), findsOneWidget);
    },
  );
}
