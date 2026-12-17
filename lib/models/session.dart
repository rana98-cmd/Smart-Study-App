class Session {
  final int? id;
  final int subjectId; // ye session kis subject ka hai
  final int minutes;
  final String date; // kab hua, text ki shakal mein

  // Focus Guard: student ne session ke dauran kitni dafa app chhodi
  final int distractions;

  // Ye dono table mein nahi hain, JOIN query se aate hain (History ke liye)
  final String? subjectName;
  final int? colorIndex;

  Session({
    this.id,
    required this.subjectId,
    required this.minutes,
    required this.date,
    this.distractions = 0,
    this.subjectName,
    this.colorIndex,
  });

  DateTime get dateTime => DateTime.parse(date);

  // Focus score: 100% se shuru, har distraction pe 20% kam
  int get focusScore {
    final score = 100 - distractions * 20;
    return score < 0 ? 0 : score;
  }

  Map<String, Object?> toMap() {
    return {
      'subjectId': subjectId,
      'minutes': minutes,
      'date': date,
      'distractions': distractions,
    };
  }

  factory Session.fromMap(Map<String, Object?> map) {
    return Session(
      id: map['id'] as int?,
      subjectId: map['subjectId'] as int,
      minutes: map['minutes'] as int,
      date: map['date'] as String,
      distractions: (map['distractions'] as int?) ?? 0,
      subjectName: map['subjectName'] as String?,
      colorIndex: map['colorIndex'] as int?,
    );
  }
}
