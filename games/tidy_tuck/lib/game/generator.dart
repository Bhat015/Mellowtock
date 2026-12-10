import 'dart:math' as math;

import 'items.dart';
import 'level.dart';
import 'rng.dart';
import 'rooms.dart';
import 'shapes.dart';
import 'solver.dart';

/// What a box should look like before searching for one.
class BoxPlan {
  BoxPlan({
    required this.pieces,
    required this.template,
    this.fixed = 0,
    this.pairs = 0,
    this.zones = 0,
    this.maxSmall = 2,
  });
  final int pieces;
  final String template; // rect, notch, round, heart, ell, divider
  final int fixed;
  final int pairs;
  final int zones;
  final int maxSmall; // max single-square items
}

class _Opt {
  _Opt(this.shape, this.kinds);
  final Shape shape;
  final List<String> kinds; // compatible non-pair kinds
}

class _Tile {
  _Tile(this.cells, this.shape, {this.kind});
  final List<Cell> cells;
  final Shape shape;
  String? kind;
  int zone = 0;
  String? pairWith; // tile index key
}

/// Generates exact-fit boxes that are solvable by construction: the
/// generator cuts the box into item-shaped pieces first, then the solver
/// confirms the puzzle and measures how hard it is.
class BoxGenerator {
  BoxGenerator(this.room);
  final RoomDef room;

  // ---------- masks ----------
  static List<String> mask(String template, int w, int h, Rng rng) {
    final g = List.generate(h, (_) => List.filled(w, '.'));
    void cut(int x, int y) {
      if (x >= 0 && y >= 0 && x < w && y < h) g[y][x] = ' ';
    }

    switch (template) {
      case 'notch':
        final corners = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)];
        rng.shuffle(corners);
        for (var i = 0; i < 1 + rng.nextInt(2); i++) {
          cut(corners[i].$1, corners[i].$2);
        }
      case 'round':
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            final dx = (x + 0.5 - w / 2) / (w / 2);
            final dy = (y + 0.5 - h / 2) / (h / 2);
            if (dx * dx + dy * dy > 1.0) cut(x, y);
          }
        }
      case 'heart':
        return _heart(w, h) ?? mask('round', w, h, rng);
      case 'ell':
        final cw = math.max(1, w ~/ 2 - rng.nextInt(2)), ch = math.max(1, h ~/ 2 - rng.nextInt(2));
        final right = rng.chance(.5), top = rng.chance(.5);
        for (var y = 0; y < ch; y++) {
          for (var x = 0; x < cw; x++) {
            cut(right ? w - 1 - x : x, top ? y : h - 1 - y);
          }
        }
      case 'divider':
        // A short built-in divider wall inside the box.
        final vertical = rng.chance(.5);
        final len = math.max(1, (vertical ? h : w) ~/ 2 - rng.nextInt(2));
        if (vertical) {
          final x = 1 + rng.nextInt(math.max(1, w - 2));
          final y0 = rng.chance(.5) ? 0 : h - len;
          for (var y = y0; y < y0 + len; y++) {
            g[y][x] = 'x';
          }
        } else {
          final y = 1 + rng.nextInt(math.max(1, h - 2));
          final x0 = rng.chance(.5) ? 0 : w - len;
          for (var x = x0; x < x0 + len; x++) {
            g[y][x] = 'x';
          }
        }
    }
    return [for (final row in g) row.join()];
  }

  static List<String>? _heart(int w, int h) {
    const hearts = {
      '5x5': ['.. ..', '.....', '.....', ' ... ', '  .  '],
      '6x5': ['.. ..', '.....', '.....', ' ... ', '  .  '],
      '7x6': [' .. .. ', '.......', '.......', ' ..... ', '  ...  ', '   .   '],
      '7x7': [' .. .. ', '.......', '.......', '.......', ' ..... ', '  ...  ', '   .   '],
      '6x6': ['.. ...', '......', '......', '......', ' .... ', '  ..  '],
    };
    final m = hearts['${w}x$h'];
    if (m == null || m.first.length != w) return null;
    return m;
  }

  // ---------- planning ----------
  /// Difficulty curve for box [number] (1..20) of this room.
  BoxPlan plan(int number, Rng rng) {
    final r = room.index;
    var t = (number - 1) / (boxesPerRoom - 1);
    if (number % 5 == 0 && number < boxesPerRoom) t *= 0.6; // breather
    if (number <= 3) t = (number - 1) * 0.05;
    final pieces = number <= 3
        ? 2 + number
        : (3 + (t * (6.5 + r * 0.6)).round()).clamp(4, 13);
    String template = 'rect';
    var fixed = 0, pairs = 0, zones = 0;
    final teach = number == 1;
    switch (room.id) {
      case 'kitchen':
        if (number > 10 && rng.chance(.35)) template = 'notch';
      case 'pencil':
        fixed = teach ? 1 : (rng.chance(.7) ? 1 + rng.nextInt(2) : 0);
        if (!teach && rng.chance(.3)) template = 'divider';
        if (fixed == 0 && template == 'rect') template = 'divider';
      case 'lunch':
        if (rng.chance(.25)) fixed = 1;
        if (number > 8 && rng.chance(.3)) template = 'notch';
      case 'sewing':
        template = teach ? 'round' : rng.pick(['round', 'heart', 'ell', 'notch', 'round', 'heart']);
      case 'toys':
        pairs = teach ? 1 : (number > 8 && rng.chance(.5) ? 2 : 1);
        if (number > 10 && rng.chance(.3)) template = rng.pick(['notch', 'ell']);
      case 'tools':
        zones = teach ? 2 : (number > 7 ? 3 : 2);
        if (number > 10 && rng.chance(.25)) fixed = 1;
      case 'suitcase':
        pairs = teach ? 1 : 1 + (rng.chance(.4) ? 1 : 0);
        if (!teach && rng.chance(.35)) zones = 2;
        if (!teach && rng.chance(.2)) fixed = 1;
        if (!teach && rng.chance(.25)) template = rng.pick(['notch', 'ell', 'divider']);
      case 'picnic':
        template = rng.pick(['rect', 'rect', 'notch', 'round', 'ell', 'heart', 'divider']);
        if (rng.chance(.3)) fixed = 1;
        if (rng.chance(.3) && template != 'heart') zones = 2;
    }
    return BoxPlan(
      pieces: pieces,
      template: template,
      fixed: fixed,
      pairs: pairs,
      zones: zones,
      maxSmall: number <= 3 ? 1 : 2 + (pieces ~/ 6),
    );
  }

  List<String> get _pool => [
    for (final k in room.kinds) k,
  ];

  double get _avgSize {
    final sizes = [for (final k in _pool) shapeOf(k).size];
    return sizes.reduce((a, b) => a + b) / sizes.length;
  }

  // ---------- generation ----------
  /// One attempt. Returns null when the random cut did not work out.
  Level? attempt(String id, int number, BoxPlan plan, Rng rng) {
    // Size the box for the planned item count.
    final avg = math.max(2.4, math.min(3.6, _avgSize));
    final extraForWalls = plan.template == 'rect' ? 1.0 : 1.22;
    final cellsWanted = (plan.pieces * avg * extraForWalls + plan.fixed * 2.5).round();
    var w = math.sqrt(cellsWanted * (0.8 + rng.nextDouble() * 0.35)).round();
    w = w.clamp(3, 7);
    var h = (cellsWanted / w).round().clamp(3, 7);
    if (plan.template == 'heart') {
      final options = [(5, 5), (6, 6), (7, 6), (7, 7)];
      final best = options.reduce((a, b) =>
          ((a.$1 * a.$2 * .78) - cellsWanted).abs() <= ((b.$1 * b.$2 * .78) - cellsWanted).abs() ? a : b);
      w = best.$1;
      h = best.$2;
    }
    if ((plan.template == 'round') && (w < 4 || h < 4)) {
      w = math.max(w, 4);
      h = math.max(h, 4);
    }
    final m = mask(plan.template, w, h, rng);
    final grid = List.generate(h, (y) => List.generate(w, (x) => m[y][x] != '.'));
    final free = grid.expand((r) => r).where((b) => !b).length;
    if (free < 3) return null;
    // Reject masks split into disconnected parts smaller than a piece.
    if (!_connected(grid, w, h)) return null;

    final tiles = <_Tile>[];
    // Pairs first, placed touching each other.
    final pairDefs = room.pairs;
    for (var i = 0; i < plan.pairs && pairDefs.isNotEmpty; i++) {
      final (a, b) = pairDefs[rng.nextInt(pairDefs.length)];
      if (!_placePair(grid, w, h, a, b, tiles, rng)) return null;
    }
    final opts = _options();
    final targetAvg = free / plan.pieces;
    final ok = _tile(grid, w, h, opts, tiles, rng, targetAvg, plan.maxSmall, 6000);
    if (!ok) return null;
    final movable = tiles.length - plan.fixed;
    if (movable < 3 || movable > 15) return null;
    if ((movable - plan.pieces).abs() > 2) return null;

    // Assign kinds with variety.
    final used = <String, int>{};
    for (final t in tiles) {
      if (t.kind != null) continue;
      final compatible = opts
          .firstWhere((o) => o.shape.key == t.shape.key, orElse: () => _Opt(t.shape, const []))
          .kinds
          .where((k) => _fitsKind(k, t.shape))
          .toList();
      if (compatible.isEmpty) return null;
      final order = rng.weightedOrder(compatible, (k) => 1 / math.pow(1 + (used[k] ?? 0), 1.6));
      t.kind = order.first;
      used[t.kind!] = (used[t.kind!] ?? 0) + 1;
    }

    // Glue some items down.
    final fixed = <FixedDef>[];
    if (plan.fixed > 0) {
      final candidates = [for (final t in tiles) if (t.pairWith == null && t.cells.length >= 2 && t.cells.length <= 4) t];
      rng.shuffle(candidates);
      for (final t in candidates.take(plan.fixed)) {
        final rot = _rotFor(t.kind!, t.shape);
        final x = t.cells.map((c) => c.x).reduce(math.min);
        final y = t.cells.map((c) => c.y).reduce(math.min);
        fixed.add(FixedDef(t.kind!, x, y, rot));
        tiles.remove(t);
      }
      if (fixed.length < plan.fixed) return null;
    }

    // Compartments grown over neighbouring items.
    List<String>? zoneRows;
    if (plan.zones > 1) {
      if (!_zones(tiles, plan.zones, rng)) return null;
      final zg = List.generate(h, (_) => List.filled(w, '0'));
      for (final t in tiles) {
        for (final c in t.cells) {
          zg[c.y][c.x] = '${t.zone}';
        }
      }
      zoneRows = [for (final r in zg) r.join()];
    }

    // Build pieces in a shuffled tray order.
    final order = [...tiles];
    rng.shuffle(order);
    final ids = {for (var i = 0; i < order.length; i++) order[i]: 'p${i + 1}'};
    final pieces = <PieceDef>[];
    final solution = <Placement>[];
    for (final t in order) {
      final kind = t.kind!;
      final item = itemById[kind]!;
      final rot = _rotFor(kind, t.shape);
      final x = t.cells.map((c) => c.x).reduce(math.min);
      final y = t.cells.map((c) => c.y).reduce(math.min);
      final partner = t.pairWith == null ? null : ids[tiles.firstWhere((o) => o.pairWith == t.pairWith && o != t)];
      var start = item.upright ? 0 : rng.nextInt(4);
      // Avoid handing over the answer: start turned if the shape cares.
      if (!item.upright && orientationsOf(kind).unique.length > 1 && start == rot) {
        start = (start + 1 + rng.nextInt(3)) % 4;
      }
      pieces.add(PieceDef(ids[t]!, kind, startRot: start, zone: t.zone, pair: partner));
      solution.add(Placement(ids[t]!, x, y, rot));
    }
    final maskRows = [
      for (var y = 0; y < h; y++)
        [for (var x = 0; x < w; x++) m[y][x]].join(),
    ];
    final draft = Level(
      id: id,
      room: room.index,
      number: number,
      mask: maskRows,
      zones: zoneRows,
      pieces: pieces,
      fixed: fixed,
      solution: solution,
      teach: number == 1 ? room.teach : null,
    );
    final res = Solver(draft).solve(limit: 40, nodeLimit: 300000);
    if (!res.solvable || res.aborted) return null;
    return Level(
      id: id,
      room: room.index,
      number: number,
      mask: maskRows,
      zones: zoneRows,
      pieces: pieces,
      fixed: fixed,
      solution: solution,
      teach: draft.teach,
      stats: LevelStats(solutions: res.solutions, nodes: res.nodes, score: difficultyScore(draft, res)),
    );
  }

  /// Generates up to [candidates] boxes for this slot and returns the one at
  /// difficulty percentile [percentile] (0 = easiest found, 1 = hardest).
  Level? curate(String id, int number, int seed, double percentile,
      {int candidates = 16, int maxTries = 600, Set<String>? avoid, int maxNodes = 30000}) {
    final found = <Level>[];
    for (var i = 0; i < maxTries && found.length < candidates; i++) {
      final rng = Rng(seed * 1000003 + i * 7919 + room.index * 104729 + number);
      final p = plan(number, rng);
      final lv = attempt(id, number, p, rng);
      if (lv == null || lv.stats!.nodes > maxNodes) continue;
      if (avoid != null && avoid.contains(signature(lv))) continue;
      found.add(lv);
    }
    if (found.isEmpty) return null;
    found.sort((a, b) => a.stats!.score.compareTo(b.stats!.score));
    final index = (percentile.clamp(0.0, 1.0) * (found.length - 1)).round();
    return found[index];
  }

  /// Identifies boxes that would play identically (same outline, same rule
  /// squares, same shapes), regardless of which objects decorate them.
  static String signature(Level lv) => [
    lv.mask.join('/'),
    lv.zones?.join('/') ?? '',
    ([for (final p in lv.pieces) '${shapeClassKey(p.kind)}z${p.zone}${p.pair == null ? '' : 'p'}']..sort()).join(','),
    ([for (final f in lv.fixed) '${f.x},${f.y}:${orientationsOf(f.kind)[f.rot].key}']..sort()).join(','),
  ].join('#');

  /// Target percentile for box [number]: rises through the room, with an
  /// easier breather every fifth box.
  static double percentileFor(int number) {
    if (number <= 2) return 0.1;
    final t = (number - 1) / (boxesPerRoom - 1);
    if (number % 5 == 0 && number < boxesPerRoom) return 0.25;
    return 0.3 + t * 0.6;
  }

  // ---------- helpers ----------
  static bool _connected(List<List<bool>> grid, int w, int h) {
    final seen = List.generate(h, (_) => List.filled(w, false));
    var start = -1;
    var total = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (!grid[y][x]) {
          total++;
          if (start < 0) start = y * w + x;
        }
      }
    }
    if (start < 0) return false;
    final stack = [start];
    var count = 0;
    seen[start ~/ w][start % w] = true;
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      count++;
      final x = i % w, y = i ~/ w;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = x + dx, ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h || grid[ny][nx] || seen[ny][nx]) continue;
        seen[ny][nx] = true;
        stack.add(ny * w + nx);
      }
    }
    return count == total;
  }

  static String _canonKey(Shape s) {
    final keys = [for (var r = 0; r < 4; r++) s.rotated(r).key]..sort();
    return keys.first;
  }

  static bool _fitsKind(String kind, Shape footprint) {
    final item = itemById[kind]!;
    for (final r in item.allowedRotations) {
      if (orientationsOf(kind)[r].key == footprint.key) return true;
    }
    return false;
  }

  static int _rotFor(String kind, Shape footprint) {
    final item = itemById[kind]!;
    for (final r in item.allowedRotations) {
      if (orientationsOf(kind)[r].key == footprint.key) return r;
    }
    throw StateError('$kind cannot take footprint ${footprint.key}');
  }

  List<_Opt> _options() {
    final byCanon = <String, _Opt>{};
    final footprints = <String, Shape>{};
    for (final k in _pool) {
      final item = itemById[k]!;
      final ori = orientationsOf(k);
      for (final r in item.upright ? const [0] : ori.unique) {
        footprints[ori[r].key] = ori[r];
      }
      final canon = _canonKey(ori[0]);
      byCanon.putIfAbsent(canon, () => _Opt(ori[0], []));
      byCanon[canon]!.kinds.add(k);
    }
    // One option per concrete footprint, carrying its canonical kind list.
    return [
      for (final f in footprints.values)
        _Opt(f, byCanon[_canonKey(f)]!.kinds),
    ];
  }

  bool _placePair(List<List<bool>> grid, int w, int h, String a, String b, List<_Tile> tiles, Rng rng) {
    List<(int, int, int)> spots(String kind) {
      final out = <(int, int, int)>[];
      final item = itemById[kind]!;
      for (final r in item.allowedRotations) {
        final s = orientationsOf(kind)[r];
        for (var y = 0; y + s.height <= h; y++) {
          for (var x = 0; x + s.width <= w; x++) {
            if (s.cells.every((c) => !grid[c.y + y][c.x + x])) out.add((x, y, r));
          }
        }
      }
      return out;
    }

    final sa = spots(a);
    rng.shuffle(sa);
    for (final (ax, ay, ar) in sa.take(12)) {
      final ca = [for (final c in orientationsOf(a)[ar].cells) Cell(c.x + ax, c.y + ay)];
      for (final c in ca) {
        grid[c.y][c.x] = true;
      }
      final sb = spots(b);
      rng.shuffle(sb);
      for (final (bx, by, br) in sb) {
        final cb = [for (final c in orientationsOf(b)[br].cells) Cell(c.x + bx, c.y + by)];
        final touching = cb.any((c) => ca.any((d) => (c.x - d.x).abs() + (c.y - d.y).abs() == 1));
        if (!touching) continue;
        for (final c in cb) {
          grid[c.y][c.x] = true;
        }
        final key = 'pair${tiles.length}';
        tiles.add(_Tile(ca, Shape.fromCells(ca), kind: a)..pairWith = key);
        tiles.add(_Tile(cb, Shape.fromCells(cb), kind: b)..pairWith = key);
        return true;
      }
      for (final c in ca) {
        grid[c.y][c.x] = false;
      }
    }
    return false;
  }

  bool _tile(List<List<bool>> grid, int w, int h, List<_Opt> opts, List<_Tile> tiles, Rng rng,
      double targetAvg, int maxSmall, int budget) {
    var steps = 0;
    var small = tiles.where((t) => t.cells.length == 1).length;
    bool dfs() {
      if (++steps > budget) return false;
      var fx = -1, fy = -1;
      outer:
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          if (!grid[y][x]) {
            fx = x;
            fy = y;
            break outer;
          }
        }
      }
      if (fx < 0) return true;
      final fitting = <(_Opt, int, int)>[];
      for (final o in opts) {
        if (o.shape.size == 1 && small >= maxSmall) continue;
        final first = o.shape.cells.first;
        final ox = fx - first.x, oy = fy - first.y;
        var ok = true;
        for (final c in o.shape.cells) {
          final x = c.x + ox, y = c.y + oy;
          if (x < 0 || y < 0 || x >= w || y >= h || grid[y][x]) {
            ok = false;
            break;
          }
        }
        if (ok) fitting.add((o, ox, oy));
      }
      final order = rng.weightedOrder(fitting, (f) {
        final s = f.$1.shape.size;
        final d = s - targetAvg;
        return math.exp(-(d * d) / 2.2) * (s == 1 ? .35 : 1) * math.pow(f.$1.kinds.length, .25);
      });
      for (final (o, ox, oy) in order.take(5)) {
        final cells = [for (final c in o.shape.cells) Cell(c.x + ox, c.y + oy)];
        for (final c in cells) {
          grid[c.y][c.x] = true;
        }
        if (o.shape.size == 1) small++;
        tiles.add(_Tile(cells, o.shape));
        if (dfs()) return true;
        tiles.removeLast();
        if (o.shape.size == 1) small--;
        for (final c in cells) {
          grid[c.y][c.x] = false;
        }
        if (steps > budget) return false;
      }
      return false;
    }

    return dfs();
  }

  bool _zones(List<_Tile> tiles, int count, Rng rng) {
    if (tiles.length < count * 2) return false;
    bool adj(_Tile a, _Tile b) => a.cells.any((c) => b.cells.any((d) => (c.x - d.x).abs() + (c.y - d.y).abs() == 1));
    for (var tries = 0; tries < 20; tries++) {
      for (final t in tiles) {
        t.zone = 0;
      }
      final seeds = [...tiles]..removeWhere((t) => t.pairWith != null);
      rng.shuffle(seeds);
      if (seeds.length < count) return false;
      for (var z = 0; z < count; z++) {
        seeds[z].zone = z + 1;
      }
      var progress = true;
      while (progress) {
        progress = false;
        final zonesOrder = List.generate(count, (i) => i + 1)..sort((a, b) =>
            tiles.where((t) => t.zone == a).length.compareTo(tiles.where((t) => t.zone == b).length));
        for (final z in zonesOrder) {
          final frontier = [
            for (final t in tiles)
              if (t.zone == 0 && tiles.any((o) => o.zone == z && adj(o, t))) t,
          ];
          if (frontier.isEmpty) continue;
          final pick = frontier[rng.nextInt(frontier.length)];
          pick.zone = z;
          // Pairs share a compartment so they can always touch.
          if (pick.pairWith != null) {
            for (final o in tiles) {
              if (o.pairWith == pick.pairWith) o.zone = z;
            }
          }
          progress = true;
          break;
        }
      }
      if (tiles.any((t) => t.zone == 0)) continue;
      final sizes = List.generate(count, (i) => tiles.where((t) => t.zone == i + 1).length);
      if (sizes.every((s) => s >= 2)) return true;
    }
    return false;
  }
}
