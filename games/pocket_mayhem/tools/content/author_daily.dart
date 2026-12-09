// Offline authoring/validation only. The app loads the explicit JSON results;
// it never performs this search or generates a runtime daily board.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:pocket_mayhem/game/model.dart';
import 'package:pocket_mayhem/game/simulation.dart';
import 'package:pocket_mayhem/game/serialization.dart';
import 'package:pocket_mayhem/game/legacy_levels.dart';
import 'author_campaign.dart' as author;

const outputPath = 'tools/content/daily.candidates.json';
const _titles = <String, List<String>>{
  'foundational': [
    'A different breakfast',
    'Second shelf snack',
    'Corner delivery',
    'The return cup',
    'A gentler landing',
    'Biscuit detour',
  ],
  'fan': [
    'A change in the breeze',
    'Crosswind cup',
    'Leafside landing',
    'The sideways gust',
    'A quieter current',
  ],
  'switch': [
    'A different dispatch',
    'Second chute',
    'Release and return',
    'Another way through',
    'The shifted parcel',
  ],
  'belt': [
    'The other conveyor',
    'Clockwork snack',
    'New delivery point',
    'A longer handoff',
    'After the moving shelf',
  ],
  'mixed': [
    'Behind the ribbon',
    'One more turn',
    'The roaming cup',
    'A bright detour',
    'Carnival crossing',
    'A different finale',
    'The late arrival',
    'Three-piece reroute',
    'Last little surprise',
  ],
};

Simulation atRate(GameLevel level, List<Placement> placements, int fps) {
  final sim = Simulation(level, placements);
  while (!sim.finished) {
    sim.advance(1 / fps);
  }
  return sim;
}

GameLevel dailyCopy(
  GameLevel base, {
  required int id,
  required String title,
  required RectBounds goal,
  required List<Placement> solution,
  required List<String> hints,
  required String decision,
}) => GameLevel(
  id: id,
  title: title,
  subtitle: decision,
  worldIndex: (base.id - 1) ~/ 24,
  parTime: base.parTime,
  source: base.source,
  sourceVelocity: base.sourceVelocity,
  goal: goal,
  fixedParts: base.fixedParts,
  gadgets: base.gadgets,
  sockets: base.sockets,
  initialPlacements: base.solution,
  solution: solution,
  switches: base.switches,
  checkpoints: base.checkpoints,
  requiredCheckpointIds: base.requiredCheckpointIds,
  hints: hints,
  decision: decision,
);

String arrangementKey(List<Placement> value) => value
    .map((p) => '${p.gadgetId}:${p.socketIndex}:${p.rotationIndex}')
    .join('|');

String baseGeometry(GameLevel base) => jsonEncode({
  'source': author.vec(base.source),
  'velocity': author.vec(base.sourceVelocity),
  'fixed': base.fixedParts.map(author.part).toList(),
  'gadgets': author.encode(base)['gadgets'],
  'sockets': base.sockets.map(author.vec).toList(),
  'goal': [base.goal.left, base.goal.top, base.goal.width, base.goal.height],
});

bool allUsed(GameLevel level, Simulation sim) =>
    level.gadgets.every((g) => sim.touchedParts.contains(g.id));

bool clearBowl(GameLevel level, List<Placement> placements) {
  final r = RectBounds(
    level.goal.left - 4,
    level.goal.top - 4,
    level.goal.width + 8,
    level.goal.height + 8,
  );
  for (final part in level.resolveParts(placements)) {
    if (part.kind == PartKind.fan) {
      final x = part.position.x.clamp(r.left, r.right);
      final y = part.position.y.clamp(r.top, r.bottom);
      if ((part.position - Vec2(x, y)).length < 20) return false;
      continue;
    }
    final a = part.start, b = part.end;
    final dx = b.x - a.x, dy = b.y - a.y;
    var low = 0.0, high = 1.0;
    var outside = false;
    for (final (p, q) in [
      (-dx, a.x - r.left),
      (dx, r.right - a.x),
      (-dy, a.y - r.top),
      (dy, r.bottom - a.y),
    ]) {
      if (p.abs() < 1e-10) {
        if (q < 0) {
          outside = true;
          break;
        }
      } else if (p < 0) {
        low = math.max(low, q / p);
      } else {
        high = math.min(high, q / p);
      }
    }
    if (!outside && low <= high) return false;
  }
  return true;
}

bool robust(GameLevel level) {
  for (final fps in [30, 60, 120]) {
    final sim = atRate(level, level.solution, fps);
    if (sim.status != SimulationStatus.won || !allUsed(level, sim)) {
      return false;
    }
  }
  for (final dx in [-1.5, 0.0, 1.5]) {
    for (final dy in [-1.5, 0.0, 1.5]) {
      final adjusted = level.copyWith(source: level.source + Vec2(dx, dy));
      if (author.run(adjusted, adjusted.solution).status !=
          SimulationStatus.won) {
        return false;
      }
    }
  }
  return true;
}

bool essential(GameLevel level) {
  // Every editable piece has a causal job in the chosen route.
  for (final g in level.gadgets) {
    final placements = level.solution.where((p) => p.gadgetId != g.id).toList();
    final reduced = level.copyWith(
      gadgets: level.gadgets.where((other) => other.id != g.id).toList(),
      solution: placements,
    );
    if (author.run(reduced, placements).status == SimulationStatus.won) {
      return false;
    }
  }
  if (author.run(level.copyWith(gadgets: [], solution: []), []).status ==
      SimulationStatus.won) {
    return false;
  }
  // A switch puzzle must still need its circuit after the bowl has moved.
  if (level.switches.isNotEmpty &&
      author.run(level.copyWith(switches: []), level.solution).status ==
          SimulationStatus.won) {
    return false;
  }
  return true;
}

String playerKind(PartKind kind) =>
    kind == PartKind.bumper ? 'bounce pad' : kind.name;

List<String> hintsFor(
  GameLevel base,
  RectBounds goal,
  List<Placement> solution,
  List<author.Sample> samples, {
  List<Placement>? initialPlacements,
}) {
  final location = goal.center.x < 140
      ? 'left side'
      : goal.center.x > 260
      ? 'right side'
      : 'center';
  final height = goal.top < 360 ? 'raised ' : '';
  final order = base.gadgets.toList()
    ..sort(
      (a, b) => samples
          .indexWhere((s) => s.touched.contains(a.id))
          .compareTo(samples.indexWhere((s) => s.touched.contains(b.id))),
    );
  final sequence = order.length == 1
      ? 'Make the ${playerKind(order.first.kind)} meet the biscuit before it drops toward the new cup.'
      : order.first.kind == order.last.kind
      ? 'The first ${playerKind(order.first.kind)} needs to feed the next one. Watch the gap between them.'
      : 'The ${playerKind(order.first.kind)} should act before the ${playerKind(order.last.kind)}. Each piece has a part in this delivery.';
  final initial = initialPlacements ?? base.solution;
  final changed = order.firstWhere((gadget) {
    final target = solution.firstWhere((p) => p.gadgetId == gadget.id);
    final before = initial.firstWhere((p) => p.gadgetId == gadget.id);
    return target.socketIndex != before.socketIndex ||
        target.rotationIndex != before.rotationIndex;
  });
  final target = solution.firstWhere((p) => p.gadgetId == changed.id);
  final before = initial.firstWhere((p) => p.gadgetId == changed.id);
  final choice = target.socketIndex != before.socketIndex
      ? 'Move the ${playerKind(changed.kind)} from spot ${before.socketIndex + 1} to spot ${target.socketIndex + 1}, then watch its next run.'
      : 'Turn the ${playerKind(changed.kind)} at spot ${before.socketIndex + 1} to ${(changed.angles[target.rotationIndex] * 180 / math.pi).round()}°, then watch its exit.';
  return [
    'Aim for the ${height}cup near the $location. The starting arrangement sends the biscuit elsewhere.',
    sequence,
    choice,
  ];
}

GameLevel? remix(GameLevel base, int id, String title) {
  final unbounded = base.copyWith(goal: const RectBounds(500, 600, 68, 34));
  final oldKey = arrangementKey(base.solution);
  final heights = [
    base.goal.top - 60,
    base.goal.top + 20,
    base.goal.top - 100,
    base.goal.top,
    base.goal.top - 30,
  ].map((y) => y.clamp(260.0, 470.0).toDouble()).toSet();
  var searched = 0;
  for (final solution in author.arrangements(base)) {
    if (arrangementKey(solution) == oldKey) continue;
    searched++;
    if (searched > 12000) break;
    final samples = author.trace(unbounded, solution);
    for (final y in heights) {
      for (var i = 1; i < samples.length; i++) {
        final before = samples[i - 1], current = samples[i];
        if (before.p.y >= y ||
            current.p.y < y ||
            current.v.y <= 50 ||
            current.t < .65 ||
            current.t > 8 ||
            !base.gadgets.every((g) => current.touched.contains(g.id))) {
          continue;
        }
        final x =
            before.p.x +
            (current.p.x - before.p.x) *
                (y - before.p.y) /
                (current.p.y - before.p.y);
        if (x < 44 || x > 356) continue;
        final goal = RectBounds(x - 34, y, 68, 34);
        if ((goal.center - base.goal.center).length < 65) continue;
        final delta = goal.center - base.goal.center;
        final direction = delta.x < 0 ? 'left' : 'right';
        final decision =
            'Reroute the ${base.gadgets.map((g) => playerKind(g.kind)).join(' and ')} delivery toward the new cup on the $direction; the old arrangement misses it.';
        var level = dailyCopy(
          base,
          id: id,
          title: title,
          goal: goal,
          solution: solution,
          hints: hintsFor(base, goal, solution, samples.take(i + 1).toList()),
          decision: decision,
        );
        if (!clearBowl(level, solution)) continue;
        final sim = author.run(level, solution);
        if (sim.status != SimulationStatus.won || !allUsed(level, sim)) {
          continue;
        }
        if (author.run(level, base.solution).status == SimulationStatus.won) {
          continue;
        }
        if (!base.switches.every((s) => sim.triggeredSwitches.contains(s.id))) {
          continue;
        }
        if (!essential(level) || !robust(level)) continue;
        if (!clearBowl(level, level.initialPlacements)) {
          final clearInitial =
              [base.initialPlacements, ...author.arrangements(base)].where(
                (p) =>
                    clearBowl(level, p) &&
                    author.run(level, p).status == SimulationStatus.lost,
              );
          if (clearInitial.isEmpty) continue;
          level = level.copyWith(initialPlacements: clearInitial.first);
        }
        stdout.writeln(
          'ACCEPT $id from ${base.id}: $title; delta=${(goal.center - base.goal.center).length.toStringAsFixed(1)}, searched=$searched, time=${sim.elapsed.toStringAsFixed(2)}',
        );
        return level.copyWith(
          parTime: sim.elapsed.ceilToDouble() + 1,
          hints: hintsFor(
            base,
            goal,
            solution,
            samples.take(i + 1).toList(),
            initialPlacements: level.initialPlacements,
          ),
        );
      }
    }
  }
  stdout.writeln('NO REMIX base ${base.id} ${base.title}; searched=$searched');
  return null;
}

void verifyFile() {
  final data = jsonDecode(File(outputPath).readAsStringSync()) as List;
  if (data.length != 30) {
    throw StateError(
      'Expected 30 daily authoring records, found ${data.length}',
    );
  }
  final levels = decodeLevels(jsonEncode(data));
  final ids = <int>{};
  for (var i = 0; i < levels.length; i++) {
    final level = levels[i];
    final evidence = data[i]['authoring'] as Map;
    final originalGoal = evidence['originalGoal'] as List;
    final originalCenter = Vec2(
      (originalGoal[0] as num).toDouble() + (originalGoal[2] as num) / 2,
      (originalGoal[1] as num).toDouble() + (originalGoal[3] as num) / 2,
    );
    if ((level.goal.center - originalCenter).length < 65) {
      throw StateError('Daily ${level.id} does not meaningfully move its goal');
    }
    final originalSolution = (evidence['sourceSolution'] as List)
        .map((p) => Placement(p[0] as String, p[1] as int, p[2] as int))
        .toList();
    if (!clearBowl(level, level.solution) ||
        !clearBowl(level, level.initialPlacements)) {
      throw StateError('A part overlaps the bowl in ${level.id}');
    }
    if (!ids.add(level.id) || level.id != 1001 + i) {
      throw StateError('Invalid daily IDs');
    }
    if (level.hints.length != 3 ||
        level.hints.toSet().length != 3 ||
        level.decision.isEmpty) {
      throw StateError('Missing helpful hints ${level.id}');
    }
    if (level.craftGoal != null || level.remixGoal != null) {
      throw StateError('Unplanned daily mastery');
    }
    if (!robust(level) || !essential(level)) {
      throw StateError('Solution failed ${level.id}');
    }
    for (final fps in [30, 60, 120]) {
      if (atRate(level, originalSolution, fps).status !=
          SimulationStatus.lost) {
        throw StateError(
          'Source campaign solution still wins daily ${level.id}',
        );
      }
      if (atRate(level, level.initialPlacements, fps).status !=
          SimulationStatus.lost) {
        throw StateError('Initial arrangement unexpectedly wins ${level.id}');
      }
    }
  }
  stdout.writeln(
    'VERIFIED ${levels.length} explicit daily puzzles: canonical, initial and source solutions at 30/60/120 Hz, nine source offsets, causal gadget/circuit checks, and clear bowls.',
  );
}

void main(List<String> args) {
  if (args.contains('--refresh-hints')) {
    final records = jsonDecode(File(outputPath).readAsStringSync()) as List;
    for (final data in records) {
      final level = decodeLevel(data as Map<String, dynamic>);
      data['hints'] = hintsFor(
        level,
        level.goal,
        level.solution,
        author.trace(level, level.solution),
        initialPlacements: level.initialPlacements,
      );
      for (final key in ['subtitle', 'decision']) {
        data[key] = (data[key] as String).replaceAll('bumper', 'bounce pad');
      }
    }
    File(outputPath).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(records)}\n',
    );
    verifyFile();
    return;
  }
  if (args.contains('--verify')) {
    verifyFile();
    return;
  }
  final byWorld = <int, List<GameLevel>>{0: workshopLevels};
  for (final (world, file) in [
    (1, 'greenhouse'),
    (2, 'factory'),
    (3, 'clockwork'),
    (4, 'carnival'),
    (5, 'grand'),
  ]) {
    byWorld[world] = decodeLevels(
      File('tools/content/$file.candidates.json').readAsStringSync(),
    );
  }
  final pools = <String, List<GameLevel>>{
    'foundational': byWorld[0]!
        .where(
          (b) =>
              b.id != 2 &&
              b.gadgets.length <= 2 &&
              b.gadgets.every(
                (g) => [PartKind.ramp, PartKind.spring].contains(g.kind),
              ),
        )
        .toList(),
    'fan': byWorld[1]!
        .where((b) => b.gadgets.any((g) => g.kind == PartKind.fan))
        .toList(),
    'switch': byWorld[2]!.where((b) => b.switches.isNotEmpty).toList(),
    'belt': byWorld[3]!
        .where((b) => b.gadgets.any((g) => g.kind == PartKind.belt))
        .toList(),
    'mixed': [
      for (
        var i = 0;
        i < math.max(byWorld[4]!.length, byWorld[5]!.length);
        i++
      ) ...[
        if (i < byWorld[4]!.length) byWorld[4]![i],
        if (i < byWorld[5]!.length) byWorld[5]![i],
      ],
    ].where((base) => base.gadgets.length == 3).toList(),
  };
  final records = <Map<String, Object?>>[];
  final used = <String>{};
  for (final entry in _titles.entries) {
    var accepted = 0;
    for (final base in pools[entry.key]!) {
      if (accepted == entry.value.length) break;
      final geometry = baseGeometry(base);
      if (used.contains(geometry)) continue;
      final level = remix(base, 1001 + records.length, entry.value[accepted]);
      if (level == null) continue;
      used.add(geometry);
      records.add({
        ...author.encode(level),
        'authoring': {
          'family': entry.key,
          'sourceCampaignId': base.id,
          'sourceSolution': base.solution.map(author.placement).toList(),
          'originalGoal': [
            base.goal.left,
            base.goal.top,
            base.goal.width,
            base.goal.height,
          ],
          'minimumGoalDisplacement': 65,
          'validatedFrameRates': [30, 60, 120],
          'sourcePerturbation': 1.5,
        },
      });
      accepted++;
      File(outputPath).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(records)}\n',
      );
    }
    stdout.writeln('FAMILY ${entry.key}: $accepted/${entry.value.length}');
  }
  verifyFile();
  if (records.length != 30) exitCode = 1;
}
