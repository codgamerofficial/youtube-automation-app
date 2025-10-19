import 'package:flutter/material.dart';

class ScheduleFAB extends StatelessWidget {
  final VoidCallback onScheduleCreated;

  const ScheduleFAB({
    super.key,
    required this.onScheduleCreated,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        _showScheduleDialog(context);
      },
      icon: const Icon(Icons.schedule_send),
      label: const Text('Schedule Post'),
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
    );
  }

  void _showScheduleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule New Post'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To schedule a new post:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _ScheduleStep(
              number: 1,
              text: 'Upload a video in the Upload tab',
            ),
            _ScheduleStep(
              number: 2,
              text: 'Instead of immediate upload, choose "Schedule for later"',
            ),
            _ScheduleStep(
              number: 3,
              text: 'Select date, time, and channel for publishing',
            ),
            _ScheduleStep(
              number: 4,
              text: 'Video will be automatically published at scheduled time',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to upload page with scheduling mode
              _navigateToUpload(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Go to Upload'),
          ),
        ],
      ),
    );
  }

  void _navigateToUpload(BuildContext context) {
    // Navigate to upload page
    Navigator.of(context).pushNamed('/upload');
  }
}

class _ScheduleStep extends StatelessWidget {
  final int number;
  final String text;

  const _ScheduleStep({
    required this.number,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}