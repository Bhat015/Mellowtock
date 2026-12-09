import '../game/game.dart';

/// Earned objectives are independent of the prototype's timing-based stars.
class LevelProgress {
  final bool completed;
  final int legacyStars;
  final double? bestTime;
  final Set<String> masteryIds;

  LevelProgress({
    this.completed = false,
    this.legacyStars = 0,
    this.bestTime,
    Iterable<String> masteryIds = const [],
  }) : masteryIds = Set.unmodifiable(masteryIds);

  bool get craft => masteryIds.contains('craft');
  bool get remix => masteryIds.contains('remix');
  int get badgeCount => (completed ? 1 : 0) + (craft ? 1 : 0) + (remix ? 1 : 0);
}

class WorldProgress {
  final int worldIndex;
  final int available;
  final int completed;
  final int masteryCount;
  final bool unlocked;
  final int target;

  const WorldProgress({
    required this.worldIndex,
    required this.available,
    required this.completed,
    required this.masteryCount,
    required this.unlocked,
    this.target = 24,
  });

  bool get finished => available >= target && completed >= target;
}

class DailyCompletion {
  final String dateKey;
  final int? levelId;
  final String catalogVersion;
  final double? bestTime;
  final Set<String> masteryIds;

  DailyCompletion({
    required this.dateKey,
    required this.levelId,
    this.catalogVersion = 'v1',
    this.bestTime,
    Iterable<String> masteryIds = const [],
  }) : masteryIds = Set.unmodifiable(masteryIds);

  /// Old daily flags retain their date without claiming a new catalog win.
  bool get legacy => levelId == null;
  bool get craft => masteryIds.contains('craft');
  bool get remix => masteryIds.contains('remix');
}

/// Capture this when opening a daily so midnight cannot change the saved day.
class DailyChallenge {
  final DateTime date;
  final String dateKey;
  final GameLevel level;
  final int catalogIndex;
  final String catalogVersion;
  final DailyCompletion? completion;

  const DailyChallenge({
    required this.date,
    required this.dateKey,
    required this.level,
    required this.catalogIndex,
    required this.catalogVersion,
    this.completion,
  });

  bool get completed => completion != null;
}

/// These colors are used by the biscuit and its trail; rewards never alter play.
class WorkshopCosmetic {
  final String id;
  final String name;
  final String description;
  final int biscuitColor;
  final int trailColor;
  final bool unlocked;

  const WorkshopCosmetic({
    required this.id,
    required this.name,
    required this.description,
    required this.biscuitColor,
    required this.trailColor,
    required this.unlocked,
  });
}
