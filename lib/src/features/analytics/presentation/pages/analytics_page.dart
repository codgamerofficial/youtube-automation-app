import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/analytics_overview.dart';
import '../widgets/channel_performance.dart';
import '../widgets/video_analytics.dart';
import '../widgets/analytics_charts.dart';
import '../../providers/analytics_provider.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(analyticsProvider.notifier).refreshAnalytics();
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              ref.read(analyticsProvider.notifier).setTimeRange(value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: '7d',
                child: Text('Last 7 days'),
              ),
              const PopupMenuItem(
                value: '30d',
                child: Text('Last 30 days'),
              ),
              const PopupMenuItem(
                value: '90d',
                child: Text('Last 90 days'),
              ),
            ],
          ),
        ],
      ),
      body: analyticsState.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    'Performance Overview',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Track your YouTube channel performance and video analytics',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Analytics Overview Cards
                  AnalyticsOverview(
                    totalViews: analyticsState.totalViews,
                    totalSubscribers: analyticsState.totalSubscribers,
                    totalVideos: analyticsState.totalVideos,
                    averageViews: analyticsState.averageViews,
                  ),

                  const SizedBox(height: 24),

                  // Charts Section
                  AnalyticsCharts(
                    viewsData: analyticsState.viewsData,
                    subscribersData: analyticsState.subscribersData,
                    timeRange: analyticsState.timeRange,
                  ),

                  const SizedBox(height: 24),

                  // Channel Performance
                  ChannelPerformance(
                    channels: analyticsState.topChannels,
                  ),

                  const SizedBox(height: 24),

                  // Top Videos
                  VideoAnalytics(
                    videos: analyticsState.topVideos,
                  ),
                ],
              ),
            ),
    );
  }
}