import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_date_utils.dart';

/// A document in the Firestore "assignments" collection.
class AssignmentModel {
  final String? id; // null until saved in Firestore
  final String title;
  final String subject;
  final String description;
  final DateTime dueDate;

  const AssignmentModel({
    this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.dueDate,
  });

  bool get isOverdue => dueDate.isBefore(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'description': description,
      'dueDate': Timestamp.fromDate(dueDate),
    };
  }

  factory AssignmentModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return AssignmentModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      description: data['description'] as String? ?? '',
      dueDate: AppDateUtils.fromFirestore(data['dueDate']),
    );
  }
}
