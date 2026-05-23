import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/gold_price_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/buttons/werq_button.dart';
import '../../../home/data/gold_price_repository.dart';
import '../../../home/presentation/providers/gold_price_provider.dart';

class AdminPricesScreen extends ConsumerWidget {
  const AdminPricesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricesAsync = ref.watch(goldPricesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage prices')),
      body: pricesAsync.when(
        data: (prices) => ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: prices.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _PriceEditCard(price: prices[i]),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.goldPrimary),
        ),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}

class _PriceEditCard extends ConsumerStatefulWidget {
  const _PriceEditCard({required this.price});

  final GoldPriceModel price;

  @override
  ConsumerState<_PriceEditCard> createState() => _PriceEditCardState();
}

class _PriceEditCardState extends ConsumerState<_PriceEditCard> {
  late final TextEditingController _buy;
  late final TextEditingController _sell;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _buy = TextEditingController(text: widget.price.buyPrice.toString());
    _sell = TextEditingController(text: widget.price.sellPrice.toString());
  }

  @override
  void dispose() {
    _buy.dispose();
    _sell.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final buy = double.tryParse(_buy.text);
    final sell = double.tryParse(_sell.text);
    if (buy == null || sell == null || sell < buy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid prices')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(goldPriceRepositoryProvider).updatePrice(
            id: widget.price.id,
            buyPrice: buy,
            sellPrice: sell,
          );
      ref.invalidate(goldPricesStreamProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Price updated — syncing live')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.price;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${karatLabel(p.karat)} • ${p.unit} • ${p.currency}',
            style: AppTypography.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _buy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Buy price'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _sell,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Sell price'),
          ),
          const SizedBox(height: 12),
          WerqButton(
            label: 'Save',
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
