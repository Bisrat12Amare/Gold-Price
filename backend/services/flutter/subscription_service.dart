// Werq (ወርቅ) — Flutter subscription API + Realtime

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'werq_supabase_client.dart';

class SubscriptionService {
  SubscriptionService({SupabaseClient? client})
      : _client = client ?? WerqSupabaseClient.instance;

  final SupabaseClient _client;
  RealtimeChannel? _channel;

  Future<Map<String, dynamic>?> fetchMySubscription() async {
    final response = await _client.rpc('get_my_subscription');
    if (response == null) return null;
    return Map<String, dynamic>.from(response as Map);
  }

  Stream<Map<String, dynamic>?> watchMySubscription() {
    final userId = _client.auth.currentUser?.id;
    final controller = StreamController<Map<String, dynamic>?>.broadcast();

    if (userId == null) {
      controller.add(null);
      return controller.stream;
    }

    Future<void> emitLatest() async {
      try {
        final sub = await fetchMySubscription();
        if (!controller.isClosed) controller.add(sub);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    emitLatest();

    _channel?.unsubscribe();
    _channel = _client
        .channel('subscriptions_user_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'subscriptions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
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
