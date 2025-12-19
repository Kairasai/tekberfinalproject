import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card_model.dart';
import '../providers/game_provider.dart';

class CardWidget extends StatelessWidget {
  final int index;
  final GameCard card;

  const CardWidget({super.key, required this.index, required this.card});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<GameProvider>().flipCard(index);
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          final rotateAnim = Tween(begin: 3.14, end: 0.0).animate(animation);
          return AnimatedBuilder(
            animation: rotateAnim,
            child: child,
            builder: (context, widget) {
              final isUnder = (ValueKey(card.state) != widget!.key);
              final value = isUnder
                  ? 3.14 * (1 - animation.value)
                  : 3.14 * animation.value;
              return Transform(
                transform: Matrix4.rotationY(value),
                alignment: Alignment.center,
                child: widget,
              );
            },
          );
        },
        child: _buildCardContent(card),
      ),
    );
  }

  Widget _buildCardContent(GameCard card) {
    if (card.state == CardState.hidden) {
      return Container(
        key: const ValueKey(1), // Key penting untuk animasi
        decoration: BoxDecoration(
          color: Colors.deepOrange,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: const Center(
          child: Icon(Icons.question_mark, color: Colors.white, size: 32),
        ),
      );
    } else {
      return Container(
        key: const ValueKey(2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.deepOrange, width: 2),
        ),
        child: Center(
          child: Icon(
            card.icon,
            size: 40,
            color: card.state == CardState.matched
                ? Colors.green
                : Colors.deepOrange,
          ),
        ),
      );
    }
  }
}
