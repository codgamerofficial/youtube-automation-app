import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';

import '../../core/services/youtube_service.dart';
import '../../core/providers/youtube_provider.dart';
import '../channels/providers/channel_provider.dart';

final uploadProvider = StateNotifierProvider<UploadNotifier, UploadState>((ref) {
  final youtubeService = ref.watch(youtubeServiceProvider);
  return UploadNotifier(youtubeService);
});

class UploadState {
  final PlatformFile? selectedFile;
  final VideoPlayerController? videoController;
  final String videoTitle;
  final String videoDescription;
  final List<String> videoTags;
  final String? selectedChannelId;
  final bool isUploading;
  final double uploadProgress;
  final String uploadStatus;
  final String? error;

  const UploadState({
    this.selectedFile,
    this.videoController,
    this.videoTitle = '',
    this.videoDescription = '',
    this.videoTags = const [],
    this.selectedChannelId,
    this.isUploading = false,
    this.uploadProgress = 0.0,
    this.uploadStatus = '',
    this.error,
  });

  bool get canUpload {
    return selectedFile != null &&
           videoTitle.isNotEmpty &&
           videoDescription.isNotEmpty &&
           selectedChannelId != null &&
           !isUploading;
  }

  UploadState copyWith({
    PlatformFile? selectedFile,
    VideoPlayerController? videoController,
    String? videoTitle,
    String? videoDescription,
    List<String>? videoTags,
    String? selectedChannelId,
    bool? isUploading,
    double? uploadProgress,
    String? uploadStatus,
    String? error,
  }) {
    return UploadState(
      selectedFile: selectedFile ?? this.selectedFile,
      videoController: videoController ?? this.videoController,
      videoTitle: videoTitle ?? this.videoTitle,
      videoDescription: videoDescription ?? this.videoDescription,
      videoTags: videoTags ?? this.videoTags,
      selectedChannelId: selectedChannelId ?? this.selectedChannelId,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      error: error ?? this.error,
    );
  }
}

class UploadNotifier extends StateNotifier<UploadState> {
  final YouTubeService _youtubeService;

  UploadNotifier(this._youtubeService) : super(const UploadState());

  Future<void> selectVideo(PlatformFile file) async {
    // Clear any previous error
    state = state.copyWith(error: null);

    try {
      // Initialize video player for preview
      final controller = VideoPlayerController.file(File(file.path!));
      await controller.initialize();

      // Auto-generate title from filename if empty
      String title = state.videoTitle;
      if (title.isEmpty) {
        title = file.name.replaceAll('.mp4', '').replaceAll('.mov', '').replaceAll('.avi', '');
      }

      state = state.copyWith(
        selectedFile: file,
        videoController: controller,
        videoTitle: title,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load video: ${e.toString()}',
      );
    }
  }

  void updateTitle(String title) {
    state = state.copyWith(videoTitle: title);
  }

  void updateDescription(String description) {
    state = state.copyWith(videoDescription: description);
  }

  void updateTags(List<String> tags) {
    state = state.copyWith(videoTags: tags);
  }

  void selectChannel(String channelId) {
    state = state.copyWith(selectedChannelId: channelId);
  }

  void clearChannelSelection() {
    state = state.copyWith(selectedChannelId: null);
  }

  Future<void> uploadVideo() async {
    if (!state.canUpload) return;

    state = state.copyWith(
      isUploading: true,
      uploadProgress: 0.0,
      uploadStatus: 'Initializing upload...',
      error: null,
    );

    try {
      // Simulate upload progress
      await _simulateProgress();

      // Upload to YouTube
      await _youtubeService.uploadVideo(
        filePath: state.selectedFile!.path!,
        title: state.videoTitle,
        description: state.videoDescription,
        tags: state.videoTags,
        privacyStatus: 'private',
      );

      state = state.copyWith(
        isUploading: false,
        uploadProgress: 1.0,
        uploadStatus: 'Upload completed successfully!',
      );

      // Clear after successful upload
      await Future.delayed(const Duration(seconds: 2));
      clearSelection();

    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: 'Upload failed: ${e.toString()}',
      );
    }
  }

  Future<void> _simulateProgress() async {
    for (double progress = 0.1; progress <= 0.9; progress += 0.1) {
      await Future.delayed(const Duration(milliseconds: 500));
      state = state.copyWith(
        uploadProgress: progress,
        uploadStatus: 'Uploading... ${(progress * 100).toStringAsFixed(0)}%',
      );
    }
  }

  void clearSelection() {
    state.videoController?.dispose();
    state = const UploadState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}