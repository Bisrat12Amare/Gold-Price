import 'package:equatable/equatable.dart';

class AnnouncementModel extends Equatable {
  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    this.summary,
    required this.priority,
    required this.isPublished,
    this.publishedAt,
    this.expiresAt,
    required this.targetAudience,
    this.imageUrl,
    this.actionUrl,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String? summary;
  final String priority;
  final bool isPublished;
  final DateTime? publishedAt;
  final DateTime? expiresAt;
  final String targetAudience;
  final String? imageUrl;
  final String? actionUrl;
  final DateTime createdAt;

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      summary: json['summary'] as String?,
      priority: json['priority'] as String? ?? 'normal',
      isPublished: json['is_published'] as bool? ?? false,
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'] as String)
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      targetAudience: json['target_audience'] as String? ?? 'all',
      imageUrl: json['image_url'] as String?,
      actionUrl: json['action_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertJson({
    required String title,
    required String body,
    String? summary,
    required String priority,
    required bool isPublished,
    required String targetAudience,
  }) {
    return {
      'title': title,
      'body': body,
      if (summary != null) 'summary': summary,
      'priority': priority,
      'is_published': isPublished,
      'target_audience': targetAudience,
    };
  }

  @override
  List<Object?> get props => [id, title, priority];
}
