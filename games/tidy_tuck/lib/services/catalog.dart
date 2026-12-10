import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../game/game.dart';

/// The bundled campaign plus today's generated box.
class Catalog {
  Catalog(this.levels) : _byId = {for (final l in levels) l.id: l};

  static Future<Catalog> load([AssetBundle? bundle]) async {
    final source = await (bundle ?? rootBundle).loadString('assets/levels/campaign.json');
    return Catalog(parseCampaign(source));
  }

  final List<Level> levels;
  final Map<String, Level> _byId;
  final Map<String, Future<Level>> _daily = {};

  Level? byId(String id) => _byId[id];

  Level box(int room, int n) => levels[room * boxesPerRoom + n - 1];

  /// The local calendar day as a UTC date, so "today" matches the player's clock.
  static DateTime today([DateTime? now]) {
    final n = now ?? DateTime.now();
    return DateTime.utc(n.year, n.month, n.day);
  }

  static String todayKey([DateTime? now]) => dailyKey(today(now));

  /// Generates off the UI thread where the platform allows.
  Future<Level> daily(DateTime day) {
    final key = dailyKey(day);
    return _daily.putIfAbsent(key, () => compute(_dailyFor, day.millisecondsSinceEpoch));
  }

  /// Resolves campaign ids and daily ids ("daily-2026-12-10").
  Future<Level?> resolve(String id) async {
    final l = _byId[id];
    if (l != null) return l;
    if (id.startsWith('daily-')) {
      final day = DateTime.tryParse(id.substring(6));
      if (day != null) return daily(DateTime.utc(day.year, day.month, day.day));
    }
    return null;
  }
}

Level _dailyFor(int ms) => dailyLevel(DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true));
