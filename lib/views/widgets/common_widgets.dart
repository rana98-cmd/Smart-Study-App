import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/notification_controller.dart';
import '../../utils/app_constants.dart';
import '../notifications_screen.dart';

/// Keeps content readable on wide screens (Chrome) and full width on phones.
class ConstrainedBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ConstrainedBody({super.key, required this.child, this.maxWidth = 900});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Friendly message when a list is empty or failed to load.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small coloured label, e.g. "Due in 2 days" or "Result".
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusChip({super.key, required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Bell icon with the unread count, opens the notification center.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    // During logout the controller is removed a moment before the screen closes
    if (!Get.isRegistered<NotificationController>()) {
      return const IconButton(onPressed: null, icon: Icon(Icons.notifications_outlined));
    }
    final controller = Get.find<NotificationController>();
    return Obx(() {
      final count = controller.unreadCount.value;
      return IconButton(
        tooltip: 'Notifications',
        onPressed: () => Get.to(() => const NotificationsScreen()),
        icon: Badge(
          isLabelVisible: count > 0,
          label: Text(count > 9 ? '9+' : '$count'),
          child: const Icon(Icons.notifications_outlined),
        ),
      );
    });
  }
}

/// Section heading used on list screens.
class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Asks "Delete ...?" and returns true if the teacher confirms.
Future<bool> confirmDelete(BuildContext context, String what) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete $what?'),
      content: Text('This $what will be removed for all students.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result == true;
}

/// Colour for each announcement category.
Color announcementColor(String category) {
  switch (category) {
    case AppConstants.categoryResult:
      return Colors.green;
    case AppConstants.categoryAttendance:
      return Colors.purple;
    case AppConstants.categoryClassUpdate:
      return Colors.teal;
    case AppConstants.categoryUrgent:
      return Colors.red;
    default:
      return Colors.blue;
  }
}

/// Colour for a deadline: red overdue, orange < 24 h, amber < 3 days, green later.
Color deadlineColor(DateTime due) {
  final diff = due.difference(DateTime.now());
  if (diff.isNegative) return Colors.red;
  if (diff.inHours < 24) return Colors.deepOrange;
  if (diff.inHours < 72) return Colors.amber.shade800;
  return Colors.green;
}

/// Bottom sheet with the full details of an item.
void showDetailsSheet({
  required BuildContext context,
  required String title,
  required List<Widget> children,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );
}
