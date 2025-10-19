import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';

class AppSettings extends ConsumerWidget {
  const AppSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'App Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Theme Settings
            _SettingsSection(
              title: 'Appearance',
              icon: Icons.palette,
              children: [
                ListTile(
                  leading: Icon(
                    themeMode == ThemeMode.light ? Icons.light_mode : Icons.dark_mode,
                  ),
                  title: const Text('Theme'),
                  subtitle: Text(
                    themeMode == ThemeMode.system
                        ? 'System'
                        : themeMode == ThemeMode.light
                            ? 'Light'
                            : 'Dark',
                  ),
                  trailing: PopupMenuButton<ThemeMode>(
                    onSelected: (value) {
                      ref.read(themeProvider.notifier).setTheme(value);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                      const PopupMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light'),
                      ),
                      const PopupMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark'),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(),

            // Notification Settings
            _SettingsSection(
              title: 'Notifications',
              icon: Icons.notifications,
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.upload),
                  title: const Text('Upload Notifications'),
                  subtitle: const Text('Get notified when uploads complete'),
                  value: true, // This would come from a provider
                  onChanged: (value) {
                    // Handle notification setting
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.schedule),
                  title: const Text('Scheduled Post Reminders'),
                  subtitle: const Text('Remind me about scheduled posts'),
                  value: true, // This would come from a provider
                  onChanged: (value) {
                    // Handle notification setting
                  },
                ),
              ],
            ),

            const Divider(),

            // Data & Storage
            _SettingsSection(
              title: 'Data & Storage',
              icon: Icons.storage,
              children: [
                ListTile(
                  leading: const Icon(Icons.cleaning_services),
                  title: const Text('Clear Cache'),
                  subtitle: const Text('Free up storage space'),
                  onTap: () {
                    _showClearCacheDialog(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('Download Quality'),
                  subtitle: const Text('Video upload quality'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      // Handle quality setting
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'high',
                        child: Text('High'),
                      ),
                      const PopupMenuItem(
                        value: 'medium',
                        child: Text('Medium'),
                      ),
                      const PopupMenuItem(
                        value: 'low',
                        child: Text('Low'),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(),

            // About
            _SettingsSection(
              title: 'About',
              icon: Icons.info,
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Version'),
                  subtitle: const Text('1.0.0'),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: const Text('Privacy Policy'),
                  onTap: () {
                    // Navigate to privacy policy
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('Terms of Service'),
                  onTap: () {
                    // Navigate to terms of service
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will remove temporary files and free up storage space. '
          'Your uploaded videos and settings will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Clear cache logic here
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache cleared successfully'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }
}