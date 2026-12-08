import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_bonuses.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_icon.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('five core stats share a single canonical icon and color table', () {
    expect(CampusStatMark.academic.icon, Icons.school_outlined);
    expect(CampusStatMark.tech.icon, Icons.code_rounded);
    expect(CampusStatMark.social.icon, Icons.volunteer_activism_rounded);
    expect(CampusStatMark.affinity.icon, Icons.favorite_rounded);
    expect(CampusStatMark.energy.icon, Icons.bolt_rounded);
    expect(CampusStatMark.money.icon, Icons.payments_outlined);
    expect(CampusStatMark.forKey('energy'), CampusStatMark.energy);
    expect(CampusStatMark.forKey('tech'), CampusStatMark.tech);
  });

  test('three rarity tiers use Basic / Handy / Clutch labels', () {
    expect(campusItemRarityLabel(CampusItemRarity.common, true), '常备');
    expect(campusItemRarityLabel(CampusItemRarity.rare, true), '好用');
    expect(campusItemRarityLabel(CampusItemRarity.epic, true), '神器');
    expect(campusItemRarityLabel(CampusItemRarity.common, false), 'Basic');
    expect(campusItemRarityLabel(CampusItemRarity.rare, false), 'Handy');
    expect(campusItemRarityLabel(CampusItemRarity.epic, false), 'Clutch');
  });

  test('indoor exhibition scene uses daylight without evening overlay', () {
    const task = CampusTask(
      'curation_labels',
      ('Exhibition labels', '布展贴签'),
      ('Indoor setup', '室内布展'),
      'life',
      1,
      6,
      sceneSource: 'curation_labels',
    );
    expect(campusSceneLighting(task), CampusSceneLighting.daylight);
  });

  test('every campus extra event has non-empty core Chinese and English copy',
      () {
    for (final event in campusExtraEvents) {
      expect(event.lineZh.trim(), isNotEmpty, reason: '${event.id} lineZh');
      expect(event.lineEn.trim(), isNotEmpty, reason: '${event.id} lineEn');
    }
  });

  testWidgets('item bonuses use % instead of pp', (tester) async {
    final voucher = campusItemsById['free_coffee_stamp']!;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CampusItemBonuses(item: voucher, compact: true)),
    ));
    expect(find.textContaining('pp'), findsNothing);
    expect(find.textContaining('%'), findsWidgets);
  });

  testWidgets(
      'settlement merges action and choice energy deltas and decouples achievements',
      (tester) async {
    final run = CampusRun.fresh(99)
      ..energy = 67
      ..academic = 12;
    final choice = DialogueChoice(
      choiceId: 'merge-check',
      labelZh: '推进',
      labelEn: 'Proceed',
      resultTextZh: '已完成。',
      resultTextEn: 'Done.',
    );
    final scene = DialogueScene(
      sceneId: 'merge-check-scene',
      speakerNameZh: '同学',
      speakerNameEn: 'Peer',
      expressionTag: 'happy',
      linesZh: const ['来吧。'],
      linesEn: const ['Let us go.'],
      choices: [choice],
    );
    const settlement = CampusDialogueSettlement(
      actionChanges: {'energy': -17},
      choiceChanges: {'energy': 4, 'academic': 12},
      spark: '1.31',
      achievements: [
        AchievementUnlockToast(
          trackId: 'academic_evergreen',
          level: 1,
          titleZh: '学业常青',
          rewardDescZh: '学习火花 +6%',
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: CampusDialogueOverlay(
            run: run,
            scene: scene,
            appearance: const CampusAppearance(),
            onChoice: (_) async => settlement,
            onContinue: () {},
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('merge-check')));
    await tester.pumpAndSettle();

    // Energy -17 and +4 must merge into a single -13 pill while retaining
    // the before-value presentation.
    final energyPill = find.byKey(const ValueKey('dialogue-delta-energy'));
    expect(energyPill, findsOneWidget);
    expect(
      find.descendant(of: energyPill, matching: find.text('80 − 13')),
      findsOneWidget,
    );
    // Spark badge displays unified text.
    expect(find.text('Spark ×1.31'), findsOneWidget);
    // Achievement receipt must NOT render inside the settlement card.
    expect(find.byKey(const ValueKey('event-achievement-recap')), findsNothing);
    expect(find.text('Achievement unlocked'), findsNothing);
  });
}
