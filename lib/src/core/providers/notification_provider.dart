import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/notification_model.dart';
import '../services/notification_service.dart';

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier();
});

class NotificationState {
  final bool isLoading;
  final List<AppNotification> notifications;
  final bool hasUnreadNotifications;
  final NotificationSettings settings;

  const NotificationState({
    this.isLoading = false,
    this.notifications = const [],
    this.hasUnreadNotifications = false,
    this.settings = const NotificationSettings(),
  });

  NotificationState copyWith({
    bool? isLoading,
    List<AppNotification>? notifications,
    bool? hasUnreadNotifications,
    NotificationSettings? settings,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      hasUnreadNotifications: hasUnreadNotifications ?? this.hasUnreadNotifications,
      settings: settings ?? this.settings,
    );
  }
}

class NotificationSettings {
  final bool uploadNotifications;
  final bool scheduleReminders;
  final bool systemNotifications;
  final bool soundEnabled;
  final bool vibrationEnabled;

  const NotificationSettings({
    this.uploadNotifications = true,
    this.scheduleReminders = true,
    this.systemNotifications = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
  });

  NotificationSettings copyWith({
    bool? uploadNotifications,
    bool? scheduleReminders,
    bool? systemNotifications,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    return NotificationSettings(
      uploadNotifications: uploadNotifications ?? this.uploadNotifications,
      scheduleReminders: scheduleReminders ?? this.scheduleReminders,
      systemNotifications: systemNotifications ?? this.systemNotifications,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier() : super(const NotificationState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadNotifications();
    _checkUnreadNotifications();
  }

  Future<void> _loadNotifications() async {
    state = state.copyWith(isLoading: true);

    try {
      // In a real app, you would load notifications from storage or API
      // For now, we'll create some sample notifications
      final sampleNotifications = [
        AppNotification(
          id: '1',
          title: 'Video Upload Complete',
          message: 'Your video "Flutter Tutorial" has been successfully uploaded to YouTube.',
          type: NotificationType.upload,
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        AppNotification(
          id: '2',
          title: 'Scheduled Post Reminder',
          message: 'Your video "React vs Flutter" will be published in 1 hour.',
          type: NotificationType.schedule,
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: false,
        ),
        AppNotification(
          id: '3',
          title: 'Upload Failed',
          message: 'Failed to upload "Advanced Dart" video. Please check your connection and try again.',
          type: NotificationType.error,
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          isRead: true,
        ),
      ];

      state = state.copyWith(
        isLoading: false,
        notifications: sampleNotifications,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
      );
    }
  }

  void addNotification(AppNotification notification) {
    final updatedNotifications = [notification, ...state.notifications];
    state = state.copyWith(notifications: updatedNotifications);

    if (!notification.isRead) {
      _checkUnreadNotifications();
    }
  }

  void markAsRead(String notificationId) {
    final updatedNotifications = state.notifications.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();

    state = state.copyWith(notifications: updatedNotifications);
    _checkUnreadNotifications();
  }

  void markAllAsRead() {
    final updatedNotifications = state.notifications.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();

    state = state.copyWith(notifications: updatedNotifications);
    _checkUnreadNotifications();
  }

  void removeNotification(String notificationId) {
    final updatedNotifications = state.notifications.where(
      (notification) => notification.id != notificationId,
    ).toList();

    state = state.copyWith(notifications: updatedNotifications);
    _checkUnreadNotifications();
  }

  void clearAllNotifications() {
    state = state.copyWith(notifications: []);
    _checkUnreadNotifications();
  }

  void _checkUnreadNotifications() {
    final hasUnread = state.notifications.any((notification) => !notification.isRead);
    state = state.copyWith(hasUnreadNotifications: hasUnread);
  }

  void updateSettings(NotificationSettings settings) {
    state = state.copyWith(settings: settings);
  }

  List<AppNotification> getUnreadNotifications() {
    return state.notifications.where((notification) => !notification.isRead).toList();
  }

  List<AppNotification> getNotificationsByType(NotificationType type) {
    return state.notifications.where((notification) => notification.type == type).toList();
  }

  void refreshNotifications() {
    _loadNotifications();
  }
}