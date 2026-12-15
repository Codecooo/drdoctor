import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

enum AuthStatus { restoring, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
  });

  const AuthState.restoring()
    : status = AuthStatus.restoring,
      user = null,
      isSubmitting = false,
      errorMessage = null;

  const AuthState.unauthenticated({this.errorMessage})
    : status = AuthStatus.unauthenticated,
      user = null,
      isSubmitting = false;

  const AuthState.authenticated(this.user)
    : status = AuthStatus.authenticated,
      isSubmitting = false,
      errorMessage = null;

  final AuthStatus status;
  final UserInfoDto? user;
  final bool isSubmitting;
  final String? errorMessage;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    UserInfoDto? user,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends Notifier<AuthState> {
  StreamSubscription<void>? _unauthSub;

  @override
  AuthState build() {
    _unauthSub?.cancel();
    final stream = ref.watch(unauthorizedStreamProvider).stream;
    _unauthSub = stream.listen((_) {
      state = const AuthState.unauthenticated();
    });
    ref.onDispose(() {
      _unauthSub?.cancel();
    });

    Future.microtask(restoreSession);
    return const AuthState.restoring();
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> restoreSession() async {
    final hasTokens = await _repo.hasStoredTokens();
    if (!hasTokens) {
      state = const AuthState.unauthenticated();
      return;
    }

    try {
      final user = await _repo.fetchUserInfo();
      state = AuthState.authenticated(user);
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _repo.logout();
        state = const AuthState.unauthenticated();
      } else {
        // Keep tokens on transient network errors, but allow anonymous browsing
        // until user retries or logs in.
        state = AuthState.unauthenticated(errorMessage: e.message);
      }
    } catch (_) {
      state = const AuthState.unauthenticated();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final user = await _repo.login(email: email, password: password);
      state = AuthState.authenticated(user);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorMessage: 'Unable to log in. Please try again.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final user = await _repo.register(email: email, password: password);
      state = AuthState.authenticated(user);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isSubmitting: false,
        errorMessage: 'Unable to create account. Please try again.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState.unauthenticated();
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
