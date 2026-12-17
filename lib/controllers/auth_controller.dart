import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/local_storage_service.dart';
import 'announcement_controller.dart';
import 'assignment_controller.dart';
import 'exam_controller.dart';
import 'notification_controller.dart';
import 'schedule_controller.dart';
import 'user_controller.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final RxBool isLoading = false.obs;

  User? get currentUser => _authService.currentUser;

  // REGISTER
  // Returns null on success, or an error message on failure.
  // Profile is NOT saved locally here, because the user stays
  // signed out until they verify their email and log in.
  Future<String?> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      isLoading.value = true;

      await _authService.register(
        name.trim(),
        email.trim(),
        password,
      );

      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // LOGIN
  // Returns null on success, or an error message on failure.
  Future<String?> login(String email, String password) async {
    try {
      isLoading.value = true;

      final user = await _authService.login(
        email.trim(),
        password,
      );

      if (user != null) {
        String name = user.displayName?.trim() ?? '';

        if (name.isEmpty) {
          // Fallback: use the part of the email before '@'
          name = (user.email ?? email.trim()).split('@').first;

          await user.updateDisplayName(name);
          await user.reload();
        }

        final updatedUser = _authService.currentUser ?? user;

        await LocalStorageService.saveUser(
          uid: updatedUser.uid,
          name: name,
          email: updatedUser.email ?? email.trim(),
        );
      }

      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // FORGOT PASSWORD
  // Returns null on success, or an error message on failure.
  Future<String?> resetPassword(String email) async {
    try {
      isLoading.value = true;

      await _authService.resetPassword(email.trim());

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not send reset email';
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    // Stop all live Firestore listeners before signing out
    await Get.delete<AssignmentController>(force: true);
    await Get.delete<AnnouncementController>(force: true);
    await Get.delete<ScheduleController>(force: true);
    await Get.delete<ExamController>(force: true);
    await Get.delete<NotificationController>(force: true);
    await Get.delete<UserController>(force: true);

    await _authService.logout();
    await LocalStorageService.clearUser();
  }
}
