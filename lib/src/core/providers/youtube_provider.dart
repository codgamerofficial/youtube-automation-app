import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/channel_model.dart';
import '../models/video_model.dart';
import '../services/youtube_service.dart';

final youtubeServiceProvider = Provider<YouTubeService>((ref) {
  return YouTubeService();
});

final youtubeChannelsProvider = FutureProvider<List<ChannelModel>>((ref) async {
  final youtubeService = ref.watch(youtubeServiceProvider);
  return youtubeService.getChannels();
});

final channelVideosProvider = FutureProvider.family<List<VideoModel>, String>((ref, channelId) async {
  final youtubeService = ref.watch(youtubeServiceProvider);
  return youtubeService.getChannelVideos(channelId);
});

final videoProvider = FutureProvider.family<VideoModel, String>((ref, videoId) async {
  final youtubeService = ref.watch(youtubeServiceProvider);
  return youtubeService.getVideo(videoId);
});

class YouTubeNotifier extends StateNotifier<YouTubeState> {
  final YouTubeService _youtubeService;

  YouTubeNotifier(this._youtubeService) : super(YouTubeState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    state = state.copyWith(isLoading: true);

    try {
      await _youtubeService.initialize();
      final channels = await _youtubeService.getChannels();

      state = state.copyWith(
        isLoading: false,
        channels: channels,
        isAuthenticated: channels.isNotEmpty,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> authenticate() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final success = await _youtubeService.authenticate();

      if (success) {
        final channels = await _youtubeService.getChannels();
        state = state.copyWith(
          isLoading: false,
          channels: channels,
          isAuthenticated: true,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Authentication failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _youtubeService.signOut();
      state = state.copyWith(
        isAuthenticated: false,
        channels: [],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> refreshChannels() async {
    try {
      final channels = await _youtubeService.getChannels();
      state = state.copyWith(channels: channels);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<List<VideoModel>> getChannelVideos(String channelId) async {
    try {
      return await _youtubeService.getChannelVideos(channelId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return [];
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final youtubeProvider = StateNotifierProvider<YouTubeNotifier, YouTubeState>((ref) {
  final youtubeService = ref.watch(youtubeServiceProvider);
  return YouTubeNotifier(youtubeService);
});

class YouTubeState {
  final bool isLoading;
  final bool isAuthenticated;
  final List<ChannelModel> channels;
  final String? error;

  const YouTubeState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.channels = const [],
    this.error,
  });

  YouTubeState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    List<ChannelModel>? channels,
    String? error,
  }) {
    return YouTubeState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      channels: channels ?? this.channels,
      error: error ?? this.error,
    );
  }
}