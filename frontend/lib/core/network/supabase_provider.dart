import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return SupabaseService.client;
});

final supabaseAuthProvider = Provider<GoTrueClient>((ref) {
  return SupabaseService.auth;
});

final supabaseSessionProvider = StreamProvider<Session?>((ref) async* {
  final auth = ref.watch(supabaseAuthProvider);
  yield auth.currentSession;
  await for (final state in auth.onAuthStateChange) {
    yield state.session;
  }
});
