import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_items_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _mobileApp(
  Widget child, {
  Locale locale = const Locale('zh'),
  double textScale = 1,
}) =>
    MaterialApp(
      theme: appTheme,
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 800),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: child,
      ),
    );

String _visibleText(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '')
    .where((text) => text.isNotEmpty)
    .join('\n');

void _expectNoHan(WidgetTester tester) {
  final text = _visibleText(tester);
  expect(RegExp(r'[\u3400-\u9fff]').hasMatch(text), isFalse, reason: text);
}

void main() {
  testWidgets('meal task opens the plain fold without picking a meal',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(41)
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 100
      ..energy = 45;
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    run.taskBoardWeek = run.totalWeekPlayed;
    run.taskBoard = [
      CampusTaskCard(
        id: 7421,
        templateId: 'weekly_meal',
        actionId: 'meal',
        rarity: CampusItemRarity.common,
        offeredWeek: run.totalWeekPlayed,
      ),
    ];
    await tester.pumpWidget(_mobileApp(
      CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('en'),
      textScale: 1.3,
    ));
    await tester.pumpAndSettle();
    final task = find.byKey(const ValueKey('campus-task-card-7421'));
    final canteen = find.byKey(const ValueKey('weekly-action-card-meal-noodlePickup'));
    final friends = find.byKey(const ValueKey('weekly-action-card-meal-peerMeal'));
    expect(canteen, findsNothing);
    expect(friends, findsNothing);
    await tester.scrollUntilVisible(task, 130, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(task), alignment: .35);
    await tester.pumpAndSettle();
    await tester.tap(task.hitTestable());
    await tester.pumpAndSettle();
    final meal = find.byKey(const ValueKey('campus-action-surface-meal'));
    final decoration = tester.widget<DecoratedBox>(meal).decoration as BoxDecoration;
    expect(decoration.gradient, isNull);
    expect(decoration.color, panelInk);
    expect(find.descendant(of: meal, matching: canteen), findsOneWidget);
    expect(find.descendant(of: meal, matching: friends), findsOneWidget);
    expect(find.descendant(of: canteen, matching: find.text('+15')), findsOneWidget);
    expect(find.descendant(of: friends, matching: find.text('+15')), findsOneWidget);
    expect(find.descendant(of: meal, matching: find.text('Energy +15')), findsNothing);
    expect(find.byType(CampusDialogueOverlay), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '360dp campus wraps actions and keeps Collection in bottom navigation',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(41)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..ownedItemIds = [
        'noise_cancelling_headphones',
        'magnetic_power_bank',
        'retro_ccd_camera',
      ]
      ..equippedItemIds = [
        'noise_cancelling_headphones',
        'magnetic_power_bank',
        'retro_ccd_camera',
      ]
      ..roguelikeCounters.addAll({
        'hotStreakActions': 1,
        'steadyMindWeek': 1,
        'tailwindRiskChecks': 1,
      });

    await tester.pumpWidget(_mobileApp(
      CampusRoguelikeDashboard(
        run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      textScale: 1.3,
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('campus-avatar-status-summary')))
          .height,
      greaterThan(90),
    );
    expect(find.byKey(const ValueKey('campus-money-stat')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-active-buffs')), findsOneWidget);
    for (final id in ['hot-streak', 'steady-mind', 'tailwind']) {
      expect(find.byKey(ValueKey('campus-buff-$id')), findsOneWidget);
    }
    final avatar = find.byKey(const ValueKey('campus-avatar-status-summary'));
    final portrait = find.byKey(const ValueKey('campus-status-portrait'));
    expect(find.descendant(of: avatar, matching: portrait), findsOneWidget);
    expect(tester.getTopRight(portrait).dx, lessThanOrEqualTo(360));
    expect(tester.getCenter(portrait).dx, greaterThan(0));
    final scroll = find.byType(Scrollable).first;
    final recovery = find.byKey(const ValueKey('campus-recovery-panel'));
    await tester.scrollUntilVisible(recovery, 130, scrollable: scroll);
    final mealGroup = find.byKey(const PageStorageKey('campus-action-group-meal'));
    await tester.ensureVisible(mealGroup);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: mealGroup, matching: find.byType(ListTile)).first);
    await tester.pumpAndSettle();
    for (final id in ['meal-campusBreakfast', 'meal-noodlePickup', 'meal-peerMeal', 'rest']) {
      expect(find.descendant(of: recovery,
          matching: find.byKey(ValueKey('weekly-action-card-$id'))), findsOneWidget);
    }
    for (final (groupId, actions) in [
      ('class', ['class']),
      ('research', ['research']),
      
      ('life', ['club', 'life']),
      ('work', ['work']),
    ]) {
      final group = find.byKey(PageStorageKey('campus-action-group-$groupId'));
      await tester.scrollUntilVisible(group, 130, scrollable: scroll);
      await Scrollable.ensureVisible(tester.element(group), alignment: .25);
      await tester.pumpAndSettle();
      await tester.tap(
          find.descendant(of: group, matching: find.byType(ListTile)).first);
      await tester.pumpAndSettle();
      for (final id in actions) {
        final item = find.byKey(ValueKey('weekly-action-card-$id'));
        await tester.scrollUntilVisible(item, 100, scrollable: scroll);
        expect(item, findsOneWidget);
      }
    }
    expect(tester.takeException(), isNull);
    await tester.tap(
        find.byType(NavigationDestination).at(CampusTab.collection.index));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('collection-people-page')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('collection-section-items')), findsNothing);
    for (final section in ['people', 'badges', 'endings']) {
      expect(
          find.byKey(ValueKey('collection-section-$section')), findsOneWidget);
    }
  });

  testWidgets('collection has four stable English sections without Han leakage',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(43)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];

    await tester.pumpWidget(_mobileApp(
      CampusAchievementItemsPage(
        run: run,
        achievementState: AchievementState(),
        showNetwork: true,
        showEndings: true,
      ),
      locale: const Locale('en'),
      textScale: 1.3,
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final section in ['items', 'people', 'badges', 'endings']) {
      expect(find.byKey(ValueKey('collection-section-$section')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('collection-items-page')), findsOneWidget);
    _expectNoHan(tester);

    for (final section in ['people', 'badges', 'endings']) {
      await tester.tap(find.byKey(ValueKey('collection-section-$section')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('collection-$section-page')), findsOneWidget);
      _expectNoHan(tester);
    }
  });

  testWidgets('risk item opens in a side panel and refreshes the choice',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(47)
      ..tech = 50
      ..energy = 50
      ..consumables['pocket_mint_tin'] = 1;
    final choice = DialogueChoice(
      choiceId: 'mobile-risk',
      labelZh: '冒险推进',
      labelEn: 'Risky push',
      statDeltas: const {'tech': 3},
      riskStat: 'tech',
      riskBaseChance: .50,
      resultTextZh: '成功了。',
      resultTextEn: 'It works.',
    );
    final scene = DialogueScene(
      sceneId: 'mobile-risk-scene',
      speakerNameZh: '项目搭档',
      speakerNameEn: 'Project partner',
      expressionTag: 'risk',
      linesZh: const ['要不要趁现在试一次？'],
      linesEn: const ['Try it while the timing is right?'],
      choices: [choice],
    );

    await tester.pumpWidget(_mobileApp(
      Stack(children: [
        const ColoredBox(color: pageInk),
        CampusDialogueOverlay(
          scene: scene,
          run: run,
          appearance: const CampusAppearance(),
          onChoice: (_, __) async => const CampusDialogueSettlement(),
        ),
      ]),
      locale: const Locale('en'),
    ));
    await tester.pumpAndSettle();

    final peek = find.byKey(const ValueKey('reveal-risk-mobile-risk'));
    expect(peek, findsNothing);
    final rail = find.byKey(const ValueKey('dialogue-risk-item-rail'));
    await tester.ensureVisible(rail);
    await tester.tap(rail);
    await tester.pumpAndSettle();
    final odds = find.descendant(
        of: find.byKey(const ValueKey('dialogue-risk-hint-mobile-risk')),
        matching: find.textContaining(RegExp(r'\b\d+%')));
    expect(tester.widget<OutlinedButton>(peek).onPressed, isNotNull);
    expect(find.textContaining(
        '+${CampusShopEngine.riskInsightBonusPoints} percentage points'), findsOneWidget);
    expect(tester.widget<Text>(odds).data, contains('50%'));
    _expectNoHan(tester);

    await tester.ensureVisible(peek);
    await tester.tap(peek);
    await tester.pumpAndSettle();
    expect(peek, findsNothing);
    expect(odds, findsOneWidget);
    expect(tester.widget<Text>(odds).data, contains('70%'));
    expect(run.consumables['pocket_mint_tin'], isNull);
    _expectNoHan(tester);
  });
}
