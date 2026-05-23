import 'package:equatable/equatable.dart';

class GoldPriceModel extends Equatable {
  const GoldPriceModel({
    required this.id,
    required this.karat,
    required this.unit,
    required this.buyPrice,
    required this.sellPrice,
    required this.currency,
    required this.spreadPercent,
    required this.isActive,
    required this.displayOrder,
    this.notes,
    required this.updatedAt,
  });

  final String id;
  final int karat;
  final String unit;
  final double buyPrice;
  final double sellPrice;
  final String currency;
  final double spreadPercent;
  final bool isActive;
  final int displayOrder;
  final String? notes;
  final DateTime updatedAt;

  double get midPrice => (buyPrice + sellPrice) / 2;

  factory GoldPriceModel.fromJson(Map<String, dynamic> json) {
    return GoldPriceModel(
      id: json['id'] as String,
      karat: (json['karat'] as num).toInt(),
      unit: json['unit'] as String,
      buyPrice: _toDouble(json['buy_price']),
      sellPrice: _toDouble(json['sell_price']),
      currency: json['currency'] as String? ?? 'ETB',
      spreadPercent: _toDouble(json['spread_percent']),
      isActive: json['is_active'] as bool? ?? true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String?,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.parse(v.toString());
  }

  GoldPriceModel copyWith({
    double? buyPrice,
    double? sellPrice,
    String? notes,
  }) {
    return GoldPriceModel(
      id: id,
      karat: karat,
      unit: unit,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      currency: currency,
      spreadPercent: spreadPercent,
      isActive: isActive,
      displayOrder: displayOrder,
      notes: notes ?? this.notes,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, karat, unit, buyPrice, sellPrice, currency];
}
