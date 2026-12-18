// A second geometry implementation used only by catalog checks.
import 'dart:io';
import 'dart:math';

import 'package:pondchime/game.dart';

typedef _P = Point<double>;

// Visit each cycle exactly once by fixing its smallest index first and
// choosing the direction with the smaller second index. Include bad paths.
Iterable<List<int>> _cycles(int n, [List<int> route = const []]) sync* {
  if (route.length >= 3 && route[1] < route.last) yield route;
  for (var i = route.isEmpty ? 0 : route.first + 1; i < n; i++) {
    if (!route.contains(i)) yield* _cycles(n, [...route, i]);
  }
}

double _cross(_P u, _P v) => u.x * v.y - u.y * v.x;

// Parametric intersection and signed angle sums are independent of the
// runtime side tests and ray casting. The clearance tests exclude points
// on edges, collinear triples and coincident positions in this catalog.
bool _simple(List<_P> loop) {
  final n = loop.length;
  for (var i = 0; i < n; i++) {
    final a = loop[i];
    final u = loop[(i + 1) % n] - a;
    for (var j = i + 2; j < n; j++) {
      if (i == 0 && j == n - 1) continue;
      final b = loop[j];
      final v = loop[(j + 1) % n] - b;
      final determinant = _cross(u, v);
      if (determinant.abs() < 1e-12) continue;
      final t = _cross(b - a, v) / determinant;
      final s = _cross(b - a, u) / determinant;
      if (t > 0 && t < 1 && s > 0 && s < 1) return false;
    }
  }
  return true;
}

bool _winds(List<_P> loop, _P point) {
  var angle = 0.0;
  var u = loop.last - point;
  for (final pad in loop) {
    final v = pad - point;
    angle += atan2(_cross(u, v), u.x * v.x + u.y * v.y);
    u = v;
  }
  return angle.abs() > pi;
}

typedef Audit = ({int cycles, int wins, int shortest, int longest});

Audit audit(Pond pond, {void Function(List<int>)? onWin}) {
  var cycles = 0;
  var wins = 0;
  var shortest = pond.pads.length + 1;
  var longest = 0;
  var mothMatters = false;
  var flowerMatters = false;
  final starts = <int>{};
  for (final route in _cycles(pond.pads.length)) {
    cycles++;
    final path = [for (final i in route) pond.pads[i]];
    final lit = _simple(path) && pond.flies.every((p) => _winds(path, p));
    final quiet = !pond.moths.any((p) => _winds(path, p));
    final visited = pond.flowers.every(route.contains);
    final accepted = lit && quiet && visited;
    if (lit && visited && !quiet) mothMatters = true;
    if (lit && quiet && !visited) flowerMatters = true;
    final error = trouble(pond, route, closing: true);
    if ((error == null) != accepted) {
      throw StateError('${pond.id} $route expected $accepted, got $error');
    }
    if (!accepted) continue;
    wins++;
    starts.addAll(route);
    onWin?.call(route);
    shortest = min(shortest, route.length);
    longest = max(longest, route.length);
  }
  if (starts.length != pond.pads.length) {
    throw StateError('${pond.id} has a lily with no winning route');
  }
  if (wins == 0 ||
      shortest != pond.par ||
      mothMatters != pond.moths.isNotEmpty ||
      flowerMatters != pond.flowers.isNotEmpty) {
    throw StateError('${pond.id} check par, moths and flowers');
  }
  return (cycles: cycles, wins: wins, shortest: shortest, longest: longest);
}

void main() {
  var cycles = 0;
  var wins = 0;
  var longer = 0;
  for (final pond in campaign) {
    final result = audit(pond);
    cycles += result.cycles;
    wins += result.wins;
    if (result.longest > result.shortest) longer++;
    stdout.writeln('${pond.id} ${pond.title} $result');
  }
  stdout.writeln(
    '$cycles cycles, $wins winning shapes, $longer ponds with longer routes',
  );
}
