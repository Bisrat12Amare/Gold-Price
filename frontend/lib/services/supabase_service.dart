import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/env_config.dart';


/// Bootstraps Supabase with persistent auth (SharedPreferences via supabase_flutter).
class SupabaseService {
  static bool _initialized = false;


  static Future<void> initialize() async {
    if (_initialized) return;


    await EnvConfig.load();
    EnvConfig.assertValid();


    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: true,
        detectSessionInUri: false,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );


    // Persisted session is restored during initialize; refresh if present
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      try {
        await Supabase.instance.client.auth.refreshSession();
      } catch (_) {
        // Offline or expired — auth listener will sign out
      }
    }


    _initialized = true;
  }


  static SupabaseClient get client => Supabase.instance.client;


  static GoTrueClient get auth => client.auth;


  static bool get hasSession => auth.currentSession != null;
}



