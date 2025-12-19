import 'dart:async';
import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../services/sound_service.dart';

class GameProvider with ChangeNotifier {
  List<GameCard> _cards = [];
  int _moves = 0;
  int _secondsElapsed = 0;
  Timer? _timer;
  bool _isProcessing = false;

  final List<IconData> _availableIcons = [
    Icons.flash_on,
    Icons.star,
    Icons.favorite,
    Icons.air,
    Icons.water_drop,
    Icons.local_fire_department,
    Icons.eco,
    Icons.pets,
  ];

  List<GameCard> get cards => _cards;
  int get moves => _moves;
  int get secondsElapsed => _secondsElapsed;
  bool get isGameOver =>
      _cards.isNotEmpty &&
      _cards.every((card) => card.state == CardState.matched);

  void startGame() {
    _moves = 0;
    _secondsElapsed = 0;
    _cards = [];
    _cancelTimer();
    _startTimer();

    List<IconData> selectedIcons = _availableIcons.take(6).toList();
    List<GameCard> deck = [];

    for (int i = 0; i < selectedIcons.length; i++) {
      deck.add(GameCard(id: i, icon: selectedIcons[i]));
      deck.add(GameCard(id: i, icon: selectedIcons[i]));
    }

    deck.shuffle();
    _cards = deck;

    notifyListeners();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsElapsed++;
      notifyListeners();
    });
  }

  void _cancelTimer() {
    _timer?.cancel();
  }

  Future<void> flipCard(int index) async {
    if (_isProcessing || _cards[index].state != CardState.hidden) return;

    SoundService().playFlip();

    _cards[index].state = CardState.visible;
    notifyListeners();

    List<int> visibleCardIndices = [];
    for (int i = 0; i < _cards.length; i++) {
      if (_cards[i].state == CardState.visible) {
        visibleCardIndices.add(i);
      }
    }

    if (visibleCardIndices.length == 2) {
      _isProcessing = true;
      _moves++;
      notifyListeners();

      int idx1 = visibleCardIndices[0];
      int idx2 = visibleCardIndices[1];

      if (_cards[idx1].id == _cards[idx2].id) {
        // MATCH!
        _cards[idx1].state = CardState.matched;
        _cards[idx2].state = CardState.matched;
        _isProcessing = false;

        if (isGameOver) {
          _cancelTimer();
        }
      } else {
        await Future.delayed(const Duration(milliseconds: 1000));
        _cards[idx1].state = CardState.hidden;
        _cards[idx2].state = CardState.hidden;
        _isProcessing = false;
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }
}
