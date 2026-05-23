import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_provider.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<void> updateProfile({
    String? fullName,
    String? phone,
    String? preferredCurrency,
    String? language,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AppException('Not authenticated');

    try {
      await _client.from('profiles').update({
        if (fullName != null) 'full_name': fullName,
        if (phone != null) 'phone': phone,
        if (preferredCurrency != null) 'preferred_currency': preferredCurrency,
        if (language != null) 'language': language,
      }).eq('id', userId);
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
});
