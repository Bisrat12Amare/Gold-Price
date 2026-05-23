import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_provider.dart';
import '../../../models/subscription_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class SubscriptionRepository {
  SubscriptionRepository(this._client);

  final SupabaseClient _client;
  RealtimeChannel? _channel;

  Future<SubscriptionModel?> fetchMySubscription() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final response = await _client.rpc('get_my_subscription');
      if (response == null) return null;
      return SubscriptionModel.fromJson(
        Map<String, dynamic>.from(response as Map),
      );
    } catch (_) {
      try {
        final data = await _client
            .from('subscriptions')
            .select()
            .eq('user_id', userId)
            .or('status.eq.active,status.eq.trial')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
        if (data == null) return null;
        return SubscriptionModel.fromJson(Map<String, dynamic>.from(data));
      } catch (e) {
        throw AppException(mapSupabaseError(e));
      }
    }
  }

  Stream<SubscriptionModel?> watchMySubscription() {
    final userId = _client.auth.currentUser?.id;
    final controller = StreamController<SubscriptionModel?>.broadcast();

    if (userId == null) {
      controller.add(null);
      return controller.stream;
    }

    Future<void> emit() async {
      try {
        final sub = await fetchMySubscription();
        if (!controller.isClosed) controller.add(sub);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    emit();

    _channel?.unsubscribe();
    _channel = _client.channel('werq_sub_$userId');

    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'subscriptions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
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

  void dispose() {
    _channel?.unsubscribe();
    _channel = null;
  }
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  final repo = SubscriptionRepository(ref.watch(supabaseClientProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final subscriptionStreamProvider =
    StreamProvider.autoDispose<SubscriptionModel?>((ref) {
  if (!ref.watch(isAuthenticatedProvider)) {
    return Stream.value(null);
  }
  return ref.watch(subscriptionRepositoryProvider).watchMySubscription();
});

final isPremiumProvider = Provider<bool>((ref) {
  final authProfile = ref.watch(authStateProvider).profile;
  if (authProfile?.isPremium == true) return true;
  final sub = ref.watch(subscriptionStreamProvider).valueOrNull;
  return sub != null && sub.isPremium && sub.isActive;
});
