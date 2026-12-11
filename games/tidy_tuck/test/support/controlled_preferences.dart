import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// Models durable storage, including failures that the ordinary memory mock
/// does not produce. Reading it again represents a fresh process's preferences.
class ControlledPreferences implements SharedPreferences {
  ControlledPreferences([Map<String, Object>? initial])
    : values = Map.of(initial ?? const {});

  final Map<String, Object> values;
  final List<(String, Object?)> writes = [];
  bool rejectWrites = false;
  bool throwWrites = false;
  Completer<void>? pauseWrites;
  int activeWrites = 0;
  int maxActiveWrites = 0;

  Future<bool> _save(String key, Object? value) async {
    activeWrites++;
    if (activeWrites > maxActiveWrites) maxActiveWrites = activeWrites;
    writes.add((key, value));
    try {
      final pause = pauseWrites;
      if (pause != null) await pause.future;
      if (throwWrites) throw StateError('Storage unavailable');
      if (rejectWrites) return false;
      if (value == null) {
        values.remove(key);
      } else {
        values[key] = value;
      }
      return true;
    } finally {
      activeWrites--;
    }
  }

  @override
  Set<String> getKeys() => values.keys.toSet();
  @override
  bool? getBool(String key) => values[key] as bool?;
  @override
  int? getInt(String key) => values[key] as int?;
  @override
  String? getString(String key) => values[key] as String?;
  @override
  List<String>? getStringList(String key) =>
      (values[key] as List<String>?)?.toList();
  @override
  Future<bool> setBool(String key, bool value) => _save(key, value);
  @override
  Future<bool> setInt(String key, int value) => _save(key, value);
  @override
  Future<bool> setString(String key, String value) => _save(key, value);
  @override
  Future<bool> setStringList(String key, List<String> value) =>
      _save(key, List<String>.of(value));
  @override
  Future<bool> remove(String key) => _save(key, null);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
