// Deterministic authoring assistant: explores the discrete arrangements of
// individually specified route briefs, then writes explicit, replayable data.
// It is never used by the shipped app to generate or award a puzzle.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:pocket_mayhem/game/model.dart';
import 'package:pocket_mayhem/game/simulation.dart';

const angles = <PartKind, List<double>>{
  PartKind.ramp: [-.65, -.3, .3, .65],
  PartKind.spring: [-.3, -.12, .12, .3],
  PartKind.fan: [-1.57, -.78, 0, .78, 1.57, 3.14],
  PartKind.bumper: [-.65, -.3, .3, .65],
  PartKind.belt: [0, .22, -.22, 3.14],
};

Gadget gadget(PartKind kind, int index) => Gadget(
  id: '${kind.name}${index + 1}',
  kind: kind,
  angles: angles[kind]!,
  length: kind == PartKind.spring ? 86 : 112,
  strength: kind == PartKind.fan
      ? 700
      : kind == PartKind.belt
      ? 125
      : 70,
);
Part wall(String id, double x, double y, double length, [double angle = 0]) =>
    Part(
      id: id,
      kind: PartKind.ramp,
      position: Vec2(x, y),
      length: length,
      rotation: angle,
    );

class Draft {
  final String title, decision;
  final Vec2 source;
  final List<Vec2> sockets;
  final List<PartKind> kinds;
  final List<Part> walls;
  final double bowlY;
  final int circuit;
  final bool ring;
  const Draft(
    this.title,
    this.decision,
    this.source,
    this.sockets,
    this.kinds, {
    this.walls = const [],
    this.bowlY = 440,
    this.circuit = 0,
    this.ring = false,
  });
}

class Sample {
  final Vec2 p, v;
  final double t;
  final Set<String> touched;
  Sample(Simulation sim)
    : p = sim.ballPosition,
      v = sim.ballVelocity,
      t = sim.elapsed,
      touched = Set.of(sim.touchedParts);
}

List<Sample> trace(GameLevel level, List<Placement> placements) {
  final sim = Simulation(level, placements);
  final result = <Sample>[Sample(sim)];
  while (!sim.finished) {
    sim.advance(1 / 120);
    result.add(Sample(sim));
  }
  return result;
}

Simulation run(GameLevel level, List<Placement> placements) {
  final sim = Simulation(level, placements);
  while (!sim.finished) {
    sim.advance(1 / 60);
  }
  return sim;
}

Iterable<List<Placement>> arrangements(GameLevel level) sync* {
  Iterable<List<Placement>> build(int index, List<Placement> current) sync* {
    if (index == level.gadgets.length) {
      yield current;
      return;
    }
    final g = level.gadgets[index];
    for (var socket = 0; socket < level.sockets.length; socket++) {
      if (current.any((p) => p.socketIndex == socket)) continue;
      for (var rotation = 0; rotation < g.angles.length; rotation++) {
        yield* build(index + 1, [
          ...current,
          Placement(g.id, socket, rotation),
        ]);
      }
    }
  }

  yield* build(0, []);
}

Map<String, Object?> vec(Vec2 p) => {'x': p.x, 'y': p.y};
String playerTerms(String value) => value.replaceAll('bumper', 'bounce pad');
List<Object> placement(Placement p) => [
  p.gadgetId,
  p.socketIndex,
  p.rotationIndex,
];
Map<String, Object?> part(Part p) => {
  'id': p.id,
  'kind': p.kind.name,
  'position': vec(p.position),
  'rotation': p.rotation,
  'length': p.length,
  'strength': p.strength,
  if (p.switchId != null) 'switchId': p.switchId,
};
Map<String, Object?> objective(MasteryGoal g) => {
  'id': g.id,
  'title': g.title,
  'description': playerTerms(g.description),
  'solution': g.solution.map(placement).toList(),
  'requiredCheckpointIds': g.requiredCheckpointIds,
  'forbiddenPartIds': g.forbiddenPartIds,
  if (g.maxGadgetsUsed != null) 'maxGadgetsUsed': g.maxGadgetsUsed,
};
Map<String, Object?> encode(GameLevel l) => {
  'id': l.id,
  'title': l.title,
  'subtitle': l.subtitle,
  'worldIndex': l.worldIndex,
  'contentVersion': l.contentVersion,
  'parTime': l.parTime,
  'source': vec(l.source),
  'sourceVelocity': vec(l.sourceVelocity),
  'goal': [l.goal.left, l.goal.top, l.goal.width, l.goal.height],
  'fixedParts': l.fixedParts.map(part).toList(),
  'gadgets': l.gadgets
      .map(
        (g) => {
          'id': g.id,
          'kind': g.kind.name,
          'length': g.length,
          'angles': g.angles,
          'strength': g.strength,
          if (g.switchId != null) 'switchId': g.switchId,
        },
      )
      .toList(),
  'sockets': l.sockets.map(vec).toList(),
  'initialPlacements': l.initialPlacements.map(placement).toList(),
  'solution': l.solution.map(placement).toList(),
  'switches': l.switches
      .map(
        (s) => {
          'id': s.id,
          'position': vec(s.position),
          'radius': s.radius,
          'delay': s.delay,
        },
      )
      .toList(),
  'checkpoints': l.checkpoints
      .map((c) => {'id': c.id, 'position': vec(c.position), 'radius': c.radius})
      .toList(),
  'requiredCheckpointIds': l.requiredCheckpointIds,
  'hints': l.hints.map(playerTerms).toList(),
  'decision': l.decision,
  if (l.craftGoal != null) 'craftGoal': objective(l.craftGoal!),
  if (l.remixGoal != null) 'remixGoal': objective(l.remixGoal!),
};

GameLevel? author(Draft draft, int id) {
  final gadgets = [
    for (var i = 0; i < draft.kinds.length; i++) gadget(draft.kinds[i], i),
  ];
  final empty = GameLevel(
    id: id,
    title: draft.title,
    subtitle: draft.decision,
    worldIndex: (id - 1) ~/ 24,
    source: draft.source,
    goal: const RectBounds(500, 600, 60, 34),
    fixedParts: draft.walls,
    gadgets: gadgets,
    sockets: draft.sockets,
    initialPlacements: [],
    solution: [],
    decision: draft.decision,
  );
  var searched = 0;
  for (final solution in arrangements(empty)) {
    searched++;
    final samples = trace(empty, solution);
    for (var i = 1; i < samples.length; i++) {
      final sample = samples[i], previous = samples[i - 1];
      if (sample.p.y < draft.bowlY ||
          previous.p.y >= draft.bowlY ||
          sample.v.y <= 50 ||
          sample.p.x < 42 ||
          sample.p.x > 358 ||
          !gadgets.every((g) => sample.touched.contains(g.id)) ||
          sample.t < .65 ||
          sample.t > 8) {
        continue;
      }
      final x =
          previous.p.x +
          (sample.p.x - previous.p.x) *
              (draft.bowlY - previous.p.y) /
              (sample.p.y - previous.p.y);
      var level = empty.copyWith(
        goal: RectBounds((x - 34).clamp(2, 330), draft.bowlY, 68, 34),
        solution: solution,
        parTime: sample.t.ceilToDouble() + 1,
      );
      var sim = run(level, solution);
      if (sim.status != SimulationStatus.won ||
          !gadgets.every((g) => sim.touchedParts.contains(g.id))) {
        continue;
      }
      // Each planned helper must change the unedited canonical route.
      var essential = true;
      for (final g in gadgets) {
        final reduced = solution.where((p) => p.gadgetId != g.id).toList();
        if (run(
              level.copyWith(
                gadgets: gadgets.where((item) => item.id != g.id).toList(),
                solution: reduced,
              ),
              reduced,
            ).status ==
            SimulationStatus.won) {
          essential = false;
          break;
        }
      }
      if (!essential) continue;
      if (run(
            level.copyWith(gadgets: const [], solution: const []),
            const [],
          ).status ==
          SimulationStatus.won) {
        continue;
      }
      if (draft.circuit > 0) {
        final contactIndex = samples.indexWhere(
          (s) => s.touched.contains(gadgets.first.id),
        );
        var afterContact = math.max(contactIndex + 8, (i * .3).round());
        if (draft.circuit == 4) {
          final fans = gadgets.where((g) => g.kind == PartKind.fan);
          if (fans.isEmpty) continue;
          final fanIndex = samples.indexWhere(
            (sample) => sample.touched.contains(fans.first.id),
          );
          if (fanIndex < contactIndex + 24) continue;
          afterContact = fanIndex - 12;
        }
        final gateIndex = (i * (draft.circuit == 3 ? .60 : .78)).round();
        if (afterContact >= gateIndex - 12 || gateIndex >= i) continue;
        final trigger = samples[afterContact], atGate = samples[gateIndex];
        final sensor = SwitchZone(
          id: 'relay',
          position: trigger.p,
          radius: 20,
          delay: draft.circuit == 1 || draft.circuit == 4
              ? 0
              : math.max(.35, (atGate.t - trigger.t) * .65),
        );
        final gate = Part(
          id: 'shutter',
          kind: PartKind.gate,
          position: atGate.p,
          rotation: math.atan2(atGate.v.y, atGate.v.x) + math.pi / 2,
          length: 120,
          switchId: 'relay',
        );
        level = level.copyWith(
          switches: [sensor],
          fixedParts: [...draft.walls, gate],
        );
        if (draft.circuit == 3) {
          final trigger2 = samples[(i * .73).round()],
              gate2 = samples[(i * .9).round()];
          level = level.copyWith(
            switches: [
              sensor,
              SwitchZone(id: 'relay2', position: trigger2.p, radius: 18),
            ],
            fixedParts: [
              ...level.fixedParts,
              Part(
                id: 'shutter2',
                kind: PartKind.gate,
                position: gate2.p,
                rotation: math.atan2(gate2.v.y, gate2.v.x) + math.pi / 2,
                length: 110,
                switchId: 'relay2',
              ),
            ],
          );
        }
        if (draft.circuit == 4) {
          final firstFan = gadgets.firstWhere((g) => g.kind == PartKind.fan);
          level = level.copyWith(
            gadgets: gadgets
                .map(
                  (g) => g.id == firstFan.id
                      ? Gadget(
                          id: g.id,
                          kind: g.kind,
                          length: g.length,
                          angles: g.angles,
                          strength: g.strength,
                          switchId: 'relay',
                        )
                      : g,
                )
                .toList(),
          );
        }
        sim = run(level, solution);
        if (sim.status != SimulationStatus.won ||
            !sim.triggeredSwitches.contains('relay')) {
          continue;
        }
        final sealed = level.copyWith(
          switches: [
            for (final zone in level.switches)
              if (zone.id == 'relay')
                const SwitchZone(id: 'relay', position: Vec2(-1000, -1000))
              else
                zone,
          ],
        );
        if (run(sealed, solution).status == SimulationStatus.won) continue;
        if (draft.circuit == 3) {
          final sealedSecond = level.copyWith(
            switches: [
              sensor,
              const SwitchZone(id: 'relay2', position: Vec2(-1000, -1000)),
            ],
          );
          if (run(sealedSecond, solution).status == SimulationStatus.won) {
            continue;
          }
        }
      }
      if (draft.ring) {
        final route = samples[(i * .60).round()];
        level = level.copyWith(
          checkpoints: [Checkpoint(id: 'delivery-ring', position: route.p)],
          requiredCheckpointIds: ['delivery-ring'],
        );
        if (run(level, solution).status != SimulationStatus.won) continue;
      }
      var robust = true;
      for (final offset in const [
        Vec2(-1.5, 0),
        Vec2(1.5, 0),
        Vec2(0, -1.5),
        Vec2(0, 1.5),
      ]) {
        if (run(
              level.copyWith(source: level.source + offset),
              solution,
            ).status !=
            SimulationStatus.won) {
          robust = false;
          break;
        }
      }
      if (!robust) continue;
      List<Placement>? initial;
      final minimumRepairs = id >= 31 && gadgets.length > 1 ? 2 : 1;
      for (final attempt in arrangements(level)) {
        final changes = solution
            .where(
              (p) => attempt.any(
                (q) =>
                    q.gadgetId == p.gadgetId &&
                    (q.socketIndex != p.socketIndex ||
                        q.rotationIndex != p.rotationIndex),
              ),
            )
            .length;
        if (changes < minimumRepairs ||
            run(level, attempt).status != SimulationStatus.lost) {
          continue;
        }
        if (minimumRepairs > 1) {
          var oneFixWins = false;
          for (final correct in solution) {
            final restored = attempt
                .map((p) => p.gadgetId == correct.gadgetId ? correct : p)
                .toList();
            if (restored.map((p) => p.socketIndex).toSet().length !=
                restored.length) {
              continue;
            }
            if (run(level, restored).status == SimulationStatus.won) {
              oneFixWins = true;
              break;
            }
          }
          if (oneFixWins) continue;
        }
        initial = attempt;
        break;
      }
      if (initial == null) continue;
      final first = solution.firstWhere(
        (p) => initial!.any(
          (q) =>
              q.gadgetId == p.gadgetId &&
              (q.rotationIndex != p.rotationIndex ||
                  q.socketIndex != p.socketIndex),
        ),
      );
      final g = gadgets.firstWhere((g) => g.id == first.gadgetId);
      level = level.copyWith(
        initialPlacements: initial,
        hints: [
          draft.decision,
          'Watch how the ${g.kind.name} sends the biscuit toward the next part of the route.',
          'Try ${g.kind.name} at spot ${first.socketIndex + 1}, aimed ${(g.angles[first.rotationIndex] * 180 / math.pi).round()}°. Then follow the rest of the route.',
        ],
      );
      stdout.writeln(
        '$id ${draft.title}: solved ${sim.elapsed.toStringAsFixed(2)}s after $searched choices',
      );
      return level;
    }
  }
  stderr.writeln('NO ROUTE $id ${draft.title} ($searched choices)');
  return null;
}

const r = PartKind.ramp,
    s = PartKind.spring,
    f = PartKind.fan,
    b = PartKind.bumper,
    c = PartKind.belt;

List<Draft> greenhouse() => [
  const Draft(
    'Leaf drift',
    'Turn the breeze across the falling path, not along the floor.',
    Vec2(150, 45),
    [Vec2(40, 190), Vec2(270, 190), Vec2(180, 330)],
    [f],
  ),
  Draft(
    'Glass corridor',
    'Keep the push inside the glass corridor until the opening below.',
    const Vec2(195, 40),
    const [
      Vec2(85, 160),
      Vec2(310, 300),
      Vec2(70, 320),
      Vec2(230, 380),
      Vec2(45, 220),
    ],
    [f, f],
    walls: [
      wall('glass-left', 120, 225, 210, math.pi / 2),
      wall('glass-right', 310, 225, 210, math.pi / 2),
    ],
  ),
  Draft(
    'Under the canopy',
    'Use a low airflow entry to avoid the canopy above the bowl.',
    const Vec2(90, 45),
    const [Vec2(90, 170), Vec2(230, 300), Vec2(310, 220), Vec2(55, 340)],
    [r, f],
    walls: [wall('canopy', 255, 135, 180)],
  ),
  Draft(
    'Seedling hop',
    'Let the spring clear the pot divider before the breeze catches the biscuit.',
    const Vec2(90, 70),
    const [Vec2(90, 230), Vec2(280, 200), Vec2(60, 350), Vec2(290, 380)],
    [s, f],
    walls: [wall('pot', 210, 370, 130, math.pi / 2)],
  ),
  const Draft(
    'Soft headwind',
    'A headwind can shorten a ramp delivery that otherwise goes too far.',
    Vec2(310, 40),
    [Vec2(305, 165), Vec2(170, 295), Vec2(55, 230), Vec2(320, 350)],
    [r, f],
  ),
  Draft(
    'The watering shelf',
    'Carry the biscuit around the end of the watering shelf.',
    const Vec2(185, 45),
    const [Vec2(175, 175), Vec2(60, 290), Vec2(310, 350), Vec2(290, 160)],
    [s, f],
    walls: [wall('shelf', 145, 325, 175)],
  ),
  const Draft(
    'Two kinds of lift',
    'A bounce changes direction once; a fan keeps pushing through its air zone.',
    Vec2(95, 50),
    [Vec2(95, 190), Vec2(245, 290), Vec2(330, 180), Vec2(75, 350)],
    [b, f],
  ),
  Draft(
    'Window breeze',
    'Guide the biscuit through the broad gap between two glass panes.',
    const Vec2(300, 45),
    const [Vec2(300, 165), Vec2(165, 275), Vec2(60, 350), Vec2(280, 375)],
    [r, f],
    walls: [
      wall('pane-top', 215, 115, 130, math.pi / 2),
      wall('pane-bottom', 215, 390, 115, math.pi / 2),
    ],
  ),
  const Draft(
    'The long gust',
    'Start the push early enough for a second fan to receive the biscuit.',
    Vec2(185, 60),
    [Vec2(65, 155), Vec2(320, 270), Vec2(65, 350), Vec2(280, 390)],
    [f, f],
  ),
  Draft(
    'Pot to pot',
    'The first sloping surface feeds a breeze beside the second pot.',
    const Vec2(70, 45),
    const [
      Vec2(75, 165),
      Vec2(190, 285),
      Vec2(330, 360),
      Vec2(50, 345),
      Vec2(300, 145),
    ],
    [r, f],
    walls: [wall('pot-rim', 275, 400, 115)],
  ),
  const Draft(
    'Rain catcher',
    'Redirect the fall, then use an upward-facing breeze to soften the landing.',
    Vec2(315, 50),
    [Vec2(310, 180), Vec2(180, 280), Vec2(70, 355), Vec2(320, 370)],
    [b, f],
  ),
  Draft(
    'Little greenhouse',
    'Find the ramp, bounce and breeze order through the greenhouse frame.',
    const Vec2(80, 45),
    const [
      Vec2(80, 160),
      Vec2(205, 285),
      Vec2(320, 390),
      Vec2(55, 340),
      Vec2(300, 160),
    ],
    [r, s, f],
    walls: [wall('frame', 200, 120, 100, math.pi / 2)],
  ),
  Draft(
    'Below the leaves',
    'A shallow ramp reaches the lower air zone without striking the leaves.',
    const Vec2(280, 60),
    const [Vec2(280, 180), Vec2(170, 290), Vec2(55, 370), Vec2(320, 340)],
    [r, f],
    walls: [wall('leaves', 115, 145, 155)],
  ),
  const Draft(
    'Breeze exchange',
    'Hand the biscuit from one fan to another instead of chasing it with one gust.',
    Vec2(225, 45),
    [Vec2(95, 165), Vec2(315, 285), Vec2(60, 350), Vec2(220, 390)],
    [f, f],
  ),
  Draft(
    'High planter',
    'Use the spring to deliver into a planter above the ordinary floor.',
    const Vec2(315, 65),
    const [Vec2(310, 210), Vec2(180, 310), Vec2(60, 190), Vec2(320, 365)],
    [s, f],
    bowlY: 360,
    walls: [wall('planter-shelf', 165, 410, 140)],
  ),
  Draft(
    'Around the stem',
    'The tall stem blocks the direct drift; bend the route around its tip.',
    const Vec2(75, 45),
    const [Vec2(80, 180), Vec2(195, 300), Vec2(320, 195), Vec2(65, 350)],
    [s, f],
    walls: [wall('stem', 210, 355, 135, math.pi / 2)],
  ),
  const Draft(
    'Crossing currents',
    'Use the first current to cross, and the second to control the descent.',
    Vec2(145, 50),
    [Vec2(35, 160), Vec2(290, 230), Vec2(60, 340), Vec2(285, 385)],
    [f, f],
  ),
  Draft(
    'The glass elbow',
    'Bank off the glass elbow before entering the final breeze.',
    const Vec2(315, 45),
    const [
      Vec2(315, 160),
      Vec2(200, 290),
      Vec2(65, 340),
      Vec2(320, 380),
      Vec2(135, 150),
    ],
    [b, f],
    walls: [
      wall('elbow-top', 140, 225, 150),
      wall('elbow-side', 65, 295, 140, math.pi / 2),
    ],
  ),
  const Draft(
    'A spring in the rain',
    'Put the bounce inside the useful part of the wind, not beyond it.',
    Vec2(200, 45),
    [Vec2(200, 230), Vec2(65, 145), Vec2(320, 300), Vec2(100, 380)],
    [s, f],
  ),
  Draft(
    'The open roof',
    'Choose a spring and breeze route beneath the two roof edges.',
    const Vec2(100, 170),
    const [Vec2(100, 335), Vec2(280, 260), Vec2(60, 250), Vec2(310, 390)],
    [s, f],
    walls: [wall('roof-left', 80, 120, 140), wall('roof-right', 310, 120, 140)],
  ),
  const Draft(
    'Three little nudges',
    'Join a ramp, bounce and final headwind into one short delivery.',
    Vec2(300, 50),
    [
      Vec2(300, 170),
      Vec2(180, 290),
      Vec2(65, 365),
      Vec2(320, 360),
      Vec2(90, 150),
    ],
    [r, b, f],
  ),
  Draft(
    'The hanging basket',
    'Reach the raised basket after a spring-assisted crossing.',
    const Vec2(85, 60),
    const [Vec2(85, 215), Vec2(230, 300), Vec2(315, 180), Vec2(55, 365)],
    [s, f],
    bowlY: 375,
    walls: [wall('basket-support', 300, 430, 145)],
  ),
  Draft(
    'Through the branches',
    'Read the clear space between branches before choosing the fan angle.',
    const Vec2(300, 40),
    const [
      Vec2(300, 175),
      Vec2(185, 290),
      Vec2(55, 190),
      Vec2(80, 370),
      Vec2(320, 380),
    ],
    [r, s, f],
    walls: [
      wall('branch', 180, 150, 95),
      wall('trunk', 225, 360, 120, math.pi / 2),
    ],
  ),
  Draft(
    'Greenhouse flourish',
    'Deliver through the complete spring-and-wind machine beside the broad glass wall.',
    const Vec2(90, 45),
    const [
      Vec2(90, 175),
      Vec2(230, 285),
      Vec2(315, 390),
      Vec2(55, 340),
      Vec2(300, 150),
    ],
    [r, s, f],
    walls: [
      wall('glass', 200, 115, 100, math.pi / 2),
      wall('low-shelf', 150, 395, 90),
    ],
  ),
];

List<Draft> factory() => [
  const Draft(
    'Press before passing',
    'Guide the biscuit through the round switch before the striped shutter.',
    Vec2(105, 40),
    [Vec2(105, 180), Vec2(245, 280), Vec2(75, 360)],
    [r],
    circuit: 1,
  ),
  const Draft(
    'Rubber stamp',
    'Use the rubber pad to reach the switch on the way to the delivery chute.',
    Vec2(285, 55),
    [Vec2(285, 190), Vec2(150, 310), Vec2(60, 355)],
    [b, r],
    circuit: 1,
  ),
  Draft(
    'Beyond the packing shelf',
    'The switch route goes around the shelf; the straight fall cannot open the shutter.',
    const Vec2(80, 50),
    const [Vec2(85, 175), Vec2(220, 300), Vec2(320, 180), Vec2(60, 355)],
    [r, f],
    walls: [wall('packing', 220, 365, 150)],
    circuit: 1,
  ),
  const Draft(
    'Spring delivery',
    'A spring reaches the release switch while a ramp prepares the final landing.',
    Vec2(305, 45),
    [Vec2(300, 185), Vec2(175, 310), Vec2(70, 190), Vec2(305, 385)],
    [s, r],
    circuit: 1,
  ),
  Draft(
    'The stamp window',
    'The window and the switch must belong to the same route.',
    const Vec2(95, 50),
    const [Vec2(95, 180), Vec2(235, 290), Vec2(310, 365), Vec2(55, 335)],
    [b, f],
    walls: [
      wall('window-top', 210, 115, 130, math.pi / 2),
      wall('window-bottom', 210, 377.5, 85, math.pi / 2),
    ],
    circuit: 1,
  ),
  const Draft(
    'Parcel sorting',
    'Choose the bounce that reaches the release sensor before the last ramp.',
    Vec2(315, 60),
    [Vec2(310, 185), Vec2(190, 290), Vec2(75, 375), Vec2(295, 390)],
    [b, r],
    circuit: 1,
  ),
  Draft(
    'The upper release',
    'The upper ramp leads to a rubber return before the release shutter.',
    const Vec2(220, 45),
    const [Vec2(220, 180), Vec2(80, 300), Vec2(310, 350), Vec2(100, 170)],
    [r, b],
    walls: [wall('packing-bar', 145, 380, 110)],
    circuit: 1,
  ),
  const Draft(
    'A gust for the switch',
    'A fan holds the biscuit in the useful sensor route; a ramp catches it afterwards.',
    Vec2(190, 55),
    [Vec2(60, 165), Vec2(200, 270), Vec2(315, 355), Vec2(85, 385)],
    [f, r],
    circuit: 1,
  ),
  Draft(
    'Door beside the post',
    'Open the linked shutter while going around the fixed post.',
    const Vec2(310, 50),
    const [Vec2(305, 180), Vec2(180, 305), Vec2(70, 185), Vec2(305, 375)],
    [s, f],
    walls: [wall('post', 225, 345, 140, math.pi / 2)],
    circuit: 1,
  ),
  const Draft(
    'The low switch',
    'Use the lower section of the machine to activate the release.',
    Vec2(90, 65),
    [Vec2(90, 205), Vec2(225, 330), Vec2(315, 190), Vec2(60, 385)],
    [r, b],
    circuit: 1,
  ),
  Draft(
    'Packing chute',
    'The fixed chute feeds a switch-reaching bounce, not a direct fall.',
    const Vec2(320, 50),
    const [Vec2(210, 275), Vec2(75, 185), Vec2(315, 375), Vec2(165, 390)],
    [s, f],
    walls: [wall('chute', 300, 155, 125, -.65)],
    circuit: 1,
  ),
  const Draft(
    'The little sorting machine',
    'Connect ramp, spring and air into a route that releases its own shutter.',
    Vec2(85, 45),
    [
      Vec2(85, 160),
      Vec2(215, 280),
      Vec2(315, 390),
      Vec2(55, 335),
      Vec2(295, 145),
    ],
    [r, s, f],
    circuit: 1,
  ),
  Draft(
    'Release on the return',
    'The returning arc touches the switch before reaching a raised delivery.',
    const Vec2(300, 60),
    const [Vec2(295, 200), Vec2(175, 310), Vec2(65, 190), Vec2(310, 380)],
    [s, f],
    bowlY: 370,
    walls: [wall('catch-shelf', 180, 420, 130)],
    circuit: 1,
  ),
  const Draft(
    'Two soft corners',
    'Two rubber corners keep the switch route low and controlled.',
    Vec2(110, 45),
    [Vec2(110, 190), Vec2(245, 310), Vec2(315, 180), Vec2(70, 370)],
    [b, b],
    circuit: 1,
  ),
  Draft(
    'A gap in the stack',
    'Use the gap in the stacked dividers to reach the release on the other side.',
    const Vec2(290, 45),
    const [Vec2(285, 175), Vec2(175, 290), Vec2(65, 360), Vec2(315, 385)],
    [r, f],
    walls: [
      wall('stack-top', 205, 110, 120, math.pi / 2),
      wall('stack-bottom', 205, 385, 125, math.pi / 2),
    ],
    circuit: 1,
  ),
  const Draft(
    'Bounce to the button',
    'Let a ramp set the speed for the spring route into the switch.',
    Vec2(75, 55),
    [
      Vec2(80, 165),
      Vec2(215, 300),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(300, 160),
    ],
    [r, s],
    circuit: 1,
  ),
  Draft(
    'Around the crate',
    'The fixed crate face is part of the switch-reaching ricochet.',
    const Vec2(315, 50),
    const [Vec2(310, 170), Vec2(185, 295), Vec2(70, 350), Vec2(310, 390)],
    [b, f],
    walls: [
      wall('crate-top', 145, 230, 140),
      wall('crate-side', 75, 305, 150, math.pi / 2),
    ],
    circuit: 1,
  ),
  const Draft(
    'Crosswind release',
    'Two different air zones carry the biscuit through the switch corridor.',
    Vec2(165, 45),
    [Vec2(45, 160), Vec2(285, 250), Vec2(55, 350), Vec2(280, 385)],
    [f, f],
    circuit: 1,
  ),
  Draft(
    'The hanging parcel',
    'Release the shutter before delivering into the raised parcel tray.',
    const Vec2(95, 65),
    const [Vec2(95, 220), Vec2(235, 300), Vec2(320, 185), Vec2(60, 370)],
    [s, f],
    bowlY: 380,
    walls: [wall('tray-support', 300, 435, 135)],
    circuit: 1,
  ),
  const Draft(
    'Rubber route',
    'A ramp and a rubber pad send the biscuit to the release from different directions.',
    Vec2(290, 45),
    [Vec2(290, 175), Vec2(165, 305), Vec2(70, 185), Vec2(300, 385)],
    [r, b],
    circuit: 1,
  ),
  Draft(
    'Over the loading rail',
    'The switch path crosses above the loading rail and comes back to the bowl.',
    const Vec2(80, 40),
    const [
      Vec2(85, 185),
      Vec2(220, 295),
      Vec2(310, 385),
      Vec2(55, 340),
      Vec2(300, 145),
    ],
    [s, r, f],
    walls: [wall('rail', 215, 370, 100, math.pi / 2)],
    circuit: 1,
  ),
  const Draft(
    'The quiet machine',
    'Use every helper once to release the shutter without an unnecessary extra bounce.',
    Vec2(310, 55),
    [
      Vec2(305, 175),
      Vec2(185, 285),
      Vec2(70, 370),
      Vec2(315, 385),
      Vec2(90, 155),
    ],
    [r, b, f],
    circuit: 1,
  ),
  Draft(
    'Between two shelves',
    'The delivery switch sits on the route between two fixed shelf ends.',
    const Vec2(90, 50),
    const [
      Vec2(95, 180),
      Vec2(235, 290),
      Vec2(315, 385),
      Vec2(55, 350),
      Vec2(295, 150),
    ],
    [r, s, f],
    walls: [wall('high-shelf', 270, 120, 130), wall('low-shelf', 145, 380, 95)],
    circuit: 1,
  ),
  Draft(
    'Toy factory parade',
    'Join the bounce, breeze and release into the factory delivery machine.',
    const Vec2(300, 45),
    const [
      Vec2(300, 170),
      Vec2(175, 285),
      Vec2(70, 370),
      Vec2(315, 390),
      Vec2(90, 150),
    ],
    [b, s, f],
    walls: [wall('parade-post', 210, 135, 90, math.pi / 2)],
    circuit: 1,
  ),
];

List<Draft> clockwork() => [
  const Draft(
    'A moving surface',
    'A belt carries the biscuit along its arrow only while they are touching.',
    Vec2(140, 45),
    [Vec2(140, 190), Vec2(270, 300), Vec2(75, 360)],
    [c],
  ),
  const Draft(
    'The belt exit',
    'Choose the belt angle that leaves enough room for the falling delivery.',
    Vec2(295, 50),
    [Vec2(290, 195), Vec2(160, 300), Vec2(65, 370)],
    [c],
  ),
  const Draft(
    'Belt and cushion',
    'Feed the end of a belt into a rubber pad to turn the moving biscuit.',
    Vec2(90, 50),
    [Vec2(95, 185), Vec2(235, 300), Vec2(315, 385), Vec2(55, 350)],
    [c, b],
  ),
  Draft(
    'Under the brass rail',
    'Drive along the belt beneath the fixed brass rail before turning toward the bowl.',
    const Vec2(305, 55),
    const [Vec2(300, 190), Vec2(180, 305), Vec2(70, 185), Vec2(310, 390)],
    [c, f],
    walls: [wall('brass-rail', 160, 130, 150)],
  ),
  const Draft(
    'A spring at the end',
    'The belt must deliver onto the spring before the biscuit drops away.',
    Vec2(105, 45),
    [Vec2(105, 190), Vec2(245, 310), Vec2(320, 180), Vec2(70, 380)],
    [c, s],
  ),
  const Draft(
    'Clockwork handoff',
    'Let a ramp receive the biscuit from the belt instead of aiming straight at the bowl.',
    Vec2(280, 40),
    [Vec2(280, 175), Vec2(160, 300), Vec2(65, 370), Vec2(310, 385)],
    [c, r],
  ),
  const Draft(
    'Wait for the shutter',
    'The relay needs a moment to retract the gate; give it a clear route and time.',
    Vec2(100, 50),
    [Vec2(105, 190), Vec2(240, 310), Vec2(315, 185), Vec2(65, 370)],
    [r, s],
    circuit: 2,
  ),
  Draft(
    'Timed belt delivery',
    'Touch the switch before the belt-fed delivery reaches the delayed shutter.',
    const Vec2(300, 45),
    const [Vec2(295, 185), Vec2(175, 300), Vec2(65, 370), Vec2(310, 390)],
    [c, f],
    walls: [wall('clock-face', 205, 125, 90, math.pi / 2)],
    circuit: 2,
  ),
  const Draft(
    'The long hand',
    'Use a belt and a spring to give the delayed release time to open.',
    Vec2(85, 60),
    [Vec2(90, 205), Vec2(230, 320), Vec2(315, 185), Vec2(55, 375)],
    [c, s],
    circuit: 2,
  ),
  Draft(
    'Across the felt shelf',
    'A moving belt clears the felt shelf; the fan catches the fall beyond its end.',
    const Vec2(180, 45),
    const [Vec2(180, 180), Vec2(55, 300), Vec2(310, 350), Vec2(295, 160)],
    [c, f],
    walls: [wall('felt', 145, 330, 170)],
  ),
  const Draft(
    'Return to the clock',
    'Use the spring return to approach the raised clock tray.',
    Vec2(315, 65),
    [Vec2(310, 205), Vec2(175, 310), Vec2(65, 185), Vec2(310, 380)],
    [c, s],
    bowlY: 375,
  ),
  Draft(
    'Brass bell machine',
    'Connect the moving surface, spring and breeze before the delayed bell shutter.',
    const Vec2(80, 45),
    const [
      Vec2(85, 165),
      Vec2(220, 285),
      Vec2(315, 390),
      Vec2(55, 340),
      Vec2(295, 150),
    ],
    [c, s, f],
    walls: [wall('bell-post', 205, 120, 100, math.pi / 2)],
    circuit: 2,
  ),
  const Draft(
    'Opposite arrows',
    'Two belts can exchange the biscuit if their arrows face useful exits.',
    Vec2(100, 40),
    [Vec2(100, 180), Vec2(245, 260), Vec2(150, 350), Vec2(300, 365)],
    [c, c],
    bowlY: 465,
  ),
  Draft(
    'The winding corridor',
    'A belt starts the trip around a fixed upright before a fan finishes it.',
    const Vec2(295, 40),
    const [Vec2(290, 175), Vec2(170, 300), Vec2(60, 185), Vec2(305, 385)],
    [c, f],
    walls: [wall('upright', 210, 350, 130, math.pi / 2)],
  ),
  const Draft(
    'A soft reset',
    'The rubber pad returns the belt delivery toward the middle of the board.',
    Vec2(90, 55),
    [Vec2(95, 195), Vec2(230, 315), Vec2(315, 190), Vec2(60, 375)],
    [c, b],
  ),
  Draft(
    'Between the clock plates',
    'Choose the belt exit that passes between the two brass plates.',
    const Vec2(305, 45),
    const [Vec2(300, 175), Vec2(175, 290), Vec2(65, 365), Vec2(310, 390)],
    [c, f],
    walls: [
      wall('plate-high', 210, 110, 120, math.pi / 2),
      wall('plate-low', 210, 375, 90, math.pi / 2),
    ],
  ),
  const Draft(
    'The second hand',
    'Use the spring and ramp route to reach the delayed release from above.',
    Vec2(115, 45),
    [Vec2(115, 185), Vec2(250, 305), Vec2(315, 185), Vec2(70, 375)],
    [s, r],
    circuit: 2,
  ),
  Draft(
    'Low gear',
    'Keep the belt path below the low brass ceiling before entering the breeze.',
    const Vec2(285, 60),
    const [Vec2(280, 205), Vec2(160, 310), Vec2(60, 380), Vec2(305, 390)],
    [c, f],
    walls: [wall('ceiling', 130, 145, 155)],
  ),
  const Draft(
    'Lift then carry',
    'A spring brings the biscuit onto a moving belt rather than straight to the bowl.',
    Vec2(205, 50),
    [Vec2(205, 235), Vec2(80, 165), Vec2(310, 300), Vec2(110, 385)],
    [s, c],
  ),
  Draft(
    'Clock tower window',
    'Use the broad window after the belt has prepared the delivery speed.',
    const Vec2(95, 40),
    const [Vec2(100, 175), Vec2(235, 290), Vec2(315, 180), Vec2(55, 370)],
    [c, b],
    walls: [
      wall('tower-upper', 210, 115, 120, math.pi / 2),
      wall('tower-lower', 210, 395, 105, math.pi / 2),
    ],
  ),
  const Draft(
    'The brass cascade',
    'Belt, bounce and breeze make a compact route through the delayed shutter.',
    Vec2(300, 55),
    [
      Vec2(295, 185),
      Vec2(180, 295),
      Vec2(65, 370),
      Vec2(310, 390),
      Vec2(90, 155),
    ],
    [c, b, f],
    circuit: 2,
  ),
  Draft(
    'Up to the loft',
    'Deliver onto the upper loft tray after the belt and spring have done their work.',
    const Vec2(90, 60),
    const [Vec2(95, 210), Vec2(230, 300), Vec2(315, 185), Vec2(55, 375)],
    [c, s],
    bowlY: 385,
    walls: [wall('loft-floor', 300, 440, 130)],
  ),
  Draft(
    'Mind the clock rail',
    'Read the belt, spring and fan sequence around the rail before releasing it.',
    const Vec2(305, 45),
    const [
      Vec2(300, 170),
      Vec2(180, 285),
      Vec2(65, 365),
      Vec2(310, 390),
      Vec2(90, 150),
    ],
    [c, s, f],
    walls: [wall('clock-rail', 205, 355, 130, math.pi / 2)],
    circuit: 2,
  ),
  Draft(
    'Set the clock',
    'Run the complete belt-and-bounce delivery while its timed shutter opens.',
    const Vec2(85, 45),
    const [
      Vec2(90, 175),
      Vec2(230, 285),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(295, 150),
    ],
    [c, b, f],
    walls: [
      wall('upper-plate', 245, 115, 130),
      wall('lower-plate', 140, 390, 90),
    ],
    circuit: 2,
  ),
];

List<Draft> carnival() => [
  const Draft(
    'Through the hoop',
    'Send the biscuit through the marked hoop before it reaches the bowl.',
    Vec2(120, 50),
    [Vec2(120, 185), Vec2(260, 310), Vec2(70, 365), Vec2(300, 180)],
    [b, f],
    ring: true,
  ),
  const Draft(
    'The ribbon ride',
    'Let the moving belt feed a bounce through the carnival delivery ring.',
    Vec2(280, 60),
    [Vec2(275, 200), Vec2(155, 315), Vec2(60, 190), Vec2(305, 390)],
    [c, b],
    ring: true,
  ),
  Draft(
    'Paper flags',
    'Use the gap beneath the flags to reach the ring with a spring and breeze.',
    const Vec2(100, 45),
    const [Vec2(100, 190), Vec2(245, 310), Vec2(320, 185), Vec2(60, 375)],
    [s, f],
    walls: [wall('flag-rail', 250, 125, 140)],
    ring: true,
  ),
  const Draft(
    'Ring toss',
    'Choose a bounce followed by air support so the delivery visits the hoop.',
    Vec2(300, 55),
    [Vec2(295, 190), Vec2(180, 300), Vec2(65, 365), Vec2(310, 390)],
    [b, f],
    ring: true,
  ),
  Draft(
    'The booth window',
    'The hoop is part of the route through the booth opening.',
    const Vec2(90, 45),
    const [Vec2(95, 180), Vec2(235, 295), Vec2(320, 185), Vec2(55, 375)],
    [r, f],
    walls: [
      wall('booth-top', 210, 115, 120, math.pi / 2),
      wall('booth-bottom', 210, 400, 105, math.pi / 2),
    ],
    ring: true,
  ),
  const Draft(
    'Lantern delivery',
    'A ramp catches a belt delivery and carries it through the lantern ring.',
    Vec2(290, 40),
    [Vec2(285, 175), Vec2(165, 305), Vec2(65, 375), Vec2(310, 390)],
    [c, r],
    ring: true,
  ),
  Draft(
    'High-wire snack',
    'A spring lifts the delivery toward the elevated carnival bowl.',
    const Vec2(100, 65),
    const [Vec2(100, 220), Vec2(240, 305), Vec2(320, 185), Vec2(60, 380)],
    [s, f],
    bowlY: 370,
    walls: [wall('wire-platform', 290, 425, 135)],
    ring: true,
  ),
  const Draft(
    'Two cushions and a hoop',
    'Use both rubber surfaces to steer through the hoop before landing.',
    Vec2(315, 50),
    [Vec2(310, 185), Vec2(185, 310), Vec2(70, 190), Vec2(315, 390)],
    [b, b],
    ring: true,
  ),
  Draft(
    'Behind the prize shelf',
    'The switch opens the prize route behind a fixed shelf.',
    const Vec2(85, 50),
    const [Vec2(90, 185), Vec2(225, 305), Vec2(315, 185), Vec2(55, 375)],
    [s, f],
    walls: [wall('prize-shelf', 245, 390, 125)],
    circuit: 1,
    ring: true,
  ),
  const Draft(
    'Balloon breeze',
    'Two fans bend the airborne delivery through one clear hoop.',
    Vec2(180, 45),
    [Vec2(55, 155), Vec2(300, 270), Vec2(65, 350), Vec2(285, 390)],
    [f, f],
    ring: true,
  ),
  Draft(
    'The ticket chute',
    'The fixed chute feeds a bounce before the hoop and bowl.',
    const Vec2(320, 55),
    const [Vec2(215, 280), Vec2(80, 190), Vec2(310, 380), Vec2(170, 395)],
    [s, f],
    walls: [wall('ticket-chute', 300, 160, 125, -.65)],
    ring: true,
  ),
  const Draft(
    'Carnival three-step',
    'A belt, rubber pad and fan all play a part in this ring delivery.',
    Vec2(90, 45),
    [
      Vec2(95, 175),
      Vec2(230, 290),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(295, 150),
    ],
    [c, b, f],
    ring: true,
  ),
  Draft(
    'The turning booth',
    'The L-shaped booth guides the bounce toward the marked route.',
    const Vec2(300, 50),
    const [Vec2(295, 180), Vec2(175, 300), Vec2(65, 365), Vec2(310, 390)],
    [b, f],
    walls: [
      wall('booth-roof', 145, 230, 145),
      wall('booth-leg', 72, 305, 150, math.pi / 2),
    ],
    ring: true,
  ),
  const Draft(
    'Ribbon to spring',
    'Choose the belt exit that lands on the spring before passing through the hoop.',
    Vec2(110, 45),
    [Vec2(110, 190), Vec2(245, 305), Vec2(315, 180), Vec2(65, 375)],
    [c, s],
    ring: true,
  ),
  Draft(
    'The sheltered hoop',
    'A canopy blocks the direct high arc; the useful route runs beneath it.',
    const Vec2(285, 55),
    const [Vec2(280, 195), Vec2(160, 305), Vec2(60, 375), Vec2(310, 390)],
    [r, f],
    walls: [wall('canopy', 125, 135, 150)],
    ring: true,
  ),
  const Draft(
    'One release, one ring',
    'The biscuit must release the shutter and visit the ring before delivery.',
    Vec2(95, 50),
    [Vec2(100, 185), Vec2(235, 305), Vec2(315, 185), Vec2(55, 375)],
    [r, s],
    circuit: 1,
    ring: true,
  ),
  Draft(
    'Around the lantern pole',
    'The spring route goes around the pole before a fan guides it through the hoop.',
    const Vec2(305, 50),
    const [Vec2(300, 185), Vec2(175, 305), Vec2(65, 190), Vec2(310, 390)],
    [s, f],
    walls: [wall('lantern-pole', 220, 350, 135, math.pi / 2)],
    ring: true,
  ),
  const Draft(
    'A longer celebration',
    'A delayed shutter rewards a complete spring-and-ramp route through the ring.',
    Vec2(105, 50),
    [Vec2(110, 190), Vec2(245, 310), Vec2(315, 185), Vec2(65, 375)],
    [r, s],
    circuit: 2,
    ring: true,
  ),
  Draft(
    'Prize on the balcony',
    'Bring a belt-fed spring delivery onto the balcony rather than the floor.',
    const Vec2(95, 65),
    const [Vec2(100, 215), Vec2(235, 305), Vec2(315, 190), Vec2(60, 380)],
    [c, s],
    bowlY: 380,
    walls: [wall('balcony', 300, 435, 130)],
    ring: true,
  ),
  const Draft(
    'Wind between ribbons',
    'A ramp, breeze and rubber pad guide the snack through the carnival ring.',
    Vec2(300, 45),
    [
      Vec2(295, 175),
      Vec2(175, 290),
      Vec2(65, 370),
      Vec2(310, 390),
      Vec2(90, 150),
    ],
    [r, b, f],
    ring: true,
  ),
  Draft(
    'The sign painter',
    'Clear the upright sign support, activate the shutter and complete the marked route.',
    const Vec2(85, 45),
    const [
      Vec2(90, 180),
      Vec2(230, 295),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(300, 150),
    ],
    [r, s, f],
    walls: [wall('sign-support', 210, 365, 120, math.pi / 2)],
    circuit: 1,
    ring: true,
  ),
  const Draft(
    'The spinning booth',
    'Conveyor contact sets up the bounce and breeze for the final hoop.',
    Vec2(310, 55),
    [
      Vec2(305, 185),
      Vec2(180, 295),
      Vec2(65, 370),
      Vec2(315, 390),
      Vec2(90, 155),
    ],
    [c, b, f],
    ring: true,
  ),
  Draft(
    'Last lantern',
    'Read the route between two shelves before choosing the three orientations.',
    const Vec2(95, 45),
    const [
      Vec2(100, 175),
      Vec2(240, 290),
      Vec2(315, 385),
      Vec2(55, 350),
      Vec2(300, 150),
    ],
    [r, s, f],
    walls: [
      wall('upper-lantern', 270, 120, 125),
      wall('lower-lantern', 145, 385, 90),
    ],
    circuit: 2,
    ring: true,
  ),
  Draft(
    'Light the carnival',
    'Deliver through a bounce, spring and breeze, releasing the shutter on the way.',
    const Vec2(300, 50),
    const [
      Vec2(295, 180),
      Vec2(175, 295),
      Vec2(65, 370),
      Vec2(310, 390),
      Vec2(90, 155),
    ],
    [b, s, f],
    walls: [wall('sign-post', 210, 130, 90, math.pi / 2)],
    circuit: 1,
    ring: true,
  ),
];

List<Draft> grand() => [
  const Draft(
    'A familiar idea',
    'Use the spring route to activate a fan only when the biscuit needs it.',
    Vec2(105, 45),
    [Vec2(105, 190), Vec2(245, 305), Vec2(315, 185), Vec2(65, 375)],
    [s, f],
    circuit: 4,
  ),
  Draft(
    'The awakened breeze',
    'The ramp route touches the switch that powers the later fan.',
    const Vec2(300, 50),
    const [Vec2(295, 185), Vec2(175, 300), Vec2(65, 190), Vec2(310, 390)],
    [r, f],
    walls: [wall('workshop-roof', 130, 135, 150)],
    circuit: 4,
  ),
  const Draft(
    'Two little releases',
    'Touch both switches to clear their separate shutters before delivery.',
    Vec2(290, 45),
    [Vec2(285, 190), Vec2(160, 300), Vec2(65, 370), Vec2(315, 390)],
    [c, r],
    circuit: 3,
  ),
  Draft(
    'The return circuit',
    'A spring return activates its fan before entering the marked delivery route.',
    const Vec2(310, 55),
    const [Vec2(305, 200), Vec2(175, 310), Vec2(65, 185), Vec2(310, 390)],
    [s, f],
    walls: [wall('circuit-post', 225, 350, 130, math.pi / 2)],
    circuit: 4,
    ring: true,
  ),
  const Draft(
    'Rubber and ribbon',
    'A belt and rubber pad prepare the path through two latched shutters.',
    Vec2(100, 45),
    [Vec2(105, 190), Vec2(245, 310), Vec2(315, 185), Vec2(65, 375)],
    [c, b],
    circuit: 3,
  ),
  Draft(
    'The first cause',
    'Find the first useful contact in the ramp, spring and fan sequence.',
    const Vec2(295, 45),
    const [
      Vec2(290, 175),
      Vec2(175, 290),
      Vec2(65, 365),
      Vec2(310, 390),
      Vec2(90, 150),
    ],
    [r, s, f],
    walls: [wall('cause-post', 210, 125, 95, math.pi / 2)],
    circuit: 1,
  ),
  const Draft(
    'A fan worth waking',
    'The spring must reach the switch before its supporting fan can push.',
    Vec2(85, 100),
    [Vec2(85, 250), Vec2(310, 200), Vec2(200, 140), Vec2(65, 380)],
    [s, f],
    circuit: 4,
  ),
  Draft(
    'The upper machine',
    'Reach the raised bowl through the belt and spring route, not a direct drop.',
    const Vec2(100, 60),
    const [Vec2(105, 210), Vec2(240, 305), Vec2(320, 190), Vec2(60, 380)],
    [c, s],
    bowlY: 375,
    walls: [wall('upper-base', 300, 435, 135)],
    circuit: 2,
    ring: true,
  ),
  const Draft(
    'Cross the circuits',
    'A spring and rubber pad reach both releases before the bowl.',
    Vec2(90, 100),
    [Vec2(95, 190), Vec2(235, 300), Vec2(315, 185), Vec2(55, 375)],
    [s, b],
    circuit: 3,
  ),
  Draft(
    'The open middle',
    'The window through the workshop frame is the useful route to the switch.',
    const Vec2(90, 45),
    const [Vec2(95, 180), Vec2(235, 295), Vec2(315, 190), Vec2(55, 375)],
    [b, f],
    walls: [
      wall('frame-high', 210, 110, 125, math.pi / 2),
      wall('frame-low', 210, 395, 115, math.pi / 2),
    ],
    circuit: 1,
    ring: true,
  ),
  const Draft(
    'Belt-fed breeze',
    'Let the belt reach the fan switch before relying on its airflow.',
    Vec2(295, 45),
    [Vec2(290, 180), Vec2(170, 300), Vec2(60, 190), Vec2(305, 390)],
    [c, f],
    circuit: 4,
  ),
  Draft(
    'The small grand machine',
    'A belt, spring and fan complete one compact chain with a delayed release.',
    const Vec2(90, 45),
    const [
      Vec2(95, 175),
      Vec2(235, 290),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(300, 150),
    ],
    [c, s, f],
    walls: [wall('grand-post', 210, 120, 100, math.pi / 2)],
    circuit: 2,
    ring: true,
  ),
  const Draft(
    'The quieter route',
    'Use a controlled fan after the spring instead of expecting an always-on breeze.',
    Vec2(310, 50),
    [Vec2(305, 190), Vec2(175, 305), Vec2(65, 185), Vec2(315, 390)],
    [s, f],
    circuit: 4,
  ),
  Draft(
    'Two doors below',
    'The belt-fed spring launches a return route that must prepare both doors.',
    const Vec2(130, 55),
    const [Vec2(130, 210), Vec2(270, 330), Vec2(70, 180), Vec2(310, 385)],
    [c, s],
    walls: [wall('upper-brace', 330, 120, 95)],
    circuit: 3,
  ),
  const Draft(
    'The final fan',
    'A rubber pad starts the delivery and wakes the final fan through its switch.',
    Vec2(295, 55),
    [Vec2(290, 195), Vec2(170, 305), Vec2(60, 185), Vec2(310, 390)],
    [b, f],
    circuit: 4,
  ),
  Draft(
    'The safe detour',
    'A spring and breeze route passes the upright before releasing the shutter.',
    const Vec2(95, 45),
    const [Vec2(100, 185), Vec2(240, 305), Vec2(320, 190), Vec2(60, 375)],
    [s, f],
    walls: [wall('detour-post', 220, 355, 130, math.pi / 2)],
    circuit: 1,
    ring: true,
  ),
  const Draft(
    'Three working pieces',
    'Use the belt, pad and fan to connect both sides of the machine.',
    Vec2(305, 50),
    [
      Vec2(300, 180),
      Vec2(180, 295),
      Vec2(65, 370),
      Vec2(315, 390),
      Vec2(90, 155),
    ],
    [c, b, f],
    circuit: 2,
    ring: true,
  ),
  Draft(
    'Beyond the two shelves',
    'Read the spring route between the fixed shelves before switching on the fan.',
    const Vec2(95, 45),
    const [
      Vec2(100, 175),
      Vec2(240, 290),
      Vec2(320, 385),
      Vec2(55, 345),
      Vec2(300, 150),
    ],
    [r, s, f],
    walls: [wall('shelf-one', 270, 120, 125), wall('shelf-two', 145, 385, 90)],
    circuit: 4,
  ),
  const Draft(
    'The paired shutters',
    'The two releases belong to different points of a spring-and-ramp route.',
    Vec2(310, 50),
    [Vec2(305, 185), Vec2(180, 310), Vec2(65, 190), Vec2(315, 390)],
    [s, r],
    circuit: 3,
    ring: true,
  ),
  Draft(
    'Balcony finale',
    'Lift the delivery onto the high balcony after the belt has set its pace.',
    const Vec2(100, 65),
    const [Vec2(105, 215), Vec2(240, 305), Vec2(320, 190), Vec2(60, 380)],
    [c, s],
    bowlY: 370,
    walls: [wall('balcony-floor', 300, 430, 135)],
    circuit: 1,
    ring: true,
  ),
  const Draft(
    'A useful chain reaction',
    'Start the spring, activate the fan and release the shutter in one physical route.',
    Vec2(295, 45),
    [
      Vec2(290, 175),
      Vec2(170, 290),
      Vec2(65, 365),
      Vec2(310, 390),
      Vec2(90, 150),
    ],
    [r, s, f],
    circuit: 4,
    ring: true,
  ),
  Draft(
    'Everything in its place',
    'The three editable pieces must connect the two fixed shelf ends.',
    const Vec2(90, 50),
    const [
      Vec2(95, 180),
      Vec2(235, 295),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(300, 150),
    ],
    [c, b, f],
    walls: [
      wall('upper-edge', 270, 115, 130),
      wall('lower-edge', 140, 390, 90),
    ],
    circuit: 2,
    ring: true,
  ),
  const Draft(
    'The last little idea',
    'Choose the complete three-part route through the hoop and timed release.',
    Vec2(305, 50),
    [
      Vec2(300, 180),
      Vec2(175, 295),
      Vec2(65, 370),
      Vec2(315, 390),
      Vec2(90, 155),
    ],
    [b, s, f],
    circuit: 2,
    ring: true,
  ),
  Draft(
    'Pocket Mayhem',
    'Set the ramp, spring and fan for the workshop final delivery through the release and ring.',
    const Vec2(90, 45),
    const [
      Vec2(95, 175),
      Vec2(235, 290),
      Vec2(315, 385),
      Vec2(55, 345),
      Vec2(300, 150),
    ],
    [r, s, f],
    walls: [
      wall('final-post', 210, 120, 100, math.pi / 2),
      wall('final-shelf', 145, 390, 90),
    ],
    circuit: 1,
    ring: true,
  ),
];

void main(List<String> arguments) {
  final authored = <GameLevel>[];
  final selection = arguments.isEmpty ? 'greenhouse' : arguments.first;
  final drafts = switch (selection) {
    'factory' => factory(),
    'clockwork' => clockwork(),
    'carnival' => carnival(),
    'grand' => grand(),
    _ => greenhouse(),
  };
  final firstId = switch (selection) {
    'factory' => 49,
    'clockwork' => 73,
    'carnival' => 97,
    'grand' => 121,
    _ => 25,
  };
  for (var i = 0; i < drafts.length; i++) {
    final draft = drafts[i];
    var level = author(draft, firstId + i);
    // Bounded source/goal refinements improve a single authored brief; they
    // never create extra counted puzzles. The accepted coordinates are explicit.
    if (level == null) {
      for (final offset in const [
        Vec2(0, 12),
        Vec2(0, -12),
        Vec2(12, 0),
        Vec2(-12, 0),
        Vec2(0, 24),
        Vec2(24, 0),
        Vec2(-24, 0),
      ]) {
        level = author(
          Draft(
            draft.title,
            draft.decision,
            draft.source + offset,
            draft.sockets,
            draft.kinds,
            walls: draft.walls,
            bowlY: draft.bowlY,
            circuit: draft.circuit,
            ring: draft.ring,
          ),
          firstId + i,
        );
        if (level != null) break;
      }
    }
    if (level == null) {
      for (final offset in const [-15.0, 15.0, -30.0]) {
        level = author(
          Draft(
            draft.title,
            draft.decision,
            draft.source,
            draft.sockets,
            draft.kinds,
            walls: draft.walls,
            bowlY: (draft.bowlY + offset).clamp(300, 475),
            circuit: draft.circuit,
            ring: draft.ring,
          ),
          firstId + i,
        );
        if (level != null) break;
      }
    }
    if (level != null) authored.add(level);
  }
  final out = File('tools/content/$selection.candidates.json');
  out.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(authored.map(encode).toList()),
  );
  stdout.writeln(
    'Validated ${authored.length}/${drafts.length}; explicit candidates written to ${out.path}',
  );
  if (authored.length != drafts.length) exitCode = 1;
}
