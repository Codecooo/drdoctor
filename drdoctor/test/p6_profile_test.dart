import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/network/network_providers.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/profile/presentation/my_strategies_screen.dart';
import 'package:drdoctor/features/profile/presentation/profile_screen.dart';
import 'package:drdoctor/features/profile/presentation/starred_strategies_screen.dart';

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

Map<String, dynamic> _myPlanJson({
  String id = 'mine-1',
  String visibility = 'Public',
  int starCount = 12,
}) {
  return {
    'id': id,
    'stageId': 'act_ea-ex-8',
    'title': 'EA-EX-8 · Relay Practice',
    'description': 'Start with Myrtle.',
    'videoUrl': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'visibility': visibility,
    'contentVersion': 1,
    'createdAt': '2026-01-01T00:00:00Z',
    'updatedAt': '2026-01-01T00:00:00Z',
    'publishedAt': visibility == 'Public' ? '2026-01-01T00:00:00Z' : null,
    'thumbnailUrl': null,
    'author': {'id': 'u1', 'userName': 'chayoon@rhodes.org'},
    'operators': [],
    'tags': [
      {'id': 't1', 'name': '1P Relay', 'slug': '1p-relay'},
    ],
    'starCount': starCount,
    'commentCount': 0,
    'isStarred': false,
  };
}

void main() {
  testWidgets('ProfileScreen renders dossier, stats, and account info', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = _MemoryTokenStorage(
      const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
    );

    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (options.path == '/api/auth/manage/info') {
          return _jsonResponse({
            'email': 'chayoon@rhodes.org',
            'isEmailConfirmed': true,
          }, 200);
        }
        if (options.path == '/api/plans/mine') {
          return _jsonResponse({
            'items': [_myPlanJson(starCount: 24)],
            'page': 1,
            'pageSize': 20,
            'totalCount': 1,
            'totalPages': 1,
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
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('chayoon'), findsOneWidget);
    expect(find.text('@chayoon'), findsOneWidget);
    expect(find.text('chayoon@rhodes.org'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('Stars earned'), findsOneWidget);
    expect(find.text('My Strategies / Plans'), findsOneWidget);
    expect(find.text('Starred Strategies'), findsOneWidget);
    expect(find.text('Unofficial fan project'), findsOneWidget);
  });

  testWidgets(
    'MyStrategiesScreen lists own plans and supports unpublish/delete',
    (tester) async {
      final storage = _MemoryTokenStorage(
        const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
      );

      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/auth/manage/info') {
            return _jsonResponse({
              'email': 'chayoon@rhodes.org',
              'isEmailConfirmed': true,
            }, 200);
          }
          if (options.method == 'GET' && options.path == '/api/plans/mine') {
            return _jsonResponse({
              'items': [_myPlanJson(visibility: 'Public')],
              'page': 1,
              'pageSize': 20,
              'totalCount': 1,
              'totalPages': 1,
            }, 200);
          }
          if (options.method == 'PUT' &&
              options.path == '/api/plans/mine-1/unpublish') {
            return _jsonResponse({
              ..._myPlanJson(visibility: 'Private'),
              'parentPlanId': null,
              'content': {'version': 1, 'placements': [], 'notes': ''},
            }, 200);
          }
          if (options.method == 'DELETE' &&
              options.path == '/api/plans/mine-1') {
            return _jsonResponse(null, 204);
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
          child: const MaterialApp(home: MyStrategiesScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EA-EX-8 · Relay Practice'), findsOneWidget);
      expect(find.text('PUBLIC'), findsOneWidget);

      await tester.tap(find.text('Unpublish'));
      await tester.pumpAndSettle();

      expect(find.text('PRIVATE'), findsOneWidget);
      expect(find.text('Publish'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete').last);
      await tester.pumpAndSettle();

      expect(find.text('No strategies present'), findsOneWidget);
    },
  );

  testWidgets('StarredStrategiesScreen loads starred plans from API', (
    tester,
  ) async {
    final storage = _MemoryTokenStorage(
      const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
    );

    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (options.path == '/api/auth/manage/info') {
          return _jsonResponse({
            'email': 'chayoon@rhodes.org',
            'isEmailConfirmed': true,
          }, 200);
        }
        if (options.method == 'GET' &&
            options.path ==
                '/api/plans/00000000-0000-0000-0000-000000000000/star') {
          return _jsonResponse([
            _myPlanJson(id: 'star-1', visibility: 'Public', starCount: 6),
          ], 200);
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
        child: const MaterialApp(home: StarredStrategiesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Starred Strategies'), findsOneWidget);
    expect(find.text('Saved Clears'), findsOneWidget);
    expect(find.text('EA-EX-8 · Relay Practice'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
  });
}
