// Curates optional objectives from real alternate routes and compiles explicit
// content records. It never adds filler when an authored brief fails validation.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:pocket_mayhem/game/model.dart';
import 'package:pocket_mayhem/game/simulation.dart';
import 'package:pocket_mayhem/game/serialization.dart';
import 'package:pocket_mayhem/game/legacy_levels.dart' show workshopLevels;
import 'author_campaign.dart' as author;

const worldNames = [
  'Biscuit Workshop',
  'Glasshouse Gardens',
  'Toybox Factory',
  'Clockwork Loft',
  'Rooftop Carnival',
  'Grand Contraption',
];

const workshopClues = [
  'The ramp already points toward the bowl. Watch the first delivery before editing.',
  'The bowl is left of the spout. Reverse the ramp so the biscuit also travels left.',
  'The high divider blocks the early crossing. Move the ramp to the lower socket.',
  'The fan must overlap the falling path; the far-side fan position cannot reach it.',
  'A small spring tilt changes the direction of its returning impulse.',
  'The first ramp sends right; the lower ramp turns the delivery back toward the bowl.',
  'The first fan crosses the table. The second adds lift near the landing.',
  'The ramp supplies speed. Aim the fan against that motion to shorten the crossing.',
  'Aim the first ramp left and let the low spring return the biscuit toward the center.',
  'Put the breeze before the spring so the bounce begins with useful sideways motion.',
  'Place the spring at the far lower socket and use the middle fan on the crossing.',
  'The upper fan is useful after the leftward start, while the spring redirects the fall.',
  'The higher spring socket gives enough room to clear the divider before the headwind.',
  'The spring and fan work above the shelf; the shelf is a real surface in the route.',
  'The first ramp must aim through the gap, with a leftward breeze beyond it.',
  'The fixed chute already starts the leftward trip. The spring catches it below.',
  'Use the upper spring and opposite upper ramp; the fixed ledge completes the bank.',
  'The low center fan is useful after the first breeze carries the biscuit through the tunnel.',
  'The second spring belongs in the middle lower socket, beyond the first bounce.',
  'The spring must clear the post; a rightward breeze stops the return from falling short.',
  'Aim across the ceiling with the ramp, then let the lower spring and headwind finish.',
  'The low right spring and the left horizontal ramp use opposite sides of the elbow.',
  'The spring begins near the spout. The upper middle ramp receives the returning biscuit.',
  'The upper ramp feeds the lower spring; the left-side breeze finishes the return.',
];

bool same(List<Placement> a, List<Placement> b) =>
    a.length == b.length &&
    a.every(
      (p) => b.any(
        (q) =>
            q.gadgetId == p.gadgetId &&
            q.socketIndex == p.socketIndex &&
            q.rotationIndex == p.rotationIndex,
      ),
    );
bool robust(GameLevel level, List<Placement> placements) {
  for (final offset in const [
    Vec2(-1.5, 0),
    Vec2(1.5, 0),
    Vec2(0, -1.5),
    Vec2(0, 1.5),
  ]) {
    if (author
            .run(level.copyWith(source: level.source + offset), placements)
            .status !=
        SimulationStatus.won) {
      return false;
    }
  }
  return true;
}

GameLevel addMastery(GameLevel level) {
  final baseline = author.run(level, level.solution);
  final baselineTrace = author.trace(level, level.solution);
  MasteryGoal? craft, remix;
  Checkpoint? bonus;
  var examined = 0;
  for (final arrangement in author.arrangements(level)) {
    if (same(arrangement, level.solution)) continue;
    final sim = author.run(level, arrangement);
    examined++;
    if (sim.status != SimulationStatus.won) continue;
    if (!robust(level, arrangement)) continue;
    if (craft == null && level.gadgets.length > 1) {
      final skipped = level.gadgets.where(
        (g) => !sim.touchedParts.contains(g.id),
      );
      final overlapsRemix =
          remix != null &&
          author
              .run(
                level.copyWith(checkpoints: [...level.checkpoints, bonus!]),
                arrangement,
              )
              .meets(remix);
      if (skipped.isNotEmpty && !overlapsRemix) {
        final omitted = skipped.first;
        final number = level.gadgets.indexOf(omitted) + 1;
        final candidate = MasteryGoal(
          id: 'craft',
          title: 'A lighter machine',
          description: 'Deliver without using ${omitted.kind.name} $number.',
          solution: arrangement,
          forbiddenPartIds: [omitted.id],
          maxGadgetsUsed: level.gadgets.length - 1,
        );
        if (baseline.meets(candidate)) {
          throw StateError('Trivial craft ${level.id}');
        }
        final margin =
            const [
              Vec2(-1.5, 0),
              Vec2(1.5, 0),
              Vec2(0, -1.5),
              Vec2(0, 1.5),
            ].every(
              (offset) => author
                  .run(
                    level.copyWith(source: level.source + offset),
                    arrangement,
                  )
                  .meets(candidate),
            );
        if (margin) craft = candidate;
      }
    }
    // A scenic route uses the full machine. This makes it a different challenge
    // from Craft's fewer-contact route, even when both appear on one board.
    if (remix == null &&
        level.gadgets.every((g) => sim.touchedParts.contains(g.id))) {
      final samples = author.trace(level, arrangement);
      SamplePoint? best;
      for (var i = 10; i < samples.length - 10; i += 4) {
        final p = samples[i].p;
        if (p.x < 28 || p.x > 372 || p.y < 75 || p.y > level.goal.top - 25) {
          continue;
        }
        var separation = double.infinity;
        for (var j = 0; j < baselineTrace.length; j += 3) {
          separation = math.min(separation, (p - baselineTrace[j].p).length);
        }
        if (separation < 65) continue;
        // Avoid obscuring a fixed obstacle, switch, or existing delivery marker.
        if (level.switches.any((s) => (s.position - p).length < 55) ||
            level.checkpoints.any((c) => (c.position - p).length < 55)) {
          continue;
        }
        if (best == null || separation > best.distance) {
          best = SamplePoint(p, separation);
        }
      }
      if (best != null) {
        final marker = Checkpoint(
          id: 'remix-ring',
          position: best.position,
          radius: 18,
        );
        final attempt = level.copyWith(
          checkpoints: [...level.checkpoints, marker],
        );
        final goal = MasteryGoal(
          id: 'remix',
          title: 'The scenic route',
          description: 'Pass through the bonus ring, then deliver the biscuit.',
          solution: arrangement,
          requiredCheckpointIds: ['remix-ring'],
        );
        if (author.run(attempt, arrangement).meets(goal) &&
            !author.run(attempt, level.solution).meets(goal) &&
            (craft == null ||
                !author.run(attempt, craft.solution).meets(goal))) {
          var margin = true;
          for (final offset in const [
            Vec2(-1.5, 0),
            Vec2(1.5, 0),
            Vec2(0, -1.5),
            Vec2(0, 1.5),
          ]) {
            if (!author
                .run(
                  attempt.copyWith(source: level.source + offset),
                  arrangement,
                )
                .meets(goal)) {
              margin = false;
              break;
            }
          }
          if (margin) {
            bonus = marker;
            remix = goal;
          }
        }
      }
    }
    if (craft != null && remix != null) break;
  }
  if (craft == null && remix == null) return level;
  final result = level.copyWith(
    craftGoal: craft,
    remixGoal: remix,
    checkpoints: [...level.checkpoints, ?bonus],
  );
  stdout.writeln(
    '${level.id}: ${craft == null ? '—' : 'craft'} / ${remix == null ? '—' : 'remix'} ($examined alternatives inspected)',
  );
  return result;
}

class SamplePoint {
  final Vec2 position;
  final double distance;
  SamplePoint(this.position, this.distance);
}

void main(List<String> args) {
  var campaign = <GameLevel>[
    for (var i = 0; i < workshopLevels.length; i++)
      workshopLevels[i].copyWith(
        worldIndex: 0,
        decision: workshopLevels[i].subtitle,
        hints: [
          workshopLevels[i].subtitle,
          workshopClues[i],
          'Compare one piece at a time with the shown placement. Start with the first useful contact.',
        ],
      ),
  ];
  for (final name in [
    'greenhouse',
    'factory',
    'clockwork',
    'carnival',
    'grand',
  ]) {
    campaign.addAll(
      decodeLevels(
        File('tools/content/$name.candidates.json').readAsStringSync(),
      ),
    );
  }
  campaign.sort((a, b) => a.id.compareTo(b.id));
  if (campaign.length != 144 ||
      !List.generate(
        144,
        (i) => i + 1,
      ).every((id) => campaign.any((l) => l.id == id))) {
    throw StateError(
      'All 144 individually validated campaign briefs must exist before compilation; currently ${campaign.length}.',
    );
  }
  final masteryPath = File('tools/content/campaign.mastery.json');
  campaign = args.contains('--reuse-mastery')
      ? decodeLevels(masteryPath.readAsStringSync())
      : campaign
            .map((level) => addMastery(level.copyWith(contentVersion: 2)))
            .toList();
  masteryPath.writeAsStringSync(
    const JsonEncoder.withIndent(
      '  ',
    ).convert(campaign.map(author.encode).toList()),
  );
  if (args.contains('--campaign-only')) {
    stdout.writeln('Campaign mastery saved; registry compilation deferred.');
    return;
  }
  final dailyPath = File('tools/content/daily.candidates.json');
  final dailies = dailyPath.existsSync()
      ? decodeLevels(dailyPath.readAsStringSync())
      : <GameLevel>[];
  if (dailies.length != 30) {
    File('tools/content/campaign.mastery.json').writeAsStringSync(
      const JsonEncoder.withIndent(
        '  ',
      ).convert(campaign.map(author.encode).toList()),
    );
    stdout.writeln(
      'Campaign mastery saved; waiting for 30 daily candidates (currently ${dailies.length}).',
    );
    return;
  }
  final codec = const JsonEncoder();
  final data =
      '// Generated by tools/content/finalize_campaign.dart from validated explicit records.\n'
      '// No random generation or scripted outcomes are used by the game.\n'
      "const campaignData = r'''[\n${campaign.map((l) => codec.convert(author.encode(l))).join(',\n')}\n]''';\n"
      "const dailyData = r'''[\n${dailies.map((l) => codec.convert(author.encode(l))).join(',\n')}\n]''';\n";
  File('lib/game/generated_content.dart').writeAsStringSync(data);
  File('lib/game/levels.dart').writeAsStringSync(
    "import 'model.dart';\nimport 'serialization.dart';\nimport 'generated_content.dart';\n\n"
    '/// Stable authored campaign IDs 1–144. All content ships offline.\n'
    'final List<GameLevel> levels = decodeLevels(campaignData);\n\n'
    '/// Independent curated daily remixes, IDs 1001–1030; a 30-entry repeating catalog.\n'
    'final List<GameLevel> dailyLevels = decodeLevels(dailyData);\n\n'
    '/// Reveals one misplaced gadget without editing the arrangement.\n'
    'Placement? nextHint(GameLevel level,List<Placement> current) {\n'
    '  for(final answer in level.solution) {\n'
    '    final placed=current.where((p)=>p.gadgetId==answer.gadgetId);\n'
    '    if(placed.isEmpty||placed.first.socketIndex!=answer.socketIndex||placed.first.rotationIndex!=answer.rotationIndex) { return answer; }\n'
    '  }\n  return null;\n}\n',
  );
  final ledger = StringBuffer('# Automated content quality ledger\n\n')
    ..writeln(
      '144 campaign puzzles and 30 separate daily remixes. Physics schema 2; source coordinates of campaign IDs 1–24 are preserved. Status: authored and automatically validated; physical-device playtesting remains separate.\n',
    )
    ..writeln(
      'The bounded kernel models one biscuit with ramps, springs, fans, bounce pads, belts, and contact-triggered latched shutters. Dominoes and articulated levers were deliberately replaced by explicit sensor circuits and conveyor timing; no rigid-body behavior or placeholder animation is claimed.\n',
    )
    ..writeln(
      'New routes come from individual briefs and bounded discrete search. Source/goal refinement repairs a failed brief without creating extra counted levels. Accepted coordinates, controls, starts, solutions, objective predicates and hints are compiled as explicit data. No runtime random layouts exist.\n',
    )
    ..writeln(
      'Validation: canonical delivery, failing initial setup except tutorial 1, contacted/essential helpers on new canonical routes, ±1.5 source perturbations on new routes, physically closed-switch failures, and separately validated nontrivial mastery. The regression suite also verifies 30/60/120 Hz outcomes and stable legacy geometry.\n',
    )
    ..writeln(
      '| ID | World | Puzzle | Decision | Canonical seconds | Craft | Remix |',
    )
    ..writeln('| --- | --- | --- | --- | ---: | --- | --- |');
  for (final level in [...campaign, ...dailies]) {
    final sim = author.run(level, level.solution);
    if (sim.status != SimulationStatus.won) {
      throw StateError('Final canonical failed ${level.id}');
    }
    for (final goal in [
      level.craftGoal,
      level.remixGoal,
    ].whereType<MasteryGoal>()) {
      if (!author.run(level, goal.solution).meets(goal) || sim.meets(goal)) {
        throw StateError('Invalid/trivial mastery ${level.id}/${goal.id}');
      }
    }
    ledger.writeln(
      '| ${level.id} | ${worldNames[level.worldIndex]} | ${level.title} | ${level.decision.replaceAll('|', '/')} | ${sim.elapsed.toStringAsFixed(2)} | ${level.craftGoal == null ? '—' : 'Validated'} | ${level.remixGoal == null ? '—' : 'Validated'} |',
    );
  }
  File('tools/content/QUALITY_LEDGER.md').writeAsStringSync(ledger.toString());
  stdout.writeln(
    'Compiled ${campaign.length} campaign + ${dailies.length} daily; Craft ${campaign.where((l) => l.craftGoal != null).length}; Remix ${campaign.where((l) => l.remixGoal != null).length}.',
  );
}
