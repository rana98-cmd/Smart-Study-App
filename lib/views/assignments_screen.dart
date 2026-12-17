import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/assignment_controller.dart';
import '../controllers/user_controller.dart';
import '../models/assignment_model.dart';
import '../utils/app_date_utils.dart';
import 'assignment_form_screen.dart';
import 'widgets/common_widgets.dart';

/// Live list of assignments. Teachers can add, edit and delete.
class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssignmentController());
    final userC = Get.find<UserController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: Obx(
        () => userC.isTeacher
            ? FloatingActionButton.extended(
                onPressed: () => Get.to(() => const AssignmentFormScreen()),
                icon: const Icon(Icons.add),
                label: const Text('New Assignment'),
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
          if (controller.assignments.isEmpty) {
            return EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No assignments yet',
              message: isTeacher
                  ? 'Tap "New Assignment" to post the first one.'
                  : 'New assignments will appear here instantly.',
            );
          }
          final items = controller.assignments;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: items.length,
            itemBuilder: (context, index) => _AssignmentCard(
              item: items[index],
              isTeacher: isTeacher,
              controller: controller,
            ),
          );
        }),
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final AssignmentModel item;
  final bool isTeacher;
  final AssignmentController controller;

  const _AssignmentCard({
    required this.item,
    required this.isTeacher,
    required this.controller,
  });

  void _showDetails(BuildContext context) {
    showDetailsSheet(
      context: context,
      title: item.title,
      children: [
        StatusChip(
          label: AppDateUtils.dueText(item.dueDate),
          color: deadlineColor(item.dueDate),
          icon: Icons.timer_outlined,
        ),
        const SizedBox(height: 16),
        _DetailRow(icon: Icons.book_outlined, text: item.subject),
        _DetailRow(icon: Icons.event, text: 'Due ${AppDateUtils.dateTime(item.dueDate)}'),
        const SizedBox(height: 12),
        Text(
          item.description.isEmpty ? 'No description' : item.description,
          style: const TextStyle(fontSize: 15, height: 1.4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = deadlineColor(item.dueDate);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetails(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(Icons.assignment_outlined, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(item.subject, style: TextStyle(color: Colors.grey.shade700)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusChip(
                          label: AppDateUtils.dueText(item.dueDate),
                          color: color,
                          icon: Icons.timer_outlined,
                        ),
                        StatusChip(
                          label: AppDateUtils.dateTime(item.dueDate),
                          color: Colors.blueGrey,
                          icon: Icons.event,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isTeacher)
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      Get.to(() => AssignmentFormScreen(existing: item));
                    } else if (value == 'delete') {
                      final ok = await confirmDelete(context, 'assignment');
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DetailRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
