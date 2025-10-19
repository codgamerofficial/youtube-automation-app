import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/channel_model.dart';
import '../../core/models/video_model.dart';
import '../../core/services/youtube_service.dart';
import '../../core/providers/youtube_provider.dart';

final channelProvider = StateNotifierProvider<ChannelNotifier, ChannelState>((ref) {
  final youtubeService = ref.watch(youtubeServiceProvider);
  return ChannelNotifier(youtubeService);
});

class ChannelState {
  final bool isLoading;
  final List<ChannelModel> channels;
  final String? selectedChannelId;
  final ChannelModel? selectedChannel;
  final Map<String, List<VideoModel>> channelVideos;
  final String? error;

  const ChannelState({
    this.isLoading = false,
    this.channels = const [],
    this.selectedChannelId,
    this.selectedChannel,
    this.channelVideos = const {},
    this.error,
  });

  ChannelState copyWith({
    bool? isLoading,
    List<ChannelModel>? channels,
    String? selectedChannelId,
    ChannelModel? selectedChannel,
    Map<String, List<VideoModel>>? channelVideos,
    String? error,
  }) {
    return ChannelState(
      isLoading: isLoading ?? this.isLoading,
      channels: channels ?? this.channels,
      selectedChannelId: selectedChannelId ?? this.selectedChannelId,
      selectedChannel: selectedChannel ?? this.selectedChannel,
      channelVideos: channelVideos ?? this.channelVideos,
      error: error ?? this.error,
    );
  }
}

class ChannelNotifier extends StateNotifier<ChannelState> {
  final YouTubeService _youtubeService;

  ChannelNotifier(this._youtubeService) : super(const ChannelState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadChannels();
  }

  Future<void> loadChannels() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final channels = await _youtubeService.getChannels();

      // Auto-select first channel if available
      String? selectedChannelId;
      ChannelModel? selectedChannel;

      if (channels.isNotEmpty) {
        selectedChannelId = channels.first.id;
        selectedChannel = channels.first;

        // Load videos for the selected channel
        await _loadChannelVideos(channels.first.id);
      }

      state = state.copyWith(
        isLoading: false,
        channels: channels,
        selectedChannelId: selectedChannelId,
        selectedChannel: selectedChannel,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refreshChannels() async {
    await loadChannels();
  }

  void selectChannel(String channelId) async {
    final channel = state.channels.where((c) => c.id == channelId).firstOrNull;

    if (channel != null) {
      state = state.copyWith(
        selectedChannelId: channelId,
        selectedChannel: channel,
      );

      // Load videos for the selected channel if not already loaded
      if (!state.channelVideos.containsKey(channelId)) {
        await _loadChannelVideos(channelId);
      }
    }
  }

  Future<void> _loadChannelVideos(String channelId) async {
    try {
      final videos = await _youtubeService.getChannelVideos(channelId);

      state = state.copyWith(
        channelVideos: {
          ...state.channelVideos,
          channelId: videos,
        },
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
      );
    }
  }

  Future<void> refreshChannelVideos(String channelId) async {
    await _loadChannelVideos(channelId);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  // Get videos for a specific channel
  List<VideoModel> getChannelVideos(String channelId) {
    return state.channelVideos[channelId] ?? [];
  }

  // Get recent videos across all channels
  List<VideoModel> getRecentVideos({int limit = 10}) {
    final allVideos = state.channelVideos.values.expand((videos) => videos).toList();
    allVideos.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return allVideos.take(limit).toList();
  }
}