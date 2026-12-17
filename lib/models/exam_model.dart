import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_date_utils.dart';

/// A document in the Firestore "exams" collection.
class ExamModel {
  final String? id;
  final String subject;
  final DateTime date; // date and start time of the exam
  final String room;
  final String notes; // e.g. syllabus or chapters

  const ExamModel({
    this.id,
    required this.subject,
    required this.date,
    required this.room,
    required this.notes,
  });

  bool get isUpcoming => AppDateUtils.daysLeft(date) >= 0;

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'date': Timestamp.fromDate(date),
      'room': room,
      'notes': notes,
    };
  }

  factory ExamModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return ExamModel(
      id: doc.id,
      subject: data['subject'] as String? ?? '',
      date: AppDateUtils.fromFirestore(data['date']),
      room: data['room'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
    );
  }
}
