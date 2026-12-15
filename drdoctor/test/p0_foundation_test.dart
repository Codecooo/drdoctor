import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/core/config/app_config.dart';
import 'package:drdoctor/core/network/api_client.dart';
import 'package:drdoctor/core/storage/token_storage.dart';
import 'package:drdoctor/features/tags/data/tag_dto.dart';
import 'package:drdoctor/shared/models/operator_summary.dart';

class _InMemoryTokenStorage implements TokenStorage {
  AuthTokens? _tokens;

  @override
  Future<void> clearTokens() async {
    _tokens = null;
  }

  @override
  Future<AuthTokens?> readTokens() async => _tokens;

  @override
  Future<void> writeTokens(AuthTokens tokens) async {
    _tokens = tokens;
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
  ) {
    return handler(options);
  }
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
    'AppConfig.resolveMediaUrl resolves relative paths against base URL',
    () {
      expect(AppConfig.resolveMediaUrl(null), isNull);
      expect(AppConfig.resolveMediaUrl('   '), isNull);
      expect(
        AppConfig.resolveMediaUrl('/api/plans/abc/thumbnail'),
        '${AppConfig.apiBaseUrl}/api/plans/abc/thumbnail',
      );
      expect(
        AppConfig.resolveMediaUrl('https://cdn.example.com/thumb.png'),
        'https://cdn.example.com/thumb.png',
      );
    },
  );

  test(
    'OperatorSummary maps profession -> Class and subProfessionId -> Archetype',
    () {
      final op = OperatorSummary.fromJson({
        'operatorId': 'char_002_amiya',
        'name': 'Amiya',
        'rarity': 5,
        'profession': 'CASTER',
        'subProfessionId': 'corecaster',
        'avatarUrl': null,
      });

      expect(op.operatorClass, 'CASTER');
      expect(op.archetypeId, 'corecaster');

      final snakeOp = OperatorSummary.fromJson({
        'operatorId': 'char_101_sora',
        'name': 'Sora',
        'rarity': 5,
        'profession': 'SUPPORT',
        'sub_profession_id': 'bard',
      });
      expect(snakeOp.archetypeId, 'bard');
    },
  );

  test('TagDto parses OpenAPI tag payload', () {
    final tag = TagDto.fromJson({
      'id': '01950000-0000-7000-8000-000000000001',
      'name': 'Low Rarity',
      'slug': 'low-rarity',
      'description': 'Budget squad clears',
      'displayOrder': 2,
    });

    expect(tag.name, 'Low Rarity');
    expect(tag.slug, 'low-rarity');
    expect(tag.displayOrder, 2);
  });

  test(
    'AuthInterceptor attaches bearer token and refreshes once on 401',
    () async {
      final storage = _InMemoryTokenStorage();
      await storage.writeTokens(
        const AuthTokens(
          accessToken: 'expired-access',
          refreshToken: 'valid-refresh',
        ),
      );

      var refreshCount = 0;
      var protectedAttempts = 0;

      final dio = createApiDio(
        tokenStorage: storage,
        baseUrl: 'http://localhost:5147',
        adapter: _StubAdapter((options) async {
          if (options.path == '/api/auth/refresh') {
            refreshCount++;
            return _jsonResponse({
              'tokenType': 'Bearer',
              'accessToken': 'fresh-access',
              'expiresIn': 3600,
              'refreshToken': 'fresh-refresh',
            }, 200);
          }
          if (options.path == '/api/plans/mine') {
            protectedAttempts++;
            if (options.headers['Authorization'] == 'Bearer expired-access') {
              return _jsonResponse({'title': 'Unauthorized'}, 401);
            }
            if (options.headers['Authorization'] == 'Bearer fresh-access') {
              return _jsonResponse({'items': []}, 200);
            }
          }
          return _jsonResponse({}, 404);
        }),
      );

      final response = await dio.get<Map<String, dynamic>>('/api/plans/mine');
      expect(response.statusCode, 200);
      expect(refreshCount, 1);
      expect(protectedAttempts, 2);

      final saved = await storage.readTokens();
      expect(saved?.accessToken, 'fresh-access');
      expect(saved?.refreshToken, 'fresh-refresh');
    },
  );
}
