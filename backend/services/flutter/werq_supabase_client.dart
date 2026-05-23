// Werq (ወርቅ) — Flutter Supabase client bootstrap
// Copy to your Flutter project: lib/core/network/werq_supabase_client.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class WerqSupabaseClient {
  WerqSupabaseClient._();

  static SupabaseClient get instance => Supabase.instance.client;

  static GoTrueClient get auth => instance.auth;

  static RealtimeClient get realtime => instance.realtime;

  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: true,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }
}
