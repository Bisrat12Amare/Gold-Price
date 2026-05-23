import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/env_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/supabase_provider.dart';
import '../../../models/gold_price_history_model.dart';
import '../../../models/gold_price_model.dart';

class GoldPriceRepository {
  GoldPriceRepository(this._client);

  final SupabaseClient _client;
  RealtimeChannel? _channel;

  Future<List<GoldPriceModel>> fetchActivePrices({
    String currency = EnvConfig.defaultCurrency,
  }) async {
    try {
      final response = await _client.rpc(
        'get_active_gold_prices',
        params: {'p_currency': currency},
      );
      return _parsePriceList(response);
    } catch (_) {
      // Fallback: direct table read (public RLS)
      try {
        final data = await _client
            .from('gold_prices')
            .select()
            .eq('is_active', true)
            .eq('currency', currency)
            .order('display_order', ascending: true);
        return _parsePriceList(data);
      } catch (e) {
        throw AppException(mapSupabaseError(e));
      }
    }
  }

  List<GoldPriceModel> _parsePriceList(dynamic response) {
    final list = response as List;
    return list
        .map((e) => GoldPriceModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<GoldPriceHistoryModel>> fetchHistory({
    required String goldPriceId,
    int limit = 50,
  }) async {
    try {
      final response = await _client.rpc(
        'get_gold_price_history',
        params: {
          'p_gold_price_id': goldPriceId,
          'p_limit': limit,
        },
      );
      return _parseHistoryList(response);
    } catch (_) {
      try {
        final data = await _client
            .from('gold_price_history')
            .select()
            .eq('gold_price_id', goldPriceId)
            .order('recorded_at', ascending: true)
            .limit(limit);
        return _parseHistoryList(data);
      } catch (e) {
        throw AppException(mapSupabaseError(e));
      }
    }
  }

  List<GoldPriceHistoryModel> _parseHistoryList(dynamic response) {
    final list = response as List;
    return list
        .map((e) =>
            GoldPriceHistoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Stream<List<GoldPriceModel>> watchPrices({
    String currency = EnvConfig.defaultCurrency,
  }) {
    final controller = StreamController<List<GoldPriceModel>>.broadcast();

    Future<void> emit() async {
      try {
        final prices = await fetchActivePrices(currency: currency);
        if (!controller.isClosed) controller.add(prices);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    emit();

    _channel?.unsubscribe();
    _channel = _client.channel('werq_gold_prices_$currency');

    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'gold_prices',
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

  Future<GoldPriceModel> updatePrice({
    required String id,
    required double buyPrice,
    required double sellPrice,
    String? notes,
  }) async {
    try {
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
      return GoldPriceModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw AppException(mapSupabaseError(e));
    }
  }

  void dispose() {
    _channel?.unsubscribe();
    _channel = null;
  }
}

final goldPriceRepositoryProvider = Provider<GoldPriceRepository>((ref) {
  final repo = GoldPriceRepository(ref.watch(supabaseClientProvider));
  ref.onDispose(repo.dispose);
  return repo;
});
