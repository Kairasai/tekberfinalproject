import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/score_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveScore(ScoreModel scoreData) async {
    try {
      await _db.collection('scores').add(scoreData.toMap());
    } catch (e) {
      // ignore: avoid_print
      print("Error saving score: $e");
      rethrow;
    }
  }
  Stream<List<ScoreModel>> getLeaderboard() {
    return _db
        .collection('scores')
        .orderBy('moves', descending: false) 
        .orderBy('time', descending: false)
        .limit(20) // Ambil top 20 saja
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ScoreModel.fromMap(doc.data()))
            .toList());
  }
}