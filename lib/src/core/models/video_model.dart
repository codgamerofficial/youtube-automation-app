import 'package:googleapis/youtube/v3.dart' as youtube;

class VideoModel {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String channelId;
  final String channelTitle;
  final DateTime publishedAt;
  final Duration? duration;
  final int viewCount;
  final int likeCount;
  final int dislikeCount;
  final int commentCount;
  final List<String> tags;
  final String privacyStatus;
  final String embedHtml;

  const VideoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.channelId,
    required this.channelTitle,
    required this.publishedAt,
    this.duration,
    required this.viewCount,
    required this.likeCount,
    required this.dislikeCount,
    required this.commentCount,
    required this.tags,
    required this.privacyStatus,
    required this.embedHtml,
  });

  factory VideoModel.fromYouTubeApi(youtube.Video video) {
    final snippet = video.snippet;
    final statistics = video.statistics;
    final contentDetails = video.contentDetails;

    return VideoModel(
      id: video.id ?? '',
      title: snippet?.title ?? '',
      description: snippet?.description ?? '',
      thumbnailUrl: snippet?.thumbnails?.default_?.url ?? '',
      channelId: snippet?.channelId ?? '',
      channelTitle: snippet?.channelTitle ?? '',
      publishedAt: snippet?.publishedAt ?? DateTime.now(),
      duration: contentDetails != null ? _parseDuration(contentDetails.duration) : null,
      viewCount: int.tryParse(statistics?.viewCount ?? '0') ?? 0,
      likeCount: int.tryParse(statistics?.likeCount ?? '0') ?? 0,
      dislikeCount: int.tryParse(statistics?.dislikeCount ?? '0') ?? 0,
      commentCount: int.tryParse(statistics?.commentCount ?? '0') ?? 0,
      tags: snippet?.tags ?? [],
      privacyStatus: video.status?.privacyStatus ?? 'private',
      embedHtml: video.player?.embedHtml ?? '',
    );
  }

  factory VideoModel.fromSearchResult(youtube.SearchResult searchResult) {
    final snippet = searchResult.snippet;

    return VideoModel(
      id: searchResult.id?.videoId ?? '',
      title: snippet?.title ?? '',
      description: snippet?.description ?? '',
      thumbnailUrl: snippet?.thumbnails?.default_?.url ?? '',
      channelId: snippet?.channelId ?? '',
      channelTitle: snippet?.channelTitle ?? '',
      publishedAt: snippet?.publishedAt ?? DateTime.now(),
      viewCount: 0, // Search results don't include statistics
      likeCount: 0,
      dislikeCount: 0,
      commentCount: 0,
      tags: [],
      privacyStatus: 'public',
      embedHtml: '',
    );
  }

  static Duration? _parseDuration(String? durationString) {
    if (durationString == null || durationString.isEmpty) return null;

    final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?');
    final match = regex.firstMatch(durationString);

    if (match == null) return null;

    final hours = int.tryParse(match.group(1) ?? '0') ?? 0;
    final minutes = int.tryParse(match.group(2) ?? '0') ?? 0;
    final seconds = int.tryParse(match.group(3) ?? '0') ?? 0;

    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }

  VideoModel copyWith({
    String? id,
    String? title,
    String? description,
    String? thumbnailUrl,
    String? channelId,
    String? channelTitle,
    DateTime? publishedAt,
    Duration? duration,
    int? viewCount,
    int? likeCount,
    int? dislikeCount,
    int? commentCount,
    List<String>? tags,
    String? privacyStatus,
    String? embedHtml,
  }) {
    return VideoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      channelId: channelId ?? this.channelId,
      channelTitle: channelTitle ?? this.channelTitle,
      publishedAt: publishedAt ?? this.publishedAt,
      duration: duration ?? this.duration,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      dislikeCount: dislikeCount ?? this.dislikeCount,
      commentCount: commentCount ?? this.commentCount,
      tags: tags ?? this.tags,
      privacyStatus: privacyStatus ?? this.privacyStatus,
      embedHtml: embedHtml ?? this.embedHtml,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'channelId': channelId,
      'channelTitle': channelTitle,
      'publishedAt': publishedAt.toIso8601String(),
      'duration': duration?.inSeconds,
      'viewCount': viewCount,
      'likeCount': likeCount,
      'dislikeCount': dislikeCount,
      'commentCount': commentCount,
      'tags': tags,
      'privacyStatus': privacyStatus,
      'embedHtml': embedHtml,
    };
  }

  factory VideoModel.fromMap(Map<String, dynamic> map) {
    return VideoModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      channelId: map['channelId'] ?? '',
      channelTitle: map['channelTitle'] ?? '',
      publishedAt: DateTime.parse(map['publishedAt'] ?? DateTime.now().toIso8601String()),
      duration: map['duration'] != null ? Duration(seconds: map['duration']) : null,
      viewCount: map['viewCount'] ?? 0,
      likeCount: map['likeCount'] ?? 0,
      dislikeCount: map['dislikeCount'] ?? 0,
      commentCount: map['commentCount'] ?? 0,
      tags: List<String>.from(map['tags'] ?? []),
      privacyStatus: map['privacyStatus'] ?? 'private',
      embedHtml: map['embedHtml'] ?? '',
    );
  }

  String get formattedDuration {
    if (duration == null) return '0:00';

    final hours = duration!.inHours;
    final minutes = duration!.inMinutes.remainder(60);
    final seconds = duration!.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  String get formattedViewCount {
    if (viewCount >= 1000000) {
      return '${(viewCount / 1000000).toStringAsFixed(1)}M views';
    } else if (viewCount >= 1000) {
      return '${(viewCount / 1000).toStringAsFixed(1)}K views';
    } else {
      return '$viewCount views';
    }
  }

  String get formattedPublishedAt {
    final now = DateTime.now();
    final difference = now.difference(publishedAt);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      } else {
        return '${difference.inHours} hours ago';
      }
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).toStringAsFixed(0)} weeks ago';
    } else {
      return '${(difference.inDays / 30).toStringAsFixed(0)} months ago';
    }
  }

  @override
  String toString() {
    return 'VideoModel(id: $id, title: $title, channelTitle: $channelTitle)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VideoModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}