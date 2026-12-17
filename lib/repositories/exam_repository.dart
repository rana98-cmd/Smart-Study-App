import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/exam_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';

/// Data layer for the "exams" collection (Create, Read, Update, Delete).
class ExamRepository {
  final CollectionReference<Map<String, dynamic>> _col =
      FirestoreService.collection(AppConstants.examsCollection);

  /// READ (real time), earliest exam first
  Stream<List<ExamModel>> watchAll() {
    return _col.orderBy('date').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => ExamModel.fromDoc(doc)).toList(),
        );
  }

  /// CREATE
  Future<void> add(ExamModel item) async {
    await _col.add({...item.toMap(), ...FirestoreService.createdFields()});
  }

  /// UPDATE
  Future<void> update(ExamModel item) async {
    await _col.doc(item.id).update({...item.toMap(), ...FirestoreService.updatedFields()});
  }

  /// DELETE
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}
