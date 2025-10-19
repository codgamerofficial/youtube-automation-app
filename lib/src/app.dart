import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'features/upload/presentation/pages/upload_page.dart';
import 'features/channels/presentation/pages/channels_page.dart';
import 'features/analytics/presentation/pages/analytics_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/notifications/presentation/pages/notifications_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'core/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: authState.isAuthenticated ? '/dashboard' : '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/upload',
        builder: (context, state) => const UploadPage(),
      ),
      GoRoute(
        path: '/channels',
        builder: (context, state) => const ChannelsPage(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsPage(),
      ),
      GoRoute(
        path: '/schedule',
        builder: (context, state) => const SchedulePage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
    ],
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isLoginPage = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLoginPage) {
        return '/login';
      } else if (isAuthenticated && isLoginPage) {
        return '/dashboard';
      }
      return null;
    },
    refreshListenable: ref.watch(authProvider.notifier),
  );
});