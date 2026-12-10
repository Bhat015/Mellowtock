import 'package:flutter_test/flutter_test.dart';
import 'package:tidy_tuck/game/game.dart';

Level tiny() => Level(
  id: 't1',
  room: 0,
  number: 1,
  mask: ['...', '...'],
  pieces: const [
    PieceDef('a', 'spoon'), // I3
    PieceDef('b', 'knife', startRot: 1), // I4 (cannot fit vertically)
    PieceDef('c', 'cookie'),
    PieceDef('d', 'cookie'),
  ],
  solution: const [],
);

void applyHint(BoardState b, Hint h) {
  for (final e in h.evict) {
    b.remove(e);
  }
  b.remove(h.target.pieceId);
  b.setRotation(h.target.pieceId, h.target.rot);
  expect(b.place(h.target.pieceId, h.target.x, h.target.y), isTrue);
}

void main() {
  group('shapes', () {
    test('rotation is clockwise and normalised', () {
      final l = Shape.parse(['#..', '###']);
      final r1 = l.rotated(1);
      expect(r1.width, 2);
      expect(r1.height, 3);
      expect(r1.key, Shape.parse(['##', '#.', '#.']).key);
      expect(l.rotated(4).key, l.key);
    });
    test('symmetric shapes have fewer unique orientations', () {
      expect(Orientations(Shape.parse(['#'])).unique, [0]);
      expect(Orientations(Shape.parse(['##', '##'])).unique, [0]);
      expect(Orientations(Shape.parse(['###'])).unique, [0, 1]);
      expect(Orientations(Shape.parse(['#..', '###'])).unique.length, 4);
    });
    test('every catalogue item parses with an art-sized footprint', () {
      for (final k in itemKinds) {
        final s = k.shape;
        expect(s.size, inInclusiveRange(1, 6), reason: k.id);
        expect(s.width <= 5 && s.height <= 5, isTrue, reason: k.id);
      }
      expect(itemById.length, itemKinds.length, reason: 'ids must be unique');
      for (final r in rooms) {
        for (final k in [...r.kinds, for (final p in r.pairs) ...[p.$1, p.$2]]) {
          expect(itemById.containsKey(k), isTrue, reason: '${r.id}: $k');
        }
      }
    });
  });

  group('board rules', () {
    test('place, overlap, bounds and turning', () {
      final b = BoardState(tiny());
      expect(b.place('a', 0, 0), isTrue);
      expect(b.place('c', 1, 0), isFalse, reason: 'overlap');
      expect(b.place('c', 2, 1), isTrue);
      expect(b.fits('b', 0, 1, rot: 0), isFalse, reason: 'too long');
      expect(b.turn('c'), TurnOutcome.turnedInBox);
      expect(b.isPlaced('c'), isTrue);
      expect(b.turn('a'), TurnOutcome.poppedOut, reason: 'a vertical spoon needs 3 rows');
      expect(b.isPlaced('a'), isFalse);
      expect(b.rotationOf('a'), 1);
    });
    test('upright items never turn', () {
      final lv = Level(id: 'u', room: 2, number: 1, mask: ['.', '.'], pieces: const [PieceDef('j', 'juice_box')], solution: const []);
      final b = BoardState(lv);
      expect(b.turn('j'), TurnOutcome.upright);
      expect(b.rotationOf('j'), 0);
      expect(b.place('j', 0, 0), isTrue);
      expect(b.complete, isTrue);
    });
    test('compartments restrict where things go', () {
      final lv = Level(
        id: 'z', room: 5, number: 1, mask: ['..', '..'], zones: ['11', '22'],
        pieces: const [PieceDef('a', 'bolt', zone: 1), PieceDef('b', 'bolt', zone: 2)], solution: const [],
      );
      final b = BoardState(lv);
      expect(b.place('a', 0, 1), isFalse);
      expect(b.place('a', 0, 0), isTrue);
      expect(b.place('b', 0, 1), isTrue);
      expect(b.complete, isTrue);
    });
    test('pairs must touch before a box counts as tucked', () {
      final lv = Level(
        id: 'p', room: 4, number: 1, mask: ['....'],
        pieces: const [PieceDef('d', 'duckling', pair: 'e'), PieceDef('e', 'duckling', pair: 'd'), PieceDef('f', 'domino')],
        solution: const [],
      );
      final b = BoardState(lv);
      b.place('d', 0, 0);
      b.place('f', 1, 0);
      b.place('e', 3, 0);
      expect(b.allPlaced, isTrue);
      expect(b.complete, isFalse);
      expect(b.unmetPairs, hasLength(1));
      b.removeAll();
      b.place('d', 0, 0);
      b.place('e', 1, 0);
      b.place('f', 2, 0);
      expect(b.complete, isTrue);
    });
    test('fixed things and dividers block squares', () {
      final lv = Level(
        id: 'f', room: 1, number: 1, mask: ['..x', '...'],
        fixed: const [FixedDef('eraser', 0, 1, 0)],
        pieces: const [PieceDef('a', 'eraser'), PieceDef('b', 'sharpener')], solution: const [],
      );
      final b = BoardState(lv);
      expect(b.fits('a', 1, 1, rot: 0), isFalse);
      expect(b.place('a', 0, 0), isTrue);
      expect(b.place('b', 2, 1), isTrue);
      expect(b.complete, isTrue);
    });
    test('snapshots restore placements and turns', () {
      final b = BoardState(tiny());
      b.place('a', 0, 0);
      b.turn('b');
      final snap = b.snapshot();
      b.removeAll();
      b.restore(snap);
      expect(b.isPlaced('a'), isTrue);
      expect(b.rotationOf('b'), 2);
      final round = BoardSnapshot.fromJson(snap.toJson().cast<String, dynamic>());
      expect(BoardState(tiny(), from: round).isPlaced('a'), isTrue);
    });
  });

  group('solver', () {
    test('solves a small exact fit and counts distinct arrangements', () {
      final lv = Level(
        id: 's', room: 0, number: 1, mask: ['...', '...'],
        pieces: const [PieceDef('a', 'spoon'), PieceDef('b', 'fork')], solution: const [],
      );
      final r = Solver(lv).solve(limit: 10);
      expect(r.solvable, isTrue);
      // A spoon and a fork are interchangeable shapes: one arrangement.
      expect(r.solutions, 1);
      expect(r.first!.length, 2);
    });
    test('reports unsolvable boxes', () {
      final lv = Level(id: 'x', room: 0, number: 1, mask: ['...', '...'], pieces: const [PieceDef('a', 'knife'), PieceDef('b', 'peeler')], solution: const []);
      expect(Solver(lv).solve().solvable, isFalse);
    });
    test('respects pinned pieces', () {
      final lv = Level(id: 'q', room: 0, number: 1, mask: ['...', '...'],
          pieces: const [PieceDef('a', 'spoon'), PieceDef('b', 'cookie'), PieceDef('c', 'peeler')], solution: const []);
      expect(Solver(lv, pinned: {'b': const Placement('b', 1, 1, 0)}).solve().solvable, isFalse);
      expect(Solver(lv, pinned: {'b': const Placement('b', 0, 1, 0)}).solve().solvable, isTrue);
    });
  });

  group('generator', () {
    test('every room produces solvable, exact-fit boxes with its rule', () {
      for (final room in rooms) {
        final gen = BoxGenerator(room);
        for (final number in [1, 7, 15]) {
          final lv = gen.curate('${room.id}-$number', number, 11, 0.5, candidates: 2, maxTries: 400);
          expect(lv, isNotNull, reason: '${room.id} box $number');
          final level = lv!;
          final fixedArea = level.fixed.fold<int>(0, (a, f) => a + itemById[f.kind]!.shape.size);
          final area = level.pieces.fold<int>(0, (a, p) => a + p.item.shape.size);
          expect(area + fixedArea, level.openCells, reason: level.id);
          final b = BoardState(level);
          for (final s in level.solution) {
            b.setRotation(s.pieceId, s.rot);
            expect(b.place(s.pieceId, s.x, s.y), isTrue, reason: '${level.id} ${s.pieceId}');
          }
          expect(b.complete, isTrue, reason: level.id);
          if (room.id == 'toys') expect(level.pieces.any((p) => p.pair != null), isTrue);
          if (room.id == 'tools') expect(level.hasZones, isTrue);
          if (room.id == 'pencil' && number == 1) expect(level.fixed, isNotEmpty);
        }
      }
    });
    test('generation is deterministic', () {
      final a = BoxGenerator(rooms[3]).curate('x', 9, 5, .5, candidates: 2);
      final b = BoxGenerator(rooms[3]).curate('x', 9, 5, .5, candidates: 2);
      expect(a!.toJson().toString(), b!.toJson().toString());
    });
  });

  group('hints', () {
    test('following hints always finishes a box', () {
      final lv = BoxGenerator(rooms[0]).curate('h', 12, 3, .5, candidates: 1)!;
      final b = BoardState(lv);
      var guard = 0;
      while (!b.complete && guard++ < 40) {
        applyHint(b, findHint(b)!);
      }
      expect(b.complete, isTrue);
    });
    test('hints recover from a wrong arrangement', () {
      for (final room in [rooms[0], rooms[4], rooms[5]]) {
        final lv = BoxGenerator(room).curate('h2', 10, 8, .5, candidates: 1)!;
        final b = BoardState(lv);
        final first = lv.pieces.first;
        outer:
        for (var y = lv.height - 1; y >= 0; y--) {
          for (var x = lv.width - 1; x >= 0; x--) {
            if (b.place(first.id, x, y)) break outer;
          }
        }
        var guard = 0;
        while (!b.complete && guard++ < 60) {
          applyHint(b, findHint(b)!);
        }
        expect(b.complete, isTrue, reason: room.id);
      }
    });
  });

  test('daily boxes are stable, solvable and varied', () {
    final start = DateTime.utc(2026, 12, 1);
    final seen = <String>{};
    for (var i = 0; i < 40; i++) {
      final lv = dailyLevel(start.add(Duration(days: i)));
      expect(lv.stats!.solutions, greaterThan(0));
      seen.add(lv.mask.join('/') + lv.pieces.map((p) => p.kind).join());
    }
    expect(seen.length, 40, reason: 'no repeated daily boxes');
    expect(dailyLevel(DateTime.utc(2026, 12, 10)).toJson().toString(),
        dailyLevel(DateTime.utc(2026, 12, 10, 23)).toJson().toString());
  });
}
