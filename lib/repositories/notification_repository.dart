import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';

/// Data layer for the "notifications" collection (the in-app notification feed).
class NotificationRepository {
  final CollectionReference<Map<String, dynamic>> _col =
      FirestoreService.collection(AppConstants.notificationsCollection);

  /// Latest notifications, newest first, live
  Stream<List<AppNotificationModel>> watchLatest({int limit = 50}) {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => AppNotificationModel.fromDoc(doc)).toList(),
        );
  }

  /// Posts a notification that every student's app receives instantly
  Future<void> post({
    required String title,
    required String body,
    required String type,
  }) async {
    await _col.add({
      'title': title,
      'body': body,
      'type': type,
      ...FirestoreService.createdFields(),
    });
  }
}
