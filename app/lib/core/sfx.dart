// Reproductor d'efectes de so propis (WAV sintetitzats a assets/sfx/).
import 'package:audioplayers/audioplayers.dart';

class Sfx {
  Sfx._();
  static final Sfx instance = Sfx._();
  final AudioPlayer _player = AudioPlayer();

  Future<void> play(String name) async {
    try {
      await _player.stop();
      await _player.play(AssetSource('sfx/$name.wav'));
    } catch (_) {
      // El so és opcional; si falla, s'ignora.
    }
  }

  Future<void> correct() => play('correct');
  Future<void> wrong() => play('wrong');
  Future<void> unlock() => play('unlock');
  Future<void> complete() => play('complete');
}