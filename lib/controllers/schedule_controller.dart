import 'dart:async';

import 'package:get/get.dart';

import '../models/class_schedule_model.dart';
import '../repositories/notification_repository.dart';
import '../repositories/schedule_repository.dart';
import '../utils/app_constants.dart';
import '../utils/app_date_utils.dart';
import '../utils/app_snackbar.dart';

/// Business logic for the weekly class timetable.
class ScheduleController extends GetxController {
  final ScheduleRepository _repo = ScheduleRepository();
  final NotificationRepository _notifications = NotificationRepository();

  final RxList<ClassScheduleModel> classes = <ClassScheduleModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxnString error = RxnString();

  StreamSubscription<List<ClassScheduleModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _repo.watchAll().listen(
          (list) {
            // Sort by day, then by start time
            list.sort((a, b) =>
                a.day != b.day ? a.day.compareTo(b.day) : a.startTime.compareTo(b.startTime));
            classes.assignAll(list);
            isLoading.value = false;
            error.value = null;
          },
          onError: (_) {
            isLoading.value = false;
            error.value = 'Could not load the timetable';
          },
        );
  }

  List<ClassScheduleModel> classesFor(int day) =>
      classes.where((c) => c.day == day).toList();

  List<ClassScheduleModel> get todayClasses => classesFor(DateTime.now().weekday);

  String _slot(ClassScheduleModel c) =>
      '${AppDateUtils.dayName(c.day)} ${AppDateUtils.hhmmTo12h(c.startTime)}'
      ' - ${AppDateUtils.hhmmTo12h(c.endTime)}';

  Future<bool> save(ClassScheduleModel item) async {
    isSaving.value = true;
    try {
      final isNew = item.id == null;
      if (isNew) {
        await _repo.add(item);
      } else {
        await _repo.update(item);
      }
      final room = item.room.isEmpty ? '' : ', room ${item.room}';
      await _notifications.post(
        title: isNew ? 'New class: ${item.subject}' : 'Class timing changed: ${item.subject}',
        body: '${_slot(item)}$room',
        type: AppConstants.typeSchedule,
      );
      return true;
    } catch (_) {
      AppSnackbar.error('Could not save the class. Only teachers can do this.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> remove(ClassScheduleModel item) async {
    if (item.id == null) return;
    try {
      await _repo.delete(item.id!);
      await _notifications.post(
        title: 'Class cancelled: ${item.subject}',
        body: _slot(item),
        type: AppConstants.typeSchedule,
      );
      AppSnackbar.success('Class removed');
    } catch (_) {
      AppSnackbar.error('Could not remove the class.');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
