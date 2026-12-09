import 'dart:io';
import 'package:pocket_mayhem/game/game.dart';

void main() {
  var failed = false;
  var objectives = 0;
  final catalog = [...levels, ...dailyLevels];
  for (final level in catalog) {
    final sim = Simulation(level, level.solution);
    while (!sim.finished) {
      sim.advance(1 / 60);
    }
    final initial = Simulation(level, level.initialPlacements);
    while (!initial.finished) {
      initial.advance(1 / 60);
    }
    stdout.writeln(
      '${level.id.toString().padLeft(2)} ${level.title}: ${sim.status.name} '
      '${sim.elapsed.toStringAsFixed(2)}s ${sim.ballPosition}; initial=${initial.status.name}',
    );
    if (sim.status != SimulationStatus.won ||
        (level.id > 1 && initial.status == SimulationStatus.won)) {
      failed = true;
    }
    for (final goal in [
      level.craftGoal,
      level.remixGoal,
    ].whereType<MasteryGoal>()) {
      final alternative = Simulation(level, goal.solution);
      while (!alternative.finished) {
        alternative.advance(1 / 60);
      }
      objectives++;
      if (!alternative.meets(goal) || sim.meets(goal)) {
        stderr.writeln('Invalid optional objective ${level.id}/${goal.id}.');
        failed = true;
      }
    }
  }
  if (failed) {
    throw StateError('A content board or objective failed validation.');
  }
  stdout.writeln(
    'Validated ${levels.length} campaign, ${dailyLevels.length} daily, and $objectives optional objective solutions.',
  );
}
