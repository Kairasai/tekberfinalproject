import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _player = AudioPlayer();

  Future<void> playFlip() async {
    await _player.stop();
    await _player.play(AssetSource('audio/flip.wav'));
  }

  Future<void> playWin() async {
    await _player.stop();
    await _player.play(AssetSource('audio/win.wav'));
  }
}
