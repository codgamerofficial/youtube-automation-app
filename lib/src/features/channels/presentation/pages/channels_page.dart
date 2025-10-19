import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/channel_list.dart';
import '../widgets/channel_stats.dart';
import '../widgets/add_channel_button.dart';
import '../../providers/channel_provider.dart';

class ChannelsPage extends ConsumerWidget {
  const ChannelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channelState = ref.watch(channelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Channel Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(channelProvider.notifier).refreshChannels();
            },
          ),
        ],
      ),
      body: channelState.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : channelState.channels.isEmpty
              ? _EmptyChannelsView(
                  onAddChannel: () {
                    // Handle add channel
                  },
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        'Your Channels',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Manage your YouTube channels and view their performance',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Channel List
                      ChannelList(
                        channels: channelState.channels,
                        selectedChannelId: channelState.selectedChannelId,
                        onChannelSelected: (channelId) {
                          ref.read(channelProvider.notifier).selectChannel(channelId);
                        },
                      ),

                      const SizedBox(height: 24),

                      // Selected Channel Stats
                      if (channelState.selectedChannel != null)
                        ChannelStats(
                          channel: channelState.selectedChannel!,
                        ),

                      const SizedBox(height: 24),

                      // Channel Actions
                      _ChannelActions(
                        selectedChannel: channelState.selectedChannel,
                        onRefreshVideos: () {
                          if (channelState.selectedChannel != null) {
                            ref.read(channelProvider.notifier).refreshChannelVideos(
                              channelState.selectedChannel!.id,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
      floatingActionButton: AddChannelButton(
        onChannelAdded: () {
          ref.read(channelProvider.notifier).refreshChannels();
        },
      ),
    );
  }
}

class _EmptyChannelsView extends StatelessWidget {
  final VoidCallback onAddChannel;

  const _EmptyChannelsView({
    required this.onAddChannel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'No Channels Connected',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Connect your YouTube channels to start managing your content',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAddChannel,
            icon: const Icon(Icons.add),
            label: const Text('Connect YouTube Channel'),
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

class _ChannelActions extends StatelessWidget {
  final dynamic selectedChannel;
  final VoidCallback onRefreshVideos;

  const _ChannelActions({
    this.selectedChannel,
    required this.onRefreshVideos,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedChannel == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to upload with pre-selected channel
                    },
                    icon: const Icon(Icons.video_call),
                    label: const Text('Upload Video'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRefreshVideos,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh Videos'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}