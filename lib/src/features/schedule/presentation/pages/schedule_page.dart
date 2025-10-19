import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/schedule_calendar.dart';
import '../widgets/schedule_list.dart';
import '../widgets/schedule_fab.dart';
import '../widgets/upcoming_posts.dart';
import '../../providers/schedule_provider.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleState = ref.watch(scheduleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Posts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(scheduleProvider.notifier).refresh();
            },
          ),
          PopupMenuButton<ScheduleViewType>(
            onSelected: (value) {
              ref.read(scheduleProvider.notifier).setViewType(value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: ScheduleViewType.list,
                child: Text('List View'),
              ),
              const PopupMenuItem(
                value: ScheduleViewType.calendar,
                child: Text('Calendar View'),
              ),
              const PopupMenuItem(
                value: ScheduleViewType.upcoming,
                child: Text('Upcoming Only'),
              ),
            ],
          ),
        ],
      ),
      body: scheduleState.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                // Quick Stats
                _ScheduleStats(
                  totalScheduled: scheduleState.scheduledPosts.where((post) => post.status == PostStatus.scheduled).length,
                  upcomingToday: scheduleState.getPostsForDate(DateTime.now()).where((post) => post.status == PostStatus.scheduled).length,
                  publishedThisWeek: scheduleState.getPublishedPosts().where((post) {
                    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
                    return post.publishedAt?.isAfter(weekAgo) ?? false;
                  }).length,
                ),

                const Divider(),

                // Main Content
                Expanded(
                  child: _buildContentByViewType(scheduleState.viewType, scheduleState),
                ),
              ],
            ),
      floatingActionButton: ScheduleFAB(
        onScheduleCreated: () {
          ref.read(scheduleProvider.notifier).refresh();
        },
      ),
    );
  }

  Widget _buildContentByViewType(ScheduleViewType viewType, ScheduleState state) {
    switch (viewType) {
      case ScheduleViewType.calendar:
        return ScheduleCalendar(
          scheduledPosts: state.scheduledPosts,
          selectedDate: state.selectedDate,
          onDateSelected: (date) {
            // Handle date selection
          },
        );
      case ScheduleViewType.upcoming:
        return UpcomingPosts(
          upcomingPosts: state.upcomingPosts,
          onPostAction: (post, action) {
            // Handle post actions (edit, delete, etc.)
          },
        );
      case ScheduleViewType.list:
      default:
        return ScheduleList(
          scheduledPosts: state.scheduledPosts,
          onPostAction: (post, action) {
            // Handle post actions
          },
        );
    }
  }
}

class _ScheduleStats extends StatelessWidget {
  final int totalScheduled;
  final int upcomingToday;
  final int publishedThisWeek;

  const _ScheduleStats({
    required this.totalScheduled,
    required this.upcomingToday,
    required this.publishedThisWeek,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              label: 'Scheduled',
              value: totalScheduled.toString(),
              color: Colors.blue,
            ),
          ),
          Expanded(
            child: _StatItem(
              label: 'Today',
              value: upcomingToday.toString(),
              color: Colors.orange,
            ),
          ),
          Expanded(
            child: _StatItem(
              label: 'This Week',
              value: publishedThisWeek.toString(),
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}