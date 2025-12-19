import 'package:flutter/material.dart';

enum CardState { hidden, visible, matched }

class GameCard {
  final int id;
  final IconData icon;
  CardState state;

  GameCard({
    required this.id,
    required this.icon,
    this.state = CardState.hidden,
  });
}
