// Werq (ወርቅ) — Flutter announcements API + Realtime

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'werq_supabase_client.dart';

class AnnouncementService {
  AnnouncementService({SupabaseClient? client})
      : _client = client ?? WerqSupabaseClient.instance;

  final SupabaseClient _client;
  RealtimeChannel? _channel;

  Future<List<Map<String, dynamic>>> fetchPublished({int limit = 20}) async {
    final response = await _client.rpc(
      'get_published_announcements',
      params: {'p_limit': limit},
    );
    return List<Map<String, dynamic>>.from(response as List);
  }

  Stream<List<Map<String, dynamic>>> watchPublished({int limit = 20}) {
    final controller = StreamController<List<Map<String, dynamic>>>.broadcast();

    Future<void> emitLatest() async {
      try {
        final items = await fetchPublished(limit: limit);
        if (!controller.isClosed) controller.add(items);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    emitLatest();

    _channel?.unsubscribe();
    _channel = _client
        .channel('announcements_live')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'announcements',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'is_published',
            value: true,
          ),
          callback: (_) => emitLatest(),
        )
        .subscribe();

    controller.onCancel = () async {
      await _channel?.unsubscribe();
      _channel = null;
    };

    return controller.stream;
  }
}
