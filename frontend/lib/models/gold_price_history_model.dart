import 'package:equatable/equatable.dart';

class GoldPriceHistoryModel extends Equatable {
  const GoldPriceHistoryModel({
    required this.id,
    required this.goldPriceId,
    required this.karat,
    required this.unit,
    required this.buyPrice,
    required this.sellPrice,
    required this.currency,
    this.changeBuy,
    this.changeSell,
    required this.recordedAt,
  });

  final String id;
  final String goldPriceId;
  final int karat;
  final String unit;
  final double buyPrice;
  final double sellPrice;
  final String currency;
  final double? changeBuy;
  final double? changeSell;
  final DateTime recordedAt;

  double get midPrice => (buyPrice + sellPrice) / 2;

  factory GoldPriceHistoryModel.fromJson(Map<String, dynamic> json) {
    double parseNum(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.parse(v.toString());
    }

    return GoldPriceHistoryModel(
      id: json['id'] as String,
      goldPriceId: json['gold_price_id'] as String,
      karat: (json['karat'] as num).toInt(),
      unit: json['unit'] as String,
      buyPrice: parseNum(json['buy_price']),
      sellPrice: parseNum(json['sell_price']),
      currency: json['currency'] as String? ?? 'ETB',
      changeBuy: json['change_buy'] != null ? parseNum(json['change_buy']) : null,
      changeSell: json['change_sell'] != null ? parseNum(json['change_sell']) : null,
      recordedAt: DateTime.parse(json['recorded_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, recordedAt, midPrice];
}
