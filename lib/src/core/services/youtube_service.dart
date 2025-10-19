import 'package:googleapis/youtube/v3.dart' as youtube;
import 'package:googleapis_auth/googleapis_auth.dart' as auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/channel_model.dart';
import '../models/video_model.dart';
import 'storage_service.dart';

class YouTubeService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: ApiConfig.youtubeClientId,
    scopes: ApiConfig.youtubeScopes,
  );

  youtube.YouTubeApi? _youtubeApi;
  auth.AutoRefreshingAuthClient? _authClient;
  GoogleSignInAccount? _currentUser;

  bool get isAuthenticated => _authClient != null && _currentUser != null;

  Future<void> initialize() async {
    final accessToken = StorageService.getAccessToken();
    final refreshToken = StorageService.getRefreshToken();

    if (accessToken != null && accessToken.isNotEmpty) {
      try {
        // Try to restore previous authentication
        _authClient = auth.AutoRefreshingAuthClient(
          auth.ClientId(ApiConfig.youtubeClientId, ApiConfig.youtubeClientSecret),
          auth.AccessCredentials(
            auth.AccessToken(
              'Bearer',
              accessToken,
              DateTime.now().add(Duration(hours: 1)),
            ),
            refreshToken,
            ApiConfig.youtubeScopes,
          ),
        );

        _youtubeApi = youtube.YouTubeApi(_authClient);

        // Try to silently sign in to get user info
        _currentUser = await _googleSignIn.signInSilently();
      } catch (e) {
        // If restoration fails, clear stored tokens
        await _clearStoredAuth();
      }
    }
  }

  Future<bool> authenticate() async {
    try {
      // Clear any existing authentication
      await signOut();

      // Trigger Google Sign-In
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return false;
      }

      _currentUser = account;

      // Get authentication details
      final GoogleSignInAuthentication authentication = await account.authentication;

      // Create authenticated HTTP client
      _authClient = auth.AutoRefreshingAuthClient(
        auth.ClientId(ApiConfig.youtubeClientId, ApiConfig.youtubeClientSecret),
        auth.AccessCredentials(
          auth.AccessToken(
            'Bearer',
            authentication.accessToken!,
            DateTime.now().add(Duration(hours: 1)),
          ),
          authentication.idToken,
          ApiConfig.youtubeScopes,
        ),
      );

      _youtubeApi = youtube.YouTubeApi(_authClient);

      // Store tokens for future use
      await StorageService.saveAccessToken(authentication.accessToken ?? '');
      await StorageService.saveRefreshToken(authentication.idToken ?? '');

      return true;
    } catch (e) {
      throw Exception('YouTube authentication failed: ${e.toString()}');
    }
  }

  Future<void> _clearStoredAuth() async {
    await StorageService.remove('youtube_access_token');
    await StorageService.remove('youtube_refresh_token');
  }

  Future<List<ChannelModel>> getChannels() async {
    if (_youtubeApi == null) {
      throw Exception('YouTube API not initialized');
    }

    try {
      final response = await _youtubeApi!.channels.list(
        ['snippet', 'statistics', 'contentDetails'],
        mine: true,
      );

      return response.items?.map((channel) => ChannelModel.fromYouTubeApi(channel)).toList() ?? [];
    } catch (e) {
      throw Exception('Failed to fetch channels: ${e.toString()}');
    }
  }

  Future<List<VideoModel>> getChannelVideos(String channelId, {int maxResults = 10}) async {
    if (_youtubeApi == null) {
      throw Exception('YouTube API not initialized');
    }

    try {
      final response = await _youtubeApi!.search.list(
        ['snippet'],
        channelId: channelId,
        order: 'date',
        type: 'video',
        maxResults: maxResults,
      );

      return response.items?.map((item) => VideoModel.fromYouTubeApi(item)).toList() ?? [];
    } catch (e) {
      throw Exception('Failed to fetch videos: ${e.toString()}');
    }
  }

  Future<youtube.Video> uploadVideo({
    required String filePath,
    required String title,
    required String description,
    required List<String> tags,
    String? privacyStatus = 'private',
  }) async {
    if (_youtubeApi == null) {
      throw Exception('YouTube API not initialized');
    }

    try {
      // Create video metadata
      final video = youtube.Video(
        snippet: youtube.VideoSnippet(
          title: title,
          description: description,
          tags: tags,
        ),
        status: youtube.VideoStatus(privacyStatus: privacyStatus),
      );

      // Upload video
      final response = await _youtubeApi!.videos.insert(
        ['snippet', 'status'],
        video,
        uploadMedia: youtube.Media(
          http.StreamedRequest('POST', Uri.parse('')),
          FileInfo(filePath, 'video/*'),
        ),
      );

      return response;
    } catch (e) {
      throw Exception('Video upload failed: ${e.toString()}');
    }
  }

  Future<VideoModel> getVideo(String videoId) async {
    if (_youtubeApi == null) {
      throw Exception('YouTube API not initialized');
    }

    try {
      final response = await _youtubeApi!.videos.list(
        ['snippet', 'statistics', 'contentDetails'],
        id: videoId,
      );

      if (response.items?.isNotEmpty ?? false) {
        return VideoModel.fromYouTubeApi(response.items!.first);
      } else {
        throw Exception('Video not found');
      }
    } catch (e) {
      throw Exception('Failed to fetch video: ${e.toString()}');
    }
  }

  Future<void> updateVideo(String videoId, {
    String? title,
    String? description,
    List<String>? tags,
    String? privacyStatus,
  }) async {
    if (_youtubeApi == null) {
      throw Exception('YouTube API not initialized');
    }

    try {
      final video = youtube.Video(
        id: videoId,
        snippet: title != null || description != null || tags != null ? youtube.VideoSnippet(
          title: title,
          description: description,
          tags: tags,
        ) : null,
        status: privacyStatus != null ? youtube.VideoStatus(privacyStatus: privacyStatus) : null,
      );

      await _youtubeApi!.videos.update(
        ['snippet', 'status'],
        video,
      );
    } catch (e) {
      throw Exception('Video update failed: ${e.toString()}');
    }
  }

  Future<void> deleteVideo(String videoId) async {
    if (_youtubeApi == null) {
      throw Exception('YouTube API not initialized');
    }

    try {
      await _youtubeApi!.videos.delete(videoId);
    } catch (e) {
      throw Exception('Video deletion failed: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
    _authClient?.close();
    _authClient = null;
    _youtubeApi = null;
    await _clearStoredAuth();
  }

  void dispose() {
    _authClient?.close();
  }
}

// Helper class for file info
class FileInfo {
  final String filePath;
  final String contentType;

  FileInfo(this.filePath, this.contentType);
}