// Emit control steps for real-UI captures; never changes the game's saved state.
import 'dart:convert';
import 'dart:io';
import 'package:pocket_mayhem/game/game.dart';

void main() {
  stdout.writeln(
    jsonEncode([
      for (final level in levels)
        {
          'id': level.id,
          'title': level.title,
          'worldIndex': level.worldIndex,
          'initial': [
            for (final p in level.initialPlacements)
              [p.gadgetId, p.socketIndex, p.rotationIndex],
          ],
          'solution': [
            for (final p in level.solution)
              [p.gadgetId, p.socketIndex, p.rotationIndex],
          ],
          'gadgets': [
            for (final g in level.gadgets)
              {'id': g.id, 'kind': g.kind.name, 'rotations': g.angles.length},
          ],
          'sockets': level.sockets.length,
        },
    ]),
  );
}
