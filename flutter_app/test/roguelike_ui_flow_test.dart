import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(430, 900),
          disableAnimations: true,
        ),
        child: child,
      ),
    );

void main() {
  testWidgets(
      'three-step onboarding switches all divisions and selects 8 credits',
      (tester) async {
    CampusOnboardingSelection? result;
    await tester.pumpWidget(_app(CampusOnboardingFlow(
      onComplete: (value) => result = value,
    )));

    expect(majorPacks, hasLength(15));
    expect(find.byKey(const ValueKey('major-amcs')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-social_sciences')));
    await tester.pump();
    expect(find.byKey(const ValueKey('major-ppe')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-arts_humanities')));
    await tester.pump();
    expect(find.byKey(const ValueKey('major-global_china')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-natural_applied')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('trait-tech_lover')));
    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    for (final id in majorPack('amcs').coreCourseIds.take(2)) {
      final finder = find.byKey(ValueKey('course-$id'));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    expect(result?.majorId, 'amcs');
    expect(result?.traitId, 'tech_lover');
    expect(result?.courseIds, hasLength(2));
    expect(selectedCourseCredits(result!.courseIds), 8);
  });

  testWidgets('double HUD shows six slots and six or seven curated cards',
      (tester) async {
    final run = CampusRun.fresh(7)
      ..majorId = 'media_arts'
      ..enrolledCourseIds = ['MEDIART101', 'MEDIART102'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));

    expect(find.byKey(const ValueKey('roguelike-double-hud')), findsOneWidget);
    for (var slot = 0; slot < 3; slot++) {
      expect(find.byKey(ValueKey('hud-equipped-slot-$slot')), findsOneWidget);
    }
    for (var slot = 0; slot < 6; slot++) {
      expect(find.byKey(ValueKey('weekly-action-slot-$slot')), findsOneWidget);
    }
    final extraEvents = campusExtraEventsForWeek(run);
    expect(5 + extraEvents.length, inInclusiveRange(6, 7));
    for (final event in extraEvents) {
      final eventCard = find.text(event.titleZh);
      await tester.scrollUntilVisible(
        eventCard,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(eventCard, findsOneWidget);
    }
    final restCard = find.byKey(const ValueKey('weekly-action-card-rest'));
    await tester.scrollUntilVisible(
      restCard,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(restCard, findsOneWidget);
    final socialCard = find.byKey(const ValueKey('weekly-action-card-social'));
    await tester.ensureVisible(socialCard);
    await tester.pumpAndSettle();
    await tester.tap(
      socialCard,
    );
    await tester.pumpAndSettle();
    expect(find.text('吃饭与邀约'), findsOneWidget);
    expect(find.text('去食堂吃饭'), findsOneWidget);
    expect(find.textContaining('媒体与艺术'), findsOneWidget);
  });

  testWidgets('later sessions show selected credits against the 10-credit cap',
      (tester) async {
    final run = CampusRun.fresh(9)
      ..majorId = 'amcs'
      ..sessionIndex = 2
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['courseSelectionRequired'] = 1;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));

    expect(
        find.byKey(const ValueKey('session-course-selection')), findsOneWidget);
    expect(find.text('8 / 10 学分'), findsOneWidget);
    final writing = find.byKey(const ValueKey('session-course-WRIT101'));
    await tester.scrollUntilVisible(
      writing,
      250,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('session-course-selection')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(writing);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(writing).value, isTrue);
    final creditTotal =
        find.byKey(const ValueKey('session-course-credit-total'));
    await tester.scrollUntilVisible(
      creditTotal,
      -250,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('session-course-selection')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('10 / 10 学分'), findsOneWidget);
    final confirm = find.byKey(const ValueKey('session-course-confirm'));
    await tester.scrollUntilVisible(
      confirm,
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('session-course-selection')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(run.enrolledCourseIds, containsAll(['MATH105', 'CS101', 'WRIT101']));
    expect(run.roguelikeCounters['courseSelectionRequired'], isNull);
  });

  testWidgets('dialogue overlay renders and accepts the river choice',
      (tester) async {
    String? selected;
    final run = CampusRun.fresh(19);
    final route = campusIfRoutesById['advent']!;
    await tester.pumpWidget(_app(Stack(children: [
      const ColoredBox(color: pageInk),
      CampusDialogueOverlay(
        scene: route.stage3Scene,
        run: run,
        appearance: const CampusAppearance(),
        onChoice: (choice, _) async => selected = choice.choiceId,
      ),
    ])));
    await tester.pump();
    expect(find.text('踏入那条河流'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('if_stage3_enter:advent')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(selected, 'if_stage3_enter:advent');
  });

  testWidgets('risky choice hides odds until a consumable reveals them',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    DialogueRiskResolution? selectedRisk;
    final run = CampusRun.fresh(23)
      ..tech = 50
      ..energy = 50
      ..consumables['printing_voucher'] = 1;
    final risky = DialogueChoice(
      choiceId: 'widget-risk',
      labelZh: '冒险推进',
      labelEn: 'Risky push',
      statDeltas: const {'tech': 3},
      riskStat: 'tech',
      riskBaseChance: .50,
      resultTextZh: '成功了。',
      resultTextEn: 'It works.',
    );
    final scene = DialogueScene(
      sceneId: 'widget-risk-scene',
      speakerNameZh: '项目搭档',
      speakerNameEn: 'Project partner',
      expressionTag: 'risk',
      linesZh: const ['要不要趁现在试一次？'],
      linesEn: const ['Try it while the timing is right?'],
      choices: [risky],
    );
    await tester.pumpWidget(_app(Stack(children: [
      const ColoredBox(color: pageInk),
      CampusDialogueOverlay(
        scene: scene,
        run: run,
        appearance: const CampusAppearance(),
        onChoice: (choice, risk) async => selectedRisk = risk,
      ),
    ])));
    await tester.pumpAndSettle();

    expect(find.text('有点冒险'), findsOneWidget);
    expect(find.textContaining('成功率'), findsNothing);
    final reveal = find.byKey(const ValueKey('reveal-risk-widget-risk'));
    await tester.ensureVisible(reveal);
    await tester.tap(reveal);
    await tester.pump();
    expect(find.textContaining('成功率 58%'), findsOneWidget);
    expect(run.consumables['printing_voucher'], isNull);

    final riskyButton = find.byKey(const ValueKey('widget-risk'));
    await tester.ensureVisible(riskyButton);
    await tester.tap(riskyButton);
    await tester.pump(const Duration(milliseconds: 500));
    expect(selectedRisk, isNotNull);
    expect(selectedRisk!.insightBoosted, isTrue);
  });

  testWidgets('mini shop purchase moves an item into the bag', (tester) async {
    final item = purchasablePermanentCampusItems.first;
    final run = CampusRun.fresh(11)
      ..money = 1000
      ..weeklyShopOfferIds = [item.id];
    await tester.pumpWidget(_app(Scaffold(
      body: CampusMiniShopSheet(run: run),
    )));
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();
    expect(run.ownedItemIds, contains(item.id));
    expect(run.money, 1000 - item.price);
  });

  testWidgets('achievement wall renders only the immediate next tier',
      (tester) async {
    final state = AchievementState(
      unlockedLevels: const {'deadline_master': 1},
    );
    await tester.pumpWidget(_app(CampusAchievementPage(state: state)));
    final card = find.byKey(const ValueKey('achievement-deadline_master'));
    await tester.ensureVisible(card);
    expect(
      find.descendant(of: card, matching: find.textContaining('目标 5')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('目标 12')),
      findsNothing,
    );
  });
}
