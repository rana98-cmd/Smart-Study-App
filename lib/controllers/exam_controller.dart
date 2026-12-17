import 'dart:async';

import 'package:get/get.dart';

import '../models/exam_model.dart';
import '../repositories/exam_repository.dart';
import '../repositories/notification_repository.dart';
import '../utils/app_constants.dart';
import '../utils/app_date_utils.dart';
import '../utils/app_snackbar.dart';

/// Business logic for the exam schedule.
class ExamController extends GetxController {
  final ExamRepository _repo = ExamRepository();
  final NotificationRepository _notifications = NotificationRepository();

  final RxList<ExamModel> exams = <ExamModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxnString error = RxnString();

  StreamSubscription<List<ExamModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _repo.watchAll().listen(
          (list) {
            exams.assignAll(list);
            isLoading.value = false;
            error.value = null;
          },
          onError: (_) {
            isLoading.value = false;
            error.value = 'Could not load exams';
          },
        );
  }

  List<ExamModel> get upcoming => exams.where((e) => e.isUpcoming).toList();
  List<ExamModel> get past => exams.where((e) => !e.isUpcoming).toList().reversed.toList();
  ExamModel? get nextExam => upcoming.isEmpty ? null : upcoming.first;

  Future<bool> save(ExamModel item) async {
    isSaving.value = true;
    try {
      final isNew = item.id == null;
      if (isNew) {
        await _repo.add(item);
      } else {
        await _repo.update(item);
      }
      final room = item.room.isEmpty ? '' : ' in ${item.room}';
      await _notifications.post(
        title: isNew ? 'Exam scheduled: ${item.subject}' : 'Exam schedule changed: ${item.subject}',
        body: '${AppDateUtils.dateTime(item.date)}$room',
        type: AppConstants.typeExam,
      );
      return true;
    } catch (_) {
      AppSnackbar.error('Could not save the exam. Only teachers can do this.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> remove(ExamModel item) async {
    if (item.id == null) return;
    try {
      await _repo.delete(item.id!);
      await _notifications.post(
        title: 'Exam cancelled: ${item.subject}',
        body: AppDateUtils.dateTime(item.date),
        type: AppConstants.typeExam,
      );
      AppSnackbar.success('Exam deleted');
    } catch (_) {
      AppSnackbar.error('Could not delete the exam.');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
