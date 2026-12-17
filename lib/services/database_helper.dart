import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/session.dart';
import '../models/subject.dart';

class DatabaseHelper {
  static Database? _database;
  static String? _databaseUid; // which user's database is open

  // Every student gets their own database file
  static Future<Database> get database async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    if (_database != null && _databaseUid == uid) return _database!;

    await _database?.close();
    _database = await _initDB(uid);
    _databaseUid = uid;
    return _database!;
  }

  static Future<Database> _initDB(String uid) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'focus_timer_$uid.db');

    return openDatabase(
      path,
      // Version 2: sessions table mein 'distractions' column (Focus Guard)
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Purane database (version 1) mein naya column jod do, data safe rehta hai
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE sessions ADD COLUMN distractions INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE subjects('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'name TEXT NOT NULL, '
              'colorIndex INTEGER NOT NULL)',
        );

        await db.execute(
          'CREATE TABLE sessions('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'subjectId INTEGER NOT NULL, '
              'minutes INTEGER NOT NULL, '
              'date TEXT NOT NULL, '
              'distractions INTEGER NOT NULL DEFAULT 0)',
        );

        const defaultSubjects = [
          'Programming Fundamentals',
          'OOP',
          'Data Structures',
          'Database Systems',
          'Operating Systems',
          'Mobile App Development',
        ];

        for (int i = 0; i < defaultSubjects.length; i++) {
          await db.insert('subjects', {
            'name': defaultSubjects[i],
            'colorIndex': i,
          });
        }
      },
    );
  }

  // SUBJECTS

  static Future<List<Subject>> getSubjects() async {
    final db = await database;
    final rows = await db.query('subjects', orderBy: 'id');
    return rows.map((row) => Subject.fromMap(row)).toList();
  }

  static Future<int> insertSubject(Subject subject) async {
    final db = await database;
    return db.insert('subjects', subject.toMap());
  }

  static Future<int> updateSubject(Subject subject) async {
    final db = await database;
    return db.update(
      'subjects',
      subject.toMap(),
      where: 'id = ?',
      whereArgs: [subject.id],
    );
  }

  static Future<void> deleteSubject(int id) async {
    final db = await database;
    await db.delete('sessions', where: 'subjectId = ?', whereArgs: [id]);
    await db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }

  // SESSIONS

  static Future<int> insertSession(Session session) async {
    final db = await database;
    return db.insert('sessions', session.toMap());
  }

  static Future<List<Session>> getSessions() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT sessions.*, subjects.name AS subjectName, '
          'subjects.colorIndex AS colorIndex '
          'FROM sessions JOIN subjects ON sessions.subjectId = subjects.id '
          'ORDER BY sessions.date DESC',
    );
    return rows.map((row) => Session.fromMap(row)).toList();
  }

  static Future<List<Session>> getSessionsForSubject(int subjectId) async {
    final db = await database;
    final rows = await db.query(
      'sessions',
      where: 'subjectId = ?',
      whereArgs: [subjectId],
      orderBy: 'date DESC',
    );
    return rows.map((row) => Session.fromMap(row)).toList();
  }

  static Future<int> deleteSession(int id) async {
    final db = await database;
    return db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }
}
