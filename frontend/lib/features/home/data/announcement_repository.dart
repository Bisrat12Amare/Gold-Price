import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_provider.dart';
import '../../../models/announcement_model.dart';

class AnnouncementRepository {
  AnnouncementRepository(this._client);

  final SupabaseClient _client;
  RealtimeChannel? _channel;

  Future<List<AnnouncementModel>> fetchPublished({int limit = 20}) async {
    try {
      final response = await _client.rpc(
        'get_published_announcements',
        params: {'p_limit': limit},
      );
      return _parseList(response);
    } catch (_) {
      try {
        final now = DateTime.now().toUtc().toIso8601String();
        final data = await _client
            .from('announcements')
            .select()
            .eq('is_published', true)
            .lte('published_at', now)
            .order('published_at', ascending: false)
            .limit(limit);
        return _parseList(data);
      } catch (e) {
        throw AppException(mapSupabaseError(e));
      }
    }
  }

  Future<List<AnnouncementModel>> fetchAllAdmin() async {
    try {
      final data = await _client
          .from('announcements')
          .select()
          .order('created_at', ascending: false);
      return _parseList(data);
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  List<AnnouncementModel> _parseList(dynamic response) {
    final list = response as List;
    return list
        .map((e) => AnnouncementModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Stream<List<AnnouncementModel>> watchPublished({int limit = 20}) {
    final controller = StreamController<List<AnnouncementModel>>.broadcast();

    Future<void> emit() async {
      try {
        final items = await fetchPublished(limit: limit);
        if (!controller.isClosed) controller.add(items);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    emit();

    _channel?.unsubscribe();
    _channel = _client.channel('werq_announcements');

    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'announcements',
          callback: (_) => emit(),
        )
        .subscribe((status, [error]) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            emit();
          }
        });

    controller.onCancel = () async {
      await _channel?.unsubscribe();
      _channel = null;
    };

    return controller.stream;
  }

  Future<AnnouncementModel> create({
    required String title,
    required String body,
    String? summary,
    required String priority,
    required bool isPublished,
    required String targetAudience,
  }) async {
    try {
      final data = await _client
          .from('announcements')
          .insert({
            'title': title,
            'body': body,
            if (summary != null) 'summary': summary,
            'priority': priority,
            'is_published': isPublished,
            'target_audience': targetAudience,
          })
          .select()
          .single();
      return AnnouncementModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  Future<AnnouncementModel> update(
    String id, {
    required String title,
    required String body,
    String? summary,
    required String priority,
    required bool isPublished,
    required String targetAudience,
  }) async {
    try {
      final data = await _client
          .from('announcements')
          .update({
            'title': title,
            'body': body,
            if (summary != null) 'summary': summary,
            'priority': priority,
            'is_published': isPublished,
            'target_audience': targetAudience,
          })
          .eq('id', id)
          .select()
          .single();
      return AnnouncementModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('announcements').delete().eq('id', id);
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  void dispose() {
    _channel?.unsubscribe();
    _channel = null;
  }
}

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  final repo = AnnouncementRepository(ref.watch(supabaseClientProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final announcementsStreamProvider =
    StreamProvider.autoDispose<List<AnnouncementModel>>((ref) {
  return ref.watch(announcementRepositoryProvider).watchPublished();
});
