import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';
import 'package:pocket_mayhem/game/legacy_levels.dart' show workshopLevels;

Simulation finish(
  GameLevel level,
  List<Placement> placements, [
  double frame = 1 / 60,
]) {
  final sim = Simulation(level, placements);
  for (var i = 0; i < 4000 && !sim.finished; i++) {
    sim.advance(frame);
  }
  return sim;
}

String placementsKey(List<Placement> placements) => jsonEncode([
  for (final p in placements) [p.gadgetId, p.socketIndex, p.rotationIndex],
]);

// Content fingerprints use physical values, not titles or claimed difficulty.
String geometry(GameLevel level) => jsonEncode([
  [level.source.x, level.source.y],
  [level.sourceVelocity.x, level.sourceVelocity.y],
  [level.goal.left, level.goal.top, level.goal.width, level.goal.height],
  for (final p in level.fixedParts)
    [
      p.id,
      p.kind.name,
      p.position.x,
      p.position.y,
      p.rotation,
      p.length,
      p.strength,
      p.switchId,
    ],
  for (final g in level.gadgets)
    [g.id, g.kind.name, g.length, g.angles, g.strength, g.switchId],
  for (final s in level.sockets) [s.x, s.y],
  placementsKey(level.initialPlacements),
  placementsKey(level.solution),
]);

void main() {
  final catalog = [...levels, ...dailyLevels];
  test('six complete worlds and a separate stable 30-board daily catalog', () {
    expect(
      levels.map((l) => l.id),
      orderedEquals(List.generate(144, (i) => i + 1)),
    );
    expect(
      dailyLevels.map((l) => l.id),
      orderedEquals(List.generate(30, (i) => i + 1001)),
    );
    expect(catalog.map((l) => l.title).toSet().length, catalog.length);
    expect(catalog.map(geometry).toSet().length, catalog.length);
    for (var world = 0; world < 6; world++) {
      expect(levels.where((l) => l.worldIndex == world).length, 24);
    }
    expect(
      catalog
          .expand(
            (l) => [
              ...l.fixedParts.map((p) => p.kind),
              ...l.gadgets.map((g) => g.kind),
            ],
          )
          .toSet(),
      PartKind.values.toSet(),
    );
    for (final level in catalog) {
      expect(level.gadgets.length, inInclusiveRange(1, 3));
      expect(level.worldIndex, inInclusiveRange(0, 5));
      if (level.id < 1000) expect(level.worldIndex, (level.id - 1) ~/ 24);
      expect(level.goal.left, greaterThanOrEqualTo(0));
      expect(level.goal.right, lessThanOrEqualTo(boardWidth));
      expect(level.goal.bottom, lessThanOrEqualTo(boardHeight));
      expect(level.decision, isNotEmpty);
      expect(level.hints.length, greaterThanOrEqualTo(2));
      expect(level.hints.every((h) => h.trim().isNotEmpty), isTrue);
      final switchIds = level.switches.map((s) => s.id).toSet();
      final ringIds = level.checkpoints.map((c) => c.id).toSet();
      expect(switchIds.length, level.switches.length);
      expect(ringIds.length, level.checkpoints.length);
      for (final part in level.resolveParts(level.solution)) {
        if (part.switchId != null) expect(switchIds, contains(part.switchId));
      }
      expect(ringIds.containsAll(level.requiredCheckpointIds), isTrue);
      for (final zone in [
        ...level.switches.map((s) => s.position),
        ...level.checkpoints.map((c) => c.position),
      ]) {
        expect(
          zone.x,
          inInclusiveRange(0, boardWidth),
          reason: '${level.id} marker off board',
        );
        expect(
          zone.y,
          inInclusiveRange(0, boardHeight),
          reason: '${level.id} marker off board',
        );
      }
      expect(
        () => level.resolveParts(level.initialPlacements),
        returnsNormally,
      );
    }
  });
  test(
    'the original 24 boards retain exact geometry, controls, IDs and starts',
    () {
      for (var i = 0; i < workshopLevels.length; i++) {
        expect(levels[i].id, workshopLevels[i].id);
        expect(
          geometry(levels[i]),
          geometry(workshopLevels[i]),
          reason: 'Legacy level ${i + 1} changed',
        );
      }
    },
  );
  for (final level in catalog) {
    group('${level.id} ${level.title}', () {
      test(
        'canonical solution wins through real physics and uses its helpers',
        () {
          final sim = finish(level, level.solution);
          expect(
            sim.status,
            SimulationStatus.won,
            reason: '${sim.failReason} at ${sim.ballPosition}',
          );
          expect(sim.elapsed, lessThanOrEqualTo(15));
          expect(sim.elapsed, lessThanOrEqualTo(level.parTime));
          expect(level.goal.contains(sim.ballPosition), isTrue);
          for (final gadget in level.gadgets) {
            expect(
              sim.touchedParts,
              contains(gadget.id),
              reason: 'Unused helper ${gadget.id}',
            );
          }
          expect(
            sim.collectedCheckpoints.containsAll(level.requiredCheckpointIds),
            isTrue,
          );
        },
      );
      test('30, 60, and 120 Hz produce identical delivery and event sets', () {
        final expected = finish(level, level.solution, 1 / 120);
        for (final frame in [1 / 30, 1 / 60]) {
          final sim = finish(level, level.solution, frame);
          expect(sim.status, expected.status);
          expect(sim.ballPosition.x, closeTo(expected.ballPosition.x, 1e-8));
          expect(sim.ballPosition.y, closeTo(expected.ballPosition.y, 1e-8));
          expect(sim.elapsed, closeTo(expected.elapsed, 1e-8));
          expect(sim.touchedParts, expected.touchedParts);
          expect(sim.triggeredSwitches, expected.triggeredSwitches);
          expect(sim.collectedCheckpoints, expected.collectedCheckpoints);
        }
      });
      if (level.id > 1) {
        test('initial setup requires a player edit', () {
          expect(
            finish(level, level.initialPlacements).status,
            SimulationStatus.lost,
          );
        });
      }
      if (level.id > 12) {
        test('removing any single canonical helper prevents delivery', () {
          for (final omitted in level.gadgets) {
            final placements = level.solution
                .where((p) => p.gadgetId != omitted.id)
                .toList();
            final reduced = level.copyWith(
              gadgets: level.gadgets.where((g) => g.id != omitted.id).toList(),
              initialPlacements: placements,
              solution: placements,
            );
            expect(
              finish(reduced, placements).status,
              SimulationStatus.lost,
              reason: '${omitted.id} was unnecessary',
            );
          }
        });
      }
      if (level.id > 24) {
        test('new content cannot deliver with all helpers removed', () {
          expect(
            finish(
              level.copyWith(gadgets: [], solution: [], initialPlacements: []),
              [],
            ).status,
            SimulationStatus.lost,
          );
        });
        test('canonical route tolerates small source perturbations', () {
          for (final offset in const [
            Vec2(-1.5, 0),
            Vec2(1.5, 0),
            Vec2(0, -1.5),
            Vec2(0, 1.5),
          ]) {
            expect(
              finish(
                level.copyWith(source: level.source + offset),
                level.solution,
              ).status,
              SimulationStatus.won,
              reason: 'Source offset $offset',
            );
          }
        });
      }
      if (level.switches.isNotEmpty) {
        test(
          'each claimed relay is causally necessary for the canonical route',
          () {
            for (final removed in level.switches) {
              final reduced = level.copyWith(
                switches: level.switches
                    .where((s) => s.id != removed.id)
                    .toList(),
              );
              expect(
                finish(reduced, level.solution).status,
                SimulationStatus.lost,
                reason:
                    '${removed.id} could remain closed without changing delivery',
              );
            }
          },
        );
      }
      for (final goal in [
        level.craftGoal,
        level.remixGoal,
      ].whereType<MasteryGoal>()) {
        test(
          '${goal.id} is a distinct, robust, actually achieved objective',
          () {
            expect(goal.id, isIn(['craft', 'remix']));
            expect(finish(level, level.solution).meets(goal), isFalse);
            expect(
              placementsKey(goal.solution),
              isNot(placementsKey(level.solution)),
            );
            for (final frame in [1 / 30, 1 / 60, 1 / 120]) {
              expect(finish(level, goal.solution, frame).meets(goal), isTrue);
            }
            for (final offset in const [
              Vec2(-1.5, 0),
              Vec2(1.5, 0),
              Vec2(0, -1.5),
              Vec2(0, 1.5),
            ]) {
              expect(
                finish(
                  level.copyWith(source: level.source + offset),
                  goal.solution,
                ).meets(goal),
                isTrue,
              );
            }
          },
        );
      }
      if (level.craftGoal != null && level.remixGoal != null) {
        test('Craft and Remix require different accomplishments', () {
          expect(
            finish(level, level.craftGoal!.solution).meets(level.remixGoal!),
            isFalse,
          );
          expect(
            finish(level, level.remixGoal!.solution).meets(level.craftGoal!),
            isFalse,
          );
        });
      }
    });
  }
  test('a hint reveals one choice without changing the arrangement', () {
    for (final level in catalog.where((l) => l.id > 1)) {
      final current = [...level.initialPlacements];
      final before = placementsKey(current);
      expect(nextHint(level, current), isNotNull);
      expect(placementsKey(current), before);
      expect(nextHint(level, level.solution), isNull);
    }
  });
}
