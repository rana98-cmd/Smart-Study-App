import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/schedule_controller.dart';
import '../controllers/user_controller.dart';
import '../models/class_schedule_model.dart';
import '../utils/app_date_utils.dart';
import 'schedule_form_screen.dart';
import 'widgets/common_widgets.dart';

/// Weekly timetable with one tab per day. Opens on today's tab.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ScheduleController());
    final userC = Get.find<UserController>();
    final today = DateTime.now().weekday; // 1 = Monday

    return DefaultTabController(
      length: 7,
      initialIndex: today - 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Class Schedule'),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              for (int day = 1; day <= 7; day++)
                Tab(text: day == today ? '${AppDateUtils.shortDay(day)} (Today)' : AppDateUtils.shortDay(day)),
            ],
          ),
        ),
        floatingActionButton: Obx(
          () => userC.isTeacher
              ? Builder(
                  // Builder gives a context below DefaultTabController
                  builder: (tabContext) => FloatingActionButton.extended(
                    onPressed: () {
                      final day = DefaultTabController.of(tabContext).index + 1;
                      Get.to(() => ScheduleFormScreen(initialDay: day));
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Class'),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        body: TabBarView(
          children: [
            for (int day = 1; day <= 7; day++)
              _DayList(day: day, controller: controller, userC: userC),
          ],
        ),
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  final int day;
  final ScheduleController controller;
  final UserController userC;

  const _DayList({required this.day, required this.controller, required this.userC});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBody(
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
        final classes = controller.classesFor(day);
        if (classes.isEmpty) {
          return EmptyState(
            icon: Icons.free_breakfast_outlined,
            title: 'No classes on ${AppDateUtils.dayName(day)}',
            message: isTeacher ? 'Tap "Add Class" to add one.' : 'Enjoy your free time!',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: classes.length,
          itemBuilder: (context, index) => _ClassCard(
            item: classes[index],
            isTeacher: isTeacher,
            controller: controller,
          ),
        );
      }),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassScheduleModel item;
  final bool isTeacher;
  final ScheduleController controller;

  const _ClassCard({
    required this.item,
    required this.isTeacher,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isNow = item.isNow;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isNow ? const BorderSide(color: Colors.teal, width: 2) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Time column
            SizedBox(
              width: 76,
              child: Column(
                children: [
                  Text(
                    AppDateUtils.hhmmTo12h(item.startTime),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 4),
                  Icon(Icons.more_vert, size: 14, color: Colors.grey.shade400),
                  const SizedBox(height: 4),
                  Text(
                    AppDateUtils.hhmmTo12h(item.endTime),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(width: 1, height: 64, color: Colors.grey.shade300),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.subject,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (isNow)
                        const StatusChip(label: 'Now', color: Colors.teal, icon: Icons.circle),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (item.room.isNotEmpty)
                    Row(
                      children: [
                        Icon(Icons.meeting_room_outlined, size: 16, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(item.room),
                      ],
                    ),
                  if (item.teacher.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.person_outline, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(item.teacher),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (isTeacher)
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    Get.to(() => ScheduleFormScreen(existing: item));
                  } else if (value == 'delete') {
                    final ok = await confirmDelete(context, 'class');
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
    );
  }
}
