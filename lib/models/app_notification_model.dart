import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_constants.dart';
import '../utils/app_date_utils.dart';

/// A document in the Firestore "notifications" collection.
/// A teacher's action (new assignment, class change...) writes one of these,
/// and every student's app picks it up live.
class AppNotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // assignment, announcement, schedule, exam
  final String createdBy; // uid of the teacher who caused it
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdBy,
    required this.createdAt,
  });

  factory AppNotificationModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AppNotificationModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: data['type'] as String? ?? AppConstants.typeAnnouncement,
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: AppDateUtils.fromFirestore(data['createdAt']),
    );
  }
}
