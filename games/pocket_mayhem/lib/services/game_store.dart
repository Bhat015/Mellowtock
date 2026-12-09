import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/game.dart';
import 'game_progress.dart';

export 'game_progress.dart';

class GameStore extends ChangeNotifier {
  static const worldCount = 6;
  static const levelsPerWorld = 24;
  static const worldUnlockCompletions = 18;
  static final _dailyEpoch = DateTime.utc(2026);

  final SharedPreferences prefs;
  final List<GameLevel> campaign;
  final List<GameLevel> dailyCatalog;
  final String dailyCatalogVersion;
  final DateTime Function() _clock;
  final Map<int, LevelProgress> _progress = {};
  final Map<String, DailyCompletion> _dailyHistory = {};
  final Set<String> _earnedCosmetics = {'classic'};
  Future<void> _writes = Future.value();
  final Map<String, Object?> _pendingValues = {};
  String? _lastSaveError;
  bool _disposed = false;

  String? get lastSaveError => _lastSaveError;
  String _selectedCosmeticId = 'classic';

  /// Compatibility views for old UI. New mastery UI should use [badgeCount].
  final Map<int, int> stars = {};
  final Map<int, double> bestTimes = {};
  bool sound;
  bool music;
  bool haptics;
  bool reducedMotion;

  GameStore(
    this.prefs, {
    List<GameLevel>? campaign,
    List<GameLevel> dailyCatalog = const [],
    this.dailyCatalogVersion = 'v1',
    DateTime Function()? clock,
  }) : campaign = List.unmodifiable(campaign ?? levels),
       dailyCatalog = List.unmodifiable(dailyCatalog),
       _clock = clock ?? DateTime.now,
       sound = _readBool(prefs, 'sound', true),
       music = _readBool(prefs, 'music', true),
       haptics = _readBool(prefs, 'haptics', true),
       reducedMotion = _readBool(prefs, 'reducedMotion', false) {
    _loadProgress();
    _loadDailyHistory();
    _loadCosmetics();
    _refreshCompatibilityViews();
    _awardCosmetics();
  }

  static bool _readBool(SharedPreferences prefs, String key, bool fallback) {
    final value = prefs.get(key);
    return value is bool ? value : fallback;
  }

  Object? _readJson(String key) {
    final value = prefs.get(key);
    if (value is! String) return null;
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }

  static double? _validTime(Object? value) =>
      value is num && value.isFinite && value >= 0 ? value.toDouble() : null;

  static int? _validStars(Object? value) =>
      value is num && value.isFinite && value == value.truncateToDouble()
      ? value.toInt().clamp(0, 3)
      : null;

  static Set<String> _masteryIds(Object? value) => value is List
      ? value
            .whereType<String>()
            .where((id) => RegExp(r'^[a-zA-Z0-9_.:-]{1,80}$').hasMatch(id))
            .toSet()
      : {};

  void _loadProgress() {
    final legacy = _readJson('progress.v1');
    if (legacy is Map) {
      for (final entry in legacy.entries) {
        final id = int.tryParse(entry.key.toString());
        final data = entry.value;
        if (id == null || id < 1 || data is! Map) continue;
        final earnedStars = _validStars(data['stars']);
        final time = _validTime(data['time']);
        if (earnedStars == null) {
          continue;
        }
        _progress[id] = LevelProgress(
          completed: earnedStars > 0,
          legacyStars: earnedStars,
          bestTime: time,
        );
      }
    }
    final saved = _readJson('progress.v2');
    if (saved is! Map || saved['version'] != 2 || saved['levels'] is! Map) {
      return;
    }
    for (final entry in (saved['levels'] as Map).entries) {
      final id = int.tryParse(entry.key.toString());
      final data = entry.value;
      if (id == null || id < 1 || data is! Map || data['completed'] is! bool) {
        continue;
      }
      final prior = _progress[id] ?? LevelProgress();
      final done = data['completed'] == true || prior.completed;
      final legacyStars = _validStars(data['legacyStars']) ?? 0;
      _progress[id] = LevelProgress(
        completed: done,
        legacyStars: done ? math.max(prior.legacyStars, legacyStars) : 0,
        bestTime: done
            ? _bestTime(prior.bestTime, _validTime(data['bestTime']))
            : null,
        masteryIds: done ? _masteryIds(data['masteryIds']) : const [],
      );
    }
  }

  static double? _bestTime(double? before, double? next) => before == null
      ? next
      : next == null
      ? before
      : math.min(before, next);

  void _refreshCompatibilityViews() {
    stars.clear();
    bestTimes.clear();
    for (final entry in _progress.entries) {
      stars[entry.key] = math.max(
        entry.value.legacyStars,
        entry.value.completed ? 1 : 0,
      );
      if (entry.value.bestTime != null) {
        bestTimes[entry.key] = entry.value.bestTime!;
      }
    }
  }

  LevelProgress progressFor(int levelId) =>
      _progress[levelId] ?? LevelProgress();
  bool isCompleted(int levelId) => progressFor(levelId).completed;
  Set<String> masteryFor(int levelId) => progressFor(levelId).masteryIds;
  bool craftComplete(int levelId) => progressFor(levelId).craft;
  bool remixComplete(int levelId) => progressFor(levelId).remix;
  int badgeCount(int levelId) => progressFor(levelId).badgeCount;
  bool get effects => sound;

  int get completed => campaign.where((level) => isCompleted(level.id)).length;
  int get totalStars =>
      campaign.fold(0, (sum, level) => sum + (stars[level.id] ?? 0));
  int get totalBadges =>
      campaign.fold(0, (sum, level) => sum + badgeCount(level.id));
  int get masteryCount => campaign.fold(
    0,
    (sum, level) =>
        sum +
        (craftComplete(level.id) ? 1 : 0) +
        (remixComplete(level.id) ? 1 : 0),
  );
  int get totalMastery => masteryCount;

  Iterable<GameLevel> _worldLevels(int worldIndex) =>
      campaign.where((level) => (level.id - 1) ~/ levelsPerWorld == worldIndex);
  int worldCompletedCount(int worldIndex) =>
      _worldLevels(worldIndex).where((level) => isCompleted(level.id)).length;

  bool isWorldUnlocked(int worldIndex) {
    if (worldIndex < 0 ||
        worldIndex >= worldCount ||
        _worldLevels(worldIndex).isEmpty) {
      return false;
    }
    return worldIndex == 0 ||
        worldCompletedCount(worldIndex) > 0 ||
        worldCompletedCount(worldIndex - 1) >= worldUnlockCompletions;
  }

  WorldProgress worldProgress(int worldIndex) {
    final available = _worldLevels(worldIndex).toList();
    return WorldProgress(
      worldIndex: worldIndex,
      available: available.length,
      completed: available.where((level) => isCompleted(level.id)).length,
      masteryCount: available.fold(
        0,
        (sum, level) =>
            sum +
            (craftComplete(level.id) ? 1 : 0) +
            (remixComplete(level.id) ? 1 : 0),
      ),
      unlocked: isWorldUnlocked(worldIndex),
    );
  }

  bool isUnlocked(int index) {
    if (index < 0 || index >= campaign.length) return false;
    final level = campaign[index];
    if (isCompleted(level.id)) return true;
    final worldIndex = (level.id - 1) ~/ levelsPerWorld;
    if (!isWorldUnlocked(worldIndex)) return false;
    final world = _worldLevels(worldIndex).toList();
    final withinWorld = world.indexWhere(
      (candidate) => candidate.id == level.id,
    );
    return withinWorld == 0 ||
        (withinWorld > 0 && isCompleted(world[withinWorld - 1].id));
  }

  int get nextIndex {
    for (var i = 0; i < campaign.length; i++) {
      if (!isCompleted(campaign[i].id) && isUnlocked(i)) return i;
    }
    if (completed == campaign.length) {
      for (var i = 0; i < campaign.length; i++) {
        final level = campaign[i];
        if ((level.craftGoal != null && !craftComplete(level.id)) ||
            (level.remixGoal != null && !remixComplete(level.id))) {
          return i;
        }
      }
    }
    return 0;
  }

  static String dateKey(DateTime date) =>
      date.toUtc().toIso8601String().substring(0, 10);
  static String get today => dateKey(DateTime.now());
  String get currentDateKey => dateKey(_clock());
  static DateTime _utcDay(DateTime date) {
    final utc = date.toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  static bool _validDateKey(Object? value) {
    if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return false;
    }
    final parsed = DateTime.tryParse('${value}T00:00:00Z');
    return parsed != null && dateKey(parsed) == value;
  }

  static String _dailyKey(String date, int? levelId) =>
      '$date:${levelId ?? 'legacy'}';

  void _loadDailyHistory() {
    // Prototype flags did not store puzzle IDs; never turn one into a new daily win.
    for (final key in prefs.getKeys()) {
      if (!key.startsWith('daily.') || prefs.get(key) != true) continue;
      final date = key.substring('daily.'.length);
      if (_validDateKey(date)) {
        _dailyHistory[_dailyKey(date, null)] = DailyCompletion(
          dateKey: date,
          levelId: null,
          catalogVersion: 'legacy',
        );
      }
    }
    final saved = _readJson('daily.history.v1');
    if (saved is! Map || saved['version'] != 1 || saved['records'] is! List) {
      return;
    }
    for (final data in saved['records'] as List) {
      if (data is! Map || !_validDateKey(data['date'])) continue;
      final id = data['levelId'];
      if (id != null && (id is! int || id < 1)) continue;
      final date = data['date'] as String;
      _dailyHistory[_dailyKey(date, id as int?)] = DailyCompletion(
        dateKey: date,
        levelId: id,
        catalogVersion: data['catalogVersion'] is String
            ? data['catalogVersion']
            : 'v1',
        bestTime: _validTime(data['bestTime']),
        masteryIds: _masteryIds(data['masteryIds']),
      );
    }
  }

  List<DailyCompletion> get dailyHistory {
    final result = _dailyHistory.values.toList()
      ..sort((a, b) {
        final date = b.dateKey.compareTo(a.dateKey);
        return date != 0 ? date : (a.levelId ?? 0).compareTo(b.levelId ?? 0);
      });
    return List.unmodifiable(result);
  }

  DailyChallenge? dailyForDate(DateTime date) {
    if (dailyCatalog.isEmpty) return null;
    final day = _utcDay(date);
    final index = day.difference(_dailyEpoch).inDays % dailyCatalog.length;
    final key = dateKey(day);
    final level = dailyCatalog[index];
    return DailyChallenge(
      date: day,
      dateKey: key,
      level: level,
      catalogIndex: index,
      catalogVersion: dailyCatalogVersion,
      completion: _dailyHistory[_dailyKey(key, level.id)],
    );
  }

  DailyChallenge? get dailyChallenge => dailyForDate(_clock());
  int get dailyIndex => dailyChallenge?.catalogIndex ?? 0;
  bool get dailyComplete =>
      dailyChallenge?.completed ??
      _dailyHistory.values.any((record) => record.dateKey == currentDateKey);
  bool isDailyComplete(DateTime date) =>
      dailyForDate(date)?.completed ??
      _dailyHistory.values.any((record) => record.dateKey == dateKey(date));

  List<DailyChallenge> dailyArchive({int days = 7, DateTime? from}) {
    if (days < 0 || days > 30) throw RangeError.range(days, 0, 30, 'days');
    final day = _utcDay(from ?? _clock());
    return List.unmodifiable([
      for (var i = 0; i < days; i++)
        ?dailyForDate(day.subtract(Duration(days: i))),
    ]);
  }

  Future<void> recordWin(
    GameLevel level,
    int medals,
    double time, {
    bool daily = false,
    bool craft = false,
    bool remix = false,
    Iterable<String> earnedMasteryIds = const [],
    DateTime? dailyDate,
  }) async {
    _validateWin(medals, time);
    final earned = _earnedIds(earnedMasteryIds, craft: craft, remix: remix);
    if (daily) {
      await _recordDaily(
        dateKey(dailyDate ?? _clock()),
        level.id,
        time,
        earned,
        dailyCatalogVersion,
      );
      return;
    }
    if (!campaign.any((candidate) => candidate.id == level.id)) {
      throw ArgumentError.value(
        level.id,
        'level',
        'Not an installed campaign puzzle',
      );
    }
    final prior = progressFor(level.id);
    _progress[level.id] = LevelProgress(
      completed: true,
      legacyStars: math.max(prior.legacyStars, medals.clamp(1, 3)),
      bestTime: _bestTime(prior.bestTime, time),
      masteryIds: {...prior.masteryIds, ...earned},
    );
    _refreshCompatibilityViews();
    _awardCosmetics();
    await _persistProgress(clearDraftId: level.id);
    _notify();
  }

  static void _validateWin(int medals, double time) {
    if (medals < 0 || medals > 3) {
      throw RangeError.range(medals, 0, 3, 'medals');
    }
    if (!time.isFinite || time < 0) throw ArgumentError.value(time, 'time');
  }

  static Set<String> _earnedIds(
    Iterable<String> ids, {
    bool craft = false,
    bool remix = false,
  }) => {..._masteryIds(ids.toList()), if (craft) 'craft', if (remix) 'remix'};

  Future<void> recordDailyWin(
    DailyChallenge challenge,
    double time, {
    bool craft = false,
    bool remix = false,
    Iterable<String> earnedMasteryIds = const [],
  }) {
    _validateWin(1, time);
    return _recordDaily(
      challenge.dateKey,
      challenge.level.id,
      time,
      _earnedIds(earnedMasteryIds, craft: craft, remix: remix),
      challenge.catalogVersion,
    );
  }

  Future<void> _recordDaily(
    String date,
    int levelId,
    double time,
    Set<String> earned,
    String catalogVersion,
  ) async {
    if (!_validDateKey(date)) throw ArgumentError.value(date, 'date');
    final key = _dailyKey(date, levelId);
    final prior = _dailyHistory[key];
    _dailyHistory[key] = DailyCompletion(
      dateKey: date,
      levelId: levelId,
      catalogVersion: catalogVersion,
      bestTime: _bestTime(prior?.bestTime, time),
      masteryIds: {...?prior?.masteryIds, ...earned},
    );
    final data = _dailyJson();
    await _saveValues({'daily.history.v1': data});
    _notify();
  }

  String _dailyJson() => jsonEncode({
    'version': 1,
    'records': [
      for (final record in dailyHistory)
        {
          'date': record.dateKey,
          'levelId': record.levelId,
          'catalogVersion': record.catalogVersion,
          'bestTime': record.bestTime,
          'masteryIds': record.masteryIds.toList()..sort(),
        },
    ],
  });

  /// Reads are immediate. Call after creation to persist the merged v2 schema.
  /// Wins also migrate automatically; the v1 copy is retained for safe downgrade.
  Future<void> migrateLegacyProgress() async {
    await _persistProgress();
    final history = _dailyJson();
    await _saveValues({'daily.history.v1': history});
  }

  Future<void> _persistProgress({int? clearDraftId}) {
    final v2 = jsonEncode({
      'version': 2,
      'levels': {
        for (final entry in _progress.entries)
          '${entry.key}': {
            'completed': entry.value.completed,
            'legacyStars': entry.value.legacyStars,
            'bestTime': entry.value.bestTime,
            'masteryIds': entry.value.masteryIds.toList()..sort(),
          },
      },
    });
    final v1 = jsonEncode({
      for (final entry in _progress.entries)
        '${entry.key}': {
          'stars': math.max(
            entry.value.legacyStars,
            entry.value.completed ? 1 : 0,
          ),
          'time': entry.value.bestTime,
        },
    });
    final cosmetics = _cosmeticsJson();
    return _saveValues({
      'progress.v2': v2,
      'progress.v1': v1,
      'cosmetics.v1': cosmetics,
      if (clearDraftId != null) 'draft.$clearDraftId': null,
    });
  }

  Future<void> _saveValues(Map<String, Object?> values) {
    final snapshot = Map<String, Object?>.of(values);
    _writes = _writes.then((_) async {
      _pendingValues.addAll(snapshot);
      final hadError = _lastSaveError != null;
      try {
        for (final entry in _pendingValues.entries.toList()) {
          final value = entry.value;
          final bool written;
          if (value == null) {
            written = await prefs.remove(entry.key);
          } else if (value is String) {
            written = await prefs.setString(entry.key, value);
          } else if (value is bool) {
            written = await prefs.setBool(entry.key, value);
          } else {
            throw StateError('Unsupported save value');
          }
          if (!written) throw StateError('Storage rejected the save');
          _pendingValues.remove(entry.key);
        }
        _lastSaveError = null;
      } catch (_) {
        // Retain earned changes in memory and retry them on the next write.
        // Unawaited draft/settings calls must not produce unhandled errors.
        _lastSaveError =
            'Changes are kept for this session. Device storage is '
            'unavailable; try saving again before closing the game.';
      }
      if (hadError || _lastSaveError != null) _notify();
    });
    return _writes;
  }

  Future<void> flush() => _writes;
  Future<void> retryPendingSaves() => _saveValues({});

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<Placement> draft(GameLevel level) {
    try {
      final data = _readJson('draft.${level.id}');
      if (data is List) {
        final result = data
            .map((p) => Placement(p[0] as String, p[1] as int, p[2] as int))
            .toList();
        level.resolveParts(result);
        return result;
      }
    } catch (_) {
      // Keep obsolete or malformed drafts from blocking a playable arrangement.
    }
    return List.of(level.initialPlacements);
  }

  Future<void> saveDraft(GameLevel level, List<Placement> placements) {
    level.resolveParts(placements);
    final data = jsonEncode(
      placements
          .map((p) => [p.gadgetId, p.socketIndex, p.rotationIndex])
          .toList(),
    );
    return _saveValues({'draft.${level.id}': data});
  }

  Future<void> setOption(String key, bool value) async {
    final storedKey = key == 'effects' ? 'sound' : key;
    switch (storedKey) {
      case 'sound':
        sound = value;
      case 'music':
        music = value;
      case 'haptics':
        haptics = value;
      case 'reducedMotion':
        reducedMotion = value;
      default:
        throw ArgumentError.value(key, 'key', 'Unknown game setting');
    }
    await _saveValues({storedKey: value});
    _notify();
  }

  static const _cosmeticDefinitions = [
    (
      id: 'classic',
      name: 'Golden biscuit',
      description: 'Your original workshop biscuit.',
      biscuit: 0xffe8b56a,
      trail: 0xffd9bd92,
      solves: 0,
      world: -1,
    ),
    (
      id: 'mint',
      name: 'Mint swirl',
      description: 'Solve 6 campaign puzzles.',
      biscuit: 0xff8bcdb0,
      trail: 0xff76b9a0,
      solves: 6,
      world: -1,
    ),
    (
      id: 'berry',
      name: 'Berry bright',
      description: 'Solve 18 campaign puzzles.',
      biscuit: 0xffe8959a,
      trail: 0xffd56d83,
      solves: 18,
      world: -1,
    ),
    (
      id: 'honey',
      name: 'Honey glow',
      description: 'Solve all 24 puzzles in the first world.',
      biscuit: 0xffefbd55,
      trail: 0xffd59b37,
      solves: 0,
      world: 0,
    ),
    (
      id: 'sky',
      name: 'Blue sky',
      description: 'Solve all 24 puzzles in the second world.',
      biscuit: 0xff92c8e8,
      trail: 0xff609dc9,
      solves: 0,
      world: 1,
    ),
    (
      id: 'lavender',
      name: 'Lavender crumb',
      description: 'Solve all 24 puzzles in the third world.',
      biscuit: 0xffb6a1dd,
      trail: 0xff8e7ab7,
      solves: 0,
      world: 2,
    ),
    (
      id: 'coral',
      name: 'Coral spark',
      description: 'Solve all 24 puzzles in the fourth world.',
      biscuit: 0xfff09c7e,
      trail: 0xffd57760,
      solves: 0,
      world: 3,
    ),
    (
      id: 'moonlight',
      name: 'Moonlit snack',
      description: 'Solve all 24 puzzles in the fifth world.',
      biscuit: 0xffb0bddf,
      trail: 0xff7f91bf,
      solves: 0,
      world: 4,
    ),
    (
      id: 'confetti',
      name: 'Final flourish',
      description: 'Solve all 24 puzzles in the sixth world.',
      biscuit: 0xffedbdce,
      trail: 0xffb69bd4,
      solves: 0,
      world: 5,
    ),
  ];

  void _loadCosmetics() {
    final saved = _readJson('cosmetics.v1');
    if (saved is! Map) return;
    final known = _cosmeticDefinitions.map((item) => item.id).toSet();
    if (saved['earned'] is List) {
      _earnedCosmetics.addAll(
        (saved['earned'] as List).whereType<String>().where(known.contains),
      );
    }
    if (saved['selected'] is String &&
        _earnedCosmetics.contains(saved['selected'])) {
      _selectedCosmeticId = saved['selected'];
    }
  }

  void _awardCosmetics() {
    for (final item in _cosmeticDefinitions) {
      final earned = item.world < 0
          ? completed >= item.solves
          : worldCompletedCount(item.world) >= levelsPerWorld;
      if (earned) _earnedCosmetics.add(item.id);
    }
  }

  String _cosmeticsJson() => jsonEncode({
    'version': 1,
    'earned': _earnedCosmetics.toList()..sort(),
    'selected': _selectedCosmeticId,
  });
  List<WorkshopCosmetic> get cosmetics => List.unmodifiable([
    for (final item in _cosmeticDefinitions)
      WorkshopCosmetic(
        id: item.id,
        name: item.name,
        description: item.description,
        biscuitColor: item.biscuit,
        trailColor: item.trail,
        unlocked: _earnedCosmetics.contains(item.id),
      ),
  ]);
  List<WorkshopCosmetic> get collection => cosmetics;
  WorkshopCosmetic get selectedCosmetic =>
      cosmetics.firstWhere((item) => item.id == _selectedCosmeticId);

  Future<bool> selectCosmetic(String id) async {
    if (!_earnedCosmetics.contains(id)) return false;
    _selectedCosmeticId = id;
    final data = _cosmeticsJson();
    await _saveValues({'cosmetics.v1': data});
    _notify();
    return true;
  }
}
