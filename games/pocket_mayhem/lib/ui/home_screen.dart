import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../game/game.dart';
import '../services/game_store.dart';
import '../services/monetization/monetization_controller.dart';
import 'contraption_painter.dart';
import 'game_screen.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _dayRefresh = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _dayRefresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  void openLevel(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          initialIndex: index,
          store: widget.store,
          monetization: widget.monetization,
        ),
      ),
    );
  }

  void openDaily(DailyChallenge challenge) {
    Navigator.of(context).push(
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
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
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
                            onPressed: _collection,
                            icon: const Icon(Icons.cookie_outlined),
                          ),
                          IconButton(
                            tooltip: 'Settings',
                            onPressed: () => _settings(context),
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
                              onPressed: () => openLevel(store.nextIndex),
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
                                    onPressed: () => openDaily(challenge),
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
                                    onPressed: _dailyArchive,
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
                                onTap: unlocked ? () => openLevel(index) : null,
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
                            onPressed: () =>
                                _openUrl('https://mellowtock.web.app'),
                            child: const Text('Made by Mellowtock Games'),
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
          onTap: () => setState(() => _selectedWorld = i),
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

  void _sheet(Widget Function(BuildContext) builder) {
    showModalBottomSheet<void>(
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

  Future<void> _openUrl(String url) async {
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

  void _settings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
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
                    if (m.adsRemoved)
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
                    if (!m.adsRemoved && m.purchaseAvailable) ...[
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
                        onPressed: m.buyRemoveAds,
                        icon: const Icon(Icons.favorite_outline),
                        label: Text('Remove ads · ${m.priceLabel ?? ''}'),
                      ),
                    ],
                    TextButton(
                      onPressed: m.restorePurchases,
                      child: const Text('Restore purchases'),
                    ),
                    if (m.privacyOptionsRequired)
                      TextButton(
                        onPressed: m.showPrivacyOptions,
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
                          onPressed: () =>
                              _openUrl('https://mellowtock.web.app/privacy'),
                          child: const Text('Privacy policy'),
                        ),
                        TextButton(
                          onPressed: () =>
                              _openUrl('https://mellowtock.web.app/terms'),
                          child: const Text('Terms'),
                        ),
                        TextButton(
                          onPressed: () =>
                              _openUrl('https://mellowtock.web.app/support'),
                          child: const Text('Support'),
                        ),
                        TextButton(
                          onPressed: () => showLicensePage(
                            context: context,
                            applicationName: 'Pocket Mayhem',
                            applicationVersion: '1.0.0',
                          ),
                          child: const Text('Licences'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Progress is saved on this device. No account needed.',
                      style: TextStyle(fontSize: 12, color: MayhemColors.muted),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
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
