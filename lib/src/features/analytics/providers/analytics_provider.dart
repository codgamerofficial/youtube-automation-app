import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/channel_model.dart';
import '../../core/models/video_model.dart';
import '../../core/services/youtube_service.dart';
import '../../channels/providers/channel_provider.dart';

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  final youtubeService = ref.watch(youtubeServiceProvider);
  final channelState = ref.watch(channelProvider);
  return AnalyticsNotifier(youtubeService, channelState);
});

class AnalyticsState {
  final bool isLoading;
  final String timeRange;
  final int totalViews;
  final int totalSubscribers;
  final int totalVideos;
  final double averageViews;
  final List<ChartDataPoint> viewsData;
  final List<ChartDataPoint> subscribersData;
  final List<ChannelModel> topChannels;
  final List<VideoModel> topVideos;
  final String? error;

  const AnalyticsState({
    this.isLoading = false,
    this.timeRange = '30d',
    this.totalViews = 0,
    this.totalSubscribers = 0,
    this.totalVideos = 0,
    this.averageViews = 0.0,
    this.viewsData = const [],
    this.subscribersData = const [],
    this.topChannels = const [],
    this.topVideos = const [],
    this.error,
  });

  AnalyticsState copyWith({
    bool? isLoading,
    String? timeRange,
    int? totalViews,
    int? totalSubscribers,
    int? totalVideos,
    double? averageViews,
    List<ChartDataPoint>? viewsData,
    List<ChartDataPoint>? subscribersData,
    List<ChannelModel>? topChannels,
    List<VideoModel>? topVideos,
    String? error,
  }) {
    return AnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      timeRange: timeRange ?? this.timeRange,
      totalViews: totalViews ?? this.totalViews,
      totalSubscribers: totalSubscribers ?? this.totalSubscribers,
      totalVideos: totalVideos ?? this.totalVideos,
      averageViews: averageViews ?? this.averageViews,
      viewsData: viewsData ?? this.viewsData,
      subscribersData: subscribersData ?? this.subscribersData,
      topChannels: topChannels ?? this.topChannels,
      topVideos: topVideos ?? this.topVideos,
      error: error ?? this.error,
    );
  }
}

class ChartDataPoint {
  final DateTime date;
  final int value;

  const ChartDataPoint(this.date, this.value);
}

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final YouTubeService _youtubeService;
  final ChannelState _channelState;

  AnalyticsNotifier(this._youtubeService, this._channelState) : super(const AnalyticsState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Calculate totals from all channels
      final totalViews = _channelState.channels.fold<int>(0, (sum, channel) => sum + channel.viewCount);
      final totalSubscribers = _channelState.channels.fold<int>(0, (sum, channel) => sum + channel.subscriberCount);
      final totalVideos = _channelState.channels.fold<int>(0, (sum, channel) => sum + channel.videoCount);
      final averageViews = totalVideos > 0 ? (totalViews / totalVideos).roundToDouble() : 0.0;

      // Generate mock chart data (in real app, this would come from YouTube Analytics API)
      final viewsData = _generateMockChartData();
      final subscribersData = _generateMockSubscribersData();

      // Get top performing channels
      final topChannels = _getTopChannels();

      // Get top performing videos
      final topVideos = _getTopVideos();

      state = state.copyWith(
        isLoading: false,
        totalViews: totalViews,
        totalSubscribers: totalSubscribers,
        totalVideos: totalVideos,
        averageViews: averageViews,
        viewsData: viewsData,
        subscribersData: subscribersData,
        topChannels: topChannels,
        topVideos: topVideos,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refreshAnalytics() async {
    await loadAnalytics();
  }

  void setTimeRange(String timeRange) {
    state = state.copyWith(timeRange: timeRange);
    loadAnalytics(); // Reload with new time range
  }

  List<ChartDataPoint> _generateMockChartData() {
    final data = <ChartDataPoint>[];
    final now = DateTime.now();

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      // Generate realistic mock data with some trends
      final baseValue = 100 + (i * 2); // Slight upward trend
      final randomVariation = (i * 3) % 50; // Some variation
      final value = baseValue + randomVariation;
      data.add(ChartDataPoint(date, value));
    }

    return data;
  }

  List<ChartDataPoint> _generateMockSubscribersData() {
    final data = <ChartDataPoint>[];
    final now = DateTime.now();

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      // Generate subscriber growth data
      final baseValue = 5 + (i ~/ 3); // Gradual growth
      final randomVariation = (i * 2) % 3;
      final value = baseValue + randomVariation;
      data.add(ChartDataPoint(date, value));
    }

    return data;
  }

  List<ChannelModel> _getTopChannels() {
    // Sort channels by view count and return top 5
    final sortedChannels = [..._channelState.channels]
      ..sort((a, b) => b.viewCount.compareTo(a.viewCount));
    return sortedChannels.take(5).toList();
  }

  List<VideoModel> _getTopVideos() {
    // Get all videos from all channels and sort by views
    final allVideos = <VideoModel>[];

    for (final channel in _channelState.channels) {
      final channelVideos = _channelState.getChannelVideos(channel.id);
      allVideos.addAll(channelVideos);
    }

    // Sort by view count and return top 10
    allVideos.sort((a, b) => b.viewCount.compareTo(a.viewCount));
    return allVideos.take(10).toList();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}