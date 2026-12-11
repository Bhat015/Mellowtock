import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/game.dart';

/// What finishing a box changed, for the Tucked! screen.
class TuckResult {
  const TuckResult({
    required this.firstTime,
    required this.neat,
    required this.newNeat,
    required this.hintEarned,
    required this.roomOpened,
    required this.roomFinished,
    required this.streak,
  });
  final bool firstTime;
  final bool neat;
  final bool newNeat;
  final bool hintEarned;

  /// Index of a room this box opened, if any.
  final int? roomOpened;
  final bool roomFinished;

  /// Daily streak after this box (daily boxes only, else 0).
  final int streak;
}

/// Everything the game remembers, stored only on this device.
class Progress extends ChangeNotifier {
  Progress(this._prefs) {
    _load();
  }

  static const _p = 'tidy_tuck.';
  static const maxEarnedHints = 5;
  static const startingHints = 3;
  static const dailyHintFloor = 3;
  static const boxesPerHint = 3;
  static const removeAdsBonusHints = 15;

  final SharedPreferences _prefs;
  final Map<String, _SaveOperation> _pendingWrites = {};
  final Map<String, BoardSnapshot?> _drafts = {};
  Future<void>? _saving;
  bool _saveFailed = false;
  bool _disposed = false;

  /// Gameplay remains usable, but queued changes are not yet durable.
  bool get hasPendingWrites => _pendingWrites.isNotEmpty;
  bool get saveFailed => _saveFailed;
  bool get isSaving => _saving != null;

  final Set<String> _tucked = {};
  final Set<String> _neat = {};
  final Set<String> _dailyDone = {};
  final Set<String> _teachSeen = {};
  int _hints = startingHints;
  int _towardHint = 0;
  String? _topUpDay;
  String? _lastLevel;
  bool _bonusGranted = false;

  bool sound = true;
  bool music = true;
  bool haptics = true;
  bool reducedMotion = false;
  bool tapToPlace = false;

  Set<String> get tucked => Set.unmodifiable(_tucked);
  int get hints => _hints;
  String? get lastLevelId => _lastLevel;
  int get totalTucked => _tucked.where((id) => !id.startsWith('daily-')).length;
  int get totalNeat => _neat.where((id) => !id.startsWith('daily-')).length;

  bool isTucked(String id) => _tucked.contains(id);
  bool isNeat(String id) => _neat.contains(id);
  bool teachSeen(String key) => _teachSeen.contains(key);
  bool dailyDone(String dayKey) => _dailyDone.contains(dayKey);

  void _load() {
    List<String> list(String key) =>
        _prefs.getStringList('$_p$key') ?? const [];
    _tucked.addAll(list('tucked'));
    _neat.addAll(list('neat'));
    _dailyDone.addAll(list('daily'));
    _teachSeen.addAll(list('teach'));
    _hints = (_prefs.getInt('${_p}hints') ?? startingHints).clamp(0, 99);
    _towardHint = (_prefs.getInt('${_p}toward_hint') ?? 0).clamp(
      0,
      boxesPerHint,
    );
    _topUpDay = _prefs.getString('${_p}topup_day');
    _lastLevel = _prefs.getString('${_p}last_level');
    _bonusGranted = _prefs.getBool('${_p}bonus_hints') ?? false;
    sound = _prefs.getBool('${_p}sound') ?? true;
    music = _prefs.getBool('${_p}music') ?? true;
    haptics = _prefs.getBool('${_p}haptics') ?? true;
    reducedMotion = _prefs.getBool('${_p}reduced_motion') ?? false;
    tapToPlace = _prefs.getBool('${_p}tap_to_place') ?? false;
  }

  void _saveSets() {
    _queue('tucked', _tucked.toList());
    _queue('neat', _neat.toList());
    _queue('daily', _dailyDone.toList());
  }

  void _saveHints() {
    _queue('hints', _hints);
    _queue('toward_hint', _towardHint);
  }

  void _queue(String key, Object? value) {
    final fullKey = '$_p$key';
    // The latest intent replaces an older queued value and takes its new place
    // in the sequence. In particular, completion saves precede draft removal.
    _pendingWrites.remove(fullKey);
    _pendingWrites[fullKey] = _SaveOperation(value);
    _startSaving();
  }

  void _startSaving({bool retry = false}) {
    if (_saving != null || (_saveFailed && !retry) || _pendingWrites.isEmpty) {
      return;
    }
    _saving = Future<void>.microtask(_drainWrites).whenComplete(() {
      _saving = null;
      _notify();
      if (!_saveFailed && _pendingWrites.isNotEmpty) _startSaving();
    });
  }

  Future<void> _drainWrites() async {
    while (_pendingWrites.isNotEmpty) {
      final entry = _pendingWrites.entries.first;
      bool saved;
      try {
        saved = await _write(entry.key, entry.value.value);
      } on Object {
        saved = false;
      }
      if (!saved) {
        _saveFailed = true;
        return;
      }
      // A newer value may have been queued while the write was in flight.
      if (identical(_pendingWrites[entry.key], entry.value)) {
        _pendingWrites.remove(entry.key);
      }
    }
    _saveFailed = false;
  }

  Future<bool> _write(String key, Object? value) => switch (value) {
    null => _prefs.remove(key),
    bool v => _prefs.setBool(key, v),
    int v => _prefs.setInt(key, v),
    String v => _prefs.setString(key, v),
    List<String> v => _prefs.setStringList(key, v),
    _ => throw ArgumentError('Unsupported saved value'),
  };

  /// Waits for the active write attempt; a failure stays queued, never hidden.
  Future<void> flush() async {
    while (_saving != null) {
      await _saving;
    }
  }

  Future<bool> retrySaves() async {
    _startSaving(retry: true);
    _notify();
    await flush();
    return !_saveFailed && !hasPendingWrites;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // ---------------------------------------------------------------- rooms

  int tuckedInRoom(int room) {
    final prefix = '${rooms[room].id}-';
    return _tucked.where((id) => id.startsWith(prefix)).length;
  }

  int neatInRoom(int room) {
    final prefix = '${rooms[room].id}-';
    return _neat.where((id) => id.startsWith(prefix)).length;
  }

  bool roomUnlocked(int room) =>
      room <= 0 || tuckedInRoom(room - 1) >= unlockThreshold;

  /// In a room, every tucked box plus the next two untucked boxes are open,
  /// so one tricky box never stops play.
  Set<int> openBoxes(int room) {
    if (!roomUnlocked(room)) return const {};
    final open = <int>{};
    var ahead = 0;
    for (var n = 1; n <= boxesPerRoom; n++) {
      if (_tucked.contains(boxId(room, n))) {
        open.add(n);
      } else if (ahead < 2) {
        open.add(n);
        ahead++;
      }
    }
    return open;
  }

  static String boxId(int room, int n) =>
      '${rooms[room].id}-${n.toString().padLeft(2, '0')}';

  /// The next box to play: first untucked open box, preferring the last room played.
  String? nextBoxId() {
    final last = _lastLevel;
    if (last != null && !last.startsWith('daily-') && !_tucked.contains(last)) {
      return last;
    }
    var startRoom = 0;
    if (last != null) {
      final i = rooms.indexWhere((r) => last.startsWith('${r.id}-'));
      if (i >= 0) startRoom = i;
    }
    for (var k = 0; k < rooms.length; k++) {
      final room = (startRoom + k) % rooms.length;
      if (!roomUnlocked(room)) continue;
      for (var n = 1; n <= boxesPerRoom; n++) {
        if (!_tucked.contains(boxId(room, n))) return boxId(room, n);
      }
    }
    return null;
  }

  void setLastLevel(String id) {
    _lastLevel = id;
    _queue('last_level', id);
  }

  // ---------------------------------------------------------------- drafts

  BoardSnapshot? draft(String id) {
    if (_drafts.containsKey(id)) return _drafts[id];
    final raw = _prefs.getString('${_p}draft.$id');
    if (raw == null) return null;
    try {
      return BoardSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  void saveDraft(String id, BoardSnapshot snapshot) {
    final saved = BoardSnapshot(
      Map.unmodifiable(snapshot.placed),
      Map.unmodifiable(snapshot.rotations),
      usedHint: snapshot.usedHint,
    );
    _drafts[id] = saved;
    _queue('draft.$id', jsonEncode(saved.toJson()));
  }

  void clearDraft(String id) {
    _drafts[id] = null;
    _queue('draft.$id', null);
  }

  // ---------------------------------------------------------------- finishing

  TuckResult recordTucked(
    Level level, {
    required bool usedHint,
    String? dayKey,
  }) {
    final id = level.id;
    final roomsOpenBefore = [
      for (var r = 0; r < rooms.length; r++) roomUnlocked(r),
    ];
    final firstTime = _tucked.add(id);
    final newNeat = !usedHint && _neat.add(id);
    var hintEarned = false;
    if (firstTime) {
      _towardHint++;
      if (_towardHint >= boxesPerHint) {
        _towardHint = 0;
        if (_hints < maxEarnedHints) {
          _hints++;
          hintEarned = true;
        }
      }
    }
    var streak = 0;
    if (dayKey != null) {
      _dailyDone.add(dayKey);
      streak = dailyStreak(dayKey);
    }
    int? opened;
    for (var r = 0; r < rooms.length; r++) {
      if (!roomsOpenBefore[r] && roomUnlocked(r)) opened = r;
    }
    final roomFinished =
        level.room >= 0 &&
        dayKey == null &&
        firstTime &&
        tuckedInRoom(level.room) == boxesPerRoom;
    _saveSets();
    _saveHints();
    clearDraft(id);
    notifyListeners();
    return TuckResult(
      firstTime: firstTime,
      neat: _neat.contains(id),
      newNeat: newNeat,
      hintEarned: hintEarned,
      roomOpened: opened,
      roomFinished: roomFinished,
      streak: streak,
    );
  }

  /// Consecutive days with a Daily Tuck, ending today (or yesterday, so a
  /// streak is never shown as lost before the day is over).
  int dailyStreak(String todayKey) {
    final parsed = DateTime.parse(todayKey);
    var day = DateTime.utc(parsed.year, parsed.month, parsed.day);
    if (!_dailyDone.contains(todayKey)) {
      day = day.subtract(const Duration(days: 1));
    }
    var n = 0;
    while (_dailyDone.contains(dailyKey(day))) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  // ---------------------------------------------------------------- hints

  bool spendHint() {
    if (_hints <= 0) return false;
    _hints--;
    _saveHints();
    notifyListeners();
    return true;
  }

  /// Rewarded or bonus hints may go above the everyday cap.
  void addHints(int n) {
    _hints = (_hints + n).clamp(0, 99);
    _saveHints();
    notifyListeners();
  }

  /// Once per day the balance tops back up to [dailyHintFloor].
  void dailyTopUp(String todayKey) {
    if (_topUpDay == todayKey) return;
    _topUpDay = todayKey;
    _queue('topup_day', todayKey);
    if (_hints < dailyHintFloor) {
      _hints = dailyHintFloor;
      _saveHints();
      notifyListeners();
    }
  }

  /// Remove Ads includes a one-time gift of hints.
  bool grantPurchaseBonus() {
    if (_bonusGranted) return false;
    _bonusGranted = true;
    _queue('bonus_hints', true);
    addHints(removeAdsBonusHints);
    return true;
  }

  // ---------------------------------------------------------------- misc

  void markTeachSeen(String key) {
    if (_teachSeen.add(key)) _queue('teach', _teachSeen.toList());
  }

  void setSetting(String key, bool value) {
    switch (key) {
      case 'sound':
        sound = value;
      case 'music':
        music = value;
      case 'haptics':
        haptics = value;
      case 'reduced_motion':
        reducedMotion = value;
      case 'tap_to_place':
        tapToPlace = value;
      default:
        return;
    }
    _queue(key, value);
    notifyListeners();
  }

  /// Forget all progress on this device (settings and purchases are kept).
  Future<void> startOver() async {
    for (final key in {..._prefs.getKeys(), ..._pendingWrites.keys}) {
      if (!key.startsWith(_p)) continue;
      if (key.startsWith('${_p}draft.') ||
          const [
            'tucked',
            'neat',
            'daily',
            'teach',
            'toward_hint',
            'last_level',
          ].any((k) => key == '$_p$k')) {
        _queue(key.substring(_p.length), null);
      }
    }
    _tucked.clear();
    _neat.clear();
    _dailyDone.clear();
    _teachSeen.clear();
    _towardHint = 0;
    _lastLevel = null;
    _drafts.clear();
    // Cache these removals immediately even if storage needs a later retry.
    for (final key in _pendingWrites.keys) {
      if (key.startsWith('${_p}draft.')) {
        _drafts[key.substring('${_p}draft.'.length)] = null;
      }
    }
    notifyListeners();
    await flush();
  }

  @visibleForTesting
  void debugSetTucked(Iterable<String> ids) {
    _tucked.addAll(ids);
    _saveSets();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class _SaveOperation {
  const _SaveOperation(this.value);
  final Object? value;
}
