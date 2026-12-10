import 'dart:io';
import 'dart:math';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_scene.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('save loads clamp negative funds and keep only three valid equipment IDs',
      () {
    final json = CampusRun.fresh(13).toJson()
      ..['money'] = -10
      ..['equippedItemIds'] = [
        'retired_item',
        'hand_warmer_pack',
        'ai_membership',
        'ai_membership',
        'literature_manager',
        'noise_cancelling_headphones',
        'retro_ccd_camera',
      ];
    final restored = CampusRun.fromJson(json);
    expect(restored.money, 0);
    expect(restored.equippedItemIds, [
      'ai_membership',
      'literature_manager',
      'noise_cancelling_headphones',
    ]);
  });

  test(
      'each advertised daily reward matches its action and refreshes next week',
      () {
    final run = CampusRun.fresh(13)..energy = 80;
    for (final entry in campusDailyItemSources.entries) {
      final source = entry.value;
      final scene = campusRegularDialogueScene(entry.key.split(':').last)!;
      final choice =
          scene.choices.singleWhere((choice) => choice.choiceId == entry.key);
      expect(choice.grantItemId, source.itemId);
      applyDialogueChoice(run, scene, choice);
      applyDialogueChoice(run, scene, choice);
      expect(run.consumables[source.itemId], 1);
      expect(campusCanClaimDailyDrop(run, source.itemId), isFalse);
    }
    run.totalWeekPlayed++;
    if (campusDailyItemSources.isNotEmpty) {
      final firstEntry = campusDailyItemSources.entries.first;
      final scene = campusRegularDialogueScene(firstEntry.key.split(':').last)!;
      final choice = scene.choices
          .singleWhere((choice) => choice.choiceId == firstEntry.key);
      applyDialogueChoice(run, scene, choice);
      expect(run.consumables[firstEntry.value.itemId], 2);
    }
    final meal = campusRegularDialogueScene('peerMeal')!;
    final acceptDrink = meal.choices.singleWhere(
      (choice) => choice.choiceId == 'accept_drink:peerMeal',
    );
    expect(acceptDrink.grantItemId, isNull);
    expect(acceptDrink.statDeltas['energy'], 6);
    final energyBeforeMeal = run.energy = 60;
    final drinksBeforeMeal = run.consumables['energy_drink'] ?? 0;
    applyDialogueChoice(run, meal, acceptDrink);
    expect(run.consumables['energy_drink'] ?? 0, drinksBeforeMeal);
    expect(run.energy, energyBeforeMeal + 6);
  });

  testWidgets('the two new ending backdrops render with the player sprite',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const frameKey = ValueKey('ending-art-preview');
    final run = CampusRun.fresh(16);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            key: frameKey,
            child: ColoredBox(
              color: const Color(0xfff1ece0),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final entry in const [
                      ('campus_tycoon', 'On My Own Tab'),
                      ('broke_survivor', 'Budget Alchemist'),
                    ]) ...[
                      Text(entry.$2),
                      const SizedBox(height: 5),
                      CampusEndingScene(
                        endingId: entry.$1,
                        run: run,
                        appearance: const CampusAppearance(),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CampusEndingScene), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    if (const bool.fromEnvironment('CS306_CAPTURE_ENDING_ART')) {
      final target = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(frameKey),
      );
      await tester.runAsync(() async {
        final frame = await target.toImage(pixelRatio: 3);
        final png = (await frame.toByteData(format: ImageByteFormat.png))!;
        final out = File('${Directory.systemTemp.path}/CS306-NewEndings.png');
        await out.writeAsBytes(png.buffer.asUint8List(), flush: true);
        frame.dispose();
      });
    }
  });

  test('repeatable game and trip choices count only the pursued outcome', () {
    final run = CampusRun.fresh(9)
      ..energy = 80
      ..money = 300;
    final game = campusRegularDialogueScene('dormCoop')!;
    final trip = campusRegularDialogueScene('travel')!;
    applyDialogueChoice(run, game, game.choices.last);
    applyDialogueChoice(run, trip, trip.choices.last);
    expect(run.roguelikeCounters['gameCount'], isNull);
    expect(run.roguelikeCounters['wandererCount'], isNull);
    for (var i = 0; i < 2; i++) {
      applyDialogueChoice(run, game, game.choices.first);
      applyDialogueChoice(run, trip, trip.choices.first);
    }
    expect(run.roguelikeCounters['gameCount'], 2);
    expect(run.roguelikeCounters['wandererCount'], 2);
    expect(run.money, 250);
  });

  test('every formal ending has a dedicated staged scene source', () {
    for (final id in roguelikeEndingCatalog.keys) {
      expect(campusEndingSceneSources[id], isNotEmpty, reason: id);
    }
    expect(campusEndingSceneSources['sprint_unfinished'], isNotEmpty);
  });

  test('successful normal date records interest but does not confirm dating', () {
    final date = campusRegularDialogueScene('dateMeet')!;
    final ask = date.choices.singleWhere(
      (choice) => choice.choiceId == 'date_ask:dateMeet',
    );
    final run = CampusRun.fresh(46)
      ..academic = CampusEndingBalance.academicMinFull;
    for (var i = 0; i < 2; i++) {
      applyDialogueChoice(run, date, date.choices.first);
    }
    final missed = CampusRun.fromJson(run.toJson());
    applyDialogueChoice(missed, date, ask,
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.miss,
          successChance: .55,
          feedbackZh: '没约成',
          feedbackEn: 'Not this time',
        ));
    expect(missed.hasRomanticChoice, isFalse);
    applyDialogueChoice(run, date, ask,
        riskResolution: const DialogueRiskResolution(
          outcome: DialogueRiskOutcome.success,
          successChance: .55,
          feedbackZh: '约好了',
          feedbackEn: 'It is a date',
        ));
    run.phase = CampusPhase.finale;
    expect(run.highestCrushLevel, greaterThanOrEqualTo(3));
    expect(evaluateRoguelikeEnding(run).id, isNot('meeting_you'));
  });

  test('normal dates credit and qualify the selected crush only', () {
    final date = campusRegularDialogueScene('dateMeet')!;
    final ask = date.choices.singleWhere(
      (choice) => choice.choiceId == 'date_ask:dateMeet',
    );
    final run = CampusRun.fresh(47)
      ..academic = CampusEndingBalance.academicMinFull
      ..crushIds.add('crush_1')
      ..socialNetwork['crush_1'] = CampusNetworkNode(level: 3);
    for (var i = 0; i < 2; i++) {
      applyDialogueChoice(
        run,
        date,
        date.choices.first,
        targetContactId: 'crush_2',
      );
    }
    applyDialogueChoice(
      run,
      date,
      ask,
      targetContactId: 'crush_2',
      riskResolution: const DialogueRiskResolution(
        outcome: DialogueRiskOutcome.success,
        successChance: 1,
        feedbackZh: '约好了',
        feedbackEn: 'It is a date',
      ),
    );

    expect(run.socialNetwork['crush_1']?.familiarityPoints, 0);
    expect(run.socialNetwork['crush_2']?.familiarityPoints, 30);
    expect(run.memories, contains('mem:romantic_choice:crush_2'));
    expect(run.hasRomanticChoiceFor('crush_1'), isFalse);
    expect(run.hasRomanticChoiceFor('crush_2'), isTrue);
    expect(run.romancePartnerIds, isEmpty);
    expect(CampusRun.fromJson(run.toJson()).romancePartnerIds, isEmpty);
  });

  test(
      'equipped items apply passive modifiers without injecting item choices into daily dialogue',
      () {
    final run = CampusRun.fresh(19)
      ..ownedItemIds = [
        'ai_membership',
        'literature_manager',
      ]
      ..equippedItemIds = [
        'ai_membership',
        'literature_manager',
      ];
    final pipeline = ItemModifierPipeline.forRun(run);
    expect(pipeline.unlockedChoiceTags, isEmpty);
    expect(pipeline.statMultiplier('academic'), greaterThan(1));
    expect(pipeline.statMultiplier('tech'), greaterThan(1));

    final scene = resolvePostAnimationDialogue(run, 'gcc', rng: Random(7));
    expect(
      scene.choices.where(
        (choice) =>
            choice.choiceId.startsWith('item:') ||
            choice.requiredItemId != null,
      ),
      isEmpty,
    );
  });

  test('a drink does not disappear at full energy', () {
    final run = CampusRun.fresh(42)
      ..energy = 100
      ..consumables = {'energy_drink': 1};
    expect(CampusShopEngine.useConsumable(run, 'energy_drink'), isFalse);
    expect(run.consumables['energy_drink'], 1);
    run.energy = 65;
    expect(CampusShopEngine.useConsumable(run, 'energy_drink'), isTrue);
    expect(run.energy, 83);
    expect(run.consumables.containsKey('energy_drink'), isFalse);
  });

  test('removed risk insight action cannot spend a consumable', () async {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final save = GameSave()
      ..campus = (CampusRun.fresh(42)
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..consumables = {'energy_drink': 2});

    await expectLater(
      SchedulerWorker.execute(
        catalog,
        save,
        GameAction.campus,
        const {
          'action': 'roguelikeRiskInsight',
          'itemId': 'energy_drink',
          'sceneId': 'regular:gcc',
          'choiceId': 'risk',
        },
        1001,
      ),
      throwsA(isA<FormatException>()
          .having((e) => e.message, 'message', '未知的校园操作')),
    );
    expect(save.campus!.consumables['energy_drink'], 2);
  });
}
