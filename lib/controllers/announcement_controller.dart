import 'dart:async';

import 'package:get/get.dart';

import '../models/announcement_model.dart';
import '../repositories/announcement_repository.dart';
import '../repositories/notification_repository.dart';
import '../utils/app_constants.dart';
import '../utils/app_snackbar.dart';

/// Business logic for announcements (general news, results, attendance...).
class AnnouncementController extends GetxController {
  final AnnouncementRepository _repo = AnnouncementRepository();
  final NotificationRepository _notifications = NotificationRepository();

  final RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxnString error = RxnString();

  StreamSubscription<List<AnnouncementModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _repo.watchAll().listen(
          (list) {
            announcements.assignAll(list);
            isLoading.value = false;
            error.value = null;
          },
          onError: (_) {
            isLoading.value = false;
            error.value = 'Could not load announcements';
          },
        );
  }

  /// Announcements posted in the last 24 hours
  int get newTodayCount => announcements
      .where((a) => DateTime.now().difference(a.createdAt).inHours < 24)
      .length;

  /// Notification title depends on the category
  String _notificationTitle(AnnouncementModel item, bool isNew) {
    if (!isNew) return 'Announcement updated: ${item.title}';
    switch (item.category) {
      case AppConstants.categoryResult:
        return 'Result published: ${item.title}';
      case AppConstants.categoryAttendance:
        return 'Attendance update: ${item.title}';
      case AppConstants.categoryClassUpdate:
        return 'Class update: ${item.title}';
      case AppConstants.categoryUrgent:
        return 'Urgent: ${item.title}';
      default:
        return 'New announcement: ${item.title}';
    }
  }

  Future<bool> save(AnnouncementModel item) async {
    isSaving.value = true;
    try {
      final isNew = item.id == null;
      if (isNew) {
        await _repo.add(item);
      } else {
        await _repo.update(item);
      }
      final preview =
          item.message.length > 90 ? '${item.message.substring(0, 90)}...' : item.message;
      await _notifications.post(
        title: _notificationTitle(item, isNew),
        body: preview,
        type: AppConstants.typeAnnouncement,
      );
      return true;
    } catch (_) {
      AppSnackbar.error('Could not save the announcement. Only teachers can do this.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> remove(AnnouncementModel item) async {
    if (item.id == null) return;
    try {
      await _repo.delete(item.id!);
      AppSnackbar.success('Announcement deleted');
    } catch (_) {
      AppSnackbar.error('Could not delete the announcement.');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
