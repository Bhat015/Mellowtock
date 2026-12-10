import 'board.dart';
import 'level.dart';
import 'shapes.dart';
import 'solver.dart';

/// One helpful move: put [target] in place, after returning [evict] to the tray.
class Hint {
  const Hint(this.target, this.evict);
  final Placement target;
  final List<String> evict;
}

/// Finds a hint that keeps as much of the player's work as possible.
Hint? findHint(BoardState board, {int nodeLimit = 250000}) {
  final level = board.level;
  SolveResult run(Map<String, Placement> pins) =>
      Solver(level, pinned: pins).solve(limit: 1, nodeLimit: nodeLimit);

  var pins = Map.of(board.placed);
  var result = run(pins);
  var evict = <String>[];
  if (!result.solvable) {
    for (final id in board.placed.keys.toList().reversed) {
      final fewer = Map.of(pins)..remove(id);
      final r = run(fewer);
      if (r.solvable) {
        result = r;
        evict = [id];
        pins = fewer;
        break;
      }
    }
  }
  if (!result.solvable) {
    pins = {};
    result = run(pins);
    if (!result.solvable || result.first == null) return null;
    final solution = result.first!;
    // Keep pieces that already match the fresh solution.
    final keep = <String>{
      for (final p in solution)
        if (board.placed[p.pieceId] == p) p.pieceId,
    };
    final target = _firstUseful(board, solution, keep);
    if (target == null) return null;
    final targetCells = target.cellsFor(level.piece(target.pieceId).kind).toSet();
    final blockers = <String>{};
    for (final c in targetCells) {
      final who = board.occupant(c.x, c.y);
      if (who != null && who != '#' && who != target.pieceId) blockers.add(who);
    }
    return Hint(target, blockers.toList());
  }
  final target = _firstUseful(board, result.first!, pins.keys.toSet());
  if (target == null) return null;
  return Hint(target, evict);
}

/// The solution placement that fills the first empty square in reading order.
Placement? _firstUseful(BoardState board, List<Placement> solution, Set<String> keep) {
  final level = board.level;
  final pending = [for (final p in solution) if (!keep.contains(p.pieceId)) p];
  if (pending.isEmpty) return null;
  Cell? firstEmpty;
  outer:
  for (var y = 0; y < level.height; y++) {
    for (var x = 0; x < level.width; x++) {
      if (level.isOpen(x, y) && board.occupant(x, y) == null) {
        firstEmpty = Cell(x, y);
        break outer;
      }
    }
  }
  if (firstEmpty != null) {
    for (final p in pending) {
      if (p.cellsFor(level.piece(p.pieceId).kind).contains(firstEmpty)) return p;
    }
  }
  return pending.first;
}
