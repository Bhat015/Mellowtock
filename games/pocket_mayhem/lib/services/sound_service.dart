import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final AudioPlayer _effects = AudioPlayer();
  final AudioPlayer _music = AudioPlayer();
  bool enabled = true;
  bool _musicWanted = false;
  bool _disposed = false;
  Future<void> _musicQueue = Future<void>.value();

  void music(bool enabled) {
    if (_disposed || enabled == _musicWanted) return;
    _musicWanted = enabled;
    _musicQueue = _musicQueue
        .then((_) async {
          if (_disposed) return;
          if (_musicWanted) {
            await _music.setReleaseMode(ReleaseMode.loop);
            await _music.play(AssetSource('audio/workshop.wav'), volume: .16);
          } else {
            await _music.pause();
          }
        })
        .catchError((Object _) {});
  }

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
    music(false);
    unawaited(_effects.stop());
  }

  void dispose() {
    _disposed = true;
    _musicWanted = false;
    unawaited(_musicQueue.whenComplete(_music.dispose));
    unawaited(_effects.dispose());
  }
}
