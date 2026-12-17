import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_schedule_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';

/// Data layer for the "class_schedules" collection (Create, Read, Update, Delete).
class ScheduleRepository {
  final CollectionReference<Map<String, dynamic>> _col =
      FirestoreService.collection(AppConstants.schedulesCollection);

  /// READ (real time), Monday first
  Stream<List<ClassScheduleModel>> watchAll() {
    return _col.orderBy('day').snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => ClassScheduleModel.fromDoc(doc)).toList(),
        );
  }

  /// CREATE
  Future<void> add(ClassScheduleModel item) async {
    await _col.add({...item.toMap(), ...FirestoreService.createdFields()});
  }

  /// UPDATE
  Future<void> update(ClassScheduleModel item) async {
    await _col.doc(item.id).update({...item.toMap(), ...FirestoreService.updatedFields()});
  }

  /// DELETE
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}
