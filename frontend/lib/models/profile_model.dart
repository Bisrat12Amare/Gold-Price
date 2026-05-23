import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  const ProfileModel({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarUrl,
    this.phone,
    required this.role,
    required this.subscriptionStatus,
    required this.preferredCurrency,
    required this.language,
    required this.isActive,
    this.lastSeenAt,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final String? phone;
  final String role;
  final String subscriptionStatus;
  final String preferredCurrency;
  final String language;
  final bool isActive;
  final DateTime? lastSeenAt;
  final DateTime createdAt;

  bool get isAdmin => role == 'admin';

  bool get isPremium =>
      subscriptionStatus == 'premium' ||
      subscriptionStatus == 'enterprise' ||
      subscriptionStatus == 'trial';

  String get displayName =>
      fullName?.isNotEmpty == true ? fullName! : email.split('@').first;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'user',
      subscriptionStatus:
          json['subscription_status'] as String? ?? 'free',
      preferredCurrency: json['preferred_currency'] as String? ?? 'ETB',
      language: json['language'] as String? ?? 'am',
      isActive: json['is_active'] as bool? ?? true,
      lastSeenAt: json['last_seen_at'] != null
          ? DateTime.parse(json['last_seen_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toUpdateJson({
    String? fullName,
    String? phone,
    String? preferredCurrency,
    String? language,
  }) {
    return {
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (preferredCurrency != null) 'preferred_currency': preferredCurrency,
      if (language != null) 'language': language,
    };
  }

  @override
  List<Object?> get props =>
      [id, email, role, subscriptionStatus, preferredCurrency];
}
