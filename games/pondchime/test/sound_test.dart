import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pondchime/sound.dart';

class _Speaker extends Fake implements AudioPlayer {
  late String path;
  int starts = 0;
  int releases = 0;
  bool sounding = false;
  bool fail = false;
  Completer<void>? loading;
  Completer<void>? starting;
  Completer<void>? stopping;

  @override
  set positionUpdater(PositionUpdater? value) => expect(value, isNull);

  @override
  Future<void> setPlayerMode(PlayerMode mode) async {
    expect(mode, PlayerMode.lowLatency);
  }

  @override
  Future<void> setAudioContext(AudioContext ctx) async {
    expect(ctx.android.audioFocus, AndroidAudioFocus.none);
  }

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {
    expect(releaseMode, ReleaseMode.stop);
  }

  @override
  Future<void> setSourceAsset(String path, {String? mimeType}) async {
    this.path = path;
    await loading?.future;
  }

  @override
  Future<void> resume() async {
    if (fail) throw StateError('unavailable');
    starts++;
    if (starting != null) await starting!.future;
    sounding = true;
  }

  @override
  Future<void> stop() async {
    if (stopping != null) await stopping!.future;
    sounding = false;
  }

  @override
  Future<void> dispose() async {
    releases++;
    sounding = false;
  }
}

void main() {
  late List<_Speaker> speakers;
  late Chimes sounds;

  setUp(() {
    speakers = [];
    sounds = Chimes.withPlayers(() {
      final speaker = _Speaker();
      speakers.add(speaker);
      return speaker;
    });
  });
  tearDown(() => sounds.dispose());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test(
    'preloads each voice once and bounds overlap, including accents',
    () async {
      await Future.wait([sounds.prepare(), sounds.prepare()]);
      expect(speakers.map((s) => s.path), [
        for (var i = 0; i < 8; i++) 'sounds/$i.wav',
        'sounds/bass.wav',
        'sounds/bloom.wav',
      ]);
      expect(speakers.every((s) => s.starts == 0), isTrue);
      sounds.note(-1, downbeat: true);
      sounds.note(8);
      sounds.note(1, downbeat: true);
      sounds.bloom();
      sounds.note(2);
      await settle();
      expect(speakers.where((s) => s.sounding), [
        speakers[1],
        speakers[2],
        speakers[8],
        speakers[9],
      ]);
      sounds.note(3);
      await settle();
      expect(speakers[1].sounding, isFalse);
      expect(speakers.where((s) => s.sounding), hasLength(4));
      sounds.silence();
      await settle();
      expect(speakers.any((s) => s.sounding), isFalse);
      sounds.note(2);
      await settle();
      expect(speakers[2].starts, 2);
      expect(speakers, hasLength(10));
    },
  );

  test(
    'a burst coalesces during load and silence cancels unplayed notes',
    () async {
      final preparing = sounds.prepare();
      final wait = Completer<void>();
      speakers[0].loading = speakers[1].loading = wait;
      sounds.note(0);
      sounds.silence();
      for (var i = 0; i < 100; i++) {
        sounds.note(1);
      }
      wait.complete();
      await preparing;
      await settle();
      expect(speakers[0].starts, 0);
      expect(speakers[1].starts, 1);
    },
  );

  test(
    'a resume completing after silence cannot leave sound playing',
    () async {
      await sounds.prepare();
      final wait = Completer<void>();
      speakers.first.starting = wait;
      sounds.note(0);
      expect(speakers.first.starts, 1);
      sounds.silence();
      wait.complete();
      await settle();
      expect(speakers.first.sounding, isFalse);
    },
  );

  test('a quick replay waits for an in-flight mute', () async {
    await sounds.prepare();
    sounds.note(0);
    await settle();
    final wait = Completer<void>();
    speakers.first.stopping = wait;
    sounds.silence();
    speakers.first.stopping = null;
    sounds.note(0);
    await settle();
    expect(speakers.first.starts, 1);
    wait.complete();
    await settle();
    expect(speakers.first.sounding, isTrue);
    expect(speakers.first.starts, 2);
  });

  test('disposing during a resume prevents a late sound', () async {
    await sounds.prepare();
    final wait = Completer<void>();
    speakers.first.starting = wait;
    sounds.note(0);
    sounds.dispose();
    wait.complete();
    await settle();
    expect(speakers.first.sounding, isFalse);
    expect(speakers.first.releases, 1);
  });

  test(
    'failed playback is isolated and retries only the failed voice',
    () async {
      await sounds.prepare();
      speakers[2].fail = true;
      sounds.note(2);
      sounds.note(3);
      await settle();
      expect(speakers[3].sounding, isTrue);
      expect(speakers[2].releases, 1);
      sounds.note(2);
      await settle();
      expect(speakers, hasLength(11));
      expect(speakers.last.path, 'sounds/2.wav');
      expect(speakers.last.sounding, isTrue);
    },
  );

  test('disposing during load releases each voice exactly once', () async {
    final preparing = sounds.prepare();
    sounds.note(3);
    sounds.dispose();
    sounds.dispose();
    await preparing;
    sounds.bloom();
    await settle();
    expect(speakers, hasLength(10));
    expect(speakers.every((s) => s.releases == 1 && s.starts == 0), isTrue);
  });
}
