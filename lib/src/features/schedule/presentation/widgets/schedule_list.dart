import 'package:flutter/material.dart';

import '../../../core/models/scheduled_post_model.dart';

class ScheduleList extends StatelessWidget {
  final List<ScheduledPost> scheduledPosts;
  final Function(ScheduledPost, String) onPostAction;

  const ScheduleList({
    super.key,
    required this.scheduledPosts,
    required this.onPostAction,
  });

  @override
  Widget build(BuildContext context) {
    if (scheduledPosts.isEmpty) {
      return _EmptyScheduleView(
        onCreateSchedule: () {
          // Navigate to create schedule
        },
      );
    }

    // Group posts by status
    final scheduled = scheduledPosts.where((post) => post.status == PostStatus.scheduled).toList();
    final published = scheduledPosts.where((post) => post.status == PostStatus.published).toList();
    final failed = scheduledPosts.where((post) => post.status == PostStatus.failed).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (scheduled.isNotEmpty) ...[
          _SectionHeader(
            title: 'Scheduled Posts',
            count: scheduled.length,
            color: Colors.blue,
          ),
          ...scheduled.map((post) => _ScheduledPostItem(
            post: post,
            onAction: onPostAction,
          )),
          const SizedBox(height: 16),
        ],

        if (published.isNotEmpty) ...[
          _SectionHeader(
            title: 'Published',
            count: published.length,
            color: Colors.green,
          ),
          ...published.take(3).map((post) => _PublishedPostItem(
            post: post,
            onAction: onPostAction,
          )),
          const SizedBox(height: 16),
        ],

        if (failed.isNotEmpty) ...[
          _SectionHeader(
            title: 'Failed',
            count: failed.length,
            color: Colors.red,
          ),
          ...failed.map((post) => _FailedPostItem(
            post: post,
            onAction: onPostAction,
          )),
        ],
      ],
    );
  }
}

class _EmptyScheduleView extends StatelessWidget {
  final VoidCallback onCreateSchedule;

  const _EmptyScheduleView({
    required this.onCreateSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.schedule,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'No Scheduled Posts',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Schedule your videos to be published automatically',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreateSchedule,
            icon: const Icon(Icons.add),
            label: const Text('Schedule First Post'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduledPostItem extends StatelessWidget {
  final ScheduledPost post;
  final Function(ScheduledPost, String) onAction;

  const _ScheduledPostItem({
    required this.post,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Status indicator
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _getStatusColor(post.status),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 12),

            // Post info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    post.channelName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatScheduledTime(post.scheduledDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

            // Actions
            PopupMenuButton<String>(
              onSelected: (value) => onAction(post, value),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem(
                  value: 'cancel',
                  child: Text('Cancel'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(PostStatus status) {
    switch (status) {
      case PostStatus.scheduled:
        return Colors.blue;
      case PostStatus.publishing:
        return Colors.orange;
      case PostStatus.published:
        return Colors.green;
      case PostStatus.failed:
        return Colors.red;
      case PostStatus.cancelled:
        return Colors.grey;
    }
  }

  String _formatScheduledTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.inDays == 0) {
      return 'Today at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Tomorrow at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return 'In ${difference.inDays} days';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

class _PublishedPostItem extends StatelessWidget {
  final ScheduledPost post;
  final Function(ScheduledPost, String) onAction;

  const _PublishedPostItem({
    required this.post,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Published ${post.publishedAt != null ? _formatTimeAgo(post.publishedAt!) : 'recently'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}

class _FailedPostItem extends StatelessWidget {
  final ScheduledPost post;
  final Function(ScheduledPost, String) onAction;

  const _FailedPostItem({
    required this.post,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Failed to publish',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => onAction(post, 'retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}