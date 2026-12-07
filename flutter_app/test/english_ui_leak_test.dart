import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_inventory_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

final _han = RegExp(r'[\u4e00-\u9fff]');

Widget _englishApp(Widget child) => MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: appTheme,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(430, 900),
          disableAnimations: true,
        ),
        child: child,
      ),
    );

void _expectNoChinese(WidgetTester tester) {
  final leaks = <String>[];
  for (final text in tester.widgetList<Text>(
    find.byType(Text, skipOffstage: false),
  )) {
    final value = text.data ?? text.textSpan?.toPlainText() ?? '';
    if (_han.hasMatch(value)) leaks.add(value);
  }
  expect(leaks, isEmpty, reason: 'English UI leaked Chinese text: $leaks');
}

void main() {
  test('all event and dialogue English fields contain no Chinese', () {
    expect(campusExtraEvents, isNotEmpty);
    expect(campusExtraEvents.map((event) => event.id).toSet(),
        hasLength(campusExtraEvents.length));
    for (final event in campusExtraEvents) {
      final scene = event.dialogue;
      final fields = <String>[
        event.titleEn,
        event.lineEn,
        scene.speakerNameEn,
        ...scene.linesEn,
        for (final choice in scene.choices) ...[
          choice.labelEn,
          choice.resultTextEn,
          if (choice.riskNearTextEn case final value?) value,
          if (choice.riskMissTextEn case final value?) value,
        ],
      ];
      expect(fields.where(_han.hasMatch), isEmpty, reason: event.id);
    }
    for (final entry in CampusRoutineCopyCatalog.byId.entries) {
      expect(
        [entry.value.speakerEn, entry.value.setupEn, entry.value.promptEn]
            .where(_han.hasMatch),
        isEmpty,
        reason: entry.key,
      );
    }
  });

  testWidgets('English onboarding and main dashboard contain no Chinese',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_englishApp(CampusOnboardingFlow(
      onComplete: (_) {},
    )));
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    for (var clip = 0; clip < 6; clip++) {
      await tester.tap(find.byKey(const ValueKey('orientation-next')));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    await tester.pumpAndSettle();
    _expectNoChinese(tester);

    final run = CampusRun.fresh(71)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['CS101', 'MATH101'];
    await tester.pumpWidget(_englishApp(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
    final meals = find.byKey(const PageStorageKey('campus-action-group-meal'));
    await tester.scrollUntilVisible(meals, 120,
        scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(meals), alignment: .3);
    await tester.pumpAndSettle();
    final social = find.byKey(const ValueKey('weekly-action-card-meal-peerMeal'));
    if (social.evaluate().isEmpty) {
      final header = find.descendant(of: meals, matching: find.byType(ListTile)).first;
      await tester.tap(header.hitTestable());
      await tester.pumpAndSettle();
    }
    await Scrollable.ensureVisible(tester.element(social), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(social);
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
  });

  testWidgets('English dialogue risk and insight flow contain no Chinese',
      (tester) async {
    final run = CampusRun.fresh(73)
      ..tech = 50
      ..consumables['pocket_mint_tin'] = 1;
    final choice = DialogueChoice(
      choiceId: 'english-risk',
      labelZh: '冒险尝试',
      labelEn: 'Try the risky route',
      riskStat: 'tech',
      riskBaseChance: .5,
      resultTextZh: '成功了。',
      resultTextEn: 'It works.',
    );
    final scene = DialogueScene(
      sceneId: 'english-risk-scene',
      speakerNameZh: '项目搭档',
      speakerNameEn: 'Project partner',
      expressionTag: 'risk',
      linesZh: const ['现在要不要试试？'],
      linesEn: const ['Should we try it now?'],
      choices: [choice],
    );
    await tester.pumpWidget(_englishApp(Stack(children: [
      const ColoredBox(color: pageInk),
      CampusDialogueOverlay(
        scene: scene,
        run: run,
        appearance: const CampusAppearance(),
        onChoice: (_, __) async => const CampusDialogueSettlement(),
      ),
    ])));
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
    final reveal = find.byKey(ValueKey('reveal-risk-${choice.choiceId}'));
    expect(reveal, findsNothing);
    final rail = find.byKey(const ValueKey('dialogue-risk-item-rail'));
    await tester.ensureVisible(rail);
    await tester.tap(rail);
    await tester.pumpAndSettle();
    await tester.tap(reveal);
    await tester.pumpAndSettle();
    _expectNoChinese(tester);
    expect(reveal, findsNothing);
    final chance = dialogueRiskSuccessChance(run, choice, insightBoosted: true);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('dialogue-risk-hint-${choice.choiceId}')),
        matching: find.textContaining('${(chance * 100).round()}%'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('English shop, bag, network and achievements contain no Chinese',
      (tester) async {
    final item = purchasablePermanentCampusItems.first;
    final run = CampusRun.fresh(79)
      ..money = 1000
      ..weeklyShopOfferIds = [item.id]
      ..ownedItemIds.add(item.id);
    run.socialNetwork['roommate'] = CampusNetworkNode()
      ..addInteraction('played_board_game');

    await tester
        .pumpWidget(_englishApp(Scaffold(body: CampusMiniShopSheet(run: run))));
    await tester.tap(find.byKey(ValueKey('shop-item-${item.id}')));
    await tester.pumpAndSettle();
    final detail = find.byKey(ValueKey('shop-detail-${item.id}'));
    expect(find.descendant(of: detail, matching: find.text('Academic')),
        findsOneWidget);
    expect(find.descendant(of: detail, matching: find.text('+10%')),
        findsOneWidget);
    _expectNoChinese(tester);

    for (final page in <Widget>[
      Scaffold(body: CampusMiniShopSheet(run: run)),
      Scaffold(body: CampusInventorySheet(run: run)),
      Scaffold(body: CampusNetworkSheet(run: run)),
      Scaffold(body: CampusAchievementPage(state: AchievementState())),
    ]) {
      await tester.pumpWidget(_englishApp(page));
      await tester.pumpAndSettle();
      _expectNoChinese(tester);
    }
    for (final id in ['hidden_spark', 'route_walker']) {
      final card = find.byKey(ValueKey('achievement-$id'));
      expect(
        find.descendant(of: card, matching: find.byIcon(Icons.lock_outline)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('???')),
        findsOneWidget,
      );
      final button =
          find.descendant(of: card, matching: find.byType(InkWell));
      expect(tester.widget<InkWell>(button).onTap, isNull);
      expect(find.byKey(ValueKey('achievement-level-$id')), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });
}
