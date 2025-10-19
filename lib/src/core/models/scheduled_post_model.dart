import 'package:uuid/uuid.dart';

class ScheduledPost {
  final String id;
  final String title;
  final String description;
  final List<String> tags;
  final String videoPath;
  final String channelId;
  final String channelName;
  final DateTime scheduledDate;
  final PostStatus status;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final DateTime? publishedAt;
  final PostFrequency? frequency;
  final String privacyStatus;

  const ScheduledPost({
    required this.id,
    required this.title,
    required this.description,
    required this.tags,
    required this.videoPath,
    required this.channelId,
    required this.channelName,
    required this.scheduledDate,
    required this.status,
    this.thumbnailUrl,
    required this.createdAt,
    this.publishedAt,
    this.frequency,
    this.privacyStatus = 'private',
  });

  factory ScheduledPost.create({
    required String title,
    required String description,
    required List<String> tags,
    required String videoPath,
    required String channelId,
    required String channelName,
    required DateTime scheduledDate,
    String? thumbnailUrl,
    PostFrequency? frequency,
    String privacyStatus = 'private',
  }) {
    return ScheduledPost(
      id: const Uuid().v4(),
      title: title,
      description: description,
      tags: tags,
      videoPath: videoPath,
      channelId: channelId,
      channelName: channelName,
      scheduledDate: scheduledDate,
      status: PostStatus.scheduled,
      thumbnailUrl: thumbnailUrl,
      createdAt: DateTime.now(),
      frequency: frequency,
      privacyStatus: privacyStatus,
    );
  }

  ScheduledPost copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? tags,
    String? videoPath,
    String? channelId,
    String? channelName,
    DateTime? scheduledDate,
    PostStatus? status,
    String? thumbnailUrl,
    DateTime? createdAt,
    DateTime? publishedAt,
    PostFrequency? frequency,
    String? privacyStatus,
  }) {
    return ScheduledPost(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      videoPath: videoPath ?? this.videoPath,
      channelId: channelId ?? this.channelId,
      channelName: channelName ?? this.channelName,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      status: status ?? this.status,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      createdAt: createdAt ?? this.createdAt,
      publishedAt: publishedAt ?? this.publishedAt,
      frequency: frequency ?? this.frequency,
      privacyStatus: privacyStatus ?? this.privacyStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'tags': tags,
      'videoPath': videoPath,
      'channelId': channelId,
      'channelName': channelName,
      'scheduledDate': scheduledDate.toIso8601String(),
      'status': status.name,
      'thumbnailUrl': thumbnailUrl,
      'createdAt': createdAt.toIso8601String(),
      'publishedAt': publishedAt?.toIso8601String(),
      'frequency': frequency?.name,
      'privacyStatus': privacyStatus,
    };
  }

  factory ScheduledPost.fromMap(Map<String, dynamic> map) {
    return ScheduledPost(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      videoPath: map['videoPath'] ?? '',
      channelId: map['channelId'] ?? '',
      channelName: map['channelName'] ?? '',
      scheduledDate: DateTime.parse(map['scheduledDate']),
      status: PostStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PostStatus.scheduled,
      ),
      thumbnailUrl: map['thumbnailUrl'],
      createdAt: DateTime.parse(map['createdAt']),
      publishedAt: map['publishedAt'] != null ? DateTime.parse(map['publishedAt']) : null,
      frequency: map['frequency'] != null
          ? PostFrequency.values.firstWhere(
              (e) => e.name == map['frequency'],
              orElse: () => PostFrequency.once,
            )
          : null,
      privacyStatus: map['privacyStatus'] ?? 'private',
    );
  }

  bool get isOverdue => scheduledDate.isBefore(DateTime.now()) && status == PostStatus.scheduled;
  bool get canPublish => status == PostStatus.scheduled && scheduledDate.isBefore(DateTime.now());
  bool get isRecurring => frequency != null && frequency != PostFrequency.once;
}

enum PostStatus {
  scheduled,
  publishing,
  published,
  failed,
  cancelled,
}

enum PostFrequency {
  once,
  daily,
  weekly,
  monthly,
}