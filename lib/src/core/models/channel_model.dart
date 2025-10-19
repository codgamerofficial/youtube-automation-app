import 'package:googleapis/youtube/v3.dart' as youtube;

class ChannelModel {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String country;
  final DateTime publishedAt;
  final int subscriberCount;
  final int videoCount;
  final int viewCount;
  final String customUrl;
  final bool isLinked;

  const ChannelModel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.country,
    required this.publishedAt,
    required this.subscriberCount,
    required this.videoCount,
    required this.viewCount,
    required this.customUrl,
    this.isLinked = false,
  });

  factory ChannelModel.fromYouTubeApi(youtube.Channel channel) {
    final snippet = channel.snippet;
    final statistics = channel.statistics;

    return ChannelModel(
      id: channel.id ?? '',
      title: snippet?.title ?? '',
      description: snippet?.description ?? '',
      thumbnailUrl: snippet?.thumbnails?.default_?.url ?? '',
      country: snippet?.country ?? '',
      publishedAt: snippet?.publishedAt ?? DateTime.now(),
      subscriberCount: int.tryParse(statistics?.subscriberCount ?? '0') ?? 0,
      videoCount: int.tryParse(statistics?.videoCount ?? '0') ?? 0,
      viewCount: int.tryParse(statistics?.viewCount ?? '0') ?? 0,
      customUrl: snippet?.customUrl ?? '',
      isLinked: true,
    );
  }

  ChannelModel copyWith({
    String? id,
    String? title,
    String? description,
    String? thumbnailUrl,
    String? country,
    DateTime? publishedAt,
    int? subscriberCount,
    int? videoCount,
    int? viewCount,
    String? customUrl,
    bool? isLinked,
  }) {
    return ChannelModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      country: country ?? this.country,
      publishedAt: publishedAt ?? this.publishedAt,
      subscriberCount: subscriberCount ?? this.subscriberCount,
      videoCount: videoCount ?? this.videoCount,
      viewCount: viewCount ?? this.viewCount,
      customUrl: customUrl ?? this.customUrl,
      isLinked: isLinked ?? this.isLinked,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'country': country,
      'publishedAt': publishedAt.toIso8601String(),
      'subscriberCount': subscriberCount,
      'videoCount': videoCount,
      'viewCount': viewCount,
      'customUrl': customUrl,
      'isLinked': isLinked,
    };
  }

  factory ChannelModel.fromMap(Map<String, dynamic> map) {
    return ChannelModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      country: map['country'] ?? '',
      publishedAt: DateTime.parse(map['publishedAt'] ?? DateTime.now().toIso8601String()),
      subscriberCount: map['subscriberCount'] ?? 0,
      videoCount: map['videoCount'] ?? 0,
      viewCount: map['viewCount'] ?? 0,
      customUrl: map['customUrl'] ?? '',
      isLinked: map['isLinked'] ?? false,
    );
  }

  @override
  String toString() {
    return 'ChannelModel(id: $id, title: $title, subscriberCount: $subscriberCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChannelModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}