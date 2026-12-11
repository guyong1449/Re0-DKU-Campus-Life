import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_sources.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/events/queued_story_rules.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_option_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void _useNarrowScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpDialogue(
  WidgetTester tester,
  CampusRun run,
  DialogueScene scene,
  String language, {
  Future<CampusDialogueSettlement?> Function(DialogueChoice)? onChoice,
}) async {
  await tester.pumpWidget(MaterialApp(
    theme: appTheme,
    locale: Locale(language),
    supportedLocales: const [Locale('zh'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.3,
        maxScaleFactor: 1.3,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: CampusDialogueOverlay(
            scene: scene,
            run: run,
            appearance: const CampusAppearance(),
            canChoose: (choice) =>
                run.money >= dialogueChoiceRequiredCash(run, choice),
            onChoice: onChoice ?? (_) async => null,
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Finder _rewardBadge(DialogueChoice choice) =>
    find.byKey(ValueKey('choice-grant-${choice.choiceId}'));

String _visibleRewardLabel(WidgetTester tester, DialogueChoice choice) {
  final text =
      find.descendant(of: _rewardBadge(choice), matching: find.byType(Text));
  expect(text, findsOneWidget);
  expect(tester.renderObject<RenderParagraph>(text).didExceedMaxLines, isFalse);
  return tester.widget<Text>(text).data!;
}

void main() {
  for (final language in ['zh', 'en']) {
    testWidgets(
        'FamilyMart shows the charged choice and its drink in $language',
        (tester) async {
      _useNarrowScreen(tester);
      final run = CampusRun.fresh(306)..money = 21;
      final scene =
          campusExtraEventsById['familymart_oden_midnight']!.dialogueFor(run);
      final choice = scene.choices.first;
      final preview = CampusStatPreviewEngine.previewChoice(run, scene, choice);
      final item = campusItemsById[preview.grantItemId]!;
      expect(item.id, 'energy_drink');
      // An unrelated weekly claim counter cannot block this regular grant.
      run.roguelikeCounters[campusDailyDropKey(run, item.id)] =
          run.totalWeekPlayed;

      await _pumpDialogue(tester, run, scene, language);
      final card = find.byKey(ValueKey(choice.choiceId));
      expect(tester.widget<CampusOptionCard>(card).locked, isTrue);
      expect(_rewardBadge(choice), findsNothing);

      run.money = 22;
      await _pumpDialogue(tester, run, scene, language,
          onChoice: (selected) async {
        applyDialogueChoice(run, scene, selected);
        return CampusDialogueSettlement(choiceId: selected.choiceId);
      });

      final name = language == 'zh' ? item.nameZh : item.nameEn;
      expect(_visibleRewardLabel(tester, choice), '+1 $name');
      expect(tester.widget<CampusOptionCard>(card).locked, isFalse);
      final cost =
          find.byKey(ValueKey('campus-choice-cost-${choice.choiceId}'));
      expect(tester.widget<CampusStatDeltaRow>(cost).guaranteed,
          contains(campusStatDeltaItem('money', -22)));

      final before = run.consumables[item.id] ?? 0;
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pump();
      expect(run.money, 0);
      expect(run.consumables[item.id], before + 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'encrypted USB previews a conditional, unique item in $language',
        (tester) async {
      _useNarrowScreen(tester);
      final run = CampusRun.fresh(702, campaignWeeks: 7)..academic = 45;
      final scene = campusExtraEventsById['encrypted_usb']!.dialogueFor(run);
      final choice = scene.choices
          .singleWhere((choice) => choice.choiceId == 'encrypted_usb:b');
      final preview = CampusStatPreviewEngine.previewChoice(run, scene, choice);
      final item = campusItemsById[preview.grantItemId]!;
      expect(item.id, 'senior_usb_drive');
      expect(choice.isRisky, isTrue);

      await _pumpDialogue(tester, run, scene, language);
      final name = language == 'zh' ? item.nameZh : item.nameEn;
      final reward = _visibleRewardLabel(tester, choice);
      expect(reward, contains('+1 $name'));
      expect(reward, contains(language == 'zh' ? '可能' : 'Possible'));
      expect(find.byKey(ValueKey('dialogue-risk-hint-${choice.choiceId}')),
          findsOneWidget);

      run.ownedItemIds.add(item.id);
      await _pumpDialogue(tester, run, scene, language);
      expect(_rewardBadge(choice), findsNothing);
    });
  }
}
