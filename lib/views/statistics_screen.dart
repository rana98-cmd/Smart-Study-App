import 'package:flutter/material.dart';

import '../services/database_helper.dart';
import '../models/session.dart';
import '../models/subject.dart';
import '../utils/app_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<Subject> subjects = [];
  List<Session> sessions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final loadedSubjects = await DatabaseHelper.getSubjects();
    final loadedSessions = await DatabaseHelper.getSessions();
    if (!mounted) return;
    setState(() {
      subjects = loadedSubjects;
      sessions = loadedSessions;
      isLoading = false;
    });
  }

  bool sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime get startOfToday {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // Kisi ek din ke total minutes
  int minutesOn(DateTime day) {
    int total = 0;
    for (final session in sessions) {
      if (sameDay(session.dateTime, day)) total += session.minutes;
    }
    return total;
  }

  int get todayMinutes => minutesOn(startOfToday);

  // Pichle 7 din (aaj samet)
  int get weekMinutes {
    final weekStart = startOfToday.subtract(const Duration(days: 6));
    int total = 0;
    for (final session in sessions) {
      if (!session.dateTime.isBefore(weekStart)) total += session.minutes;
    }
    return total;
  }

  int get totalMinutes {
    int total = 0;
    for (final session in sessions) {
      total += session.minutes;
    }
    return total;
  }

  // Focus Guard: saare sessions ka average focus score
  int get averageFocus {
    if (sessions.isEmpty) return 0;
    int total = 0;
    for (final session in sessions) {
      total += session.focusScore;
    }
    return (total / sessions.length).round();
  }

  int get totalDistractions {
    int total = 0;
    for (final session in sessions) {
      total += session.distractions;
    }
    return total;
  }

  int minutesForSubject(int subjectId) {
    int total = 0;
    for (final session in sessions) {
      if (session.subjectId == subjectId) total += session.minutes;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    // Har subject ke total minutes, zyada se kam ki tarteeb mein
    final subjectTotals = subjects
        .map((subject) => MapEntry(subject, minutesForSubject(subject.id!)))
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final int maxSubject =
    subjectTotals.isEmpty ? 1 : subjectTotals.first.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 4 chhote cards (2 x 2)
          Row(
            children: [
              Expanded(
                child: statCard('Today', '$todayMinutes min', Icons.today),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: statCard(
                    'This Week', '$weekMinutes min', Icons.date_range),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: statCard(
                    'Total Time', '$totalMinutes min', Icons.timer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: statCard(
                    'Sessions', '${sessions.length}', Icons.check_circle),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: statCard(
                    'Focus Score', '$averageFocus%', Icons.shield),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: statCard('Distractions', '$totalDistractions',
                    Icons.notifications_paused),
              ),
            ],
          ),
          const SizedBox(height: 24),

          const Text(
            'Last 7 Days',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: weekChart(),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Time per Subject',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: subjectTotals.isEmpty
                  ? const Text(
                'No sessions yet. Complete a focus session to see your stats.',
              )
                  : Column(
                children: subjectTotals.map((entry) {
                  return subjectBar(
                      entry.key, entry.value, maxSubject);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  // 7 din ka bar chart, sirf Containers se (koi package nahi)
  Widget weekChart() {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final List<DateTime> days = List.generate(
      7,
          (i) => startOfToday.subtract(Duration(days: 6 - i)),
    );
    final List<int> values = days.map((day) => minutesOn(day)).toList();

    int maxValue = 0;
    for (final value in values) {
      if (value > maxValue) maxValue = value;
    }

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final double barHeight =
          maxValue == 0 ? 4 : 4 + 116 * values[i] / maxValue;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('${values[i]}', style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  height: barHeight,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: i == 6 ? AppColors.primary : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dayNames[days[i].weekday - 1],
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // Ek subject ki line: naam, minutes, aur rangeen bar
  Widget subjectBar(Subject subject, int minutes, int maxMinutes) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subject.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text('$minutes min'),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: minutes / maxMinutes,
              minHeight: 12,
              color: subject.color,
              backgroundColor: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }
}
