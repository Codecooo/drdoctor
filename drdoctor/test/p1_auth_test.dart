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
import 'package:drdoctor/features/auth/data/auth_models.dart';
import 'package:drdoctor/features/auth/data/auth_repository.dart';
import 'package:drdoctor/features/auth/presentation/login_screen.dart';
import 'package:drdoctor/features/auth/presentation/register_screen.dart';
import 'package:drdoctor/features/tags/data/tag_repository.dart';

class _InMemoryTokenStorage implements TokenStorage {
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

void main() {
  test('deriveUsernameFromEmail extracts local part or falls back cleanly', () {
    expect(deriveUsernameFromEmail('kaltsit@rhodes.org'), 'kaltsit');
    expect(deriveUsernameFromEmail('Amiya'), 'Amiya');
    expect(deriveUsernameFromEmail('  '), 'Doctor');
    expect(deriveUsernameFromEmail(null), 'Doctor');
  });

  test(
    'AuthRepository login persists tokens and fetches manage/info',
    () async {
      final storage = _InMemoryTokenStorage();
      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/auth/login') {
            expect(options.queryParameters['useCookies'], false);
            return _jsonResponse({
              'tokenType': 'Bearer',
              'accessToken': 'tok-access',
              'expiresIn': 3600,
              'refreshToken': 'tok-refresh',
            }, 200);
          }
          if (options.path == '/api/auth/manage/info') {
            expect(options.headers['Authorization'], 'Bearer tok-access');
            return _jsonResponse({
              'email': 'doctor@rhodes.org',
              'isEmailConfirmed': true,
            }, 200);
          }
          return _jsonResponse({}, 404);
        }),
      );

      final repo = AuthRepository(dio: dio, tokenStorage: storage);
      final user = await repo.login(
        email: 'doctor@rhodes.org',
        password: 'Password123!',
      );

      expect(user.email, 'doctor@rhodes.org');
      expect(user.displayUsername, 'doctor');
      expect((await storage.readTokens())?.accessToken, 'tok-access');

      await repo.logout();
      expect(await storage.readTokens(), isNull);
    },
  );

  test(
    'AuthRepository register posts email/password only and logs in',
    () async {
      final storage = _InMemoryTokenStorage();
      var registerCalled = false;

      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/auth/register') {
            registerCalled = true;
            final body = options.data as Map<String, dynamic>;
            expect(body.keys.toSet(), {'email', 'password'});
            return _jsonResponse(null, 200);
          }
          if (options.path == '/api/auth/login') {
            return _jsonResponse({
              'tokenType': 'Bearer',
              'accessToken': 'reg-access',
              'expiresIn': 3600,
              'refreshToken': 'reg-refresh',
            }, 200);
          }
          if (options.path == '/api/auth/manage/info') {
            return _jsonResponse({
              'email': 'recruit@rhodes.org',
              'isEmailConfirmed': false,
            }, 200);
          }
          return _jsonResponse({}, 404);
        }),
      );

      final repo = AuthRepository(dio: dio, tokenStorage: storage);
      final user = await repo.register(
        email: 'recruit@rhodes.org',
        password: 'Password123!',
      );

      expect(registerCalled, isTrue);
      expect(user.displayUsername, 'recruit');
    },
  );

  testWidgets(
    'RegisterScreen omits Username field and validates email/password',
    (tester) async {
      final storage = _InMemoryTokenStorage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [tokenStorageProvider.overrideWithValue(storage)],
          child: const MaterialApp(home: RegisterScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Username'), findsNothing);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Email is required.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);
    },
  );

  testWidgets('LoginScreen preserves form input on API failure', (
    tester,
  ) async {
    final storage = _InMemoryTokenStorage();
    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        return _jsonResponse({'detail': 'Invalid login attempt.'}, 401);
      }),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          dioProvider.overrideWithValue(dio),
          tagsProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email'),
      'doctor@rhodes.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'wrongpass',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, 'Log in').last);
    await tester.pumpAndSettle();

    expect(find.text('Invalid login attempt.'), findsOneWidget);
    expect(find.text('doctor@rhodes.org'), findsOneWidget);
  });

  testWidgets('Restored session shows derived username on Dashboard', (
    tester,
  ) async {
    final storage = _InMemoryTokenStorage();
    await storage.writeTokens(
      const AuthTokens(accessToken: 'saved', refreshToken: 'saved-refresh'),
    );

    final dio = createApiDio(
      tokenStorage: storage,
      baseUrl: 'http://localhost:5147',
      adapter: _StubAdapter((options) async {
        if (options.path == '/api/auth/manage/info') {
          return _jsonResponse({
            'email': 'amiya@rhodes.org',
            'isEmailConfirmed': true,
          }, 200);
        }
        if (options.path == '/api/tags') {
          return _jsonResponse([], 200);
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
        child: const DrDoctorApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('amiya'), findsOneWidget);
  });
}
