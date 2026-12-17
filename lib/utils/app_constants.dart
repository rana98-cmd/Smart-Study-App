/// All fixed names used across the app, kept in one place
/// so the UI, controllers and repositories never hard-code strings.
class AppConstants {
  AppConstants._();

  // Firestore collections
  static const String usersCollection = 'users';
  static const String assignmentsCollection = 'assignments';
  static const String announcementsCollection = 'announcements';
  static const String schedulesCollection = 'class_schedules';
  static const String examsCollection = 'exams';
  static const String notificationsCollection = 'notifications';

  // User roles
  static const String roleStudent = 'student';
  static const String roleTeacher = 'teacher';

  // FCM topic every device subscribes to
  static const String studentsTopic = 'students';

  // Notification types (used to pick an icon in the notification center)
  static const String typeAssignment = 'assignment';
  static const String typeAnnouncement = 'announcement';
  static const String typeSchedule = 'schedule';
  static const String typeExam = 'exam';

  // Announcement categories
  static const String categoryGeneral = 'General';
  static const String categoryResult = 'Result';
  static const String categoryAttendance = 'Attendance';
  static const String categoryClassUpdate = 'Class Update';
  static const String categoryUrgent = 'Urgent';

  static const List<String> announcementCategories = [
    categoryGeneral,
    categoryResult,
    categoryAttendance,
    categoryClassUpdate,
    categoryUrgent,
  ];

  // Week days, index 0 = Monday (DateTime.monday == 1)
  static const List<String> weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
}
