import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_provider.dart';
import '../../../models/profile_model.dart';

class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;

  Future<List<ProfileModel>> fetchAllProfiles() async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      return (data as List)
          .map((e) => ProfileModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  Future<ProfileModel> updateUserRole({
    required String userId,
    required String role,
  }) async {
    try {
      final data = await _client
          .from('profiles')
          .update({'role': role})
          .eq('id', userId)
          .select()
          .single();
      return ProfileModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  Future<ProfileModel> setUserActive({
    required String userId,
    required bool isActive,
  }) async {
    try {
      final data = await _client
          .from('profiles')
          .update({'is_active': isActive})
          .eq('id', userId)
          .select()
          .single();
      return ProfileModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  Future<int> countActivePrices() async {
    final data = await _client
        .from('gold_prices')
        .select('id')
        .eq('is_active', true);
    return (data as List).length;
  }

  Future<int> countUsers() async {
    final data = await _client.from('profiles').select('id');
    return (data as List).length;
  }

  Future<int> countPublishedAnnouncements() async {
    final data = await _client
        .from('announcements')
        .select('id')
        .eq('is_published', true);
    return (data as List).length;
  }
}

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(supabaseClientProvider));
});

final adminProfilesProvider = FutureProvider.autoDispose<List<ProfileModel>>((ref) {
  return ref.watch(adminRepositoryProvider).fetchAllProfiles();
});

final adminStatsProvider = FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final repo = ref.watch(adminRepositoryProvider);
  final results = await Future.wait([
    repo.countUsers(),
    repo.countActivePrices(),
    repo.countPublishedAnnouncements(),
  ]);
  return {
    'users': results[0],
    'prices': results[1],
    'announcements': results[2],
  };
});
