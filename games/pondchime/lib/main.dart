import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'game.dart';
import 'journal.dart';
import 'sound.dart';
import 'surface.dart';
import 'water.dart';

part 'screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  final fonts = ['Fredoka', 'DMSans'];
  LicenseRegistry.addLicense(() async* {
    for (final font in fonts) {
      final text = await rootBundle.loadString(
        'assets/fonts/$font-LICENSE.txt',
      );
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
  runApp(Pondchime(await Journal.load(), Chimes()));
}

class Pondchime extends StatelessWidget {
  const Pondchime(this.journal, this.sound, {super.key});
  final Journal journal;
  final Chimes sound;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pondchime',
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'DM Sans',
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
      ),
    ),
    home: _Game(journal, sound),
  );
}

enum _View { home, play, book, settings }

class _Game extends StatefulWidget {
  const _Game(this.journal, this.chimes);
  final Journal journal;
  final Chimes chimes;
  @override
  State<_Game> createState() => _GameState();
}

class _GameState extends State<_Game>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Journal get journal => widget.journal;
  Chimes get audio => widget.chimes;

  final clock = ValueNotifier<double>(0);
  late final Ticker ticker;
  Duration last = Duration.zero;
  _View view = _View.home;
  _View from = _View.home;
  Pond pond = campaign.first;
  List<int> route = [];
  String? message;
  int? hint;
  double? beat;
  bool playing = false;
  bool foreground = true;
  bool still = false;
  List<Pond> concert = [];
  double secondsPerNote = .62;
  Timer? midnight;

  bool get expired => daily && pond.id != dailyPond(DateTime.now()).id;
  bool get solved => beat != null;
  bool get daily => pond.id.startsWith('daily-');
  bool get motionOff =>
      journal.reduced || MediaQuery.disableAnimationsOf(context);
  int get index => campaign.indexOf(pond);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(audio.prepare());
    ticker = createTicker(tick);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    midnight?.cancel();
    ticker.dispose();
    clock.dispose();
    audio.dispose();
    journal.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (!foreground) {
      audio.silence();
      ticker.stop();
    } else {
      setState(() {});
    }
  }

  void syncClock() {
    still = motionOff;
    if (view == _View.play && expired && playing) {
      audio.silence();
      playing = false;
    }
    final activeScene = view == _View.home || (view == _View.play && !expired);
    final animate =
        foreground && activeScene && (playing || (!solved && !still));
    if (animate && !ticker.isActive) {
      last = Duration.zero;
      ticker.start();
    } else if (!animate && ticker.isActive) {
      ticker.stop();
    }
  }

  void tick(Duration elapsed) {
    final dt = min(.08, (elapsed - last).inMicroseconds / 1e6);
    last = elapsed;
    if (!foreground) return;
    if (playing && solved) {
      final b = beat!;
      final next = b + dt / secondsPerNote;
      beat = next;
      if (b.floor() != next.floor()) {
        if (concert.isNotEmpty && next >= route.length * 2) {
          advanceConcert();
          return;
        }
        final n = next.floor() % route.length;
        if (journal.sound) audio.note(pond.notes[route[n]], downbeat: n == 0);
      } else if (still) {
        return;
      }
    }
    clock.value += dt;
  }

  void startConcert() {
    final songs = campaign.where((p) => journal.song(p) != null).toList();
    if (songs.isEmpty) return;
    sail(songs.first, listen: true);
    concert = songs;
  }

  void advanceConcert() {
    if (concert.isEmpty) return;
    final i = concert.indexOf(pond) + 1;
    if (i == concert.length) {
      change(_View.book);
    } else {
      setState(() {
        pond = concert[i];
        route = journal.song(pond)!;
        perform();
      });
    }
  }

  void cycleTempo() => setState(() {
    secondsPerNote = switch (secondsPerNote) {
      .62 => .42,
      .42 => .84,
      _ => .62,
    };
  });

  void change(_View page) {
    midnight?.cancel();
    concert = [];
    audio.silence();
    setState(() {
      view = page;
      playing = false;
      beat = null;
      hint = null;
      message = null;
    });
  }

  void back() => change(view == _View.play ? from : _View.home);

  void sail(Pond p, {bool listen = false}) {
    if (view != _View.play) from = view;
    change(_View.play);
    pond = p;
    if (daily) {
      final now = DateTime.now().toUtc();
      final tomorrow = DateTime.utc(now.year, now.month, now.day + 1);
      midnight = Timer(tomorrow.difference(now), () {
        if (mounted) setState(() {});
      });
    }
    final song = listen ? journal.song(p) : null;
    route = song ?? journal.draft(p);
    if (song != null) perform();
  }

  void perform() {
    beat = 0;
    playing = true;
    if (journal.sound) audio.note(pond.notes[route.first], downbeat: true);
  }

  void toggleSound() {
    journal.setSound(!journal.sound);
    if (!journal.sound) {
      audio.silence();
    } else if (!playing) {
      audio.note(3);
    }
  }

  void edit(List<int> next) {
    setState(() {
      hint = null;
      message = null;
      route = next;
    });
    journal.saveDraft(pond, route);
  }

  void choose(int i) {
    if (solved || route.lastOrNull == i || expired) return;
    final closing = route.firstOrNull == i;
    final next = closing ? route : [...route, i];
    final error = trouble(pond, next, closing: closing);
    if (error != null) {
      setState(() {
        hint = null;
        message = error;
      });
      return;
    }
    if (closing) {
      journal.saveSong(pond, route);
      setState(() {
        hint = null;
        message = null;
        if (journal.sound) audio.bloom();
        perform();
      });
    } else {
      edit(next);
      if (journal.sound) audio.note(pond.notes[i]);
    }
  }

  void suggest() {
    final next = nextHint(pond, route);
    setState(() {
      hint = next;
      message = next == null
          ? 'No way home yet. Undo one stop.'
          : route.isNotEmpty && route.first == next
          ? 'Tap your first lily to close the loop.'
          : 'Sail to the glowing lily.';
    });
  }

  void listenPause() {
    setState(() => playing = !playing);
    if (!playing) audio.silence();
  }

  void remix() {
    audio.silence();
    setState(() {
      playing = false;
      beat = null;
      hint = null;
      message = null;
      route = journal.draft(pond);
    });
  }

  void howTo() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ink,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _title('How to sail', 25),
              const SizedBox(height: 14),
              const Text(
                'Tap or drag from lily to lily. Visit at least three, then return to the first lily with the cream ring. Lift your finger whenever you like.\n\nKeep every golden firefly inside your loop. Leave the blue moths outside. Stop at every pink lotus. Avoid crossing your own trail or touching an insect.\n\nA short solution earns a pearl. Longer songs open the next pond too. Use Hint as often as you like.',
              ),
              const SizedBox(height: 18),
              _button(
                'Got it',
                Icons.check_rounded,
                () => Navigator.pop(ctx),
                bright: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: journal,
    builder: (context, _) {
      syncClock();
      return PopScope(
        canPop: view == _View.home,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) back();
        },
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/art/pond.webp',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
              if (view == _View.play)
                ColoredBox(
                  color: const [
                    Color(0x00000000),
                    Color(0x30232479),
                    Color(0x242a6e27),
                    Color(0x3d5f194c),
                  ][pond.chapter],
                ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 570),
                    child: Column(
                      children: [
                        if (journal.failed)
                          Material(
                            color: const Color(0xff553632),
                            child: TextButton(
                              onPressed: journal.retry,
                              child: const Text(
                                'Local save unavailable. Tap to retry.',
                                style: TextStyle(color: cream),
                              ),
                            ),
                          ),
                        Expanded(
                          child: switch (view) {
                            _View.home => home(),
                            _View.play => play(),
                            _View.book => book(),
                            _View.settings => settings(),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
