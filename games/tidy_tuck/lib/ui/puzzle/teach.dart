import 'package:flutter/material.dart';

import '../../game/game.dart';
import '../../services/app_services.dart';
import '../palette.dart';
import '../widgets/common.dart';
import 'piece_view.dart';

/// The card that introduces a room's new idea on its first box.
Future<void> showTeachCard(BuildContext context, {required String key, required RoomDef room, bool reducedMotion = false}) {
  final style = styleForRoom(room.index);
  final (List<String> items, int zone) = switch (key) {
    'turn' => (['spatula', 'cookie'], 0),
    'fixed' => (['ruler'], 0),
    'upright' => (['juice_box', 'bottle'], 0),
    'shapes' => (['button', 'spool', 'yarn'], 0),
    'pairs' => (['duck', 'duckling'], 0),
    'zones' => (['hammer'], 2),
    'mix' => (['sock_left', 'sock_right'], 0),
    _ => (['watermelon', 'strawberry'], 0),
  };
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      backgroundColor: TT.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                room.name.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: style.accent, letterSpacing: 1.4),
              ),
              const SizedBox(height: 6),
              Text(room.teachTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                decoration: BoxDecoration(
                  color: style.felt,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: style.frame, width: 5),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final kind in items) ...[
                        PieceArt(
                          kind: kind,
                          cell: 44,
                          zone: zone,
                          pinned: key == 'fixed',
                          pairColor: key == 'pairs' || key == 'mix' ? pairColors.first : null,
                        ),
                        if (kind != items.last) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(room.teachText, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 18),
              PillButton(
                label: "Let's tidy",
                color: TT.sageDeep,
                textColor: Colors.white,
                onTap: () => Navigator.pop(context),
                expand: true,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shown when the hint jar is empty.
Future<void> showOutOfHints(BuildContext context, AppServices s) {
  s.monetization.prepareRewarded();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: TT.card,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: ListenableBuilder(
          listenable: s.monetization,
          builder: (context, _) {
            final m = s.monetization;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TuckView(pose: TuckPose.sleep, size: 110),
                Text('Out of hints for now', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'You get a new hint for every 3 boxes you tuck, and your hints top back up to 3 every day.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: TT.inkSoft),
                ),
                const SizedBox(height: 18),
                if (m.rewardedConfigured && !m.adsRemoved) ...[
                  PillButton(
                    label: m.rewardedReady ? 'Watch an ad for 2 hints' : 'Ad not ready yet',
                    icon: Icons.play_circle_rounded,
                    color: TT.butter,
                    expand: true,
                    onTap: m.rewardedReady
                        ? () async {
                            final earned = await m.showRewarded();
                            // The reward never depends on this sheet still being open.
                            if (earned) {
                              s.progress.addHints(2);
                              s.feel.play('star');
                            }
                            if (earned && context.mounted) Navigator.pop(context);
                          }
                        : null,
                  ),
                  const SizedBox(height: 10),
                ],
                PillButton(
                  label: 'Keep trying',
                  color: TT.sageDeep,
                  textColor: Colors.white,
                  expand: true,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
