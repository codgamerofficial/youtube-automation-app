import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/auth_text_field.dart';
import '../../channels/providers/channel_provider.dart';

class UploadForm extends StatelessWidget {
  final String? initialTitle;
  final String? initialDescription;
  final List<String>? initialTags;
  final String? initialChannelId;
  final Function(String) onTitleChanged;
  final Function(String) onDescriptionChanged;
  final Function(List<String>) onTagsChanged;
  final Function(String)? onChannelChanged;

  const UploadForm({
    super.key,
    this.initialTitle,
    this.initialDescription,
    this.initialTags,
    this.initialChannelId,
    required this.onTitleChanged,
    required this.onDescriptionChanged,
    required this.onTagsChanged,
    this.onChannelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Video Details',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Title Field
        AuthTextField(
          controller: TextEditingController(text: initialTitle),
          label: 'Video Title',
          hint: 'Enter an engaging title for your video',
          onChanged: onTitleChanged,
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Please enter a title';
            }
            if (value!.length < 5) {
              return 'Title must be at least 5 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Description Field
        TextFormField(
          initialValue: initialDescription,
          decoration: InputDecoration(
            labelText: 'Description',
            hintText: 'Describe your video content...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.all(16),
          ),
          maxLines: 5,
          onChanged: onDescriptionChanged,
        ),
        const SizedBox(height: 16),

        // Tags Field
        TextFormField(
          initialValue: initialTags?.join(', '),
          decoration: InputDecoration(
            labelText: 'Tags',
            hintText: 'Enter tags separated by commas',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.all(16),
          ),
          onChanged: (value) {
            final tags = value.split(',')
                .map((tag) => tag.trim())
                .where((tag) => tag.isNotEmpty)
                .toList();
            onTagsChanged(tags);
          },
        ),
        const SizedBox(height: 8),

        // Channel Selection
        Consumer(
          builder: (context, ref, child) {
            final channelState = ref.watch(channelProvider);

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload Channel',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (channelState.channels.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: Colors.orange),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No channels connected. Go to Channels tab to connect your YouTube channels.',
                                style: TextStyle(color: Colors.orange.shade700),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Select Channel',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        ),
                        value: initialChannelId,
                        items: channelState.channels.map((channel) {
                          return DropdownMenuItem(
                            value: channel.id,
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    image: DecorationImage(
                                      image: NetworkImage(channel.thumbnailUrl),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(channel.title),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            onChannelChanged?.call(value);
                          }
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // Privacy Settings
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Settings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _PrivacyOption(
                  title: 'Public',
                  subtitle: 'Anyone can search and view',
                  value: 'public',
                  groupValue: 'public', // This would come from provider
                  onChanged: (value) {
                    // Handle privacy change
                  },
                ),
                _PrivacyOption(
                  title: 'Unlisted',
                  subtitle: 'Only people with the link can view',
                  value: 'unlisted',
                  groupValue: 'public',
                  onChanged: (value) {
                    // Handle privacy change
                  },
                ),
                _PrivacyOption(
                  title: 'Private',
                  subtitle: 'Only you can view',
                  value: 'private',
                  groupValue: 'public',
                  onChanged: (value) {
                    // Handle privacy change
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PrivacyOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final Function(String?) onChanged;

  const _PrivacyOption({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(value),
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: onChanged,
            activeColor: Colors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}