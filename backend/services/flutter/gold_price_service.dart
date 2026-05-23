// Werq (ወርቅ) — Flutter gold price API + Realtime service

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'werq_supabase_client.dart';

class GoldPriceService {
  GoldPriceService({SupabaseClient? client})
      : _client = client ?? WerqSupabaseClient.instance;

  final SupabaseClient _client;
  RealtimeChannel? _pricesChannel;

  Future<List<Map<String, dynamic>>> fetchActivePrices({
    String currency = 'ETB',
  }) async {
    final response = await _client.rpc(
      'get_active_gold_prices',
      params: {'p_currency': currency},
    );
    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<List<Map<String, dynamic>>> fetchPriceHistory({
    required String goldPriceId,
    int limit = 100,
    DateTime? from,
  }) async {
    final response = await _client.rpc(
      'get_gold_price_history',
      params: {
        'p_gold_price_id': goldPriceId,
        'p_limit': limit,
        if (from != null) 'p_from': from.toUtc().toIso8601String(),
      },
    );
    return List<Map<String, dynamic>>.from(response as List);
  }

  /// Subscribe to live gold price updates (INSERT/UPDATE on gold_prices).
  Stream<List<Map<String, dynamic>>> watchLivePrices({
    String currency = 'ETB',
  }) {
    final controller = StreamController<List<Map<String, dynamic>>>.broadcast();

    Future<void> emitLatest() async {
      try {
        final prices = await fetchActivePrices(currency: currency);
        if (!controller.isClosed) controller.add(prices);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    emitLatest();

    _pricesChannel?.unsubscribe();
    _pricesChannel = _client
        .channel('gold_prices_live')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'gold_prices',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'is_active',
            value: true,
          ),
          callback: (_) => emitLatest(),
        )
        .subscribe();

    controller.onCancel = () async {
      await _pricesChannel?.unsubscribe();
      _pricesChannel = null;
    };

    return controller.stream;
  }

  /// Admin only: update a gold price row.
  Future<Map<String, dynamic>> updatePrice({
    required String id,
    required double buyPrice,
    required double sellPrice,
    String? notes,
  }) async {
    final data = await _client
        .from('gold_prices')
        .update({
          'buy_price': buyPrice,
          'sell_price': sellPrice,
          if (notes != null) 'notes': notes,
        })
        .eq('id', id)
        .select()
        .single();

    return Map<String, dynamic>.from(data);
  }

  Future<void> dispose() async {
    await _pricesChannel?.unsubscribe();
    _pricesChannel = null;
  }
}
