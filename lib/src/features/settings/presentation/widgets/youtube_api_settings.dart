import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/youtube_service.dart';
import '../../../core/providers/youtube_provider.dart';
import '../../../core/config/api_config.dart';

class YouTubeApiSettings extends ConsumerStatefulWidget {
  const YouTubeApiSettings({super.key});

  @override
  ConsumerState<YouTubeApiSettings> createState() => _YouTubeApiSettingsState();
}

class _YouTubeApiSettingsState extends ConsumerState<YouTubeApiSettings> {
  bool _isConnecting = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnectionStatus();
  }

  Future<void> _checkConnectionStatus() async {
    final youtubeService = ref.read(youtubeServiceProvider);
    setState(() {
      _isConnected = youtubeService.isAuthenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _isConnected ? Icons.link : Icons.link_off,
                  color: _isConnected ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  'YouTube API Integration',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _isConnected
                  ? 'Connected to YouTube API'
                  : 'Connect your YouTube account to enable video uploads and management',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),

            if (!_isConnected) ...[
              // Connection Instructions
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, size: 20, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          'Setup Instructions:',
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1. Your Client ID and Secret are already configured\n'
                      '2. Click "Connect to YouTube" below\n'
                      '3. Sign in with your Google account\n'
                      '4. Grant permissions for YouTube access',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isConnecting ? null : _connectToYouTube,
                icon: _isConnecting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Icon(_isConnected ? Icons.link_off : Icons.link),
                label: Text(_isConnecting
                    ? 'Connecting...'
                    : _isConnected
                        ? 'Disconnect from YouTube'
                        : 'Connect to YouTube'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isConnected ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            if (_isConnected) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Successfully connected! You can now upload videos and manage your YouTube channels.',
                        style: TextStyle(color: Colors.green.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _connectToYouTube() async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final youtubeNotifier = ref.read(youtubeProvider.notifier);

      if (_isConnected) {
        // Disconnect
        await youtubeNotifier.signOut();
        setState(() {
          _isConnected = false;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Disconnected from YouTube'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        // Connect
        final success = await youtubeNotifier.authenticate();

        if (success) {
          setState(() {
            _isConnected = true;
          });

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Successfully connected to YouTube!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          throw Exception('Authentication failed');
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }
}