import 'package:flutter/material.dart';

import '../../../core/models/scheduled_post_model.dart';

class ScheduleCalendar extends StatelessWidget {
  final List<ScheduledPost> scheduledPosts;
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;

  const ScheduleCalendar({
    super.key,
    required this.scheduledPosts,
    this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Calendar Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Schedule Calendar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                // Navigate to full calendar view
              },
              icon: const Icon(Icons.calendar_today),
              label: const Text('Full Calendar'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Mini Calendar (simplified for demo)
        _MiniCalendar(
          scheduledPosts: scheduledPosts,
          selectedDate: selectedDate,
          onDateSelected: onDateSelected,
        ),

        const SizedBox(height: 24),

        // Posts for selected date
        if (selectedDate != null) ...[
          Text(
            'Posts for ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _PostsForDate(
            posts: _getPostsForDate(selectedDate!),
          ),
        ],
      ],
    );
  }

  List<ScheduledPost> _getPostsForDate(DateTime date) {
    return scheduledPosts.where((post) {
      return post.scheduledDate.year == date.year &&
             post.scheduledDate.month == date.month &&
             post.scheduledDate.day == date.day;
    }).toList();
  }
}

class _MiniCalendar extends StatelessWidget {
  final List<ScheduledPost> scheduledPosts;
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;

  const _MiniCalendar({
    required this.scheduledPosts,
    this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Month header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_getMonthName(now.month)} ${now.year}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.chevron_left),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.chevron_right),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Days header
            Row(
              children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                  .map((day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),

            const SizedBox(height: 8),

            // Calendar grid (simplified)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: daysInMonth,
              itemBuilder: (context, index) {
                final day = index + 1;
                final date = DateTime(now.year, now.month, day);
                final postsForDay = _getPostsForDay(date);

                return _CalendarDay(
                  day: day,
                  date: date,
                  postsCount: postsForDay.length,
                  isSelected: selectedDate?.day == day,
                  isToday: day == now.day,
                  onTap: () => onDateSelected(date),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<ScheduledPost> _getPostsForDay(DateTime date) {
    return scheduledPosts.where((post) {
      return post.scheduledDate.year == date.year &&
             post.scheduledDate.month == date.month &&
             post.scheduledDate.day == date.day;
    }).toList();
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}

class _CalendarDay extends StatelessWidget {
  final int day;
  final DateTime date;
  final int postsCount;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  const _CalendarDay({
    required this.day,
    required this.date,
    required this.postsCount,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.red.shade100 : null,
          border: Border.all(
            color: isToday ? Colors.red : Colors.grey.shade300,
            width: isToday ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                day.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.red : Colors.black,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (postsCount > 0)
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PostsForDate extends StatelessWidget {
  final List<ScheduledPost> posts;

  const _PostsForDate({
    required this.posts,
  });

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.event_note, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              'No posts scheduled for this date',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: posts.map((post) => _DatePostItem(post: post)).toList(),
    );
  }
}

class _DatePostItem extends StatelessWidget {
  final ScheduledPost post;

  const _DatePostItem({
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _getStatusColor(post.status),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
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
                    '${post.scheduledDate.hour}:${post.scheduledDate.minute.toString().padLeft(2, '0')} - ${post.channelName}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              _getStatusText(post.status),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _getStatusColor(post.status),
                fontWeight: FontWeight.bold,
              ),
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

  String _getStatusText(PostStatus status) {
    switch (status) {
      case PostStatus.scheduled:
        return 'Scheduled';
      case PostStatus.publishing:
        return 'Publishing';
      case PostStatus.published:
        return 'Published';
      case PostStatus.failed:
        return 'Failed';
      case PostStatus.cancelled:
        return 'Cancelled';
    }
  }
}