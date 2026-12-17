import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/announcement_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';

/// Data layer for the "announcements" collection (Create, Read, Update, Delete).
class AnnouncementRepository {
  final CollectionReference<Map<String, dynamic>> _col =
      FirestoreService.collection(AppConstants.announcementsCollection);

  /// READ (real time), newest first
  Stream<List<AnnouncementModel>> watchAll() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => AnnouncementModel.fromDoc(doc)).toList(),
        );
  }

  /// CREATE
  Future<void> add(AnnouncementModel item) async {
    await _col.add({...item.toMap(), ...FirestoreService.createdFields()});
  }

  /// UPDATE
  Future<void> update(AnnouncementModel item) async {
    await _col.doc(item.id).update({...item.toMap(), ...FirestoreService.updatedFields()});
  }

  /// DELETE
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}
