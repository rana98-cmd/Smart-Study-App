import 'package:flutter/material.dart';

import '../services/database_helper.dart';
import '../models/session.dart';
import '../models/subject.dart';
import 'add_edit_subject_screen.dart';
import 'timer_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  final Subject subject;

  const SubjectDetailScreen({super.key, required this.subject});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late Subject subject;
  List<Session> sessions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    subject = widget.subject;
    loadSessions();
  }

  // Sirf is subject ke sessions (READ)
  Future<void> loadSessions() async {
    final loaded = await DatabaseHelper.getSessionsForSubject(subject.id!);
    if (!mounted) return;
    setState(() {
      sessions = loaded;
      isLoading = false;
    });
  }

  int get totalMinutes {
    int total = 0;
    for (final session in sessions) {
      total += session.minutes;
    }
    return total;
  }

  // DateTime → "11/11/2026  14:05"
  String formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> startSession() async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TimerScreen(subject: subject)),
    );
    if (saved == true) await loadSessions();
  }

  Future<void> editSubject() async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditSubjectScreen(subject: subject),
      ),
    );
    if (saved == true) {
      // Naya naam/rang database se dobara laao
      final all = await DatabaseHelper.getSubjects();
      if (!mounted) return;
      setState(() {
        subject = all.firstWhere((s) => s.id == subject.id);
      });
    }
  }

  // DELETE: pehle confirm, phir subject aur us ke sessions delete
  Future<void> deleteSubject() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete subject?'),
        content: Text(
          '"${subject.name}" and all its sessions will be deleted. This cannot be undone.',
        ),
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
    if (confirm != true) return;

    await DatabaseHelper.deleteSubject(subject.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${subject.name} deleted')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(subject.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: editSubject,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: deleteSubject,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Upar rangeen card: total time aur sessions
          Card(
            color: subject.color,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  infoBox('$totalMinutes min', 'Total Time'),
                  infoBox('${sessions.length}', 'Sessions'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 55,
            child: FilledButton.icon(
              onPressed: startSession,
              icon: const Icon(Icons.play_arrow),
              label: const Text(
                'Start Focus Session',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Sessions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (sessions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('No sessions yet. Start your first one!'),
              ),
            )
          else
            ...sessions.map((session) {
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: subject.color,
                    child: const Icon(Icons.timer, color: Colors.white),
                  ),
                  title: Text('${session.minutes} min'),
                  subtitle: Text(
                    '${formatDate(session.dateTime)}  ·  Focus ${session.focusScore}%',
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget infoBox(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
