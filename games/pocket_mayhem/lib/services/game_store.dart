import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/game.dart';

class GameStore extends ChangeNotifier {
  final SharedPreferences prefs;
  final Map<int, int> stars = {};
  final Map<int, double> bestTimes = {};
  bool sound;
  bool haptics;
  bool reducedMotion;
  GameStore(this.prefs)
    : sound = prefs.getBool('sound') ?? true,
      haptics = prefs.getBool('haptics') ?? true,
      reducedMotion = prefs.getBool('reducedMotion') ?? false {
    try {
      final saved =
          jsonDecode(prefs.getString('progress.v1') ?? '{}')
              as Map<String, dynamic>;
      for (final entry in saved.entries) {
        final id = int.tryParse(entry.key);
        if (id != null && entry.value is Map) {
          final starValue = entry.value['stars'];
          final timeValue = entry.value['time'];
          if (starValue is! num ||
              !starValue.isFinite ||
              (timeValue != null &&
                  (timeValue is! num || !timeValue.isFinite))) {
            continue;
          }
          stars[id] = starValue.toInt().clamp(0, 3);
          bestTimes[id] = timeValue is num ? timeValue.toDouble() : 999;
        }
      }
    } catch (_) {
      /* Keep malformed local data from blocking play. */
    }
  }
  int get completed => stars.values.where((v) => v > 0).length;
  int get totalStars => stars.values.fold(0, (a, b) => a + b);
  bool isUnlocked(int index) =>
      index == 0 || (stars[levels[index - 1].id] ?? 0) > 0;
  int get nextIndex => levels.indexWhere((l) => (stars[l.id] ?? 0) == 0) < 0
      ? 0
      : levels.indexWhere((l) => (stars[l.id] ?? 0) == 0);
  static String get today =>
      DateTime.now().toUtc().toIso8601String().substring(0, 10);
  int get dailyIndex =>
      DateTime.now().toUtc().difference(DateTime.utc(2026)).inDays.abs() %
      levels.length;
  bool get dailyComplete => prefs.getBool('daily.$today') ?? false;
  Future<void> recordWin(
    GameLevel level,
    int medals,
    double time, {
    bool daily = false,
  }) async {
    if (daily) {
      await prefs.setBool('daily.$today', true);
    } else {
      stars[level.id] = medals > (stars[level.id] ?? 0)
          ? medals
          : stars[level.id]!;
      bestTimes[level.id] = time < (bestTimes[level.id] ?? 999)
          ? time
          : bestTimes[level.id]!;
      await prefs.setString(
        'progress.v1',
        jsonEncode({
          for (final id in stars.keys)
            '$id': {'stars': stars[id], 'time': bestTimes[id]},
        }),
      );
      await prefs.remove('draft.${level.id}');
    }
    notifyListeners();
  }

  List<Placement> draft(GameLevel level) {
    try {
      final data = jsonDecode(prefs.getString('draft.${level.id}') ?? 'null');
      if (data is List) {
        final result = data
            .map((p) => Placement(p[0] as String, p[1] as int, p[2] as int))
            .toList();
        level.resolveParts(result);
        return result;
      }
    } catch (_) {
      /* An old draft can safely fall back to its authored layout. */
    }
    return List.of(level.initialPlacements);
  }

  Future<void> saveDraft(GameLevel level, List<Placement> placements) =>
      prefs.setString(
        'draft.${level.id}',
        jsonEncode(
          placements
              .map((p) => [p.gadgetId, p.socketIndex, p.rotationIndex])
              .toList(),
        ),
      );
  Future<void> setOption(String key, bool value) async {
    if (key == 'sound') sound = value;
    if (key == 'haptics') haptics = value;
    if (key == 'reducedMotion') reducedMotion = value;
    await prefs.setBool(key, value);
    notifyListeners();
  }
}
