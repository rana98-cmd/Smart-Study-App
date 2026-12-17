import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_constants.dart';
import '../utils/app_date_utils.dart';

/// A document in the Firestore "announcements" collection.
class AnnouncementModel {
  final String? id;
  final String title;
  final String message;
  final String category; // General, Result, Attendance, Class Update, Urgent
  final DateTime createdAt;

  AnnouncementModel({
    this.id,
    required this.title,
    required this.message,
    required this.category,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'message': message,
      'category': category,
    };
  }

  factory AnnouncementModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AnnouncementModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      category: data['category'] as String? ?? AppConstants.categoryGeneral,
      createdAt: AppDateUtils.fromFirestore(data['createdAt']),
    );
  }
}
