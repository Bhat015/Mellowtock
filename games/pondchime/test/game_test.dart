import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pondchime/game.dart';

import '../tools/audit.dart';

typedef _P = Point<double>;

const _square = <_P>[
  Point(.1, .1),
  Point(.9, .1),
  Point(.9, .9),
  Point(.1, .9),
];

Pond _example({
  List<_P> pads = _square,
  List<_P> flies = const [Point(.4, .3)],
  List<_P> moths = const [],
  Set<int> flowers = const {},
}) => Pond(
  id: 'test',
  title: 'Test',
  chapter: 0,
  pads: pads,
  flies: flies,
  moths: moths,
  flowers: flowers,
  notes: List.generate(pads.length, (i) => i),
  solution: const [0, 1, 2],
);

void _checkHint(Pond p) {
  for (final start in p.solution.indexed) {
    for (final step in [1, -1]) {
      final stops = [
        for (var i = 0; i < p.par; i++)
          p.solution[(start.$1 + i * step) % p.par],
      ];
      for (var i = 0; i <= p.par; i++) {
        expect(
          trouble(p, stops.sublist(0, i), closing: false),
          isNull,
          reason: p.id,
        );
      }
      expect(trouble(p, stops, closing: true), isNull, reason: p.id);
    }
  }
}

// For each extendable draft, find the minimum final length among all
// winning songs. Pad indices are single digits in this eight-pad catalog.
Audit _checkCompletions(Pond pond) {
  final lengths = <String, int>{};
  final result = audit(
    pond,
    onWin: (route) {
      for (var start = 0; start < route.length; start++) {
        for (final step in [1, -1]) {
          var key = '';
          for (var i = 0; i < route.length; i++) {
            key += route[(start + i * step) % route.length].toString();
            lengths[key] = min(lengths[key] ?? route.length, route.length);
          }
        }
      }
    },
  );
  expect(nextHint(pond, []), pond.solution.first);
  for (var i = 0; i < pond.pads.length; i++) {
    expect(lengths, contains('$i'), reason: pond.id);
  }
  for (final MapEntry(:key, value: length) in lengths.entries) {
    final route = key.split('').map(int.parse).toList(growable: false);
    final next = nextHint(pond, route);
    if (length == route.length) {
      expect(next, route.first, reason: '${pond.id} $key should close');
    } else {
      expect(
        lengths['$key$next'],
        length,
        reason: '${pond.id} $key hint $next',
      );
    }
  }
  return result;
}

// Distances in units of board width on the 0.84 aspect play surface.
_P _scale(_P p) => Point(p.x, p.y / .84);

double _gap(_P a, _P b, _P p) {
  final ab = b - a;
  final ap = p - a;
  final t =
      (ap.x * ab.x + ap.y * ab.y) / ab.squaredDistanceTo(const Point(0, 0));
  return p.distanceTo(a + ab * t.clamp(0.0, 1.0));
}

void main() {
  group('Route rules', () {
    test(
      'Keep drafts, require three stops and reject bad indices or repeats',
      () {
        final p = _example();
        for (final partial in <List<int>>[
          [],
          [0],
          [0, 1],
        ]) {
          expect(trouble(p, partial, closing: false), isNull);
          expect(trouble(p, partial, closing: true), contains('three'));
        }
        for (final route in [
          [-1],
          [4],
          [0, 1, 4],
          [1, 0, 1],
          [1, 2, 3, 1],
        ]) {
          for (final closing in [true, false]) {
            expect(trouble(p, route, closing: closing), isNotNull);
          }
        }
      },
    );

    test('Reject crossings in the draft and on the final leg home', () {
      final p = _example();
      expect(trouble(p, [0, 2, 1, 3], closing: false), contains('cross'));
      expect(trouble(p, [0, 1, 3, 2], closing: false), isNull);
      expect(trouble(p, [0, 1, 3, 2], closing: true), contains('cross'));
    });

    test('A lily exactly on a leg must be visited in order', () {
      final p = _example(pads: [..._square, const Point(.5, .1)]);
      expect(trouble(p, [0, 1], closing: false), contains('between'));
      expect(trouble(p, [0, 4, 1, 2], closing: true), isNull);
      expect(trouble(p, [0, 4, 1], closing: true), isNotNull);
      expect(trouble(p, [0, 4, 1, 0], closing: false), isNotNull);
      expect(trouble(p, [4, 0, 1], closing: false), contains('between'));
    });

    test('No insect may sit on the boundary, including the return leg', () {
      final p = _example(flies: [const Point(.35, .35)]);
      expect(trouble(p, [0, 1, 2], closing: false), isNull);
      expect(trouble(p, [0, 1, 2], closing: true), contains('firefly'));
      final q = _example(moths: [const Point(.5, .1)]);
      expect(trouble(q, [0, 1], closing: false), contains('moth'));
      expect(trouble(q, [1, 2, 3, 0], closing: true), contains('moth'));
    });

    test('All fireflies inside, all moths outside and all flowers visited', () {
      const route = [0, 1, 2];
      final p = _example(flies: [const Point(.4, .3), const Point(.2, .8)]);
      expect(trouble(p, route, closing: false), isNull);
      expect(trouble(p, route, closing: true), contains('firefly'));
      final q = _example(moths: [const Point(.7, .2), const Point(.2, .8)]);
      expect(trouble(q, route, closing: true), contains('moth'));
      final r = _example(flowers: {0, 3});
      expect(trouble(r, route, closing: true), contains('lotus'));
      expect(trouble(r, [...route, 3], closing: true), isNull);
    });

    test('A notch can leave a moth out and a ray can pass a vertex', () {
      final p = _example(
        pads: [..._square, const Point(.5, .5)],
        flies: [const Point(.3, .5)],
        moths: [const Point(.5, .75)],
      );
      expect(trouble(p, [0, 1, 2, 3], closing: true), contains('moth'));
      expect(trouble(p, [0, 1, 2, 4, 3], closing: true), isNull);
      expect(trouble(p, [3, 4, 2, 1, 0], closing: true), isNull);
    });
  });

  group('Campaign', () {
    test(
      'Stable ordered IDs, chapter rules and one distinct sound per pad',
      () {
        expect(campaign, hasLength(36));
        expect(campaign.map((p) => p.title).toSet(), hasLength(36));
        for (final (i, p) in campaign.indexed) {
          expect(p.id, 'pond-${(i + 1).toString().padLeft(2, '0')}');
          expect(p.chapter, i ~/ 9);
          expect(p.pads.length, inInclusiveRange(3, 8));
          expect(p.flies, isNotEmpty);
          expect(p.moths.isNotEmpty, p.chapter.isOdd);
          expect(p.flowers.isNotEmpty, p.chapter >= 2);
          expect(p.notes.length, p.pads.length);
          expect(p.notes.toSet(), hasLength(p.pads.length));
          expect(p.notes, everyElement(inInclusiveRange(0, 7)));
          expect(p.par, inInclusiveRange(3, 6));
        }
      },
    );

    test('Every hint prefix, start and direction is playable', () {
      for (final pond in campaign) {
        _checkHint(pond);
      }
    });

    test('Reed Tip can start with the fourth lily and still earn a pearl', () {
      final pond = campaign[1];
      final route = [3];
      expect(pond.solution, isNot(contains(3)));
      for (var i = 1; i < pond.par; i++) {
        final next = nextHint(pond, route);
        expect(next, isNotNull);
        route.add(next!);
      }
      expect(nextHint(pond, route), 3);
      expect(trouble(pond, route, closing: true), isNull);
      expect(nextHint(pond, [0, 1, 2, 3]), 0);
    });

    test('A dead end needs undo, while a longer-only song gets a hint', () {
      final hush = campaign[9];
      expect(trouble(hush, [2, 3], closing: false), isNull);
      expect(nextHint(hush, [2, 3]), isNull);
      expect(nextHint(hush, [2]), isNotNull);
      expect(nextHint(hush, [3, 3]), isNull);
      final sparks = campaign[2];
      expect(nextHint(sparks, [2]), isNotNull);
      expect(nextHint(sparks, [2, 1, 0]), 3);
    });

    test(
      'Independent solver checks every cycle, first stop and winnable prefix',
      () {
        final results = campaign.map(_checkCompletions).toList();
        expect(results.fold(0, (n, r) => n + r.cycles), 37254);
        expect(results.fold(0, (n, r) => n + r.wins), 235);
        expect(results.where((r) => r.longest > r.shortest), hasLength(34));
      },
    );

    test('Targets are separated, and no possible leg grazes an insect', () {
      for (final p in campaign) {
        final pads = p.pads.map(_scale).toList();
        final bugs = [...p.flies, ...p.moths].map(_scale).toList();
        for (final pos in [...p.pads, ...p.flies, ...p.moths]) {
          expect(pos.x, inInclusiveRange(.11, .89), reason: p.id);
          expect(pos.y, inInclusiveRange(.10, .90), reason: p.id);
        }
        for (final (i, a) in bugs.indexed) {
          for (final b in [...bugs.skip(i + 1), ...pads]) {
            expect(a.distanceTo(b), greaterThanOrEqualTo(.16), reason: p.id);
          }
        }
        for (final (i, a) in pads.indexed) {
          for (final b in pads.skip(i + 1)) {
            expect(a.distanceTo(b), greaterThanOrEqualTo(.24), reason: p.id);
            for (final c in pads) {
              if (c == a || c == b) continue;
              expect(_gap(a, b, c), greaterThanOrEqualTo(.07), reason: p.id);
            }
            for (final bug in bugs) {
              expect(_gap(a, b, bug), greaterThanOrEqualTo(.05), reason: p.id);
            }
          }
        }
        final stops = p.solution.map((i) => pads[i]).toList();
        var before = stops.last;
        for (final stop in stops) {
          for (final c in pads) {
            if (c != before && c != stop) {
              expect(
                _gap(before, stop, c),
                greaterThanOrEqualTo(.11),
                reason: p.id,
              );
            }
          }
          before = stop;
        }
      }
    });
  });

  group('Daily songs', () {
    test(
      'Identity changes at UTC midnight, independent of the caller zone',
      () {
        final night = DateTime.parse('2028-03-01T05:29:59+05:30');
        final next = night.add(const Duration(seconds: 1));
        expect(dailyPond(night).id, 'daily-2028-02-29');
        expect(dailyPond(night.toLocal()).pads, dailyPond(night).pads);
        expect(dailyPond(next.toLocal()).id, 'daily-2028-03-01');
      },
    );

    test('All 132 layouts repeat on schedule, with distinct date IDs', () {
      final start = DateTime.utc(2026, 12, 18);
      final layouts = <String>{};
      final sources = <String>{};
      for (var i = 0; i < 132; i++) {
        final p = dailyPond(start.add(Duration(days: i)));
        final repeat = dailyPond(start.add(Duration(days: i + 132)));
        expect(repeat.id, isNot(p.id));
        expect(repeat.pads, p.pads);
        expect(repeat.notes, p.notes);
        layouts.add(p.pads.toString());
        sources.add(p.title);
        final source = campaign.singleWhere((item) => item.title == p.title);
        expect(p.notes, source.notes.map((n) => 7 - n));
        expect(p.par, source.par);
        _checkHint(p);
      }
      expect(layouts, hasLength(132));
      expect(sources, hasLength(33));
    });
  });
}
