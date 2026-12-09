import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';

GameLevel fixture({
  List<Part> parts = const [],
  List<SwitchZone> switches = const [],
  List<Checkpoint> checkpoints = const [],
  List<String> required = const [],
  Vec2 velocity = Vec2.zero,
}) => GameLevel(
  id: 0,
  title: 'Mechanism fixture',
  subtitle: '',
  source: const Vec2(200, 100),
  sourceVelocity: velocity,
  goal: const RectBounds(166, 430, 68, 34),
  fixedParts: parts,
  switches: switches,
  checkpoints: checkpoints,
  requiredCheckpointIds: required,
  gadgets: const [],
  sockets: const [],
  initialPlacements: const [],
  solution: const [],
);

Simulation finish(GameLevel level, [double dt = 1 / 60]) {
  final sim = Simulation(level, []);
  for (var i = 0; i < 4000 && !sim.finished; i++) {
    sim.advance(dt);
  }
  return sim;
}

void main() {
  test('bounce pad returns impact energy without a spring impulse', () {
    Simulation hit(PartKind kind) {
      final sim = Simulation(
        fixture(
          velocity: const Vec2(0, 200),
          parts: [
            Part(
              id: 'surface',
              kind: kind,
              position: const Vec2(200, 160),
              length: 180,
            ),
          ],
        ),
        [],
      );
      while (sim.impactCount == 0 && !sim.finished) {
        sim.advance(1 / 120);
      }
      return sim;
    }

    final ramp = hit(PartKind.ramp), bumper = hit(PartKind.bumper);
    expect(bumper.ballVelocity.y, lessThan(ramp.ballVelocity.y - 100));
    expect(bumper.ballVelocity.length, lessThan(bumper.impacts.single.speed));
  });

  test('belt drives only a biscuit touching its physical surface', () {
    final level = fixture(
      parts: const [
        Part(
          id: 'belt',
          kind: PartKind.belt,
          position: Vec2(200, 190),
          length: 200,
          strength: 125,
        ),
      ],
    );
    final sim = Simulation(level, []);
    for (var i = 0; i < 15; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.ballPosition.x, 200);
    for (var i = 0; i < 180; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.touchedParts, contains('belt'));
    expect(sim.ballPosition.x, greaterThan(230));
    expect(sim.ballVelocity.x, lessThanOrEqualTo(125));
  });

  const gate = Part(
    id: 'door',
    kind: PartKind.gate,
    position: Vec2(200, 260),
    length: 220,
    switchId: 'button',
  );
  test(
    'a contact switch opens its gate; an untouched switch leaves it solid',
    () {
      final open = finish(
        fixture(
          parts: [gate],
          switches: const [SwitchZone(id: 'button', position: Vec2(200, 160))],
        ),
      );
      final shut = finish(
        fixture(
          parts: [gate],
          switches: const [SwitchZone(id: 'button', position: Vec2(70, 160))],
        ),
      );
      expect(open.status, SimulationStatus.won);
      expect(open.triggeredSwitches, contains('button'));
      expect(open.isPartActive(gate), isFalse);
      expect(shut.status, SimulationStatus.lost);
      expect(shut.touchedParts, contains('door'));
      expect(shut.isPartActive(gate), isTrue);
    },
  );

  test('delayed relay is deterministic and cannot open before its delay', () {
    final level = fixture(
      parts: [gate],
      switches: const [
        SwitchZone(id: 'button', position: Vec2(200, 150), delay: 1.0),
      ],
    );
    final sim = Simulation(level, []);
    while (!sim.triggeredSwitches.contains('button')) {
      sim.advance(1 / 120);
    }
    expect(sim.switchProgress('button'), 0);
    for (var i = 0; i < 60; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.switchProgress('button'), closeTo(.5, 1e-8));
    expect(sim.isPartActive(gate), isTrue);
    for (var i = 0; i < 61; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.isPartActive(gate), isFalse);
    final at30 = finish(level, 1 / 30), at120 = finish(level, 1 / 120);
    expect(at30.status, SimulationStatus.won);
    expect(at30.elapsed, at120.elapsed);
    expect(at30.ballPosition.x, at120.ballPosition.x);
  });

  test('a linked fan stays off until its switch is touched', () {
    const fan = Part(
      id: 'fan',
      kind: PartKind.fan,
      position: Vec2(100, 160),
      strength: 700,
      switchId: 'button',
    );
    final sim = Simulation(
      fixture(
        parts: [fan],
        switches: const [
          SwitchZone(id: 'button', position: Vec2(200, 185), radius: 8),
        ],
      ),
      [],
    );
    expect(sim.isPartActive(fan), isFalse);
    while (!sim.triggeredSwitches.contains('button')) {
      expect(sim.ballPosition.x, 200);
      sim.advance(1 / 120);
    }
    expect(sim.isPartActive(fan), isTrue);
    for (var i = 0; i < 8; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.ballPosition.x, greaterThan(200));
  });

  test(
    'delivery rings are real swept contacts and missing one prevents a win',
    () {
      final hit = finish(
        fixture(
          checkpoints: const [Checkpoint(id: 'ring', position: Vec2(200, 210))],
          required: ['ring'],
        ),
      );
      final miss = finish(
        fixture(
          checkpoints: const [Checkpoint(id: 'ring', position: Vec2(80, 210))],
          required: ['ring'],
        ),
      );
      expect(hit.status, SimulationStatus.won);
      expect(hit.collectedCheckpoints, contains('ring'));
      expect(miss.status, SimulationStatus.lost);
      expect(miss.failReason, contains('marked delivery ring'));
    },
  );

  test('mastery uses actual contacts and never grants before delivery', () {
    final level = fixture(
      checkpoints: const [Checkpoint(id: 'route', position: Vec2(200, 220))],
    );
    final sim = Simulation(level, []);
    const goal = MasteryGoal(
      id: 'remix',
      title: 'Ring route',
      description: 'Visit the ring.',
      solution: [],
      requiredCheckpointIds: ['route'],
    );
    expect(sim.meets(goal), isFalse);
    while (!sim.finished) {
      sim.advance(1 / 60);
    }
    expect(sim.meets(goal), isTrue);
    const other = MasteryGoal(
      id: 'remix',
      title: 'Other route',
      description: 'Visit another ring.',
      solution: [],
      requiredCheckpointIds: ['missing'],
    );
    expect(sim.meets(other), isFalse);
  });
}
