import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/assignment_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';

/// Data layer for the "assignments" collection (Create, Read, Update, Delete).
class AssignmentRepository {
  final CollectionReference<Map<String, dynamic>> _col =
      FirestoreService.collection(AppConstants.assignmentsCollection);

  /// READ (real time): emits a new list every time Firestore changes
  Stream<List<AssignmentModel>> watchAll() {
    return _col.orderBy('dueDate').snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => AssignmentModel.fromDoc(doc)).toList(),
        );
  }

  /// CREATE
  Future<void> add(AssignmentModel item) async {
    await _col.add({...item.toMap(), ...FirestoreService.createdFields()});
  }

  /// UPDATE
  Future<void> update(AssignmentModel item) async {
    await _col.doc(item.id).update({...item.toMap(), ...FirestoreService.updatedFields()});
  }

  /// DELETE
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}
