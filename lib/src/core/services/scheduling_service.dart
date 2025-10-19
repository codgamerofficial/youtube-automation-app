import 'dart:async';
import 'dart:convert';

import 'scheduled_post_model.dart';
import 'storage_service.dart';
import 'notification_service.dart';

class SchedulingService {
  static const String _scheduledPostsKey = 'scheduled_posts';
  Timer? _schedulerTimer;
  bool _isRunning = false;

  Future<void> initialize() async {
    await _loadScheduledPosts();
    _startScheduler();
  }

  void _startScheduler() {
    if (_isRunning) return;

    _isRunning = true;
    _schedulerTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkScheduledPosts();
    });
  }

  void _stopScheduler() {
    _schedulerTimer?.cancel();
    _isRunning = false;
  }

  Future<void> _checkScheduledPosts() async {
    try {
      final posts = await getScheduledPosts();
      final now = DateTime.now();

      for (final post in posts) {
        if (post.canPublish && post.status == PostStatus.scheduled) {
          await _publishScheduledPost(post);
        }
      }
    } catch (e) {
      print('Error checking scheduled posts: $e');
    }
  }

  Future<void> _publishScheduledPost(ScheduledPost post) async {
    try {
      // Update post status to publishing
      await updateScheduledPost(post.copyWith(status: PostStatus.publishing));

      // Here you would integrate with YouTube API to upload the video
      // For now, we'll simulate the upload process

      await Future.delayed(const Duration(seconds: 5)); // Simulate upload time

      // Update post status to published
      await updateScheduledPost(post.copyWith(
        status: PostStatus.published,
        publishedAt: DateTime.now(),
      ));

      // Send notification
      await NotificationService.showNotification(
        id: post.id.hashCode,
        title: 'Video Published',
        body: '"${post.title}" has been published to ${post.channelName}',
      );

      // If it's a recurring post, create the next occurrence
      if (post.isRecurring) {
        await _createNextRecurringPost(post);
      }
    } catch (e) {
      // Update post status to failed
      await updateScheduledPost(post.copyWith(status: PostStatus.failed));

      await NotificationService.showNotification(
        id: 'error_${post.id.hashCode}'.hashCode,
        title: 'Upload Failed',
        body: 'Failed to publish "${post.title}". Please check and try again.',
      );
    }
  }

  Future<void> _createNextRecurringPost(ScheduledPost post) async {
    if (post.frequency == null) return;

    final nextDate = _calculateNextOccurrence(post.scheduledDate, post.frequency!);
    if (nextDate == null) return;

    final nextPost = ScheduledPost.create(
      title: post.title,
      description: post.description,
      tags: post.tags,
      videoPath: post.videoPath,
      channelId: post.channelId,
      channelName: post.channelName,
      scheduledDate: nextDate,
      thumbnailUrl: post.thumbnailUrl,
      frequency: post.frequency,
      privacyStatus: post.privacyStatus,
    );

    await addScheduledPost(nextPost);
  }

  DateTime? _calculateNextOccurrence(DateTime currentDate, PostFrequency frequency) {
    switch (frequency) {
      case PostFrequency.daily:
        return currentDate.add(const Duration(days: 1));
      case PostFrequency.weekly:
        return currentDate.add(const Duration(days: 7));
      case PostFrequency.monthly:
        return DateTime(
          currentDate.year,
          currentDate.month + 1,
          currentDate.day,
        );
      case PostFrequency.once:
      default:
        return null;
    }
  }

  Future<List<ScheduledPost>> getScheduledPosts() async {
    try {
      final postsJson = StorageService.getString(_scheduledPostsKey);
      if (postsJson == null || postsJson.isEmpty) {
        return [];
      }

      final List<dynamic> postsList = json.decode(postsJson);
      return postsList.map((post) => ScheduledPost.fromMap(post)).toList();
    } catch (e) {
      print('Error loading scheduled posts: $e');
      return [];
    }
  }

  Future<void> _saveScheduledPosts(List<ScheduledPost> posts) async {
    try {
      final postsJson = json.encode(posts.map((post) => post.toMap()).toList());
      await StorageService.setString(_scheduledPostsKey, postsJson);
    } catch (e) {
      print('Error saving scheduled posts: $e');
    }
  }

  Future<void> addScheduledPost(ScheduledPost post) async {
    final posts = await getScheduledPosts();
    posts.add(post);
    await _saveScheduledPosts(posts);

    // Schedule notification reminder
    await _scheduleReminderNotification(post);
  }

  Future<void> updateScheduledPost(ScheduledPost post) async {
    final posts = await getScheduledPosts();
    final index = posts.indexWhere((p) => p.id == post.id);

    if (index != -1) {
      posts[index] = post;
      await _saveScheduledPosts(posts);

      if (post.status == PostStatus.published || post.status == PostStatus.cancelled) {
        await _cancelReminderNotification(post);
      }
    }
  }

  Future<void> deleteScheduledPost(String postId) async {
    final posts = await getScheduledPosts();
    posts.removeWhere((post) => post.id == postId);
    await _saveScheduledPosts(posts);

    await _cancelReminderNotification(
      posts.firstWhere((post) => post.id == postId),
    );
  }

  Future<void> _scheduleReminderNotification(ScheduledPost post) async {
    // Schedule a notification 1 hour before the post
    final reminderTime = post.scheduledDate.subtract(const Duration(hours: 1));

    if (reminderTime.isAfter(DateTime.now())) {
      await NotificationService.scheduleNotification(
        id: 'reminder_${post.id.hashCode}'.hashCode,
        title: 'Scheduled Post Reminder',
        body: '"${post.title}" will be published in 1 hour',
        scheduledDate: reminderTime,
      );
    }
  }

  Future<void> _cancelReminderNotification(ScheduledPost post) async {
    await NotificationService.cancelNotification(
      'reminder_${post.id.hashCode}'.hashCode,
    );
  }

  Future<List<ScheduledPost>> getUpcomingPosts({int limit = 10}) async {
    final posts = await getScheduledPosts();
    final now = DateTime.now();

    return posts
        .where((post) => post.scheduledDate.isAfter(now) && post.status == PostStatus.scheduled)
        .toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
  }

  Future<List<ScheduledPost>> getOverduePosts() async {
    final posts = await getScheduledPosts();
    final now = DateTime.now();

    return posts
        .where((post) => post.isOverdue && post.status == PostStatus.scheduled)
        .toList();
  }

  void dispose() {
    _stopScheduler();
  }
}