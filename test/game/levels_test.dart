import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';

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

void main() {
  test('campaign has 24 unique authored boards and all three mechanics', () {
    expect(levels.length, 24);
    expect(levels.map((l) => l.id).toSet().length, levels.length);
    expect(levels.map((l) => l.title).toSet().length, levels.length);
    expect(
      levels.expand((l) => l.gadgets).map((g) => g.kind).toSet(),
      PartKind.values.toSet(),
    );
    for (final level in levels) {
      expect(level.gadgets.length, inInclusiveRange(1, 3));
      expect(level.goal.left, greaterThanOrEqualTo(0));
      expect(level.goal.right, lessThanOrEqualTo(boardWidth));
      expect(level.goal.bottom, lessThanOrEqualTo(boardHeight));
      expect(
        () => level.resolveParts(level.initialPlacements),
        returnsNormally,
      );
    }
  });

  for (final level in levels) {
    test('level ${level.id}: authored solution wins through real physics', () {
      final sim = finish(level, level.solution);
      expect(
        sim.status,
        SimulationStatus.won,
        reason: '${level.title}: ${sim.failReason} at ${sim.ballPosition}',
      );
      expect(sim.elapsed, lessThanOrEqualTo(15));
      expect(sim.elapsed, lessThanOrEqualTo(level.parTime));
      expect(level.goal.contains(sim.ballPosition), isTrue);
      for (final gadget in level.gadgets) {
        expect(
          sim.touchedParts,
          contains(gadget.id),
          reason: 'Unused gadget in ${level.title}',
        );
      }
    });
    test(
      'level ${level.id}: results do not depend on 30, 60, or 120 Hz rendering',
      () {
        final expected = finish(level, level.solution, 1 / 120);
        for (final frame in [1 / 30, 1 / 60]) {
          final sim = finish(level, level.solution, frame);
          expect(sim.status, expected.status);
          expect(sim.ballPosition.x, closeTo(expected.ballPosition.x, 1e-8));
          expect(sim.ballPosition.y, closeTo(expected.ballPosition.y, 1e-8));
          expect(sim.elapsed, closeTo(expected.elapsed, 1e-8));
        }
      },
    );
    if (level.id > 1) {
      test('level ${level.id}: initial arrangement needs a player edit', () {
        expect(
          finish(level, level.initialPlacements).status,
          SimulationStatus.lost,
        );
      });
    }
    if (level.id > 12) {
      test('level ${level.id}: each advanced gadget changes the outcome', () {
        expect(level.gadgets.length, inInclusiveRange(2, 3));
        for (final omitted in level.gadgets) {
          final placements = level.solution
              .where((p) => p.gadgetId != omitted.id)
              .toList();
          final reduced = GameLevel(
            id: level.id,
            title: level.title,
            subtitle: level.subtitle,
            source: level.source,
            sourceVelocity: level.sourceVelocity,
            goal: level.goal,
            fixedParts: level.fixedParts,
            gadgets: level.gadgets.where((g) => g.id != omitted.id).toList(),
            sockets: level.sockets,
            initialPlacements: placements,
            solution: placements,
          );
          expect(
            finish(reduced, placements).status,
            SimulationStatus.lost,
            reason: '${omitted.id} was unnecessary in ${level.title}',
          );
        }
      });
    }
  }

  test('a hint reveals one choice without changing the current placements', () {
    final level = levels.last;
    final current = [...level.initialPlacements];
    final hint = nextHint(level, current)!;
    expect(hint.gadgetId, level.solution.first.gadgetId);
    expect(
      current.first.rotationIndex,
      level.initialPlacements.first.rotationIndex,
    );
    expect(nextHint(level, level.solution), isNull);
  });
}
