import 'package:cloud_firestore/cloud_firestore.dart';

/// A document in the Firestore "class_schedules" collection.
class ClassScheduleModel {
  final String? id;
  final String subject;
  final int day; // 1 = Monday ... 7 = Sunday
  final String startTime; // "09:00" (24-hour, so it sorts correctly)
  final String endTime; // "10:30"
  final String room;
  final String teacher;

  const ClassScheduleModel({
    this.id,
    required this.subject,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.teacher,
  });

  /// True if this class is running right now.
  bool get isNow {
    final now = DateTime.now();
    if (now.weekday != day) return false;
    final current =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return current.compareTo(startTime) >= 0 && current.compareTo(endTime) < 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
      'room': room,
      'teacher': teacher,
    };
  }

  factory ClassScheduleModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return ClassScheduleModel(
      id: doc.id,
      subject: data['subject'] as String? ?? '',
      day: (data['day'] as num?)?.toInt() ?? 1,
      startTime: data['startTime'] as String? ?? '00:00',
      endTime: data['endTime'] as String? ?? '00:00',
      room: data['room'] as String? ?? '',
      teacher: data['teacher'] as String? ?? '',
    );
  }
}
