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
    run.roguelikeCounters['classThisWeek'] = 1;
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
        (unlock) => unlock.trackId == 'academic_evergreen' && unlock.level == 1,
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

  test('daily action and shop tiers persist at current thresholds', () {
    final save = GameSave();
    final run = CampusRun.fresh(57)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..energy = 100;
    save.campus = run;

    for (var i = 0; i < 3; i++) {
      engine.apply(save, const {
        'action': 'roguelikeAction',
        'taskId': 'class',
      });
    }
    expect(
      save.campusAchievementState['unlockedLevels'],
      containsPair('study_checkin', 1),
    );

    for (final itemId in [
      'ai_membership',
      'iced_americano',
      'energy_drink',
    ]) {
      engine.apply(save, {
        'action': 'roguelikePurchase',
        'itemId': itemId,
      });
    }
    expect(
      save.campusAchievementState['unlockedLevels'],
      allOf(
        containsPair('shop_regular', 1),
        containsPair('first_equipment', 1),
        containsPair('treasure_bag', 1),
      ),
    );
  });

  test('new runs with the same seed earn progress once per saved run', () {
    final save = GameSave();
    CampusRun start() {
      engine.apply(save, const {'action': 'start', 'seed': 17});
      return save.campus!;
    }

    final first = start();
    expect(save.campusAchievementState['unlockedLevels'],
        containsPair('money_maker', 1));
    first.totalMoneyEarned = 30;
    syncAchievementState(save, first, catalog);
    final second = start();
    expect(second.achievementRunId, isNot(first.achievementRunId));
    second.totalMoneyEarned = 40;
    syncAchievementState(save, second, catalog);
    final restored = GameSave.fromJson(save.toJson());
    reconcileSavedAchievements(restored, catalog);
    expect(restored.campusAchievementState['progressValues'],
        containsPair('money_maker', 70));
  });

  test('seventh-week result records the ending once before the next load', () {
    final run = CampusRun.fresh(21, campaignWeeks: 7)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..totalWeekPlayed = 7
      ..weekInSession = 7
      ..academic = 170
      ..energy = 35;
    run.roguelikeCounters['classThisWeek'] = 1;
    final save = GameSave()..campus = run;
    engine.apply(save, const {'action': 'roguelikeAction', 'taskId': 'rest'});
    expect(run.phase, CampusPhase.finale);
    expect(
        save.campusAchievementState['unlockedLevels'],
        allOf(containsPair('parallel_self', 1),
            containsPair('seven_week_explorer', 1)));
    final restored = GameSave.fromJson(save.toJson());
    reconcileSavedAchievements(restored, catalog);
    expect(
        restored.campusAchievementState['progressValues'],
        allOf(containsPair('parallel_self', 1),
            containsPair('seven_week_explorer', 1)));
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
      ..energy = 25;
    run.roguelikeCounters['actionSlot'] =
        CampusRoguelikeEngine.actionSlotsPerWeek;
    initializeWeeklyRewardTracking(run);
    save.campus = run;
    syncAchievementState(save, run);

    engine.apply(save, const {
      'action': 'roguelikeAction',
      'taskId': 'rest',
    });

    expect(pendingWeeklyAchievementUnlocks(run), isEmpty);
    expect(pendingWeeklyBreakthroughs(run), isEmpty);
  });
}
