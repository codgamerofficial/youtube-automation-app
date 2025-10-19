import 'package:flutter/material.dart';

import '../../../core/models/notification_model.dart';

class NotificationFilter extends StatefulWidget {
  final NotificationType? selectedType;
  final Function(NotificationType?) onTypeSelected;

  const NotificationFilter({
    super.key,
    this.selectedType,
    required this.onTypeSelected,
  });

  @override
  State<NotificationFilter> createState() => _NotificationFilterState();
}

class _NotificationFilterState extends State<NotificationFilter> {
  NotificationType? _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.selectedType;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: 'All',
              isSelected: _selectedType == null,
              onTap: () {
                setState(() => _selectedType = null);
                widget.onTypeSelected(null);
              },
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Uploads',
              isSelected: _selectedType == NotificationType.upload,
              onTap: () {
                setState(() => _selectedType = NotificationType.upload);
                widget.onTypeSelected(NotificationType.upload);
              },
              color: Colors.green,
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Schedule',
              isSelected: _selectedType == NotificationType.schedule,
              onTap: () {
                setState(() => _selectedType = NotificationType.schedule);
                widget.onTypeSelected(NotificationType.schedule);
              },
              color: Colors.blue,
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Errors',
              isSelected: _selectedType == NotificationType.error,
              onTap: () {
                setState(() => _selectedType = NotificationType.error);
                widget.onTypeSelected(NotificationType.error);
              },
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? (color ?? Colors.red).withOpacity(0.1) : Colors.grey.shade100,
          border: Border.all(
            color: isSelected ? (color ?? Colors.red) : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? (color ?? Colors.red) : Colors.grey[600],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}