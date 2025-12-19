import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/score_model.dart';
import '../services/sound_service.dart';
import '../providers/game_provider.dart';
import '../services/firestore_service.dart';
import '../widgets/card_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameProvider>().startGame();
    });
  }

  void _handleWin(GameProvider game) async {
    if (_isDialogShowing) return;
    SoundService().playWin();
    setState(() => _isDialogShowing = true);

    final user = FirebaseAuth.instance.currentUser;
    final score = ScoreModel(
      uid: user?.uid ?? 'anon',
      email: user?.email ?? 'Anonymous',
      moves: game.moves,
      timeInSeconds: game.secondsElapsed,
      date: DateTime.now(),
    );

    FirestoreService().saveScore(score);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("🎉 YOU WIN!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: Colors.amber),
            const SizedBox(height: 16),
            Text("Moves: ${game.moves}"),
            Text("Time: ${game.secondsElapsed}s"),
            const SizedBox(height: 16),
            const Text(
              "Score saved to Leaderboard!",
              style: TextStyle(color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text("Back to Menu"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isDialogShowing = false);
              context.read<GameProvider>().startGame();
            },
            child: const Text("Play Again"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Memory Match")),
      body: Consumer<GameProvider>(
        builder: (context, game, child) {
          if (game.isGameOver && !_isDialogShowing) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _handleWin(game),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _infoCard("Moves", "${game.moves}", Icons.touch_app),
                    _infoCard("Time", "${game.secondsElapsed}s", Icons.timer),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 0.8,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: game.cards.length,
                    itemBuilder: (context, index) {
                      return CardWidget(index: index, card: game.cards[index]);
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<GameProvider>().startGame();
                    setState(() => _isDialogShowing = false);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text("Restart"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepOrange.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.deepOrange, size: 20),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
