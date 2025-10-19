import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';

import '../widgets/video_picker.dart';
import '../widgets/upload_form.dart';
import '../widgets/upload_progress.dart';
import '../../providers/upload_provider.dart';

class UploadPage extends ConsumerStatefulWidget {
  const UploadPage({super.key});

  @override
  ConsumerState<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends ConsumerState<UploadPage> {
  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(uploadProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Video'),
        actions: [
          if (uploadState.selectedFile != null)
            TextButton(
              onPressed: () {
                ref.read(uploadProvider.notifier).clearSelection();
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Video Picker
            if (uploadState.selectedFile == null)
              VideoPicker(
                onVideoSelected: (file) {
                  ref.read(uploadProvider.notifier).selectVideo(file);
                },
              ),

            // Video Preview
            if (uploadState.selectedFile != null) ...[
              _VideoPreview(
                filePath: uploadState.selectedFile!.path!,
                controller: uploadState.videoController,
              ),
              const SizedBox(height: 24),
            ],

            // Upload Form
            if (uploadState.selectedFile != null)
              UploadForm(
                initialTitle: uploadState.videoTitle,
                initialDescription: uploadState.videoDescription,
                initialTags: uploadState.videoTags,
                initialChannelId: uploadState.selectedChannelId,
                onTitleChanged: (title) {
                  ref.read(uploadProvider.notifier).updateTitle(title);
                },
                onDescriptionChanged: (description) {
                  ref.read(uploadProvider.notifier).updateDescription(description);
                },
                onTagsChanged: (tags) {
                  ref.read(uploadProvider.notifier).updateTags(tags);
                },
                onChannelChanged: (channelId) {
                  ref.read(uploadProvider.notifier).selectChannel(channelId);
                },
              ),

            // Upload Progress
            if (uploadState.isUploading)
              UploadProgress(
                progress: uploadState.uploadProgress,
                status: uploadState.uploadStatus,
              ),

            // Upload Button
            if (uploadState.selectedFile != null && !uploadState.isUploading)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: uploadState.canUpload
                      ? () {
                          ref.read(uploadProvider.notifier).uploadVideo();
                        }
                      : null,
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text('Upload Video'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

            // Error Display
            if (uploadState.error != null)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        uploadState.error!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        ref.read(uploadProvider.notifier).clearError();
                      },
                      icon: Icon(Icons.close, color: Colors.red),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  final String filePath;
  final VideoPlayerController? controller;

  const _VideoPreview({
    required this.filePath,
    this.controller,
  });

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(_VideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = VideoPlayerController.file(File(widget.filePath));
    }

    try {
      await _controller.initialize();
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      // Handle initialization error
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: FloatingActionButton.small(
                onPressed: () {
                  setState(() {
                    if (_controller.value.isPlaying) {
                      _controller.pause();
                    } else {
                      _controller.play();
                    }
                  });
                },
                backgroundColor: Colors.black54,
                child: Icon(
                  _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}