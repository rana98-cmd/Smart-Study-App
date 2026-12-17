import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around the Firebase SDK.
/// Repositories talk to Firestore only through this class.
class FirestoreService {
  FirestoreService._();

  static FirebaseFirestore get db => FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> collection(String name) {
    return db.collection(name);
  }

  /// uid of the logged-in user (null when logged out)
  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  /// Fields added to every new document
  static Map<String, dynamic> createdFields() {
    return {
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': currentUid,
    };
  }

  /// Field added whenever a document is edited
  static Map<String, dynamic> updatedFields() {
    return {
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
