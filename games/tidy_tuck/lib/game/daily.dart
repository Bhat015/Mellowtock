import 'generator.dart';
import 'level.dart';
import 'rooms.dart';

/// Stable key for a UTC calendar day, e.g. 2026-12-10.
String dailyKey(DateTime day) {
  final d = day.toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

int _dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2026, 1, 1)).inDays;

/// The same box for everyone on a given day, generated offline.
/// Rooms rotate so each day feels different; difficulty sits mid-curve.
Level dailyLevel(DateTime day) {
  final d = day.toUtc();
  final n = _dayNumber(d);
  final room = rooms[n.abs() % rooms.length];
  final gen = BoxGenerator(room);
  final seed = 20260000 + n * 31;
  final number = 9 + (n.abs() % 6); // boxes 9..14 of the room's curve
  final level = gen.curate('daily-${dailyKey(d)}', number, seed, 0.5, candidates: 5, maxTries: 160);
  if (level == null) throw StateError('No daily box for ${dailyKey(d)}');
  return Level(
    id: level.id,
    room: room.index,
    number: number,
    mask: level.mask,
    zones: level.zones,
    pieces: level.pieces,
    fixed: level.fixed,
    solution: level.solution,
    stats: level.stats,
  );
}
