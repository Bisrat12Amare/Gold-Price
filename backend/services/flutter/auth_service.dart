// Werq (ወርቅ) — Flutter authentication service (persistent session)
// Dependencies: supabase_flutter, flutter_riverpod

import 'package:supabase_flutter/supabase_flutter.dart';
import 'werq_supabase_client.dart';

class WerqAuthService {
  WerqAuthService({SupabaseClient? client})
      : _client = client ?? WerqSupabaseClient.instance;

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  bool get isAuthenticated => currentSession != null;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {
        if (fullName != null) 'full_name': fullName,
      },
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> refreshSession() async {
    await _client.auth.refreshSession();
  }

  Future<Map<String, dynamic>?> getMyProfile() async {
    final userId = currentUser?.id;
    if (userId == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    return data;
  }

  Future<bool> isAdmin() async {
    final profile = await getMyProfile();
    return profile?['role'] == 'admin';
  }

  Future<void> updateProfile({
    String? fullName,
    String? phone,
    String? preferredCurrency,
    String? language,
    String? avatarUrl,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) {
      throw const AuthException('Not authenticated');
    }

    await _client.from('profiles').update({
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (preferredCurrency != null) 'preferred_currency': preferredCurrency,
      if (language != null) 'language': language,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    }).eq('id', userId);
  }
}
