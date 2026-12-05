import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_rewards.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = GameCatalog(
    File('assets/curriculum.json').readAsStringSync(),
    File('assets/events.json').readAsStringSync(),
  );
  final engine = CampusEngine(catalog, 1729);

  test('last AP settles achievements and weekly reward markers', () {
    final save = GameSave();
    final run = CampusRun.fresh(41, campaignWeeks: 7)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 74
      ..energy = 80;
    run.roguelikeCounters['actionSlot'] =
        CampusRoguelikeEngine.actionSlotsPerWeek;
    initializeWeeklyRewardTracking(run);
    run.academic = 75;
    save.campus = run;

    engine.apply(save, const {
      'action': 'roguelikeAction',
      'taskId': 'rest',
    });

    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
    expect(
      pendingWeeklyAchievementUnlocks(run).any(
        (unlock) =>
            unlock.trackId == 'academic_evergreen' && unlock.level == 1,
      ),
      isTrue,
    );
    expect(
      pendingWeeklyBreakthroughs(run)
          .map((item) => '${item.stat}:${item.threshold}'),
      containsAll(['academic:75', 'energy:75']),
    );

    final restored = GameSave.fromJson(save.toJson());
    expect(
      restored.campusAchievementState['unlockedLevels'],
      containsPair('academic_evergreen', 1),
    );
  });

  test('academic tech and social thresholds only announce the first crossing',
      () {
    final run = CampusRun.fresh(51)
      ..academic = 59
      ..tech = 74
      ..social = 89;
    initializeWeeklyRewardTracking(run);
    run
      ..academic = 60
      ..tech = 75
      ..social = 90;

    recordWeeklyBreakthroughs(run);
    expect(
      pendingWeeklyBreakthroughs(run)
          .map((item) => '${item.stat}:${item.threshold}'),
      containsAll(['academic:60', 'tech:75', 'social:90']),
    );

    acknowledgeWeeklyRewards(run);
    run
      ..academic = 59
      ..tech = 74
      ..social = 89;
    initializeWeeklyRewardTracking(run);
    run
      ..academic = 60
      ..tech = 75
      ..social = 90;
    recordWeeklyBreakthroughs(run);

    expect(pendingWeeklyBreakthroughs(run), isEmpty);
  });

  test('an ordinary settled week has no achievement or breakthrough notice',
      () {
    final save = GameSave();
    final run = CampusRun.fresh(61)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 70
      ..tech = 30
      ..social = 40
      ..energy = 50;
    run.roguelikeCounters['actionSlot'] =
        CampusRoguelikeEngine.actionSlotsPerWeek;
    initializeWeeklyRewardTracking(run);
    save.campus = run;

    engine.apply(save, const {
      'action': 'roguelikeAction',
      'taskId': 'rest',
    });

    expect(pendingWeeklyAchievementUnlocks(run), isEmpty);
    expect(pendingWeeklyBreakthroughs(run), isEmpty);
  });
}
