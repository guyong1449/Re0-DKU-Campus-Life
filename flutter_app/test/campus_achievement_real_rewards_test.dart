import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_task_board.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _NormalRoll implements Random {
  const _NormalRoll();
  @override
  double nextDouble() => .99;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

void main() {
  test('all 30 titles have exactly one permanent reward and real tier text',
      () {
    expect(campusAchievementTracks, hasLength(30));
    expect(AchievementBonusKind.values, hasLength(9));
    final mapped =
        AchievementBonusKind.values.expand((kind) => kind.trackIds).toList();
    expect(mapped, unorderedEquals(campusAchievementTracks.map((t) => t.id)));
    for (final kind in AchievementBonusKind.values) {
      final maxLevels = kind.trackIds
          .map((id) => campusAchievementTracksById[id]!.tiers.length)
          .reduce((a, b) => a + b);
      expect(maxLevels * kind.perTier, greaterThanOrEqualTo(kind.cap));
    }
    for (final track in campusAchievementTracks) {
      final kind = AchievementBonusKind.forTrack(track.id)!;
      final (en, zh) = kind.label(kind.perTier);
      for (final tier in track.tiers) {
        expect(tier.rewardDescEn, en);
        expect(tier.rewardDescZh, zh);
      }
    }
  });

  test(
      'new-run allowance applies once per new campaign, not to old cash or earnings',
      () {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final engine = CampusEngine(catalog, 17);
    final save = GameSave();
    engine.apply(save, {'action': 'start', 'seed': 11});
    final old = save.campus!;
    old.roguelikeCounters['extremeDeadlineCount'] = 1;
    final oldBalance = old.money;
    final state = AchievementState.fromJson(save.campusAchievementState);
    updateAchievements(state, old);
    save.campusAchievementState = state.toJson();
    expect(old.money, oldBalance);

    final restored = GameSave.fromJson(save.toJson());
    engine.apply(restored, {'action': 'start', 'slotId': 'slot_2', 'seed': 12});
    final next = restored.campus!;
    expect(next.money, oldBalance + 25);
    expect(next.totalMoneyEarned, 0);
    engine.apply(restored, {'action': 'selectSlot', 'slotId': 'slot_1'});
    expect(restored.campus!.money, oldBalance);
    engine.apply(restored, {'action': 'selectSlot', 'slotId': 'slot_2'});
    expect(restored.campus!.money, oldBalance + 25);
  });

  test('rest and side-job bonuses apply to actual engine settlements', () {
    final plainRest = CampusRun.fresh(40)
      ..energy = 20
      ..roguelikeCounters['actionSlot'] = 3;
    final rested = CampusRun.fromJson(plainRest.toJson())
      ..roguelikeCounters['dormMushroomProgress'] = 1;
    updateAchievements(AchievementState(), rested);
    CampusRoguelikeEngine.performAction(plainRest, 'rest');
    CampusRoguelikeEngine.performAction(rested, 'rest');
    expect(rested.energy, plainRest.energy + 3);

    final plainWork = CampusRun.fresh(41)..energy = 100;
    final worker = CampusRun.fromJson(plainWork.toJson());
    AchievementBonusSnapshot.fromState(AchievementState(
      unlockedLevels: {'first_equipment': 1},
    )).applyTo(worker);
    final before = worker.money;
    CampusRoguelikeEngine.performAction(plainWork, 'work',
        rng: const _NormalRoll());
    CampusRoguelikeEngine.performAction(worker, 'work',
        rng: const _NormalRoll());
    final normalPay = plainWork.money - before;
    expect(normalPay, greaterThan(0));
    expect(worker.money - before, normalPay + normalPay * 3 ~/ 100);
    expect(worker.totalMoneyEarned, worker.money - before);
  });

  test('integer task bonuses carry fractional points through save and reload',
      () {
    var run = CampusRun.fresh(52);
    AchievementBonusSnapshot.fromState(AchievementState(
      unlockedLevels: {'credit_collector': 1},
    )).applyTo(run);
    const card = CampusTaskCard(
      id: 123,
      templateId: 'common_print_run',
      actionId: 'class',
      rarity: CampusItemRarity.common,
      offeredWeek: 1,
    );
    var totalReward = 0;
    for (var i = 0; i < 9; i++) {
      run.flowCombo = 0;
      final paid = CampusTaskBoardEngine.completeTask(run, card,
          flipped: false, rng: const _NormalRoll());
      totalReward += paid.rewardAmount;
      if (i == 3) run = CampusRun.fromJson(run.toJson());
    }
    expect(totalReward, 37);
    expect(
        run.roguelikeCounters['achievementPayoutRemainder:task:academic'], 8);
    expect(
        run.roguelikeCounters['achievementPayoutRemainder:work:money'], isNull);
  });

  for (final lang in ['zh', 'en']) {
    testWidgets('expanded $lang card shows the new-run reward, not a badge',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        locale: Locale(lang),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: CampusAchievementPage(state: AchievementState()),
      ));
      await tester
          .tap(find.byKey(const ValueKey('achievement-domain-academic')));
      await tester.pumpAndSettle();
      final card = find.byKey(const ValueKey('achievement-deadline_master'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(card.hitTestable(), 200,
          scrollable: find.byType(Scrollable));
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      final detail =
          find.byKey(const ValueKey('achievement-detail-deadline_master'));
      expect(
        find.descendant(
          of: detail,
          matching: find.textContaining(
              lang == 'zh' ? '新局初始生活费 +¥25' : 'New-run allowance +¥25'),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
