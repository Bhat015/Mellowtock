import 'dart:math';

import 'ponds.dart';

export 'ponds.dart';

// Board coordinates range from 0 to 1. Allow rounding error on reflected
// coordinates without giving the line any visible thickness.
const _epsilon = 1e-9;
typedef _Point = Point<double>;

int _side(_Point a, _Point b, _Point p) {
  final cross = (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x);
  if (cross.abs() <= _epsilon) return 0;
  return cross < 0 ? -1 : 1;
}

bool _touches(_Point a, _Point b, _Point p) =>
    _side(a, b, p) == 0 &&
    p.x >= min(a.x, b.x) - _epsilon &&
    p.x <= max(a.x, b.x) + _epsilon &&
    p.y >= min(a.y, b.y) - _epsilon &&
    p.y <= max(a.y, b.y) + _epsilon;

// Boundary points have already been excluded by _touches. Count half-open
// y intervals so a horizontal ray through a vertex counts it exactly once.
bool _inside(List<_Point> polygon, _Point p) {
  var inside = false;
  var a = polygon.last;
  for (final b in polygon) {
    if ((a.y > p.y) != (b.y > p.y)) {
      final x = a.x + (p.y - a.y) * (b.x - a.x) / (b.y - a.y);
      if (x > p.x) inside = !inside;
    }
    a = b;
  }
  return inside;
}

/// A route stores each pad once, leaving the trip home implicit. A draft
/// may be empty. Check the entire route even on resume from local storage.
String? trouble(Pond pond, List<int> route, {required bool closing}) {
  if (route.any((i) => i < 0 || i >= pond.pads.length)) {
    return 'Choose a lily on this pond.';
  }
  final seen = route.toSet();
  if (seen.length != route.length) return 'Visit each lily only once.';
  if (closing && route.length < 3) return 'Visit at least three lilies.';

  final path = [for (final i in route) pond.pads[i]];
  final edgeCount = closing ? path.length : path.length - 1;
  for (var i = 0; i < edgeCount; i++) {
    final next = (i + 1) % path.length;
    final a = path[i];
    final b = path[next];
    // A pad on an edge must be an explicit stop. This also rules out
    // collinear overlaps and non-adjacent edges meeting at a vertex.
    for (var p = 0; p < pond.pads.length; p++) {
      if (p != route[i] && p != route[next] && _touches(a, b, pond.pads[p])) {
        return 'Stop at the lily in between.';
      }
    }
    for (var j = 0; j < i - 1; j++) {
      if (next == j) continue; // The last and first edges share a pad.
      final c = path[j];
      final d = path[j + 1];
      if (_side(a, b, c) * _side(a, b, d) < 0 &&
          _side(c, d, a) * _side(c, d, b) < 0) {
        return 'Keep your trail from crossing.';
      }
    }
    if (pond.flies.any((point) => _touches(a, b, point))) {
      return 'Sail around the firefly.';
    }
    if (pond.moths.any((point) => _touches(a, b, point))) {
      return 'Sail around the moth.';
    }
  }
  if (!closing) return null;
  if (!seen.containsAll(pond.flowers)) return 'Visit every pink lotus.';
  if (pond.flies.any((point) => !_inside(path, point))) {
    return 'Keep every firefly inside.';
  }
  if (pond.moths.any((point) => _inside(path, point))) {
    return 'Leave the blue moths outside.';
  }
  return null;
}

/// Return a single next stop on a shortest completion of this draft, or the
/// starting pad to sail home. Null means the player needs to undo a stop.
int? nextHint(Pond pond, List<int> route) {
  if (trouble(pond, route, closing: false) != null) return null;
  if (route.length >= 3 && trouble(pond, route, closing: true) == null) {
    return route.first;
  }

  // The verified pearl route is optimal in either direction, from any pad.
  final target = pond.solution;
  if (route.isEmpty) return target.first;
  final start = target.indexOf(route.first);
  if (start >= 0 && route.length < target.length) {
    for (final step in [1, -1]) {
      int at(int i) => target[(start + step * i) % target.length];
      if (route.indexed.every((e) => e.$2 == at(e.$1))) return at(route.length);
    }
  }

  // Other songs can be just as short. Search in increasing stop count,
  // pruning crossed trails and branches with too few stops left for lotuses.
  // With at most eight pads and at least one already fixed, there are at
  // most seven free choices at the first branch. Never change the draft.
  final path = route.toList();
  bool finish(int size) {
    if (path.length == size) return trouble(pond, path, closing: true) == null;
    final needed = pond.flowers.where((i) => !path.contains(i)).length;
    final room = size - path.length;
    if (needed > room) return false;
    for (var i = 0; i < pond.pads.length; i++) {
      if (path.contains(i) || (needed == room && !pond.flowers.contains(i))) {
        continue;
      }
      path.add(i);
      if ((path.length == size ||
              trouble(pond, path, closing: false) == null) &&
          finish(size)) {
        return true;
      }
      path.removeLast();
    }
    return false;
  }

  for (
    var size = max(pond.par, route.length + 1);
    size <= pond.pads.length;
    size++
  ) {
    if (finish(size)) return path[route.length];
  }
  return null;
}
