import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/network/network_providers.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/comments/data/comment_repository.dart';
import 'package:drdoctor/features/strategy/presentation/strategy_detail_screen.dart';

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

Map<String, dynamic> _publicPlanJson({
  int starCount = 24,
  bool isStarred = false,
}) {
  return {
    'id': 'plan-1',
    'stageId': 'act_ea-ex-8',
    'parentPlanId': null,
    'title': 'EA-EX-8 · Relay Practice',
    'description': 'Start with Myrtle.',
    'videoUrl': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'visibility': 'Public',
    'content': {'version': 1, 'placements': [], 'notes': ''},
    'contentVersion': 1,
    'createdAt': '2026-01-01T00:00:00Z',
    'updatedAt': '2026-01-01T00:00:00Z',
    'publishedAt': '2026-01-01T00:00:00Z',
    'thumbnailUrl': null,
    'author': {'id': 'u1', 'userName': 'chayoon@rhodes.org'},
    'operators': [],
    'tags': [],
    'starCount': starCount,
    'commentCount': 1,
    'isStarred': isStarred,
  };
}

void main() {
  test(
    'CommentRepository executes star, unstar, and comment CRUD endpoints',
    () async {
      final storage = _MemoryTokenStorage(
        const AuthTokens(accessToken: 'tok', refreshToken: 'ref'),
      );

      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.method == 'PUT' && options.path == '/api/plans/p1/star') {
            return _jsonResponse({'isStarred': true, 'starCount': 11}, 200);
          }
          if (options.method == 'DELETE' &&
              options.path == '/api/plans/p1/star') {
            return _jsonResponse({'isStarred': false, 'starCount': 10}, 200);
          }
          if (options.method == 'POST' &&
              options.path == '/api/plans/p1/comments') {
            return _jsonResponse({
              'id': 'c1',
              'planId': 'p1',
              'author': {'id': 'u1', 'userName': 'doctor@rhodes.org'},
              'content': 'Nice clear!',
              'createdAt': '2026-01-01T00:00:00Z',
              'updatedAt': null,
            }, 201);
          }
          if (options.method == 'PATCH' &&
              options.path == '/api/plans/p1/comments/c1') {
            return _jsonResponse({
              'id': 'c1',
              'planId': 'p1',
              'author': {'id': 'u1', 'userName': 'doctor@rhodes.org'},
              'content': 'Updated clear!',
              'createdAt': '2026-01-01T00:00:00Z',
              'updatedAt': '2026-01-02T00:00:00Z',
            }, 200);
          }
          if (options.method == 'DELETE' &&
              options.path == '/api/plans/p1/comments/c1') {
            return _jsonResponse(null, 204);
          }
          return _jsonResponse({}, 404);
        }),
      );

      final repo = CommentRepository(dio);
      final starred = await repo.starPlan('p1');
      expect(starred.isStarred, isTrue);
      expect(starred.starCount, 11);

      final unstarred = await repo.unstarPlan('p1');
      expect(unstarred.isStarred, isFalse);
      expect(unstarred.starCount, 10);

      final created = await repo.createComment(
        planId: 'p1',
        content: 'Nice clear!',
      );
      expect(created.author.displayUsername, 'doctor');
      expect(created.content, 'Nice clear!');

      final edited = await repo.updateComment(
        planId: 'p1',
        commentId: 'c1',
        content: 'Updated clear!',
      );
      expect(edited.content, 'Updated clear!');
      expect(edited.updatedAt, isNotNull);

      await repo.deleteComment(planId: 'p1', commentId: 'c1');
    },
  );

  testWidgets('StrategyDetailScreen toggles star and posts/deletes comments', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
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
            'email': 'doctor@rhodes.org',
            'isEmailConfirmed': true,
          }, 200);
        }
        if (options.path == '/api/plans/plan-1') {
          return _jsonResponse(_publicPlanJson(), 200);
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
        if (options.method == 'GET' &&
            options.path == '/api/plans/plan-1/comments') {
          return _jsonResponse({
            'items': [],
            'page': 1,
            'pageSize': 20,
            'totalCount': 0,
            'totalPages': 0,
          }, 200);
        }
        if (options.method == 'PUT' &&
            options.path == '/api/plans/plan-1/star') {
          return _jsonResponse({'isStarred': true, 'starCount': 25}, 200);
        }
        if (options.method == 'POST' &&
            options.path == '/api/plans/plan-1/comments') {
          return _jsonResponse({
            'id': 'c-new',
            'planId': 'plan-1',
            'author': {'id': 'u-me', 'userName': 'doctor@rhodes.org'},
            'content': 'Myrtle timing worked!',
            'createdAt': DateTime.now().toUtc().toIso8601String(),
            'updatedAt': null,
          }, 201);
        }
        if (options.method == 'DELETE' &&
            options.path == '/api/plans/plan-1/comments/c-new') {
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
        child: const MaterialApp(home: StrategyDetailScreen(planId: 'plan-1')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Star'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('No comments yet.'), findsOneWidget);

    await tester.tap(find.text('Star'));
    await tester.pumpAndSettle();

    expect(find.text('Starred'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Add a comment…'),
      'Myrtle timing worked!',
    );
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(find.text('Myrtle timing worked!'), findsOneWidget);
    expect(find.text('1 comments'), findsOneWidget);

    // Author menu (edit/delete) is visible for own comment.
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Myrtle timing worked!'), findsNothing);
    expect(find.text('0 comments'), findsOneWidget);
  });

  testWidgets('Anonymous user is prompted to sign in when tapping Star', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = _MemoryTokenStorage();
    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (options.path == '/api/plans/plan-1') {
          return _jsonResponse(_publicPlanJson(), 200);
        }
        if (options.path == '/api/plans/plan-1/comments') {
          return _jsonResponse({
            'items': [],
            'page': 1,
            'pageSize': 20,
            'totalCount': 0,
            'totalPages': 0,
          }, 200);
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
        child: const MaterialApp(home: StrategyDetailScreen(planId: 'plan-1')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Star'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to star strategies.'), findsOneWidget);
  });
}
