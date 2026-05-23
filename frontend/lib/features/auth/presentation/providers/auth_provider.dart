import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../models/profile_model.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_state.dart';

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AuthViewState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isAdmin;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isAuthenticated;
});

class AuthNotifier extends StateNotifier<AuthViewState> {
  AuthNotifier(this._repository) : super(const AuthViewState()) {
    _bootstrap();
  }

  final AuthRepository _repository;
  StreamSubscription<AuthState>? _authSub;

  Future<void> _bootstrap() async {
    state = const AuthViewState(status: AuthStatus.initial);

    try {
      final session = await _repository.recoverSession();
      if (session != null) {
        await _loadProfile();
      } else {
        state = const AuthViewState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = AuthViewState(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }

    _authSub?.cancel();
    _authSub = _repository.authStateChanges.listen(_onAuthChange);
  }

  void _onAuthChange(AuthState authState) {
    switch (authState.event) {
      case AuthChangeEvent.initialSession:
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.tokenRefreshed:
      case AuthChangeEvent.mfaChallengeVerified:
        if (authState.session != null) {
          _loadProfile();
        } else {
          state = const AuthViewState(status: AuthStatus.unauthenticated);
        }
        break;
      case AuthChangeEvent.signedOut:
      case AuthChangeEvent.userDeleted:
        state = const AuthViewState(status: AuthStatus.unauthenticated);
        break;
      case AuthChangeEvent.userUpdated:
        if (authState.session != null) _loadProfile();
        break;
      case AuthChangeEvent.passwordRecovery:
        break;
    }
  }

  Future<void> _loadProfile() async {
    try {
      ProfileModel? profile = await _repository.fetchProfile();
      profile ??= await _repository.ensureProfile();
      state = AuthViewState(
        status: AuthStatus.authenticated,
        profile: profile,
      );
    } catch (e) {
      state = AuthViewState(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    try {
      await _repository.signIn(email: email, password: password);
      await _loadProfile();
      return state.isAuthenticated;
    } catch (e) {
      state = AuthViewState(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, clearError: true);
    try {
      await _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      await _loadProfile();
      return state.isAuthenticated;
    } catch (e) {
      state = AuthViewState(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = const AuthViewState(status: AuthStatus.unauthenticated);
  }

  Future<void> refreshProfile() async => _loadProfile();

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
