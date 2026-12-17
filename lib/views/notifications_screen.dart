import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/notification_controller.dart';
import '../controllers/user_controller.dart';
import '../models/app_notification_model.dart';
import '../utils/app_constants.dart';
import '../utils/app_date_utils.dart';
import '../utils/app_snackbar.dart';
import 'announcements_screen.dart';
import 'assignments_screen.dart';
import 'exams_screen.dart';
import 'schedule_screen.dart';
import 'widgets/common_widgets.dart';
import '../utils/app_colors.dart';

/// Notification center: every update posted by teachers, newest first.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationController _controller = Get.find<NotificationController>();

  // Teacher ke liye ye screen "Sent Updates" hai: jo us ne students ko bheja
  bool get _isTeacher =>
      Get.isRegistered<UserController>() && Get.find<UserController>().isTeacher;

  @override
  void dispose() {
    // Everything the student has seen here counts as read
    _controller.markAllRead();
    super.dispose();
  }

  IconData _icon(String type) {
    switch (type) {
      case AppConstants.typeAssignment:
        return Icons.assignment_outlined;
      case AppConstants.typeSchedule:
        return Icons.schedule;
      case AppConstants.typeExam:
        return Icons.event_note_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }

  Color _color(String type) {
    switch (type) {
      case AppConstants.typeAssignment:
        return AppColors.primary;
      case AppConstants.typeSchedule:
        return Colors.teal;
      case AppConstants.typeExam:
        return Colors.pink;
      default:
        return Colors.orange;
    }
  }

  void _open(AppNotificationModel n) {
    switch (n.type) {
      case AppConstants.typeAssignment:
        Get.to(() => const AssignmentsScreen());
        break;
      case AppConstants.typeSchedule:
        Get.to(() => const ScheduleScreen());
        break;
      case AppConstants.typeExam:
        Get.to(() => const ExamsScreen());
        break;
      default:
        Get.to(() => const AnnouncementsScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isTeacher ? 'Sent Updates' : 'Notifications'),
        actions: [
          if (!_isTeacher)
            TextButton(
              onPressed: _controller.markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: ConstrainedBody(
        child: Obx(() {
          if (_controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = _controller.items;
          final token = _controller.deviceToken.value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (token != null && !_isTeacher) _TokenCard(token: token),
              if (_isTeacher && items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Everything posted here reached every student instantly.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: _isTeacher
                      ? const EmptyState(
                          icon: Icons.send_outlined,
                          title: 'Nothing sent yet',
                          message: 'Updates you post will appear here and reach every student.',
                        )
                      : const EmptyState(
                          icon: Icons.notifications_none,
                          title: 'No notifications yet',
                          message: 'New assignments, class changes, exams and results will show up here.',
                        ),
                ),
              ...items.map((n) {
                final unread = !_isTeacher && _controller.isUnread(n);
                final color = _color(n.type);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: unread ? AppColors.primaryLight : null,
                  child: ListTile(
                    onTap: () => _open(n),
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.15),
                      child: Icon(_icon(n.type), color: color),
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(fontWeight: unread ? FontWeight.bold : FontWeight.w500),
                    ),
                    subtitle: Text('${n.body}\n${AppDateUtils.timeAgo(n.createdAt)}'),
                    isThreeLine: true,
                    trailing: unread
                        ? const CircleAvatar(radius: 5, backgroundColor: AppColors.primary)
                        : null,
                  ),
                );
              }),
            ],
          );
        }),
      ),
    );
  }
}

/// Shows this phone's FCM token so a push can be tested from the Firebase console.
class _TokenCard extends StatelessWidget {
  final String token;

  const _TokenCard({required this.token});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: const Icon(Icons.phonelink_ring, color: Colors.green),
        title: const Text('Push notifications are on'),
        subtitle: Text(
          'Device token: ${token.substring(0, token.length > 24 ? 24 : token.length)}...',
        ),
        trailing: IconButton(
          tooltip: 'Copy token',
          icon: const Icon(Icons.copy),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: token));
            AppSnackbar.success('Token copied. Paste it in Firebase console > Messaging > Send test message.');
          },
        ),
      ),
    );
  }
}
