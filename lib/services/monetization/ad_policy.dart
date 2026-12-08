/// Frequency policy, independent of any advertising SDK or UI.
/// Only [recordAdShown] spends a frequency allowance.
class AdPolicy {
  AdPolicy();

  final Set<String> completedLevelIds = <String>{};
  int lifetimeActivePlayMs = 0;
  int activePlayMsSinceAd = 0;
  int newWinsSinceAd = 0;
  int sessionImpressions = 0;
  DateTime? lastActivityUtc;
  final List<DateTime> impressionTimesUtc = <DateTime>[];

  static const firstExperience = Duration(minutes: 10);
  static const minimumInterval = Duration(minutes: 5);
  static const sessionGap = Duration(minutes: 30);

  void observeActivity(DateTime now) {
    final utc = now.toUtc();
    final previous = lastActivityUtc;
    if (previous != null && utc.difference(previous) >= sessionGap) {
      sessionImpressions = 0;
    }
    // A clock rollback must not discard an existing session or daily cap.
    if (previous == null || utc.isAfter(previous)) lastActivityUtc = utc;
  }

  void trackActivePlay(Duration duration) {
    if (duration.isNegative) return;
    lifetimeActivePlayMs += duration.inMilliseconds;
    activePlayMsSinceAd += duration.inMilliseconds;
  }

  bool recordLevelCompletion(String id) {
    if (id.isEmpty || !completedLevelIds.add(id)) return false;
    newWinsSinceAd += 1;
    return true;
  }

  bool canShow({required bool firstCompletion, required DateTime now}) {
    pruneOldImpressions(now);
    return firstCompletion &&
        completedLevelIds.length > 10 &&
        lifetimeActivePlayMs >= firstExperience.inMilliseconds &&
        newWinsSinceAd >= 4 &&
        activePlayMsSinceAd >= minimumInterval.inMilliseconds &&
        sessionImpressions < 2 &&
        impressionTimesUtc.length < 4;
  }

  void recordAdShown(DateTime now) {
    pruneOldImpressions(now);
    impressionTimesUtc.add(now.toUtc());
    sessionImpressions += 1;
    newWinsSinceAd = 0;
    activePlayMsSinceAd = 0;
  }

  void pruneOldImpressions(DateTime now) {
    final cutoff = now.toUtc().subtract(const Duration(hours: 24));
    impressionTimesUtc.removeWhere((time) => !time.isAfter(cutoff));
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'completedLevelIds': completedLevelIds.toList(),
    'lifetimeActivePlayMs': lifetimeActivePlayMs,
    'activePlayMsSinceAd': activePlayMsSinceAd,
    'newWinsSinceAd': newWinsSinceAd,
    'sessionImpressions': sessionImpressions,
    'lastActivityUtc': lastActivityUtc?.toIso8601String(),
    'impressionTimesUtc': impressionTimesUtc
        .map((value) => value.toIso8601String())
        .toList(),
  };

  factory AdPolicy.fromJson(Map<String, dynamic> json) {
    final policy = AdPolicy();
    if (json['version'] != 1) return policy;
    int nonnegative(String key) {
      final value = json[key];
      return value is int && value >= 0 ? value : 0;
    }

    final ids = json['completedLevelIds'];
    if (ids is List) {
      policy.completedLevelIds.addAll(ids.whereType<String>());
    }
    policy.lifetimeActivePlayMs = nonnegative('lifetimeActivePlayMs');
    policy.activePlayMsSinceAd = nonnegative('activePlayMsSinceAd');
    policy.newWinsSinceAd = nonnegative('newWinsSinceAd');
    policy.sessionImpressions = nonnegative('sessionImpressions');
    final lastActivity = json['lastActivityUtc'];
    if (lastActivity is String) {
      policy.lastActivityUtc = DateTime.tryParse(lastActivity)?.toUtc();
    }
    final impressions = json['impressionTimesUtc'];
    if (impressions is List) {
      for (final value in impressions.whereType<String>()) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) policy.impressionTimesUtc.add(parsed.toUtc());
      }
    }
    return policy;
  }
}
