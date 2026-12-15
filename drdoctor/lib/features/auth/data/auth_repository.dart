import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_models.dart';

class AuthRepository {
  AuthRepository({required this._dio, required this._tokenStorage});

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<UserInfoDto> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        queryParameters: const {'useCookies': false},
        data: {'email': email.trim(), 'password': password},
      );
      final tokenData = AccessTokenResponse.fromJson(response.data!);
      await _tokenStorage.writeTokens(
        AuthTokens(
          accessToken: tokenData.accessToken,
          refreshToken: tokenData.refreshToken,
        ),
      );
      return await fetchUserInfo();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<UserInfoDto> register({
    required String email,
    required String password,
  }) async {
    try {
      await _dio.post<void>(
        '/api/auth/register',
        data: {'email': email.trim(), 'password': password},
      );
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }

    return login(email: email, password: password);
  }

  Future<UserInfoDto> fetchUserInfo() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/auth/manage/info',
      );
      return UserInfoDto.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  Future<bool> hasStoredTokens() async {
    final tokens = await _tokenStorage.readTokens();
    return tokens != null;
  }

  Future<void> logout() async {
    await _tokenStorage.clearTokens();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.watch(dioProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});
