import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/announcement_controller.dart';
import '../controllers/user_controller.dart';
import '../models/announcement_model.dart';
import '../utils/app_date_utils.dart';
import 'announcement_form_screen.dart';
import 'widgets/common_widgets.dart';

/// Live announcements (news, results, attendance, class updates).
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AnnouncementController());
    final userC = Get.find<UserController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      floatingActionButton: Obx(
        () => userC.isTeacher
            ? FloatingActionButton.extended(
                onPressed: () => Get.to(() => const AnnouncementFormScreen()),
                icon: const Icon(Icons.campaign),
                label: const Text('Announce'),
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
          if (controller.announcements.isEmpty) {
            return EmptyState(
              icon: Icons.campaign_outlined,
              title: 'No announcements yet',
              message: isTeacher
                  ? 'Tap "Announce" to post news, results or attendance updates.'
                  : 'Announcements will appear here instantly.',
            );
          }
          final items = controller.announcements;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: items.length,
            itemBuilder: (context, index) => _AnnouncementCard(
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

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementModel item;
  final bool isTeacher;
  final AnnouncementController controller;

  const _AnnouncementCard({
    required this.item,
    required this.isTeacher,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final color = announcementColor(item.category);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showDetailsSheet(
          context: context,
          title: item.title,
          children: [
            Row(
              children: [
                StatusChip(label: item.category, color: color),
                const SizedBox(width: 8),
                Text(
                  AppDateUtils.dateTime(item.createdAt),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(item.message, style: const TextStyle(fontSize: 15, height: 1.4)),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 5)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusChip(label: item.category, color: color),
                        const Spacer(),
                        Text(
                          AppDateUtils.timeAgo(item.createdAt),
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade800),
                    ),
                  ],
                ),
              ),
              if (isTeacher)
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      Get.to(() => AnnouncementFormScreen(existing: item));
                    } else if (value == 'delete') {
                      final ok = await confirmDelete(context, 'announcement');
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
