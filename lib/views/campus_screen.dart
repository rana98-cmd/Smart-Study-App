import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/announcement_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/assignment_controller.dart';
import '../controllers/exam_controller.dart';
import '../controllers/schedule_controller.dart';
import '../controllers/user_controller.dart';
import '../utils/app_date_utils.dart';
import 'announcement_form_screen.dart';
import 'announcements_screen.dart';
import 'assignment_form_screen.dart';
import 'exam_form_screen.dart';
import 'schedule_form_screen.dart';
import 'assignments_screen.dart';
import 'exams_screen.dart';
import 'login_screen.dart';
import 'schedule_screen.dart';
import 'widgets/common_widgets.dart';
import '../utils/app_colors.dart';

/// Teacher logout: poochho, phir sab band kar ke Login screen
Future<void> confirmTeacherLogout(BuildContext context) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Logout'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Logout'),
        ),
      ],
    ),
  );
  if (confirm != true) return;

  await Get.put(AuthController()).logout();
  Get.offAll(() => LoginScreen());
}

/// Campus hub: live summary of deadlines, exams and classes,
/// plus entry points to every real-time module.
class CampusScreen extends StatelessWidget {
  const CampusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userC = Get.find<UserController>();
    // Get.put returns the existing controller if it is already running
    final assignmentC = Get.put(AssignmentController());
    final announcementC = Get.put(AnnouncementController());
    final scheduleC = Get.put(ScheduleController());
    final examC = Get.put(ExamController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus'),
        actions: [
          const NotificationBell(),
          // Teacher ke paas Home tab nahi, is liye logout yahan
          Obx(
            () => userC.isTeacher
                ? IconButton(
                    onPressed: () => confirmTeacherLogout(context),
                    icon: const Icon(Icons.logout),
                    tooltip: 'Logout',
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: ConstrainedBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _RoleCard(userC: userC),
            const SizedBox(height: 20),
            Obx(() {
              // Teacher ko "Up Next" ki jagah post karne ke shortcuts
              if (userC.isTeacher) return const _TeacherQuickPost();

              final next = assignmentC.nextDeadline;
              final exam = examC.nextExam;
              final today = scheduleC.todayClasses;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Up Next'),
                  Card(
                child: Column(
                  children: [
                    _UpNextTile(
                      icon: Icons.assignment_late_outlined,
                      color: next == null ? Colors.grey : deadlineColor(next.dueDate),
                      title: next == null ? 'No upcoming deadlines' : next.title,
                      subtitle: next == null
                          ? 'You are all caught up'
                          : '${next.subject} - ${AppDateUtils.dueText(next.dueDate)}',
                      onTap: () => Get.to(() => const AssignmentsScreen()),
                    ),
                    const Divider(height: 1),
                    _UpNextTile(
                      icon: Icons.event_note_outlined,
                      color: Colors.pink,
                      title: exam == null ? 'No exams scheduled' : exam.subject,
                      subtitle: exam == null
                          ? 'Exam dates will appear here'
                          : '${AppDateUtils.examCountdown(exam.date)} - ${AppDateUtils.dateTime(exam.date)}',
                      onTap: () => Get.to(() => const ExamsScreen()),
                    ),
                    const Divider(height: 1),
                    _UpNextTile(
                      icon: Icons.schedule,
                      color: Colors.teal,
                      title: today.isEmpty
                          ? 'No classes today'
                          : '${today.length} ${today.length == 1 ? 'class' : 'classes'} today',
                      subtitle: today.isEmpty
                          ? AppDateUtils.dayName(DateTime.now().weekday)
                          : 'First: ${today.first.subject} at ${AppDateUtils.hhmmTo12h(today.first.startTime)}',
                      onTap: () => Get.to(() => const ScheduleScreen()),
                    ),
                  ],
                ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 20),
            SectionTitle(userC.isTeacher ? 'Manage' : 'Modules'),
            Obx(
              () => GridView.extent(
                maxCrossAxisExtent: 260,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                // Thora lamba box, taake bare font wale phone pe bhi text poora aaye
                childAspectRatio: 0.95,
                children: [
                  _ModuleTile(
                    icon: Icons.assignment_outlined,
                    color: AppColors.primary,
                    title: 'Assignments',
                    subtitle: '${assignmentC.dueSoonCount} due soon',
                    onTap: () => Get.to(() => const AssignmentsScreen()),
                  ),
                  _ModuleTile(
                    icon: Icons.campaign_outlined,
                    color: Colors.orange,
                    title: 'Announcements',
                    subtitle: '${announcementC.newTodayCount} new today',
                    onTap: () => Get.to(() => const AnnouncementsScreen()),
                  ),
                  _ModuleTile(
                    icon: Icons.calendar_view_week_outlined,
                    color: Colors.teal,
                    title: 'Class Schedule',
                    subtitle: '${scheduleC.classes.length} classes a week',
                    onTap: () => Get.to(() => const ScheduleScreen()),
                  ),
                  _ModuleTile(
                    icon: Icons.event_note_outlined,
                    color: Colors.pink,
                    title: 'Exams',
                    subtitle: '${examC.upcoming.length} upcoming',
                    onTap: () => Get.to(() => const ExamsScreen()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.bolt, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Live: changes made by teachers appear here instantly.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final UserController userC;

  const _RoleCard({required this.userC});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = userC.user.value;
      final isTeacher = userC.isTeacher;
      return Card(
        color: AppColors.primaryDark,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white24,
                child: Icon(
                  isTeacher ? Icons.co_present : Icons.school,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile == null || profile.name.isEmpty ? 'Welcome' : profile.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isTeacher
                          ? 'You can post and edit campus updates'
                          : 'You get live campus updates',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  userC.roleLabel,
                  style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Teacher ke liye: ek tap mein nayi cheez post karna
class _TeacherQuickPost extends StatelessWidget {
  const _TeacherQuickPost();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Quick Post'),
        Card(
          child: Column(
            children: [
              _UpNextTile(
                icon: Icons.assignment_outlined,
                color: AppColors.primary,
                title: 'New assignment',
                subtitle: 'Every student gets a notification',
                onTap: () => Get.to(() => const AssignmentFormScreen()),
              ),
              const Divider(height: 1),
              _UpNextTile(
                icon: Icons.campaign_outlined,
                color: Colors.orange,
                title: 'New announcement',
                subtitle: 'Results, attendance or class updates',
                onTap: () => Get.to(() => const AnnouncementFormScreen()),
              ),
              const Divider(height: 1),
              _UpNextTile(
                icon: Icons.schedule,
                color: Colors.teal,
                title: 'Add a class',
                subtitle: 'Weekly class schedule',
                onTap: () => Get.to(
                  () => ScheduleFormScreen(initialDay: DateTime.now().weekday),
                ),
              ),
              const Divider(height: 1),
              _UpNextTile(
                icon: Icons.event_note_outlined,
                color: Colors.pink,
                title: 'Add an exam',
                subtitle: 'Exam date and room',
                onTap: () => Get.to(() => const ExamFormScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpNextTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _UpNextTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModuleTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color),
              ),
              const Spacer(),
              // Lamba naam box se bahar na jaye: zaroorat ho to text chhota ho jata hai
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
