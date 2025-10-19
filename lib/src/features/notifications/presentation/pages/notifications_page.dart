import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/notification_list.dart';
import '../widgets/notification_filter.dart';
import '../../providers/notification_provider.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationState = ref.watch(notificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notificationState.hasUnreadNotifications)
            TextButton.icon(
              onPressed: () {
                ref.read(notificationProvider.notifier).markAllAsRead();
              },
              icon: const Icon(Icons.done_all),
              label: const Text('Mark All Read'),
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear_all') {
                ref.read(notificationProvider.notifier).clearAllNotifications();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_all',
                child: Text('Clear All'),
              ),
            ],
          ),
        ],
      ),
      body: notificationState.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                // Notification Filter
                NotificationFilter(
                  selectedType: null, // Show all by default
                  onTypeSelected: (type) {
                    // Handle filter selection
                  },
                ),

                const Divider(),

                // Notifications List
                Expanded(
                  child: NotificationList(
                    notifications: notificationState.notifications,
                    onNotificationTap: (notification) {
                      ref.read(notificationProvider.notifier).markAsRead(notification.id);
                    },
                    onNotificationDismiss: (notification) {
                      ref.read(notificationProvider.notifier).removeNotification(notification.id);
                    },
                  ),
                ),
              ],
            ),
    );
  }
}