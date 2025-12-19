class ScoreModel {
  final String uid;
  final String email;
  final int moves;
  final int timeInSeconds;
  final DateTime date;

  ScoreModel({
    required this.uid,
    required this.email,
    required this.moves,
    required this.timeInSeconds,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'moves': moves,
      'time': timeInSeconds,
      'date': date.toIso8601String(),
    };
  }

  // Konversi dari Map Firestore ke Object Dart
  factory ScoreModel.fromMap(Map<String, dynamic> map) {
    return ScoreModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? 'Unknown',
      moves: map['moves'] ?? 0,
      timeInSeconds: map['time'] ?? 0,
      date: DateTime.parse(map['date']),
    );
  }
}
