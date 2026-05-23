import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/gold_price_repository.dart';
import '../../../../models/gold_price_history_model.dart';
import '../../../../models/gold_price_model.dart';

/// Live gold prices from Supabase Realtime + REST/RPC.
final goldPricesStreamProvider =
    StreamProvider.autoDispose<List<GoldPriceModel>>((ref) {
  final currency =
      ref.watch(authStateProvider).profile?.preferredCurrency ?? 'ETB';
  return ref.watch(goldPriceRepositoryProvider).watchPrices(currency: currency);
});

final selectedGoldPriceProvider =
    Provider.autoDispose<GoldPriceModel?>((ref) {
  final prices = ref.watch(goldPricesStreamProvider).valueOrNull;
  if (prices == null || prices.isEmpty) return null;
  return prices.firstWhere(
    (p) => p.karat == 24 && p.unit == 'gram',
    orElse: () => prices.first,
  );
});

final goldPriceHistoryProvider = FutureProvider.autoDispose
    .family<List<GoldPriceHistoryModel>, String>((ref, goldPriceId) {
  return ref
      .watch(goldPriceRepositoryProvider)
      .fetchHistory(goldPriceId: goldPriceId);
});
