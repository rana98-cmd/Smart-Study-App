import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';

/// One place for all pop-up messages, so every screen looks the same.
class AppSnackbar {
  AppSnackbar._();

  static void success(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade50,
      colorText: Colors.green.shade900,
      icon: Icon(Icons.check_circle, color: Colors.green.shade700),
      margin: const EdgeInsets.all(12),
    );
  }

  static void error(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red.shade900,
      icon: Icon(Icons.error_outline, color: Colors.red.shade700),
      margin: const EdgeInsets.all(12),
    );
  }

  /// In-app notification banner (new assignment, class change, etc.)
  static void notify(String title, String body) {
    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
      icon: const Icon(Icons.notifications_active, color: Colors.white),
      duration: const Duration(seconds: 5),
      margin: const EdgeInsets.all(12),
    );
  }
}
