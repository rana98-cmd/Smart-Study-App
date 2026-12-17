import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_constants.dart';

/// A row in the Firestore "users" collection.
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'student' or 'teacher'

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isTeacher => role == AppConstants.roleTeacher;

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? AppConstants.roleStudent,
    );
  }
}
