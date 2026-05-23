import 'package:equatable/equatable.dart';

class SubscriptionModel extends Equatable {
  const SubscriptionModel({
    required this.id,
    required this.userId,
    required this.planType,
    required this.status,
    required this.startsAt,
    this.endsAt,
    this.trialEndsAt,
    required this.autoRenew,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String planType;
  final String status;
  final DateTime startsAt;
  final DateTime? endsAt;
  final DateTime? trialEndsAt;
  final bool autoRenew;
  final DateTime createdAt;

  bool get isPremium =>
      planType == 'premium' || planType == 'enterprise';

  bool get isActive =>
      status == 'active' || status == 'trial';

  bool get isTrial => status == 'trial';

  bool get isFree => planType == 'free';

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      planType: json['plan_type'] as String? ?? 'free',
      status: json['status'] as String? ?? 'active',
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: json['ends_at'] != null
          ? DateTime.parse(json['ends_at'] as String)
          : null,
      trialEndsAt: json['trial_ends_at'] != null
          ? DateTime.parse(json['trial_ends_at'] as String)
          : null,
      autoRenew: json['auto_renew'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, planType, status];
}
