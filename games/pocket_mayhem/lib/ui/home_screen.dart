import 'package:flutter/material.dart';
import '../game/game.dart';
import '../services/game_store.dart';
import '../services/monetization/monetization_controller.dart';
import 'game_screen.dart';
import 'theme.dart';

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

class _HomeScreenState extends State<HomeScreen> {
  void openLevel(int index, {bool daily = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          initialIndex: index,
          store: widget.store,
          monetization: widget.monetization,
          daily: daily,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.store, widget.monetization]),
    builder: (context, _) {
      final theme = Theme.of(context).textTheme;
      final store = widget.store;
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: MayhemColors.mint,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.cookie_outlined,
                              size: 22,
                              color: MayhemColors.ink,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'POCKET MAYHEM',
                              style: theme.labelSmall?.copyWith(
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w800,
                                color: MayhemColors.teal,
                              ),
                            ),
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
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                    sliver: SliverToBoxAdapter(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth > 760;
                          final intro = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Little ideas.\nBig reactions.',
                                style: theme.displayLarge,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'A biscuit. A few clever changes.\nAn unnecessarily brilliant machine.',
                                style: theme.bodyLarge?.copyWith(
                                  color: MayhemColors.muted,
                                ),
                              ),
                              const SizedBox(height: 24),
                              if (wide) _continueCard(store, theme),
                            ],
                          );
                          final art = ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Image.asset(
                              'assets/images/workshop_hero.png',
                              height: wide ? 330 : 260,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              alignment: Alignment.centerRight,
                            ),
                          );
                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(flex: 4, child: intro),
                                const SizedBox(width: 30),
                                Expanded(flex: 6, child: art),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              intro,
                              art,
                              const SizedBox(height: 18),
                              _continueCard(store, theme),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Your little victories',
                              style: theme.titleLarge,
                            ),
                          ),
                          const Icon(
                            Icons.star_rounded,
                            color: MayhemColors.gold,
                            size: 22,
                          ),
                          const SizedBox(width: 5),
                          Text('${store.totalStars}', style: theme.titleMedium),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                    sliver: SliverToBoxAdapter(
                      child: SoftPanel(
                        color: const Color(0xFFEAF2E9),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: MayhemColors.mint,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                store.dailyComplete
                                    ? Icons.check_rounded
                                    : Icons.wb_sunny_outlined,
                                color: MayhemColors.teal,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'The daily little challenge',
                                    style: theme.titleMedium,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    store.dailyComplete
                                        ? 'Delivered today. Come back for the next one.'
                                        : 'Revisit a contraption. Find a cleaner route.',
                                    style: theme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Play daily replay',
                              onPressed: () =>
                                  openLevel(store.dailyIndex, daily: true),
                              icon: const Icon(Icons.arrow_forward_rounded),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 8),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '01  /  The Biscuit Workshop',
                                  style: theme.titleLarge,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${store.completed} of ${levels.length} contraptions delivered',
                                  style: theme.bodyMedium?.copyWith(
                                    color: MayhemColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.handyman_outlined,
                            color: MayhemColors.teal,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) => SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: constraints.crossAxisExtent > 700
                              ? 6
                              : 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent:
                              126 +
                              (MediaQuery.textScalerOf(context).scale(1) - 1) *
                                  66,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final level = levels[index];
                          final unlocked = store.isUnlocked(index);
                          final stars = store.stars[level.id] ?? 0;
                          return Semantics(
                            label:
                                'Puzzle ${index + 1}, ${level.title}, ${unlocked ? '$stars of 3 stars' : 'locked'}',
                            button: true,
                            child: Material(
                              color: unlocked
                                  ? MayhemColors.paper
                                  : const Color(0xFFF1ECE1),
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: unlocked ? () => openLevel(index) : null,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          unlocked && index == store.nextIndex
                                          ? MayhemColors.teal
                                          : MayhemColors.line,
                                      width:
                                          unlocked && index == store.nextIndex
                                          ? 1.7
                                          : 1,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      unlocked
                                          ? Text(
                                              '${index + 1}'.padLeft(2, '0'),
                                              style: theme.headlineMedium,
                                            )
                                          : const Icon(
                                              Icons.lock_outline_rounded,
                                              color: MayhemColors.muted,
                                              size: 23,
                                            ),
                                      const SizedBox(height: 6),
                                      Text(
                                        level.title,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.bodySmall?.copyWith(
                                          color: MayhemColors.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(
                                          3,
                                          (i) => Icon(
                                            i < stars
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            size: 15,
                                            color: i < stars
                                                ? MayhemColors.gold
                                                : MayhemColors.line,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }, childCount: levels.length),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 20,
                            color: MayhemColors.coral,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'A little tinkering goes a long way.',
                            style: theme.bodySmall,
                          ),
                          Text(
                            'POCKET MAYHEM',
                            style: theme.bodySmall?.copyWith(
                              letterSpacing: 2,
                              fontSize: 10,
                              color: MayhemColors.teal,
                            ),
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

  Widget _continueCard(GameStore store, TextTheme theme) => Row(
    children: [
      Expanded(
        child: FilledButton.icon(
          onPressed: () => openLevel(store.nextIndex),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(
            store.completed == 0
                ? 'Let’s make a little mayhem'
                : 'Continue tinkering',
          ),
        ),
      ),
    ],
  );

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
