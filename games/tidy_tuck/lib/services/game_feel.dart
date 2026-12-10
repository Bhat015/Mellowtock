import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'progress.dart';

/// Sounds and vibration, each behind its own switch.
class GameFeel {
  GameFeel(this._progress);

  final Progress _progress;
  // Players are created in [init], so tests and headless tools stay silent.
  List<AudioPlayer>? _pool;
  AudioPlayer? _music;
  final _random = math.Random();
  int _next = 0;
  bool _musicPlaying = false;
  bool _disposed = false;
  bool _foreground = true;
  Future<void> _musicQueue = Future<void>.value();
  final Map<String, DateTime> _last = {};

  static const _volumes = {
    'pick': .45,
    'drop_s': .6,
    'drop_m': .6,
    'drop_l': .65,
    'turn': .4,
    'back': .4,
    'nope': .4,
    'hint': .5,
    'chime': .6,
    'lid': .7,
    'star': .5,
    'tap': .35,
    'pair': .45,
  };

  Future<void> init() async {
    final pool = _pool = [for (var i = 0; i < 4; i++) AudioPlayer()];
    _music = AudioPlayer();
    for (final p in pool) {
      await p.setPlayerMode(PlayerMode.lowLatency).catchError((Object _) {});
      await p.setReleaseMode(ReleaseMode.stop).catchError((Object _) {});
    }
    await AudioCache.instance.loadAll([for (final n in _volumes.keys) 'audio/$n.wav']).catchError((Object _) => <Uri>[]);
  }

  void play(String name, {double? pitch}) {
    final pool = _pool;
    if (pool == null || _disposed || !_progress.sound || !_foreground) return;
    final now = DateTime.now();
    final last = _last[name];
    if (last != null && now.difference(last).inMilliseconds < 60) return;
    _last[name] = now;
    final player = pool[_next];
    _next = (_next + 1) % pool.length;
    final rate = pitch ?? (0.96 + _random.nextDouble() * 0.08);
    unawaited(() async {
      try {
        await player.stop();
        await player.setPlaybackRate(rate);
        await player.play(AssetSource('audio/$name.wav'), volume: _volumes[name] ?? .5);
      } on Object {
        // Sound is decoration; never let it interrupt play.
      }
    }());
  }

  /// Drop sound by item size: small things click, big things thock.
  void drop(int cells) => play(cells <= 1 ? 'drop_s' : cells <= 3 ? 'drop_m' : 'drop_l');

  void haptic(HapticKind kind) {
    if (!_progress.haptics) return;
    switch (kind) {
      case HapticKind.pick:
        HapticFeedback.selectionClick();
      case HapticKind.place:
        HapticFeedback.lightImpact();
      case HapticKind.nope:
        HapticFeedback.selectionClick();
      case HapticKind.finish:
        HapticFeedback.mediumImpact();
    }
  }

  void setForeground(bool value) {
    _foreground = value;
    syncMusic();
  }

  /// Starts or stops the background loop to match settings and app state.
  void syncMusic() {
    final music = _music;
    if (music == null) return;
    final want = !_disposed && _foreground && _progress.music;
    if (want == _musicPlaying) return;
    _musicPlaying = want;
    _musicQueue = _musicQueue.then((_) async {
      if (_disposed) return;
      if (want) {
        await music.setReleaseMode(ReleaseMode.loop);
        await music.play(AssetSource('audio/music.wav'), volume: .22);
      } else {
        await music.pause();
      }
    }).catchError((Object _) {});
  }

  void dispose() {
    _disposed = true;
    final music = _music;
    if (music != null) unawaited(_musicQueue.whenComplete(music.dispose));
    for (final p in _pool ?? const <AudioPlayer>[]) {
      unawaited(p.dispose());
    }
  }
}

enum HapticKind { pick, place, nope, finish }
