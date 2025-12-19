import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import '../models/score_model.dart';
import '../services/firestore_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Top Players"),
        backgroundColor: Colors.deepOrange,
      ),
      body: StreamBuilder<List<ScoreModel>>(
        stream: FirestoreService().getLeaderboard(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final scores = snapshot.data ?? [];

          if (scores.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada skor. Jadilah yang pertama!",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            itemCount: scores.length,
            itemBuilder: (context, index) {
              final score = scores[index];
              final isTop3 = index < 3;

              return Card(
                color: isTop3
                    ? Colors.orange.withOpacity(0.2)
                    : Colors.grey[800],
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isTop3 ? Colors.amber : Colors.grey,
                    child: Text(
                      "#${index + 1}",
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    score.email.split('@')[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    DateFormat('dd MMM HH:mm').format(score.date),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${score.moves} Moves",
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${score.timeInSeconds}s",
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
