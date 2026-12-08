import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final AudioPlayer _effects = AudioPlayer();
  bool enabled = true;
  DateTime _lastImpact = DateTime.fromMillisecondsSinceEpoch(0);
  void play(String name) {
    if (!enabled) return;
    if (name == 'tap') {
      final now = DateTime.now();
      if (now.difference(_lastImpact).inMilliseconds < 90) return;
      _lastImpact = now;
    }
    unawaited(
      _effects
          .play(
            AssetSource('audio/$name.wav'),
            volume: name == 'win' ? .65 : .35,
          )
          .catchError((Object _) {}),
    );
  }

  void stop() {
    unawaited(_effects.stop());
  }

  void dispose() {
    unawaited(_effects.dispose());
  }
}
