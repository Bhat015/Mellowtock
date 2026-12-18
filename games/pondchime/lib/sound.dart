import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// One warm player per sample. Four overlapping attacks fit below full scale.
class Chimes {
  Chimes() : this.withPlayers(AudioPlayer.new);

  @visibleForTesting
  Chimes.withPlayers(AudioPlayer Function() create)
    : _voices = [
        for (var pitch = 0; pitch < 8; pitch++) _Voice('$pitch', create),
        _Voice('bass', create),
        _Voice('bloom', create),
      ];

  /// Widget tests and previews can run without a native plugin.
  Chimes.silent() : _voices = const [];

  final List<_Voice> _voices;
  final _ringing = <_Voice>[];
  bool _disposed = false;

  Future<void> prepare() async {
    await Future.wait(_voices.map((voice) => voice.prepare()));
  }

  void note(int pitch, {bool downbeat = false}) {
    if (pitch < 0 || pitch >= 8) return;
    _strike(pitch);
    if (downbeat) _strike(8);
  }

  void bloom() => _strike(9);

  void _strike(int index) {
    if (_disposed || _voices.isEmpty) return;
    final voice = _voices[index];
    _ringing.remove(voice);
    if (_ringing.length == 4) _ringing.removeAt(0).silence();
    _ringing.add(voice);
    voice.strike();
  }

  void silence() {
    for (final voice in _ringing) {
      voice.silence();
    }
    _ringing.clear();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _ringing.clear();
    for (final voice in _voices) {
      voice.dispose();
    }
  }
}

class _Voice {
  _Voice(this.sample, this.create);

  final String sample;
  final AudioPlayer Function() create;
  AudioPlayer? _player;
  Future<void>? _loading;
  Future<void>? _stopping;
  Stopwatch? _wanted;
  bool _busy = false;
  bool _played = false;
  bool _disposed = false;

  Future<void> prepare() async {
    if (_disposed || _player != null) return;
    await (_loading ??= _load().whenComplete(() => _loading = null));
  }

  Future<void> _load() async {
    AudioPlayer? player;
    try {
      // SoundPool has no playback cursor. Don't poll ten players every frame.
      player = create()..positionUpdater = null;
      if (!kIsWeb) {
        await player.setAudioContext(
          AudioContext(
            android: const AudioContextAndroid(
              usageType: AndroidUsageType.game,
              audioFocus: AndroidAudioFocus.none,
            ),
          ),
        );
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      await player.setReleaseMode(ReleaseMode.stop);
      await player
          .setSourceAsset('sounds/$sample.wav')
          .timeout(const Duration(seconds: 4));
      if (!_disposed) {
        _player = player;
        return;
      }
    } catch (_) {
      // A missing device or failed decode must not block the next gesture.
    }
    if (player != null) await _release(player);
  }

  void strike() {
    _wanted = Stopwatch()..start();
    unawaited(_play());
  }

  void silence() {
    _wanted = null;
    final player = _player;
    if (_played && player != null) unawaited(_stop(player));
  }

  Future<void> _stop(AudioPlayer player) async {
    try {
      // An immediate replay must wait for an earlier mute to finish.
      await (_stopping ??= player.stop().timeout(
        const Duration(milliseconds: 300),
      ));
    } catch (_) {
      if (player == _player) _discard();
    } finally {
      _stopping = null;
    }
  }

  // Only the latest strike can wait for loading or a previous platform call.
  Future<void> _play() async {
    if (_busy) return;
    _busy = true;
    try {
      if (_player == null) await prepare();
      final player = _player;
      if (player == null) return;
      while (_wanted != null) {
        // Android low latency mode never signals completion. Stop resets it.
        if (_played) await _stop(player);
        final strike = _wanted;
        if (_player != player ||
            strike == null ||
            strike.elapsedMilliseconds > 120) {
          return;
        }
        _played = true;
        await player.resume().timeout(const Duration(milliseconds: 300));
        // A web resume can complete after a background or mute request.
        if (_wanted == null && !_disposed) await _stop(player);
        if (_wanted == strike) return;
      }
    } catch (_) {
      // Recreate only this voice on its next strike.
      _discard();
    } finally {
      _busy = false;
      if (_disposed) _discard();
    }
  }

  void _discard() {
    final player = _player;
    _player = null;
    _played = false;
    if (player != null) unawaited(_release(player));
  }

  Future<void> _release(AudioPlayer player) async {
    try {
      await player.dispose();
    } catch (_) {
      // Best effort if the audio device failed during load or playback.
    }
  }

  void dispose() {
    _disposed = true;
    if (_busy) {
      silence();
    } else {
      _discard();
    }
  }
}
