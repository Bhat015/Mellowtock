import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../game/game.dart';
import '../services/game_store.dart';
import '../services/monetization/monetization_controller.dart';
import '../services/monetization/audience.dart';
import 'contraption_painter.dart';
import 'game_screen.dart';
import 'grown_up_gate.dart';
import 'theme.dart';
import 'world_style.dart';

class HomeScreen extends StatefulWidget {
  final GameStore store;
  final MonetizationController monetization;
  const HomeScreen({
    super.key,
    required this.store,
    required this.monetization,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int? _selectedWorld;
  Timer? _dayRefresh;
  ModalRoute<dynamic>? _settingsRoute;
  bool _adultActionBusy = false;
  bool _agePromptDismissed = false;
  bool get _interactionBusy =>
      _adultActionBusy || widget.monetization.consentUiBusy;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restoreConsentSurface();
    _dayRefresh = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    _dayRefresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
      _restoreConsentSurface();
    } else {
      widget.monetization.setConsentSurface(ConsentSurface.hidden);
    }
  }

  void _restoreConsentSurface() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _adultActionBusy) return;
      if (WidgetsBinding.instance.lifecycleState != null &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        widget.monetization.setConsentSurface(ConsentSurface.hidden);
        return;
      }
      final surface = _settingsRoute?.isCurrent == true
          ? ConsentSurface.settings
          : ModalRoute.of(context)?.isCurrent == true
          ? ConsentSurface.home
          : ConsentSurface.hidden;
      widget.monetization.setConsentSurface(surface);
    });
  }

  Future<void> openLevel(int index) async {
    if (_interactionBusy) return;
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          initialIndex: index,
          store: widget.store,
          monetization: widget.monetization,
        ),
      ),
    );
    _restoreConsentSurface();
  }

  Future<void> openDaily(DailyChallenge challenge) async {
    if (_interactionBusy) return;
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          initialIndex: 0,
          store: widget.store,
          monetization: widget.monetization,
          daily: true,
          dailyChallenge: challenge,
        ),
      ),
    );
    _restoreConsentSurface();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.store, widget.monetization]),
    builder: (context, _) {
      final store = widget.store;
      final theme = Theme.of(context).textTheme;
      final worldIndex = _selectedWorld ?? levels[store.nextIndex].worldIndex;
      final world = WorldStyle.forIndex(worldIndex);
      final challenge = store.dailyChallenge;
      final worldLevels = levels
          .asMap()
          .entries
          .where((entry) => entry.value.worldIndex == worldIndex)
          .toList();
      final progress = store.worldProgress(worldIndex);
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: CustomScrollView(
                slivers: [
                  if (store.lastSaveError != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SoftPanel(
                          color: const Color(0xFFFFE6D9),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(store.lastSaveError!),
                              TextButton(
                                onPressed: store.retryPendingSaves,
                                child: const Text('Try saving again'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 12, 0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'POCKET MAYHEM',
                              style: TextStyle(
                                letterSpacing: 2.2,
                                fontWeight: FontWeight.w800,
                                color: MayhemColors.teal,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Biscuit collection',
                            onPressed: _interactionBusy ? null : _collection,
                            icon: const Icon(Icons.cookie_outlined),
                          ),
                          IconButton(
                            tooltip: 'Settings',
                            onPressed: _interactionBusy
                                ? null
                                : () => _settings(context),
                            icon: const Icon(Icons.tune_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Little ideas.\nBig reactions.',
                            style: theme.displayLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Make something wonderfully unnecessary.',
                            style: theme.bodyLarge?.copyWith(
                              color: MayhemColors.muted,
                            ),
                          ),
                          const SizedBox(height: 18),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(26),
                            child: Image.asset(
                              'assets/images/workshop_hero.png',
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              alignment: Alignment.centerRight,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _interactionBusy
                                  ? null
                                  : () => openLevel(store.nextIndex),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(
                                store.completed == 0
                                    ? 'Let’s make a little mayhem'
                                    : store.completed == levels.length
                                    ? 'Revisit a little masterpiece'
                                    : 'Continue tinkering',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Text(
                              '${store.completed} / ${levels.length} deliveries · No rush. No lives to lose.',
                              style: theme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.monetization.adsConfigured &&
                      widget.monetization.needsAgeChoice &&
                      !_agePromptDismissed)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                        child: SoftPanel(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Who is playing?', style: theme.titleLarge),
                              const SizedBox(height: 8),
                              const Text(
                                'You can choose an age group or keep playing without choosing. This is saved only on this device.',
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  TextButton(
                                    onPressed: _interactionBusy
                                        ? null
                                        : _chooseAgeGroup,
                                    child: const Text('Choose age group'),
                                  ),
                                  TextButton(
                                    onPressed: _interactionBusy
                                        ? null
                                        : () => setState(
                                            () => _agePromptDismissed = true,
                                          ),
                                    child: const Text('Not now'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (challenge != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                        child: SoftPanel(
                          color: const Color(0xFFEAF2E9),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.wb_sunny_outlined,
                                    color: MayhemColors.teal,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'A little challenge for today',
                                      style: theme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                challenge.level.title,
                                style: theme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                store.dailyComplete
                                    ? 'Delivered today. Revisit it for another route.'
                                    : 'A separate daily puzzle. Yours to play offline.',
                                style: theme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  FilledButton.tonalIcon(
                                    onPressed: _interactionBusy
                                        ? null
                                        : () => openDaily(challenge),
                                    icon: Icon(
                                      store.dailyComplete
                                          ? Icons.replay_rounded
                                          : Icons.play_arrow_rounded,
                                    ),
                                    label: Text(
                                      store.dailyComplete
                                          ? 'Play again'
                                          : 'Play today',
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _interactionBusy
                                        ? null
                                        : _dailyArchive,
                                    child: const Text('Recent challenges'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Six places to get carried away',
                            style: theme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Deliver 18 biscuits in a world to open the next. Stay for the extra routes.',
                            style: theme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final count = constraints.maxWidth > 650 ? 3 : 2;
                              final width =
                                  (constraints.maxWidth - (count - 1) * 12) /
                                  count;
                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: List.generate(
                                  WorldStyle.all.length,
                                  (i) => SizedBox(
                                    width: width,
                                    child: _worldCard(i, i == worldIndex),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${(worldIndex + 1).toString().padLeft(2, '0')} / ${world.name}',
                                  style: theme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${progress.completed} of ${progress.available} deliveries · ${progress.masteryCount} mastery badges',
                                  style: theme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(world.icon, color: world.accent),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) => SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: constraints.crossAxisExtent > 700
                              ? 6
                              : 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent:
                              122 +
                              (MediaQuery.textScalerOf(context).scale(1) - 1) *
                                  64,
                        ),
                        delegate: SliverChildBuilderDelegate((context, cell) {
                          final index = worldLevels[cell].key;
                          final level = worldLevels[cell].value;
                          final unlocked = store.isUnlocked(index);
                          return Semantics(
                            label:
                                'Puzzle ${level.id}, ${level.title}, ${unlocked ? '${store.badgeCount(level.id)} badges' : 'locked'}',
                            button: true,
                            child: Material(
                              color: unlocked
                                  ? MayhemColors.paper
                                  : const Color(0xFFF1ECE1),
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: unlocked && !_interactionBusy
                                    ? () => openLevel(index)
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color:
                                          unlocked && index == store.nextIndex
                                          ? world.accent
                                          : MayhemColors.line,
                                      width:
                                          unlocked && index == store.nextIndex
                                          ? 1.8
                                          : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      unlocked
                                          ? Text(
                                              '${level.id}'.padLeft(2, '0'),
                                              style: theme.headlineMedium,
                                            )
                                          : const Icon(
                                              Icons.lock_outline_rounded,
                                              size: 24,
                                              color: MayhemColors.muted,
                                            ),
                                      const SizedBox(height: 4),
                                      Text(
                                        level.title,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.bodySmall?.copyWith(
                                          color: MayhemColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            store.isCompleted(level.id)
                                                ? Icons.check_circle_rounded
                                                : Icons.radio_button_unchecked,
                                            size: 15,
                                            color: store.isCompleted(level.id)
                                                ? MayhemColors.teal
                                                : MayhemColors.line,
                                          ),
                                          if (level.craftGoal != null) ...[
                                            const SizedBox(width: 5),
                                            Icon(
                                              Icons.build_circle_outlined,
                                              size: 16,
                                              color:
                                                  store.craftComplete(level.id)
                                                  ? MayhemColors.gold
                                                  : MayhemColors.line,
                                            ),
                                          ],
                                          if (level.remixGoal != null) ...[
                                            const SizedBox(width: 5),
                                            Icon(
                                              Icons.alt_route_rounded,
                                              size: 16,
                                              color:
                                                  store.remixComplete(level.id)
                                                  ? MayhemColors.coral
                                                  : MayhemColors.line,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }, childCount: worldLevels.length),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: MayhemColors.coral,
                            size: 20,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'A little tinkering goes a long way.',
                            style: theme.bodySmall,
                          ),
                          TextButton(
                            onPressed: _interactionBusy
                                ? null
                                : () => _openUrl('https://mellowtock.web.app'),
                            child: const Text('Made by MellowtockGames'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _worldCard(int i, bool selected) {
    final world = WorldStyle.all[i];
    final progress = widget.store.worldProgress(i);
    return Semantics(
      button: true,
      selected: selected,
      label: '${world.name}, ${progress.unlocked ? 'open' : 'locked'}',
      child: Material(
        color: world.paper,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _interactionBusy
              ? null
              : () => setState(() => _selectedWorld = i),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? world.accent : MayhemColors.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: SizedBox(
                    height: 88,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: WorldScenery(i),
                      child: Center(
                        child: Icon(
                          progress.unlocked
                              ? world.icon
                              : Icons.lock_outline_rounded,
                          color: world.accent,
                          size: 34,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        world.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progress.unlocked
                            ? '${progress.completed} / ${progress.available} delivered'
                            : '18 deliveries in world $i',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress.available == 0
                              ? 0
                              : progress.completed / progress.available,
                          minHeight: 4,
                          color: world.accent,
                          backgroundColor: world.wash,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sheet(Widget Function(BuildContext) builder) async {
    if (_interactionBusy) return;
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
            child: builder(context),
          ),
        ),
      ),
    );
    _restoreConsentSurface();
  }

  void _dailyArchive() => _sheet(
    (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Little challenges, at your pace',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'A rotating collection of 30 puzzles, with the past seven days always within reach. No streak to lose. The schedule uses UTC.',
        ),
        const SizedBox(height: 16),
        for (final challenge in widget.store.dailyArchive(days: 7))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.wb_sunny_outlined),
            title: Text(challenge.level.title),
            subtitle: Text(challenge.date.toIso8601String().substring(0, 10)),
            trailing: const Icon(Icons.play_arrow_rounded),
            onTap: () {
              Navigator.pop(context);
              openDaily(challenge);
            },
          ),
      ],
    ),
  );
  void _collection() => _sheet(
    (context) => ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The biscuit tin',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'A little colour for your next adventure. Earn styles by playing; every style rolls exactly the same.',
          ),
          const SizedBox(height: 16),
          for (final cosmetic in widget.store.cosmetics)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                width: 42,
                height: 42,
                child: CustomPaint(
                  painter: _BiscuitSwatch(Color(cosmetic.biscuitColor)),
                ),
              ),
              title: Text(cosmetic.name),
              subtitle: Text(cosmetic.description),
              trailing: Icon(
                !cosmetic.unlocked
                    ? Icons.lock_outline_rounded
                    : widget.store.selectedCosmetic.id == cosmetic.id
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: cosmetic.unlocked
                    ? MayhemColors.teal
                    : MayhemColors.muted,
              ),
              onTap: cosmetic.unlocked
                  ? () => widget.store.selectCosmetic(cosmetic.id)
                  : null,
            ),
        ],
      ),
    ),
  );

  Future<void> _adultAction(Future<void> Function() action) async {
    if (_interactionBusy) return;
    setState(() => _adultActionBusy = true);
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    try {
      if (await confirmGrownUp(context) && mounted) await action();
    } finally {
      if (mounted) {
        setState(() => _adultActionBusy = false);
        _restoreConsentSurface();
      }
    }
  }

  Future<void> _chooseAgeGroup() async {
    if (_interactionBusy) return;
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    final choice = await showDialog<_AgeSelection>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Who is playing?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Choose an age group. You can change this in Settings. No birthday is needed.',
              ),
              const SizedBox(height: 12),
              for (final band in AudienceAgeBand.values)
                TextButton(
                  onPressed: () => Navigator.pop(context, _AgeSelection(band)),
                  child: Text(band.label),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, const _AgeSelection(null)),
            child: const Text('Not now'),
          ),
        ],
      ),
    );
    if (choice != null && mounted) {
      await widget.monetization.setAgeBand(choice.band);
      if (mounted) setState(() => _agePromptDismissed = choice.band == null);
    }
    _restoreConsentSurface();
  }

  Future<void> _openUrl(String url) =>
      _adultAction(() => _launchExternalUrl(url));

  Future<void> _openPolicy(String url) async {
    if (_interactionBusy) return;
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    try {
      await _launchExternalUrl(url);
    } finally {
      _restoreConsentSurface();
    }
  }

  Future<void> _launchExternalUrl(String url) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      /* Fall through to the visible address. */
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: SelectableText('Open this address in your browser: $url'),
        ),
      );
    }
  }

  Future<void> _settings(BuildContext context) async {
    if (_interactionBusy) return;
    widget.monetization.setConsentSurface(ConsentSurface.hidden);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        _settingsRoute = ModalRoute.of(context);
        _restoreConsentSurface();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.store, widget.monetization]),
              builder: (context, _) {
                final m = widget.monetization;
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Make yourself comfortable',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Little sounds'),
                        subtitle: const Text(
                          'Clicks, pops, and happy deliveries',
                        ),
                        value: widget.store.sound,
                        onChanged: (v) => widget.store.setOption('sound', v),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Workshop music'),
                        subtitle: const Text(
                          'A soft soundtrack while you tinker',
                        ),
                        value: widget.store.music,
                        onChanged: (v) => widget.store.setOption('music', v),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Haptics'),
                        value: widget.store.haptics,
                        onChanged: (v) => widget.store.setOption('haptics', v),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Gentle motion'),
                        subtitle: const Text('Reduce decorative movement'),
                        value: widget.store.reducedMotion,
                        onChanged: (v) =>
                            widget.store.setOption('reducedMotion', v),
                      ),
                      const Divider(height: 28),
                      if (m.adsConfigured)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Age group'),
                          subtitle: Text(m.ageBand?.label ?? 'Not chosen'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: _interactionBusy ? null : _chooseAgeGroup,
                        ),
                      if (m.billingConfigured && m.adsRemoved)
                        const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.favorite_rounded,
                            color: MayhemColors.coral,
                          ),
                          title: Text('Your workshop is ad-free'),
                          subtitle: Text(
                            'Thank you for supporting Pocket Mayhem.',
                          ),
                        ),
                      if (m.billingConfigured &&
                          !m.adsRemoved &&
                          m.purchaseAvailable) ...[
                        Text(
                          'An uninterrupted little escape',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'One purchase removes all automatic ads. Every puzzle stays yours to play.',
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _interactionBusy
                              ? null
                              : () => _adultAction(m.buyRemoveAds),
                          icon: const Icon(Icons.favorite_outline),
                          label: Text('Remove ads · ${m.priceLabel ?? ''}'),
                        ),
                      ],
                      if (m.billingConfigured)
                        TextButton(
                          onPressed: _interactionBusy
                              ? null
                              : () => _adultAction(m.restorePurchases),
                          child: const Text('Restore purchases'),
                        ),
                      if (m.adsConfigured && m.privacyOptionsRequired)
                        TextButton(
                          onPressed: _interactionBusy
                              ? null
                              : m.showPrivacyOptions,
                          child: const Text('Privacy choices'),
                        ),
                      if (m.statusMessage case final message?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            message,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      const Divider(height: 24),
                      Wrap(
                        spacing: 6,
                        children: [
                          TextButton(
                            onPressed: _interactionBusy
                                ? null
                                : () => _openPolicy(
                                    'https://mellowtock.web.app/privacy',
                                  ),
                            child: const Text('Privacy policy'),
                          ),
                          TextButton(
                            onPressed: _interactionBusy
                                ? null
                                : () => _openPolicy(
                                    'https://mellowtock.web.app/terms',
                                  ),
                            child: const Text('Terms'),
                          ),
                          TextButton(
                            onPressed: _interactionBusy
                                ? null
                                : () => _openUrl(
                                    'https://mellowtock.web.app/support',
                                  ),
                            child: const Text('Support'),
                          ),
                          TextButton(
                            onPressed: _interactionBusy
                                ? null
                                : () async {
                                    widget.monetization.setConsentSurface(
                                      ConsentSurface.hidden,
                                    );
                                    await Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const LicensePage(
                                          applicationName: 'Pocket Mayhem',
                                          applicationVersion: '1.0.0',
                                        ),
                                      ),
                                    );
                                    _restoreConsentSurface();
                                  },
                            child: const Text('Licences'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Progress is saved on this device. No account needed.',
                        style: TextStyle(
                          fontSize: 12,
                          color: MayhemColors.muted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
    _settingsRoute = null;
    _restoreConsentSurface();
  }
}

class _AgeSelection {
  final AudienceAgeBand? band;
  const _AgeSelection(this.band);
}

class _BiscuitSwatch extends CustomPainter {
  final Color tint;
  const _BiscuitSwatch(this.tint);
  @override
  void paint(Canvas canvas, Size size) =>
      drawBiscuit(canvas, size.center(Offset.zero), 17, .2, tint: tint);
  @override
  bool shouldRepaint(covariant _BiscuitSwatch oldDelegate) =>
      tint != oldDelegate.tint;
}
