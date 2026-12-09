import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_mayhem/services/monetization/ad_policy.dart';

void main() {
  final now = DateTime.utc(2026, 12, 8, 12);

  AdPolicy eligiblePolicy() {
    final policy = AdPolicy()..trackActivePlay(const Duration(minutes: 10));
    for (var index = 1; index <= 11; index++) {
      policy.recordLevelCompletion('level-$index');
    }
    return policy;
  }

  test('both first ten wins and ten active minutes are protected', () {
    final policy = AdPolicy()..trackActivePlay(const Duration(minutes: 20));
    for (var index = 1; index <= 10; index++) {
      policy.recordLevelCompletion('level-$index');
    }
    expect(policy.canShow(firstCompletion: true, now: now), isFalse);
    policy.recordLevelCompletion('level-11');
    expect(policy.canShow(firstCompletion: true, now: now), isTrue);

    final fastPlayer = AdPolicy()
      ..trackActivePlay(const Duration(minutes: 9, seconds: 59));
    for (var index = 0; index < 20; index++) {
      fastPlayer.recordLevelCompletion('$index');
    }
    expect(fastPlayer.canShow(firstCompletion: true, now: now), isFalse);
  });

  test('repeat wins cannot advance the counter or trigger an ad', () {
    final policy = eligiblePolicy();
    expect(policy.recordLevelCompletion('level-11'), isFalse);
    expect(policy.completedLevelIds, hasLength(11));
    expect(policy.newWinsSinceAd, 11);
    expect(policy.canShow(firstCompletion: false, now: now), isFalse);
  });

  test('after an ad both four new wins AND five active minutes are needed', () {
    final policy = eligiblePolicy()..recordAdShown(now);
    policy.trackActivePlay(const Duration(minutes: 5));
    for (var index = 12; index <= 14; index++) {
      policy.recordLevelCompletion('level-$index');
    }
    expect(policy.canShow(firstCompletion: true, now: now), isFalse);
    policy.recordLevelCompletion('level-15');
    expect(policy.canShow(firstCompletion: true, now: now), isTrue);

    policy.recordAdShown(now);
    policy.sessionImpressions = 0;
    for (var index = 16; index <= 20; index++) {
      policy.recordLevelCompletion('level-$index');
    }
    expect(policy.canShow(firstCompletion: true, now: now), isFalse);
  });

  test('two per session and four per rolling day survive restoration', () {
    final policy = eligiblePolicy()..observeActivity(now);
    policy.recordAdShown(now);
    policy.recordAdShown(now.add(const Duration(minutes: 5)));
    policy.trackActivePlay(const Duration(minutes: 10));
    for (var index = 12; index <= 16; index++) {
      policy.recordLevelCompletion('level-$index');
    }
    expect(policy.canShow(firstCompletion: true, now: now), isFalse);
    final restored = AdPolicy.fromJson(policy.toJson());
    restored.observeActivity(now.add(const Duration(minutes: 10)));
    expect(restored.sessionImpressions, 2);
    restored.observeActivity(now.add(const Duration(minutes: 41)));
    expect(restored.sessionImpressions, 0);
    expect(restored.canShow(firstCompletion: true, now: now), isTrue);
    restored.recordAdShown(now.add(const Duration(hours: 1)));
    restored.recordAdShown(now.add(const Duration(hours: 2)));
    restored.sessionImpressions = 0;
    restored.trackActivePlay(const Duration(minutes: 5));
    for (var index = 17; index <= 20; index++) {
      restored.recordLevelCompletion('level-$index');
    }
    expect(
      restored.canShow(
        firstCompletion: true,
        now: now.add(const Duration(hours: 23)),
      ),
      isFalse,
    );
    expect(
      restored.canShow(
        firstCompletion: true,
        now: now.add(const Duration(hours: 24)),
      ),
      isTrue,
    );
  });

  test(
    'checking availability never spends an impression or resets progress',
    () {
      final policy = eligiblePolicy();
      expect(policy.canShow(firstCompletion: true, now: now), isTrue);
      expect(policy.canShow(firstCompletion: true, now: now), isTrue);
      expect(policy.sessionImpressions, 0);
      expect(policy.newWinsSinceAd, 11);
      expect(policy.impressionTimesUtc, isEmpty);
    },
  );

  test('clock rollback cannot erase recorded daily impressions', () {
    final policy = eligiblePolicy()..observeActivity(now);
    for (var index = 0; index < 4; index++) {
      policy.recordAdShown(now);
    }
    policy.observeActivity(now.subtract(const Duration(days: 1)));
    policy.pruneOldImpressions(now.subtract(const Duration(days: 1)));
    expect(policy.impressionTimesUtc, hasLength(4));
    expect(policy.sessionImpressions, 4);
    expect(policy.lastActivityUtc, now);
  });

  test('unknown saved schema starts a fresh protected experience', () {
    final policy = AdPolicy.fromJson({'version': 99});
    expect(policy.canShow(firstCompletion: true, now: now), isFalse);
  });
}
