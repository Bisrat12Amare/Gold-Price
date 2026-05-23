import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads Supabase URL and anon key from assets/.env, --dart-define, or defaults.
class EnvConfig {
  EnvConfig._();

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      await dotenv.load(fileName: 'assets/.env');
    } catch (_) {
      // .env optional when using --dart-define only
    }
    _loaded = true;
  }

  static String get supabaseUrl {
    const fromDefine = String.fromEnvironment('SUPABASE_URL');
    if (fromDefine.isNotEmpty) return fromDefine;
    return dotenv.env['SUPABASE_URL'] ??
        'https://rxkrkxnoyvupsgfoprlf.supabase.co';
  }

  static String get supabaseAnonKey {
    const fromDefine = String.fromEnvironment('SUPABASE_ANON_KEY');
    if (fromDefine.isNotEmpty) return fromDefine;
    final fromEnv = dotenv.env['SUPABASE_ANON_KEY'];
    if (fromEnv != null && fromEnv.isNotEmpty && !fromEnv.contains('PLACEHOLDER')) {
      return fromEnv;
    }
    // Supabase demo local anon key (local `supabase start` only)
    return 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0';
  }

  static const String defaultCurrency = 'ETB';

  static void assertValid() {
    if (!supabaseUrl.startsWith('http')) {
      throw StateError('Invalid SUPABASE_URL in assets/.env');
    }
    if (supabaseAnonKey.length < 20) {
      throw StateError('Missing SUPABASE_ANON_KEY in assets/.env');
    }
  }
}
