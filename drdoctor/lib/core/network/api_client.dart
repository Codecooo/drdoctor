import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

/// Creates the shared [Dio] instance configured for the DrDoctor API.
Dio createApiDio({
  required TokenStorage tokenStorage,
  String? baseUrl,
  void Function()? onUnauthorized,
  HttpClientAdapter? adapter,
}) {
  final resolvedBaseUrl = baseUrl ?? AppConfig.apiBaseUrl;
  final dio = Dio(
    BaseOptions(
      baseUrl: resolvedBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );

  if (adapter != null) {
    dio.httpClientAdapter = adapter;
  }

  // Dedicated client without auth interceptor for token refresh calls.
  final refreshDio = Dio(
    BaseOptions(
      baseUrl: resolvedBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  if (adapter != null) {
    refreshDio.httpClientAdapter = adapter;
  }

  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      refreshDio: refreshDio,
      tokenStorage: tokenStorage,
      onUnauthorized: onUnauthorized,
    ),
  );

  return dio;
}

/// Attaches bearer tokens and handles single-flight 401 token refresh.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._tokenStorage,
    this.onUnauthorized,
  });

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;
  final void Function()? onUnauthorized;

  static const _retryExtraKey = 'drdoctor_auth_retried';
  Completer<AuthTokens?>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthEndpoint(options.path)) {
      final tokens = await _tokenStorage.readTokens();
      if (tokens != null && tokens.accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final alreadyRetried = options.extra[_retryExtraKey] == true;

    if (statusCode != 401 ||
        alreadyRetried ||
        _isPublicAuthEndpoint(options.path)) {
      handler.next(err);
      return;
    }

    final currentTokens = await _tokenStorage.readTokens();
    if (currentTokens == null || currentTokens.refreshToken.isEmpty) {
      handler.next(err);
      return;
    }

    final refreshed = await _refreshSingleFlight(currentTokens.refreshToken);
    if (refreshed == null) {
      await _tokenStorage.clearTokens();
      onUnauthorized?.call();
      handler.next(err);
      return;
    }

    final retryOptions = options.copyWith(
      headers: {
        ...options.headers,
        'Authorization': 'Bearer ${refreshed.accessToken}',
      },
      extra: {...options.extra, _retryExtraKey: true},
    );

    try {
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _tokenStorage.clearTokens();
        onUnauthorized?.call();
      }
      handler.next(retryError);
    }
  }

  Future<AuthTokens?> _refreshSingleFlight(String refreshToken) async {
    final existing = _refreshCompleter;
    if (existing != null) {
      return existing.future;
    }

    final completer = Completer<AuthTokens?>();
    _refreshCompleter = completer;

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data;
      final accessToken = data?['accessToken']?.toString();
      final nextRefreshToken = data?['refreshToken']?.toString();
      if (accessToken == null ||
          accessToken.isEmpty ||
          nextRefreshToken == null ||
          nextRefreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      final tokens = AuthTokens(
        accessToken: accessToken,
        refreshToken: nextRefreshToken,
      );
      await _tokenStorage.writeTokens(tokens);
      completer.complete(tokens);
      return tokens;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  bool _isPublicAuthEndpoint(String path) {
    return path.endsWith('/api/auth/login') ||
        path.endsWith('/api/auth/register') ||
        path.endsWith('/api/auth/refresh');
  }
}
