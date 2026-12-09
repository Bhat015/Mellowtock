import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/game/game.dart';

GameLevel fixture({
  Vec2 source = const Vec2(200, 100),
  Vec2 velocity = Vec2.zero,
  List<Part> parts = const [],
  RectBounds goal = const RectBounds(350, 450, 30, 30),
}) => GameLevel(
  id: 0,
  title: 'fixture',
  subtitle: '',
  source: source,
  sourceVelocity: velocity,
  goal: goal,
  fixedParts: parts,
  gadgets: const [],
  sockets: const [],
  initialPlacements: const [],
  solution: const [],
);

void main() {
  test('gravity moves the biscuit and no collision invents a win', () {
    final sim = Simulation(fixture(), []);
    for (var i = 0; i < 60; i++) {
      sim.advance(1 / 60);
    }
    expect(sim.ballPosition.y, greaterThan(300));
    expect(sim.status, SimulationStatus.running);
    for (var i = 0; i < 600 && !sim.finished; i++) {
      sim.advance(1 / 60);
    }
    expect(sim.status, SimulationStatus.lost);
    expect(sim.failReason, isNotEmpty);
  });

  test('a fast downward biscuit cannot tunnel through a thin ramp', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(200, 130),
        velocity: const Vec2(0, 690),
        parts: const [
          Part(
            id: 'floor',
            kind: PartKind.ramp,
            position: Vec2(200, 160),
            length: 200,
          ),
        ],
      ),
      [],
    );
    for (var i = 0; i < 12; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.ballPosition.y, lessThan(160));
    expect(sim.touchedParts, contains('floor'));
    expect(sim.impactCount, greaterThan(0));
  });

  test('a tilted ramp changes horizontal velocity', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(200, 130),
        velocity: const Vec2(0, 200),
        parts: const [
          Part(
            id: 'r',
            kind: PartKind.ramp,
            position: Vec2(200, 160),
            rotation: .65,
            length: 140,
          ),
        ],
      ),
      [],
    );
    for (var i = 0; i < 30; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.ballVelocity.x, greaterThan(50));
    expect(sim.touchedParts, contains('r'));
  });

  test('a fan only pushes inside its directed air zone', () {
    const fan = Part(
      id: 'f',
      kind: PartKind.fan,
      position: Vec2(100, 150),
      strength: 700,
    );
    final inFront = Simulation(
      fixture(source: const Vec2(180, 150), parts: [fan]),
      [],
    );
    final behind = Simulation(
      fixture(source: const Vec2(60, 150), parts: [fan]),
      [],
    );
    for (var i = 0; i < 10; i++) {
      inFront.advance(1 / 120);
      behind.advance(1 / 120);
    }
    expect(inFront.ballVelocity.x, greaterThan(20));
    expect(behind.ballVelocity.x, 0);
    expect(inFront.touchedParts, contains('f'));
    expect(behind.touchedParts, isEmpty);
  });

  test('a spring supplies a bounded outward impulse on contact', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(200, 130),
        velocity: const Vec2(0, 200),
        parts: const [
          Part(
            id: 's',
            kind: PartKind.spring,
            position: Vec2(200, 160),
            length: 100,
            strength: 110,
          ),
        ],
      ),
      [],
    );
    for (var i = 0; i < 12; i++) {
      sim.advance(1 / 120);
    }
    expect(sim.ballVelocity.y, lessThan(-150));
    expect(sim.ballVelocity.length, lessThan(701));
    expect(sim.impactCount, 1);
  });

  test('background pauses cannot cause unbounded catchup', () {
    final sim = Simulation(fixture(), []);
    sim.advance(3600);
    expect(sim.elapsed, closeTo(.1, 1e-8));
    sim.advance(double.infinity);
    sim.advance(double.nan);
    sim.advance(-1);
    sim.advance(0);
    expect(sim.elapsed, closeTo(.1, 1e-8));
  });

  test(
    'a settled biscuit ends with a clear failure instead of waiting forever',
    () {
      final sim = Simulation(
        fixture(
          source: const Vec2(200, 100),
          parts: const [
            Part(
              id: 'floor',
              kind: PartKind.ramp,
              position: Vec2(200, 300),
              length: 300,
            ),
          ],
        ),
        [],
      );
      for (var i = 0; i < 2000 && !sim.finished; i++) {
        sim.advance(1 / 60);
      }
      expect(sim.status, SimulationStatus.lost);
      expect(sim.failReason, 'The biscuit got stuck.');
      expect(sim.elapsed, lessThan(6));
    },
  );

  test('finished simulations stay frozen', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(200, 95),
        velocity: const Vec2(0, 200),
        goal: const RectBounds(180, 100, 40, 30),
      ),
      [],
    );
    sim.advance(1 / 30);
    expect(sim.status, SimulationStatus.won);
    final position = sim.ballPosition;
    final time = sim.elapsed;
    sim.advance(10);
    expect(sim.ballPosition.x, position.x);
    expect(sim.ballPosition.y, position.y);
    expect(sim.elapsed, time);
  });

  test('the bowl catches a descending entry through its open top', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(200, 80),
        velocity: const Vec2(0, 200),
        goal: const RectBounds(170, 100, 60, 40),
      ),
      [],
    );
    sim.advance(.1);
    expect(sim.status, SimulationStatus.won);
    expect(sim.ballPosition.y, greaterThanOrEqualTo(100));
    expect(sim.ballPosition.x, inInclusiveRange(182, 218));
  });

  test('entering the bowl from its side collides and cannot score', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(145, 125),
        velocity: const Vec2(500, 0),
        goal: const RectBounds(180, 100, 80, 60),
      ),
      [],
    );
    sim.advance(.1);
    expect(sim.status, isNot(SimulationStatus.won));
    expect(sim.touchedParts, contains('bowl-left'));
    expect(sim.ballPosition.x, lessThan(180));
  });

  test('a biscuit launched at the underside cannot score through the base', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(220, 190),
        velocity: const Vec2(0, -500),
        goal: const RectBounds(180, 100, 80, 60),
      ),
      [],
    );
    sim.advance(.1);
    expect(sim.status, isNot(SimulationStatus.won));
    expect(sim.touchedParts, contains('bowl-base'));
    expect(sim.ballPosition.y, greaterThan(160));
  });

  test('starting inside the bowl is not a top-entry delivery', () {
    final sim = Simulation(
      fixture(
        source: const Vec2(220, 125),
        goal: const RectBounds(180, 100, 80, 60),
      ),
      [],
    );
    sim.advance(.1);
    expect(sim.status, isNot(SimulationStatus.won));
  });

  test(
    'the biscuit cannot score through an opening narrower than its diameter',
    () {
      final sim = Simulation(
        fixture(
          source: const Vec2(200, 80),
          velocity: const Vec2(0, 200),
          goal: const RectBounds(190, 100, 20, 40),
        ),
        [],
      );
      for (var i = 0; i < 60; i++) {
        sim.advance(1 / 60);
      }
      expect(sim.status, isNot(SimulationStatus.won));
    },
  );

  test('invalid, duplicate and missing placements are rejected', () {
    final level = levels[5];
    expect(() => Simulation(level, []), throwsArgumentError);
    expect(
      () => Simulation(level, [
        const Placement('ramp', 0, 0),
        const Placement('ramp2', 0, 0),
      ]),
      throwsArgumentError,
    );
    expect(
      () => Simulation(level, [
        const Placement('ramp', 0, 0),
        const Placement('ramp2', 100, 0),
      ]),
      throwsArgumentError,
    );
    expect(
      () => Simulation(level, [
        const Placement('ramp', 0, 0),
        const Placement('ramp2', 1, 100),
      ]),
      throwsArgumentError,
    );
  });
}
