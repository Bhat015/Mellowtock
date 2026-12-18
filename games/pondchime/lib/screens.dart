part of 'main.dart';

const _glaze = Color(0xeb073741);
const _rim = Color(0x727fcdbe);
const _shadow = Shadow(
  color: Color(0xa4042534),
  offset: Offset(0, 3),
  blurRadius: 4,
);
const _chapters = [
  'Firefly Cove',
  'Blue Dusk',
  'Lotus Lane',
  'Midnight Garden',
];

TextStyle _display(double size, [Color color = cream]) => TextStyle(
  fontFamily: 'Fredoka',
  fontVariations: const [FontVariation('wght', 590)],
  fontSize: size,
  height: 1.12,
  color: color,
);

Widget _title(String text, double size) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(text, style: _display(size).copyWith(shadows: const [_shadow])),
);

Widget _caption(String text) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 12,
      color: mint,
      letterSpacing: 2,
      shadows: [_shadow],
    ),
  ),
);

Widget _button(
  String label,
  IconData icon,
  VoidCallback? action, {
  bool bright = false,
  bool compact = false,
}) {
  final color = bright ? const Color(0xff4b321d) : cream;
  return Opacity(
    opacity: action == null ? .56 : 1,
    child: Material(
      color: Colors.transparent,
      child: Ink(
        height: bright && !compact ? 62 : 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: bright
              ? const LinearGradient(
                  colors: [Color(0xffffe29a), Color(0xffffbe51)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : const LinearGradient(
                  colors: [Color(0xf81c6063), Color(0xfa0d4952)],
                ),
          border: Border.all(color: bright ? cream : _rim, width: 1.35),
          boxShadow: [
            BoxShadow(
              color: bright ? const Color(0xffb76d2f) : const Color(0x83032f39),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          onTap: action,
          borderRadius: BorderRadius.circular(32),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      color: bright ? color : mint,
                      size: bright ? 28 : 21,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      label,
                      style: _display(bright && !compact ? 24 : 18, color),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _round(String label, IconData icon, VoidCallback? action) => IconButton(
  tooltip: label,
  onPressed: action,
  icon: Icon(icon),
  style: IconButton.styleFrom(
    minimumSize: const Size.square(48),
    foregroundColor: cream,
    backgroundColor: _glaze,
    side: const BorderSide(color: _rim),
  ),
);

Widget _tool(String label, IconData icon, VoidCallback? action) => Expanded(
  child: TextButton(
    style: TextButton.styleFrom(
      foregroundColor: cream,
      disabledForegroundColor: const Color(0x8791c1be),
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
    ),
    onPressed: action,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  ),
);

Widget _panel(Widget child) => DecoratedBox(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(26),
    color: _glaze,
    border: Border.all(color: _rim),
  ),
  child: child,
);

Widget _row(List<Widget> children) => Row(
  children: [
    for (final (i, child) in children.indexed) ...[
      if (i != 0) const SizedBox(width: 12),
      Expanded(child: child),
    ],
  ],
);

/// Small windows keep the full control strip accessible by scrolling.
Widget _portrait(double minimum, Widget Function(double) build) =>
    LayoutBuilder(
      builder: (context, box) {
        final height = max(box.maxHeight, minimum);
        final body = SizedBox(height: height, child: build(height));
        return height > box.maxHeight
            ? SingleChildScrollView(child: body)
            : body;
      },
    );

extension _Screens on _GameState {
  Widget get soundButton => _round(
    journal.sound ? 'Mute' : 'Unmute',
    journal.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
    toggleSound,
  );

  Widget home() => _portrait(516, (h) {
    final next = journal.unlocked;
    final end = next == campaign.length;
    final first = next == 0 && journal.draft(campaign.first).isEmpty;
    final label = first
        ? 'Start sailing'
        : end
        ? 'Play a song'
        : 'Continue  ·  ${next + 1}';
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, max(16, h * .04)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              soundButton,
              _round(
                'Settings',
                Icons.settings_rounded,
                () => change(_View.settings),
              ),
            ],
          ),
          SizedBox(height: h * .025),
          Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Pondchime',
                style: _display(82).copyWith(
                  letterSpacing: -2.5,
                  shadows: const [
                    Shadow(color: Color(0xffa45a34), offset: Offset(0, 4)),
                    Shadow(
                      color: Color(0xff012831),
                      offset: Offset(0, 7),
                      blurRadius: 9,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Draw a loop. Make a song.',
              style: _display(20, mint).copyWith(shadows: const [_shadow]),
            ),
          ),
          Expanded(
            child: RepaintBoundary(
              child: ValueListenableBuilder(
                valueListenable: clock,
                builder: (context, t, _) =>
                    WaterScene(time: t, still: motionOff),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              children: [
                _button(
                  label,
                  Icons.play_arrow_rounded,
                  () => end ? change(_View.book) : sail(campaign[next]),
                  bright: true,
                ),
                const SizedBox(height: 17),
                _row([
                  _button('Daily pond', Icons.wb_twilight_rounded, () {
                    final p = dailyPond(DateTime.now());
                    sail(p, listen: journal.draft(p).isEmpty);
                  }),
                  _button(
                    'Songbook',
                    Icons.library_music_rounded,
                    () => change(_View.book),
                  ),
                ]),
              ],
            ),
          ),
          SizedBox(height: max(13, h * .034)),
          _caption('MellowtockGames'),
        ],
      ),
    );
  });

  Widget heading(String top, String name) => Row(
    children: [
      _round('Back', Icons.arrow_back_rounded, back),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              _caption(top),
              const SizedBox(height: 4),
              _title(name, 28),
            ],
          ),
        ),
      ),
      soundButton,
    ],
  );

  String get prompt {
    if (message != null) return message!;
    if (solved) {
      if (concert.isNotEmpty) return 'Your pond concert';
      if (daily) return 'Today’s tune  ·  ${route.length} notes';
      if (route.length == pond.par) {
        return 'Pearl earned  ·  ${route.length} notes';
      }
      return 'Your tune  ·  ${route.length} notes';
    }
    if (index == 0) {
      return switch (route.length) {
        0 => 'Tap a lily to play your first note.',
        1 => 'Tap or slide to the other lilies.',
        2 => 'One more lily. Circle the firefly!',
        _ => 'Tap your first lily to close the loop.',
      };
    }
    return [
      pond.flies.length == 1 ? 'Circle the firefly' : 'Circle all fireflies',
      if (pond.moths.isNotEmpty) 'leave moths out',
      if (pond.flowers.isNotEmpty) 'visit pink lotuses',
    ].join(' · ');
  }

  Widget play() => _portrait(540, (h) {
    if (expired) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _title('A new day on the pond', 26),
            const SizedBox(height: 12),
            const Text(
              'The daily pond changed at midnight UTC. Yesterday’s song has expired.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _button(
              'Today’s pond',
              Icons.wb_twilight_rounded,
              () => sail(dailyPond(DateTime.now())),
              bright: true,
            ),
            const SizedBox(height: 16),
            _button('Home', Icons.home_rounded, back),
          ],
        ),
      );
    }
    final inConcert = concert.isNotEmpty;
    final lastPond = index == campaign.length - 1;
    final hasNext = !daily && !lastPond;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 14, 12, max(12, h * .025)),
      child: Column(
        children: [
          heading(
            inConcert
                ? 'Concert  ·  ${concert.indexOf(pond) + 1} / ${concert.length}'
                : daily
                ? 'Daily pond'
                : 'Pond ${index + 1}  /  ${campaign.length}',
            pond.title,
          ),
          const SizedBox(height: 12),
          // Keep the playing surface stationary while the prompt changes.
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(60).clamp(60, 100),
            child: LayoutBuilder(
              builder: (context, box) => Center(
                child: Semantics(
                  liveRegion: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: box.maxWidth,
                      child: Text(
                        prompt,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: message != null || solved ? gold : cream,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          height: 1.28,
                          shadows: const [_shadow],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: .84,
                child: PondSurface(
                  key: ValueKey(pond.id),
                  pond: pond,
                  route: route,
                  hint: hint,
                  clock: clock,
                  beat: () => beat,
                  still: motionOff,
                  choose: choose,
                ),
              ),
            ),
          ),
          if (!solved) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 20,
              child: Center(
                child: _caption(
                  route.length >= 3
                      ? 'Return to the ring  ·  ${pond.par} for a pearl'
                      : index == 0
                      ? 'Circle the firefly'
                      : 'Pearl  ·  ${pond.par} notes',
                ),
              ),
            ),
            const SizedBox(height: 15),
            _panel(
              Row(
                children: [
                  _tool(
                    'Undo',
                    Icons.undo_rounded,
                    route.isEmpty
                        ? null
                        : () => edit(route.sublist(0, route.length - 1)),
                  ),
                  _tool(
                    'Clear',
                    Icons.refresh_rounded,
                    route.isEmpty ? null : () => edit([]),
                  ),
                  _tool('Hint', Icons.lightbulb_outline_rounded, suggest),
                  _tool('Help', Icons.help_outline_rounded, howTo),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 48,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ValueListenableBuilder(
                        valueListenable: clock,
                        builder: (context, t, _) => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final (i, p) in route.indexed)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: Container(
                                  height: 10 + pond.notes[p] * 3,
                                  width: 10,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color:
                                        i == (beat?.floor() ?? 0) % route.length
                                        ? gold
                                        : mint.withValues(alpha: .5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton.icon(
                    onPressed: cycleTempo,
                    icon: const Icon(
                      Icons.speed_rounded,
                      size: 21,
                      color: mint,
                    ),
                    label: Text(switch (secondsPerNote) {
                      .42 => 'Lively',
                      .84 => 'Slow',
                      _ => 'Gentle',
                    }, style: _display(17)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _round(
                  playing ? 'Pause' : 'Listen',
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  listenPause,
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: inConcert
                      ? _button('Stop', Icons.stop_rounded, back)
                      : _button('Remix', Icons.refresh_rounded, remix),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: inConcert
                      ? _button(
                          pond == concert.last ? 'Finish' : 'Skip',
                          Icons.skip_next_rounded,
                          advanceConcert,
                          bright: true,
                          compact: true,
                        )
                      : _button(
                          hasNext
                              ? 'Next pond'
                              : daily
                              ? 'Home'
                              : 'Songbook',
                          hasNext
                              ? Icons.arrow_forward_rounded
                              : daily
                              ? Icons.home_rounded
                              : Icons.library_music_rounded,
                          () => hasNext
                              ? sail(campaign[index + 1])
                              : change(daily ? _View.home : _View.book),
                          bright: true,
                          compact: true,
                        ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  });

  Widget book() {
    final count = campaign.where((p) => journal.song(p) != null).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: [
          heading('$count / ${campaign.length} songs', 'Songbook'),
          const SizedBox(height: 16),
          if (count > 0)
            _button(
              'Play all songs',
              Icons.queue_music_rounded,
              startConcert,
              bright: true,
              compact: true,
            )
          else
            const Text(
              'Close a loop to save your first song.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cream),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: campaign.length,
              itemBuilder: (context, i) {
                final p = campaign[i];
                final song = journal.song(p);
                final locked = i > journal.unlocked && song == null;
                return Column(
                  children: [
                    if (i % 9 == 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: _caption(_chapters[p.chapter]),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _panel(
                        ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                          enabled: !locked,
                          leading: Text(
                            (i + 1).toString().padLeft(2, '0'),
                            style: _display(19, locked ? Colors.white38 : mint),
                          ),
                          title: Text(
                            p.title,
                            style: _display(
                              20,
                              locked ? Colors.white54 : cream,
                            ),
                          ),
                          subtitle: song == null
                              ? null
                              : Text(
                                  '${song.length} notes${journal.pearl(p) ? "  ·  Pearl" : ""}',
                                  style: const TextStyle(color: gold),
                                ),
                          trailing: Icon(
                            locked
                                ? Icons.lock_outline_rounded
                                : song == null
                                ? Icons.sailing_rounded
                                : Icons.play_circle_fill_rounded,
                            color: locked ? Colors.white38 : gold,
                          ),
                          onTap: locked ? null : () => sail(p, listen: true),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget settings() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
    children: [
      heading('Pondchime', 'Settings'),
      const SizedBox(height: 30),
      _panel(
        Column(
          children: [
            SwitchListTile(
              title: const Text('Sound'),
              value: journal.sound,
              onChanged: (_) => toggleSound(),
            ),
            SwitchListTile(
              title: const Text('Reduce motion'),
              value: motionOff,
              onChanged: MediaQuery.disableAnimationsOf(context)
                  ? null
                  : journal.setReduced,
            ),
            ListTile(
              title: const Text('How to sail'),
              trailing: const Icon(Icons.help_outline_rounded),
              onTap: howTo,
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      _panel(
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Your songs\n\nThe last loop you finish at each pond replaces its song. Your best pearl stays. The daily tune changes at midnight UTC.\n\nPrivacy in this preview\n\nThis game saves progress and settings locally. There are no ads, purchases, accounts or analytics. Clearing app data removes your songs.',
          ),
        ),
      ),
      const SizedBox(height: 18),
      TextButton(
        onPressed: () =>
            showLicensePage(context: context, applicationName: 'Pondchime'),
        child: const Text('Open-source licenses'),
      ),
      const SizedBox(height: 16),
      _caption('MellowtockGames'),
    ],
  );
}
