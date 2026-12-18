import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game.dart';

// Keep the actual shortest route so a restored pearl can be validated just
// like a song. The latest recording can be longer than the shortest one.
class _Page {
  List<int>? song;
  List<int>? best;
  List<int>? draft;

  void record(List<int> route) {
    song = route;
    if (best == null || route.length < best!.length) best = route;
    draft = null;
  }

  Map<String, Object> toJson() => {
    'song': ?song,
    if (best != null && best!.length < song!.length) 'best': best!,
    'draft': ?draft,
  };
}

/// One local journal per game. Changes are visible immediately, including
/// while storage is unavailable. Only the current UTC daily has a page.
class Journal extends ChangeNotifier {
  Journal.memory({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _key = 'pondchime.journal';
  static const _version = 1;

  static Future<Journal> load({
    SharedPreferencesAsync? preferences,
    DateTime Function()? clock,
  }) async {
    final journal = Journal.memory(clock: clock);
    journal._preferences = preferences;
    journal._canWrite = await journal._read();
    if (!journal._canWrite) journal._failed = true;
    return journal;
  }

  final DateTime Function() _clock;
  final _catalog = {for (final p in campaign) p.id: p};
  final _pages = <String, _Page>{};
  SharedPreferencesAsync? _preferences;
  bool _canWrite = true;
  bool _failed = false;
  bool _disposed = false;
  bool _queued = false;
  Future<void> _pending = Future.value();
  bool? _sound;
  bool? _reduced;
  DateTime? _day;
  Pond? _daily;

  bool get sound => _sound ?? true;
  bool get reduced => _reduced ?? false;
  bool get failed => _failed;

  int get unlocked {
    final index = campaign.indexWhere((p) => _pages[p.id]?.song == null);
    return index < 0 ? campaign.length : index;
  }

  void setSound(bool value) {
    _sound = value;
    _changed();
  }

  void setReduced(bool value) {
    _reduced = value;
    _changed();
  }

  Pond? _lookup(String id) {
    if (!id.startsWith('daily-')) return _catalog[id];
    final now = _clock().toUtc();
    final day = DateTime.utc(now.year, now.month, now.day);
    if (_day != day) {
      _daily = dailyPond(day);
      _day = day;
    }
    return id == _daily?.id ? _daily : null;
  }

  _Page? _page(Pond p) => _lookup(p.id) == null ? null : _pages[p.id];

  List<int>? song(Pond p) => _page(p)?.song?.toList();
  List<int> draft(Pond p) => _page(p)?.draft?.toList() ?? [];
  bool pearl(Pond p) => _page(p)?.best?.length == p.par;

  void saveSong(Pond p, List<int> route) => _save(p, route, closing: true);
  void saveDraft(Pond p, List<int> route) => _save(p, route, closing: false);

  void _save(Pond p, List<int> route, {required bool closing}) {
    final pond = _lookup(p.id);
    if (pond == null || trouble(pond, route, closing: closing) != null) return;
    if (p.id.startsWith('daily-')) {
      _pages.removeWhere((id, _) => id.startsWith('daily-') && id != p.id);
    }
    final page = _pages.putIfAbsent(p.id, _Page.new);
    if (closing) {
      page.record(route.toList());
    } else {
      page.draft = route.isEmpty ? null : route.toList();
    }
    _changed();
  }

  String _encode() => jsonEncode({
    'version': _version,
    'sound': sound,
    'reduced': reduced,
    'ponds': {
      for (final entry in _pages.entries)
        if (_lookup(entry.key) != null &&
            (entry.value.song != null || entry.value.draft != null))
          entry.key: entry.value.toJson(),
    },
  });

  static List<int>? _validated(
    Pond pond,
    Object? raw, {
    required bool closing,
  }) {
    if (raw is! List ||
        raw.isEmpty ||
        raw.length > pond.pads.length ||
        raw.any((i) => i is! int)) {
      return null;
    }
    final route = List<int>.from(raw);
    return trouble(pond, route, closing: closing) == null ? route : null;
  }

  // After a failed initial read, retry must merge any edits made in memory
  // with the saved progress. Never write over an unreadable or newer schema.
  Future<bool> _read() async {
    try {
      _preferences ??= SharedPreferencesAsync();
      final raw = await _preferences!.getString(_key);
      if (raw == null) return true;
      final data = jsonDecode(raw);
      if (data is! Map ||
          data['version'] != _version ||
          data['ponds'] is! Map) {
        return false;
      }
      final pages = data['ponds'] as Map;
      if (data['sound'] is bool) _sound ??= data['sound'] as bool;
      if (data['reduced'] is bool) _reduced ??= data['reduced'] as bool;
      for (final id in pages.keys.cast<String>()) {
        final p = _lookup(id);
        final rawPage = pages[id];
        if (p == null) continue;
        if (rawPage is! Map) {
          _failed = true;
          continue;
        }
        final song = _validated(p, rawPage['song'], closing: true);
        final best = _validated(p, rawPage['best'], closing: true);
        final draft = _validated(p, rawPage['draft'], closing: false);
        if ((rawPage.containsKey('song') && song == null) ||
            (rawPage.containsKey('best') && best == null) ||
            (rawPage.containsKey('draft') && draft == null)) {
          _failed = true;
        }
        final edited = _pages[id];
        final page = edited ?? _Page();
        page.song ??= song ?? best;
        for (final route in [song, best]) {
          if (route != null &&
              (page.best == null || route.length < page.best!.length)) {
            page.best = route;
          }
        }
        // Every edit either replaced the draft or explicitly cleared it.
        if (edited == null) page.draft = draft;
        _pages[id] = page;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  void _changed() {
    if (_canWrite && _preferences != null) _enqueue();
    notifyListeners();
  }

  void retry() {
    if (failed) _enqueue();
  }

  // Coalesce changes made during a write. At most one other snapshot waits.
  void _enqueue() {
    if (_queued) return;
    _queued = true;
    _pending = _pending.then((_) async {
      _queued = false;
      if (!_canWrite) {
        _canWrite = await _read();
        if (!_canWrite) return;
        if (!_disposed) notifyListeners();
      }
      final wasFailed = failed;
      try {
        await _preferences!.setString(_key, _encode());
        _failed = false;
      } catch (_) {
        _failed = true;
      }
      if (!_disposed && failed != wasFailed) notifyListeners();
    });
  }

  Future<void> flush() => _pending;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
