import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/database_helper.dart';
import '../models/session.dart';
import '../models/subject.dart';
import '../controllers/assignment_controller.dart';
import '../controllers/auth_controller.dart';
import '../utils/app_date_utils.dart';
import '../services/local_storage_service.dart';

import 'add_edit_subject_screen.dart';
import 'assignments_screen.dart';
import 'subject_detail_screen.dart';
import 'login_screen.dart';
import 'widgets/common_widgets.dart';
import '../utils/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Subject> subjects = [];
  List<Session> sessions = [];
  Map<String, String?> studentProfile = {};

  bool isLoading = true;
  String? loadError;

  final int dailyGoal = 60;
  final AuthController authController = Get.put(AuthController());
  // Teacher ke assignments (Firestore, live): Home pe agli deadline dikhane ke liye
  final AssignmentController assignmentC = Get.put(AssignmentController());

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final profile = await LocalStorageService.getUser();
      final loadedSubjects = await DatabaseHelper.getSubjects();
      final loadedSessions = await DatabaseHelper.getSessions();

      if (!mounted) return;

      setState(() {
        studentProfile = profile;
        subjects = loadedSubjects;
        sessions = loadedSessions;
        isLoading = false;
        loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString();
      });
    }
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  int get todayMinutes {
    int total = 0;
    for (final session in sessions) {
      if (isToday(session.dateTime)) total += session.minutes;
    }
    return total;
  }

  int get todaySessions {
    return sessions.where((s) => isToday(s.dateTime)).length;
  }

  int totalMinutesFor(int subjectId) {
    int total = 0;
    for (final session in sessions) {
      if (session.subjectId == subjectId) total += session.minutes;
    }
    return total;
  }

  Future<void> openAddEdit({Subject? subject}) async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditSubjectScreen(subject: subject),
      ),
    );

    if (saved == true) {
      await loadData();
    }
  }

  Future<void> openDetail(Subject subject) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubjectDetailScreen(subject: subject),
      ),
    );
    await loadData();
  }

  Future<void> confirmLogout() async {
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

    try {
      await authController.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Study'),
        actions: [
          const NotificationBell(),
          IconButton(
            onPressed: confirmLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openAddEdit(),
        tooltip: 'Add Subject',
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : loadError != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load dashboard data'),
            const SizedBox(height: 8),
            Text(loadError!),
            ElevatedButton(
              onPressed: loadData,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            studentProfileCard(),
            const SizedBox(height: 16),
            summaryCard(),
            const SizedBox(height: 16),
            nextDeadlineCard(),
            const SizedBox(height: 24),
            const Text(
              'My Subjects',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap to open, long press to edit',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            if (subjects.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No subjects yet. Tap + to add one.',
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: subjects.length,
                gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  return subjectCard(subjects[index]);
                },
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget studentProfileCard() {
    final name = studentProfile['name'] ?? '';
    final email = studentProfile['email'] ?? '';

    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          name.isEmpty ? 'Student Profile' : name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          email.isEmpty ? 'No saved email' : email,
        ),
        trailing: const Icon(Icons.offline_pin, color: Colors.green),
      ),
    );
  }

  Widget summaryCard() {
    final double progress =
    (todayMinutes / dailyGoal).clamp(0.0, 1.0).toDouble();

    return Card(
      color: AppColors.primaryDark,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's Study",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                statBox('$todaySessions', 'Sessions'),
                statBox('$todayMinutes min', 'Focus Time'),
                statBox('$dailyGoal min', 'Daily Goal'),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.white24,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).round()}% of daily goal',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  // Campus se agli deadline: student ko pata ho kya parhna hai
  Widget nextDeadlineCard() {
    return Obx(() {
      final next = assignmentC.nextDeadline;
      return Card(
        child: ListTile(
          onTap: () => Get.to(() => const AssignmentsScreen()),
          leading: const CircleAvatar(
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.assignment_outlined, color: AppColors.primary),
          ),
          title: Text(
            next == null ? 'No upcoming deadlines' : 'Next: ${next.title}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            next == null
                ? 'Assignments from your teachers will show here'
                : '${next.subject} - ${AppDateUtils.dueText(next.dueDate)}',
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
    });
  }

  Widget statBox(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget subjectCard(Subject subject) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openDetail(subject),
        onLongPress: () => openAddEdit(subject: subject),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: subject.color,
                child: Text(
                  subject.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                subject.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${totalMinutesFor(subject.id!)} min total',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
