import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_provider.dart';
import '../../../models/profile_model.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  Session? get currentSession => _auth.currentSession;

  User? get currentUser => _auth.currentUser;

  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  Future<Session?> recoverSession() async {
    try {
      if (_auth.currentSession != null) return _auth.currentSession;
      final response = await _auth.refreshSession();
      return response.session;
    } catch (_) {
      return _auth.currentSession;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (response.session == null) {
        throw const AppException('Sign in failed — no session returned.');
      }
      await ensureProfile();
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName},
      );

      if (response.session == null && response.user != null) {
        await _auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
      }

      if (_auth.currentSession == null) {
        throw const AppException(
          'Account created but no session. Check email confirmation settings in Supabase.',
        );
      }

      await ensureProfile(fullName: fullName);
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  /// Creates profile row if DB trigger has not run yet.
  Future<ProfileModel> ensureProfile({String? fullName}) async {
    try {
      final rpc = await _client.rpc(
        'ensure_profile',
        params: {'p_full_name': fullName},
      );
      return ProfileModel.fromJson(Map<String, dynamic>.from(rpc as Map));
    } catch (_) {
      final user = currentUser;
      if (user == null) {
        throw const AppException('Not authenticated');
      }

      await _client.from('profiles').upsert({
        'id': user.id,
        'email': user.email ?? '',
        if (fullName != null) 'full_name': fullName,
        'subscription_status': 'free',
      });

      final profile = await fetchProfile();
      if (profile == null) {
        throw const AppException('Could not create profile. Run COMPLETE_SCHEMA.sql in Supabase.');
      }
      return profile;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<ProfileModel?> fetchProfile() async {
    final userId = currentUser?.id;
    if (userId == null) return null;

    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (data == null) return null;
      return ProfileModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});
