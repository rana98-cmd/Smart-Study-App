import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/exam_controller.dart';
import '../controllers/user_controller.dart';
import '../models/exam_model.dart';
import '../utils/app_date_utils.dart';
import 'exam_form_screen.dart';
import 'widgets/common_widgets.dart';

/// Live exam schedule with a countdown for each exam.
class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExamController());
    final userC = Get.find<UserController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Exam Schedule')),
      floatingActionButton: Obx(
        () => userC.isTeacher
            ? FloatingActionButton.extended(
                onPressed: () => Get.to(() => const ExamFormScreen()),
                icon: const Icon(Icons.add),
                label: const Text('Add Exam'),
              )
            : const SizedBox.shrink(),
      ),
      body: ConstrainedBody(
        child: Obx(() {
          final isTeacher = userC.isTeacher;
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.error.value != null) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: controller.error.value!,
              message: 'Check your internet connection and try again.',
            );
          }
          if (controller.exams.isEmpty) {
            return EmptyState(
              icon: Icons.event_note_outlined,
              title: 'No exams scheduled',
              message: isTeacher
                  ? 'Tap "Add Exam" to publish the exam schedule.'
                  : 'Exam dates will appear here as soon as they are announced.',
            );
          }
          final upcoming = controller.upcoming;
          final past = controller.past;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (upcoming.isNotEmpty) const SectionTitle('Upcoming'),
              ...upcoming.map((e) => _ExamCard(item: e, isTeacher: isTeacher, controller: controller)),
              if (past.isNotEmpty) const SectionTitle('Completed'),
              ...past.map((e) => _ExamCard(item: e, isTeacher: isTeacher, controller: controller)),
            ],
          );
        }),
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamModel item;
  final bool isTeacher;
  final ExamController controller;

  const _ExamCard({
    required this.item,
    required this.isTeacher,
    required this.controller,
  });

  Color get _color {
    final days = AppDateUtils.daysLeft(item.date);
    if (days < 0) return Colors.grey;
    if (days <= 2) return Colors.red;
    if (days <= 7) return Colors.deepOrange;
    return Colors.pink;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final days = AppDateUtils.daysLeft(item.date);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: item.notes.isEmpty
            ? null
            : () => showDetailsSheet(
                  context: context,
                  title: item.subject,
                  children: [
                    Text(AppDateUtils.dateTime(item.date)),
                    if (item.room.isNotEmpty) Text('Room: ${item.room}'),
                    const SizedBox(height: 12),
                    Text(item.notes, style: const TextStyle(fontSize: 15, height: 1.4)),
                  ],
                ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Countdown box
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      days < 0 ? '-' : '$days',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
                    ),
                    Text(
                      days == 1 ? 'day' : 'days',
                      style: TextStyle(fontSize: 11, color: color),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.subject,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(AppDateUtils.dateTime(item.date)),
                    if (item.room.isNotEmpty)
                      Text('Room: ${item.room}', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 6),
                    StatusChip(
                      label: AppDateUtils.examCountdown(item.date),
                      color: color,
                      icon: Icons.hourglass_bottom,
                    ),
                  ],
                ),
              ),
              if (isTeacher)
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      Get.to(() => ExamFormScreen(existing: item));
                    } else if (value == 'delete') {
                      final ok = await confirmDelete(context, 'exam');
                      if (ok) await controller.remove(item);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
