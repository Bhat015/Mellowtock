import 'dart:io';
import 'package:pocket_mayhem/game/game.dart';

void main() {
  var failed = false;
  for (final level in levels) {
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
  }
  if (failed) throw StateError('A campaign board failed validation.');
}
