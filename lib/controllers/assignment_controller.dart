import 'dart:async';

import 'package:get/get.dart';

import '../models/assignment_model.dart';
import '../repositories/assignment_repository.dart';
import '../repositories/notification_repository.dart';
import '../utils/app_constants.dart';
import '../utils/app_date_utils.dart';
import '../utils/app_snackbar.dart';

/// Business logic for assignments. The screens never touch Firestore directly.
class AssignmentController extends GetxController {
  final AssignmentRepository _repo = AssignmentRepository();
  final NotificationRepository _notifications = NotificationRepository();

  final RxList<AssignmentModel> assignments = <AssignmentModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxnString error = RxnString();

  StreamSubscription<List<AssignmentModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _sub = _repo.watchAll().listen(
          (list) {
            assignments.assignAll(list);
            isLoading.value = false;
            error.value = null;
          },
          onError: (_) {
            isLoading.value = false;
            error.value = 'Could not load assignments';
          },
        );
  }

  /// Assignments whose deadline has not passed (already sorted by due date)
  List<AssignmentModel> get upcoming =>
      assignments.where((a) => !a.isOverdue).toList();

  AssignmentModel? get nextDeadline => upcoming.isEmpty ? null : upcoming.first;

  /// Due within the next 3 days
  int get dueSoonCount => upcoming
      .where((a) => a.dueDate.difference(DateTime.now()).inHours < 72)
      .length;

  /// Create or update, then notify students. Returns true on success.
  Future<bool> save(AssignmentModel item) async {
    isSaving.value = true;
    try {
      final isNew = item.id == null;
      if (isNew) {
        await _repo.add(item);
      } else {
        await _repo.update(item);
      }
      await _notifications.post(
        title: isNew ? 'New assignment: ${item.title}' : 'Assignment updated: ${item.title}',
        body: '${item.subject} - due ${AppDateUtils.dateTime(item.dueDate)}',
        type: AppConstants.typeAssignment,
      );
      return true;
    } catch (_) {
      AppSnackbar.error('Could not save the assignment. Only teachers can do this.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> remove(AssignmentModel item) async {
    if (item.id == null) return;
    try {
      await _repo.delete(item.id!);
      AppSnackbar.success('Assignment deleted');
    } catch (_) {
      AppSnackbar.error('Could not delete the assignment.');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
