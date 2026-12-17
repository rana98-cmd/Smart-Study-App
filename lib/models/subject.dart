import 'package:flutter/material.dart';

// Subjects ke 6 rang. Database mein sirf rang ka number (index) save hota hai.
const List<Color> subjectColors = [
  Colors.indigo,
  Colors.teal,
  Colors.orange,
  Colors.pink,
  Colors.green,
  Colors.purple,
];

class Subject {
  final int? id; // database khud deta hai (1, 2, 3...)
  final String name;
  final int colorIndex;

  Subject({this.id, required this.name, required this.colorIndex});

  // Number se asal rang nikalta hai
  Color get color => subjectColors[colorIndex % subjectColors.length];

  // Object → Map (database mein daalne ke liye)
  Map<String, Object?> toMap() {
    return {'name': name, 'colorIndex': colorIndex};
  }

  // Map → Object (database se nikaalne ke baad)
  factory Subject.fromMap(Map<String, Object?> map) {
    return Subject(
      id: map['id'] as int?,
      name: map['name'] as String,
      colorIndex: map['colorIndex'] as int,
    );
  }
}
