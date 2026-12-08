import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedRandom implements Random {
  _FixedRandom(this.roll);
  final double roll;
  @override
  bool nextBool() => false;
  @override
  int nextInt(int max) => 0;
  @override
  double nextDouble() => roll;
}

CampusRun _run({int week = 1, int energy = 50, int campaignWeeks = 24}) =>
    CampusRun.fresh(17, campaignWeeks: campaignWeeks)
      ..enrolledCourseIds = ['CS101', 'MATH105', 'CHEM110']
      ..weekInSession = week
      ..totalWeekPlayed = week
      ..energy = energy
      ..academic = 30
      ..tech = 30
      ..social = 30;

void main() {
  test('settled class increments the same course footprint across saves', () {
    var run = _run()..enrolledCourseIds = ['CS101'];
    final key = CampusWeeklyClassEngine.sceneKey('CS101');
    expect(CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.notes), isTrue);
    run = CampusRun.fromJson(run.toJson());
    expect(run.sceneSeenCount(key), 1);
    run.totalWeekPlayed++;
    expect(CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.notes), isTrue);
    expect(run.sceneSeenCount(key), 2);
  });

  test('a tech-risk research action keeps both practice buffs until debit', () {
    final run = _run(energy: 65)..tech = 50;
    final choice = DialogueChoice(
      choiceId: 'tech-check', labelEn: 'Try', labelZh: '试试',
      resultTextEn: 'Done', resultTextZh: '做完了', riskStat: 'tech');
    final scene = DialogueScene(sceneId: 'tech-check', speakerNameEn: '',
        speakerNameZh: '', expressionTag: 'focused', linesEn: ['Try it'],
        linesZh: ['试试'], choices: [choice]);
    final normalChance = dialogueRiskSuccessChance(run, choice);
    final normalCost = CampusRoguelikeEngine.actionEnergyCost(run, 'research');
    run.roguelikeCounters[WeeklyClassBuff.practice.key] = 1;
    final risk = resolveDialogueRisk(run, choice, rng: _FixedRandom(.01))!;
    expect(risk.successChance, closeTo(normalChance + .06, .00001));
    applyDialogueChoice(run, scene, choice,
        riskResolution: risk, labMomentumConsumedByAction: true);
    expect(WeeklyClassBuff.practice.remaining(run), 1);
    final energy = run.energy;
    CampusRoguelikeEngine.performAction(run, 'research', rng: _FixedRandom(.9));
    expect(energy - run.energy, normalCost - 4);
    expect(WeeklyClassBuff.practice.remaining(run), 0);
  });

  test('social achievements affect social checks only', () {
    final run = _run();
    double chance(String stat) => dialogueRiskSuccessChance(run, DialogueChoice(
      choiceId: stat, labelEn: 'Try', labelZh: '试试',
      resultTextEn: 'Done', resultTextZh: '好了', riskStat: stat));
    const stats = ['social', 'tech', 'academic', 'energy', 'money'];
    final before = {for (final stat in stats) stat: chance(stat)};
    AchievementBonusSnapshot.fromState(AchievementState(
        unlockedLevels: {'campus_popularity': 2})).applyTo(run);
    for (final stat in stats) {
      expect(chance(stat), closeTo(before[stat]! + (stat == 'social' ? .04 : 0), .00001));
    }
  });

  test('money risk uses the balance rather than skill', () {
    final run = _run()..money = 500;
    final choice = DialogueChoice(choiceId: 'money-check', labelEn: 'Try',
        labelZh: '试试', resultTextEn: 'Done', resultTextZh: '做完了',
        riskStat: 'money');
    final initial = dialogueRiskSuccessChance(run, choice);
    run.tech += 20;
    expect(dialogueRiskSuccessChance(run, choice), initial);
    run.money += 100;
    expect(dialogueRiskSuccessChance(run, choice), closeTo(initial + .05, .00001));
  });

  test('cycles major courses per week and maps all seven weeks', () {
    final run = CampusRun.fresh(7, campaignWeeks: 7)
      ..enrolledCourseIds = ['CS101', 'MATH105', 'CHEM110'];
    const majorIds = ['CS101', 'MATH105', 'CHEM110'];
    const settings = [
      CampusSetting.tieredHall,
      CampusSetting.tieredHall,
      CampusSetting.teachingLab,
    ];
    for (var slot = 0; slot < majorIds.length; slot++) {
      run
        ..totalWeekPlayed = 1
        ..weekInSession = 1
        ..roguelikeCounters[CampusWeeklyClassEngine.doneKey] = 1
        ..roguelikeCounters[CampusWeeklyClassEngine.doneCountKey] = slot;
      final session = CampusWeeklyClassEngine.buildSession(run);
      expect(session.courseId, majorIds[slot]);
      expect(session.dialogue.speakerNameZh, run.instructor(majorIds[slot]).$2);
      final spec = campusWeeklyClassSceneSpec(session);
      expect(spec.setting, settings[slot]);
      expect(spec.isSolo, isFalse);
      expect(spec.ambientLoop, CampusAmbientLoop.working);
    }
    run
      ..roguelikeCounters.remove(CampusWeeklyClassEngine.doneKey)
      ..roguelikeCounters.remove(CampusWeeklyClassEngine.doneCountKey)
      ..totalWeekPlayed = 7
      ..weekInSession = 7;
    final finalSpec =
        campusWeeklyClassSceneSpec(CampusWeeklyClassEngine.buildSession(run));
    expect(finalSpec.activity, CampusSceneActivity.present);
    expect(finalSpec.setting, CampusSetting.posterHall);
    run.enrolledCourseIds.clear();
    expect(CampusWeeklyClassEngine.buildSession(run).courseId,
        majorPack(run.majorId).coreCourseIds.first);
  });

  test('cost respects low energy and discounts without skipping the week', () {
    final run = _run(energy: 5);
    expect(CampusWeeklyClassEngine.energyCost(run, WeeklyClassBuff.notes), 5);
    expect(
        CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.notes,
            rng: _FixedRandom(.8)),
        isTrue);
    expect(run.energy, 0);
    expect(run.totalWeekPlayed, 1);
    expect(run.roguelikeCounters['actionSlot'] ?? 1, 1);
    expect(run.academic, 34);
    expect(run.roguelikeCounters['classThisWeek'], 1);
    expect(WeeklyClassBuff.notes.remaining(run), 2);
    var restored = CampusRun.fromJson(run.toJson());
    while (CampusWeeklyClassEngine.needsClass(restored)) {
      expect(CampusWeeklyClassEngine.settle(restored, WeeklyClassBuff.notes),
          isTrue);
    }
    restored = CampusRun.fromJson(restored.toJson());
    expect(CampusWeeklyClassEngine.needsClass(restored), isFalse);
    expect(CampusWeeklyClassEngine.settle(restored, WeeklyClassBuff.notes),
        isFalse);
    final healthy = _run();
    final before =
        CampusWeeklyClassEngine.energyCost(healthy, WeeklyClassBuff.ask);
    healthy.roguelikeCounters['steadyMindWeek'] = 1;
    expect(CampusWeeklyClassEngine.energyCost(healthy, WeeklyClassBuff.ask),
        before - 2);
  });

  test('class drops use exact pools and exam weeks always grant one item', () {
    for (final buff in WeeklyClassBuff.values) {
      for (final week in [1, 4, 7]) {
        final run = _run(week: week);
        final rolls = week == 1 ? .60 : .99;
        expect(
            CampusWeeklyClassEngine.settle(run, buff, rng: _FixedRandom(rolls)),
            isTrue);
        final expectedDrops = buff.isSkip || week == 1 ? 0 : 1;
        expect(
            run.consumables.values.fold(0, (a, b) => a + b), expectedDrops);
      }
      final run = _run();
      expect(CampusWeeklyClassEngine.settle(run, buff, rng: _FixedRandom(.59)),
          isTrue);
      if (buff.isSkip) {
        expect(run.consumables, isEmpty);
        continue;
      }
      expect(
          run.consumables.keys.single,
          switch (buff) {
            WeeklyClassBuff.notes => 'pocket_mint_tin',
            WeeklyClassBuff.practice => 'iced_lemon_tea',
            WeeklyClassBuff.ask => 'free_coffee_stamp',
            WeeklyClassBuff.skip ||
            WeeklyClassBuff.skipWork ||
            WeeklyClassBuff.skipSocial =>
              '',
          });
    }
    final run = _run();
    CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.notes,
        rng: _FixedRandom(.04));
    expect(run.ownedItemIds, contains('cross_major_timetable'));
    expect(run.consumables, isEmpty);
  });

  test('notes boost exactly two academic actions, lab lowers cost and risk',
      () {
    final plain = _run(campaignWeeks: 7, energy: 100);
    final notes = CampusRun.fromJson(plain.toJson())
      ..roguelikeCounters[WeeklyClassBuff.notes.key] = 2;
    CampusRoguelikeEngine.performAction(plain, 'class', rng: _FixedRandom(.7));
    CampusRoguelikeEngine.performAction(notes, 'class', rng: _FixedRandom(.7));
    expect(notes.academic, greaterThan(plain.academic));
    expect(WeeklyClassBuff.notes.remaining(notes), 1);
    CampusRoguelikeEngine.performAction(notes, 'research',
        rng: _FixedRandom(.7));
    expect(WeeklyClassBuff.notes.remaining(notes), 0);

    final lab = _run();
    final standardCost =
        CampusRoguelikeEngine.actionEnergyCost(lab, 'research');
    final choice = DialogueChoice(
        choiceId: 'tech-check',
        labelZh: '试一下',
        riskStat: 'tech',
        riskBaseChance: .5,
        resultTextZh: '完成');
    final normalChance = dialogueRiskSuccessChance(lab, choice);
    lab.roguelikeCounters[WeeklyClassBuff.practice.key] = 1;
    expect(CampusRoguelikeEngine.actionEnergyCost(lab, 'research'),
        standardCost - 4);
    expect(dialogueRiskSuccessChance(lab, choice),
        closeTo(normalChance + .06, .0001));
    CampusRoguelikeEngine.performAction(lab, 'research', rng: _FixedRandom(.7));
    expect(WeeklyClassBuff.practice.remaining(lab), 0);
  });

  test('faculty rapport adds affinity and clears with all buffs at week end',
      () {
    final run = _run();
    final teacher = run.instructor('CS101').$2;
    run.socialNetwork['professor:$teacher'] =
        CampusNetworkNode(familiarityPoints: 9);
    final choice = DialogueChoice(
        choiceId: 'academic-check',
        labelZh: '答题',
        riskStat: 'academic',
        riskBaseChance: .5,
        resultTextZh: '完成');
    final plain = CampusRun.fromJson(run.toJson());
    expect(
        CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.ask,
            rng: _FixedRandom(.9)),
        isTrue);
    plain
      ..academic = run.academic
      ..energy = run.energy;
    expect(dialogueRiskSuccessChance(run, choice),
        closeTo(dialogueRiskSuccessChance(plain, choice) + .08, .0001));
    final affinity = run.socialNetwork['professor:$teacher']!;
    expect(affinity.familiarityPoints,
        9 + CampusBalanceConfig.weeklyClassAskAffinityGain);
    expect(affinity.level, 1);
    expect(affinity.pendingMilestoneLevels, isEmpty);
    for (final buff in WeeklyClassBuff.values) {
      run.roguelikeCounters[buff.key] = buff.uses;
    }
    CampusRoguelikeEngine.performAction(run, 'rest');
    expect(run.totalWeekPlayed, 2);
    for (final buff in WeeklyClassBuff.values) {
      expect(run.roguelikeCounters.containsKey(buff.key), isFalse);
    }
  });

  test('game engine saves the class atomically and rejects stale submissions',
      () {
    final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final engine = GameEngine(catalog, 42);
    final save = GameSave()..campus = _run(energy: 5);
    const args = {
      'action': 'roguelikeWeeklyClass',
      'taskId': 'weekly_class:practice',
      'week': 1,
    };
    var result = engine.apply(save, GameAction.campus, args);
    var restored = GameSave.fromJson(result.toJson());
    expect(restored.campus!.energy, 0);
    expect(restored.campus!.totalWeekPlayed, 1);
    expect(
        restored.campus!.roguelikeCounters[CampusWeeklyClassEngine.doneKey], 1);
    expect(WeeklyClassBuff.practice.remaining(restored.campus!), 1);
    while (CampusWeeklyClassEngine.needsClass(restored.campus!)) {
      result = engine.apply(restored, GameAction.campus, args);
      restored = GameSave.fromJson(result.toJson());
    }
    expect(() => engine.apply(restored, GameAction.campus, args),
        throwsFormatException);
    final newWeek = GameSave()..campus = _run(week: 2);
    expect(() => engine.apply(newWeek, GameAction.campus, args),
        throwsFormatException);
  });

  test('directed class drops never include the paid sandwich', () {
    expect(campusDirectedDropPools['class'], [
      'pocket_mint_tin',
      'butter_croissant',
      'iced_lemon_tea',
      'usbc_adapter',
      'clear_umbrella',
    ]);
    expect(campusDirectedDropPools['work'], contains('fresh_sandwich'));
    expect(campusItemsById['pocket_mint_tin']!.statModifiers, {
      'academic': 4,
      'energy': 6,
      'sparkIgnitionPercent': 15,
    });
    expect(campusItemsById['fresh_sandwich']!.statModifiers['energy'], 22);
  });

  test('ask uses restrained affinity and skipWork/skipSocial settle & preview accurately', () {
    final askRun = _run(energy: 60);
    final session = CampusWeeklyClassEngine.buildSession(askRun);
    final ids = session.dialogue.choices.map((c) => c.choiceId).toList();
    expect(ids, [
      WeeklyClassBuff.notes.choiceId,
      WeeklyClassBuff.practice.choiceId,
      WeeklyClassBuff.ask.choiceId,
      WeeklyClassBuff.skipWork.choiceId,
      WeeklyClassBuff.skipSocial.choiceId,
      WeeklyClassBuff.skip.choiceId,
    ]);
    final askDrop = CampusWeeklyClassEngine.dropPreview(askRun, WeeklyClassBuff.ask);
    expect(askDrop.$1, contains('+${CampusBalanceConfig.weeklyClassAskAffinityGain}'));
    expect(askDrop.$2, contains('+${CampusBalanceConfig.weeklyClassAskAffinityGain}'));
    expect(CampusBalanceConfig.weeklyClassAskAffinityGain, lessThanOrEqualTo(4));

    final workRun = _run(energy: 60);
    final workChoice = session.dialogue.choices
        .firstWhere((c) => c.choiceId == WeeklyClassBuff.skipWork.choiceId);
    final workPreview = CampusStatPreviewEngine.previewChoice(
      workRun,
      session.dialogue,
      workChoice,
      weeklyClassBuff: WeeklyClassBuff.skipWork,
    );
    expect(workPreview.guaranteed['money'],
        CampusBalanceConfig.weeklyClassSkipWorkMoneyGain);
    expect(workPreview.guaranteed['academic'],
        CampusBalanceConfig.weeklyClassSkipAcademicPenalty);
    final moneyBefore = workRun.money;
    final acadBefore = workRun.academic;
    expect(CampusWeeklyClassEngine.settle(workRun, WeeklyClassBuff.skipWork), isTrue);
    expect(workRun.money, moneyBefore + CampusBalanceConfig.weeklyClassSkipWorkMoneyGain);
    expect(workRun.academic, acadBefore + CampusBalanceConfig.weeklyClassSkipAcademicPenalty);
    expect(workRun.consumables, isEmpty);

    final socialRun = _run(energy: 60);
    final socialChoice = session.dialogue.choices
        .firstWhere((c) => c.choiceId == WeeklyClassBuff.skipSocial.choiceId);
    final socialPreview = CampusStatPreviewEngine.previewChoice(
      socialRun,
      session.dialogue,
      socialChoice,
      weeklyClassBuff: WeeklyClassBuff.skipSocial,
    );
    expect(socialPreview.guaranteed['social'],
        CampusBalanceConfig.weeklyClassSkipSocialGain);
    expect(socialPreview.guaranteed['affinity'],
        CampusBalanceConfig.weeklyClassSkipSocialAffinityGain);
    final socialBefore = socialRun.social;
    expect(CampusWeeklyClassEngine.settle(socialRun, WeeklyClassBuff.skipSocial), isTrue);
    expect(socialRun.social, socialBefore + CampusBalanceConfig.weeklyClassSkipSocialGain);
    expect(socialRun.socialNetwork['mentor_club']?.familiarityPoints,
        CampusBalanceConfig.weeklyClassSkipSocialAffinityGain);
    expect(socialRun.studentHistory['mentor_club'], isNotEmpty);
    expect(socialRun.consumables, isEmpty);
  });
}
