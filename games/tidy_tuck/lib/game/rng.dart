import 'dart:math' as math;

/// Small deterministic PRNG (mulberry32) so a seed always produces the same
/// box on every device and platform, including the web preview.
class Rng {
  Rng(int seed) : _s = seed & 0xFFFFFFFF;
  int _s;

  static int _imul(int a, int b) {
    final ah = (a >>> 16) & 0xFFFF, al = a & 0xFFFF;
    final bh = (b >>> 16) & 0xFFFF, bl = b & 0xFFFF;
    return ((al * bl) + ((((ah * bl) + (al * bh)) & 0xFFFF) << 16)) &
        0xFFFFFFFF;
  }

  int nextUint32() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _s;
    t = _imul(t ^ (t >>> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >>> 7), t | 61)) & 0xFFFFFFFF)) & 0xFFFFFFFF;
    return (t ^ (t >>> 14)) & 0xFFFFFFFF;
  }

  double nextDouble() => nextUint32() / 4294967296.0;

  /// 0 <= result < n
  int nextInt(int n) => (nextDouble() * n).floor().clamp(0, n - 1);

  bool chance(double p) => nextDouble() < p;

  T pick<T>(List<T> items) => items[nextInt(items.length)];

  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final t = list[i];
      list[i] = list[j];
      list[j] = t;
    }
  }

  /// Weighted random order: higher weight tends to come first.
  List<T> weightedOrder<T>(List<T> items, double Function(T) weight) {
    final keyed = <(double, T)>[];
    for (final it in items) {
      final w = weight(it);
      if (w <= 0) continue;
      var u = nextDouble();
      if (u <= 0) u = 1e-12;
      keyed.add((-math.log(u) / w, it));
    }
    keyed.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final k in keyed) k.$2];
  }
}
