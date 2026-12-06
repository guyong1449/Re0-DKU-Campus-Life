import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart'
    show campusPeers;
import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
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
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Locale locale = const Locale('zh')}) => MaterialApp(
      theme: appTheme,
      locale: locale,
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
      'four-step onboarding switches all divisions and presets 8 credits',
      (tester) async {
    CampusOnboardingSelection? result;
    await tester.pumpWidget(_app(CampusOnboardingFlow(
      onComplete: (value) => result = value,
    )));

    expect(find.byKey(const ValueKey('onboarding-character-step')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-look:f04')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        find.byKey(const ValueKey('onboarding-preview:f04')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pumpAndSettle();

    expect(majorPacks, hasLength(16));
    expect(find.byKey(const ValueKey('major-amcs')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-social_sciences')));
    await tester.pump();
    expect(find.byKey(const ValueKey('major-ppe')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-arts_humanities')));
    await tester.pump();
    expect(find.byKey(const ValueKey('major-global_china')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-natural_applied')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('trait-tech_lover')));
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-3')));
    expect(result?.majorId, 'amcs');
    expect(result?.traitId, 'tech_lover');
    expect(result?.studentName, 'Alex');
    expect(result?.appearance.look, CampusPortraitLook.f04);
    expect(result?.courseIds, hasLength(2));
    expect(selectedCourseCredits(result!.courseIds), 8);
  });

  testWidgets('undecided onboarding searches and manually selects courses',
      (tester) async {
    CampusOnboardingSelection? result;
    await tester.pumpWidget(_app(CampusOnboardingFlow(
      onComplete: (value) => result = value,
    )));

    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pumpAndSettle();
    expect(find.text('选定专业方向可直接使用预设课表；若暂不定专业，每期需手动选课。'), findsNothing);
    expect(find.text('DKU 通常在大二下正式确定专业；你可以先跨学部探索，但每期需要手动选课。'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('major-undecided')));
    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('use-major-preset')), findsOneWidget);
    expect(
        tester
            .widget<OutlinedButton>(
                find.byKey(const ValueKey('use-major-preset')))
            .onPressed,
        isNull);
    expect(find.text('0 / 8 学分'), findsOneWidget);
    final search = find.byKey(const ValueKey('onboarding-course-search'));
    await tester.enterText(search, 'GCHINA 108');
    await tester.pump();
    expect(find.byKey(const ValueKey('course-GCHINA108')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-CS101')), findsNothing);

    await tester.tap(
        find.byKey(const ValueKey('onboarding-course-filter-arts_humanities')));
    await tester.pump();
    for (final id in ['GCHINA108', 'ARHU101']) {
      await tester.enterText(search, id);
      await tester.pump();
      final course = find.byKey(ValueKey('course-$id'));
      await tester.tap(course);
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('onboarding-next-3')));
    expect(result?.majorId, 'undecided');
    expect(result?.courseIds, containsAll(['GCHINA108', 'ARHU101']));
    expect(selectedCourseCredits(result!.courseIds), 8);
  });

  testWidgets(
      'English onboarding keeps undecided copy and course search English',
      (tester) async {
    await tester.pumpWidget(_app(
      CampusOnboardingFlow(onComplete: (_) {}),
      locale: const Locale('en'),
    ));

    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pumpAndSettle();
    expect(
      find.text(
          'Choose a major direction for preset course schedules; staying undecided means selecting courses manually each session.'),
      findsNothing,
    );
    expect(
      find.text(
          'DKU students typically declare in sophomore spring. Feel free to explore across divisions, though you will pick courses manually each session.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('major-undecided')));
    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    await tester.pumpAndSettle();
    expect(
        find.widgetWithText(TextField, 'Course code or title'), findsOneWidget);
  });

  testWidgets('daily campus page keeps four tabs and separates event cards',
      (tester) async {
    final run = CampusRun.fresh(7)
      ..majorId = 'media_arts'
      ..enrolledCourseIds = ['MEDIART101', 'MEDIART102']
      ..ownedItemIds = [
        'noise_cancelling_headphones',
        'magnetic_power_bank',
        'retro_ccd_camera',
      ]
      ..equippedItemIds = [
        'noise_cancelling_headphones',
        'magnetic_power_bank',
        'retro_ccd_camera',
      ];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));

    expect(find.byKey(const ValueKey('roguelike-double-hud')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-play-navigation')), findsOneWidget);
    for (final label in ['校园', '课表', '小卖部', '收藏']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
        find.byKey(const ValueKey('campus-top-course-entry')), findsOneWidget);
    expect(find.text('课表'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('campus-play-navigation')),
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );
    expect(find.byKey(const ValueKey('campus-avatar-status-summary')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-status-summary')), findsOneWidget);
    expect(find.text('媒体与艺术'), findsNothing);
    expect(find.byKey(const ValueKey('campus-equipped-items')), findsOneWidget);
    for (var slot = 0; slot < 3; slot++) {
      expect(find.byKey(ValueKey('campus-equipped-item-slot-$slot')),
          findsOneWidget);
    }
    expect(find.byKey(const ValueKey('campus-energy-bar')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-ap-counter')), findsNothing);
    expect(find.text('5 / 5 AP'), findsNothing);
    expect(find.byKey(const ValueKey('ap-unused')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('campus-equipped-item-slot-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('collection-items-page')), findsOneWidget);
    expect(find.text('已拥有道具'), findsOneWidget);
    expect(find.text('背包消耗品'), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-inventory-drawer')), findsNothing);
    await tester.tap(find.text('校园'));
    await tester.pumpAndSettle();
    expect(find.text('第 1 周 · 周一 · 上午'), findsOneWidget);
    expect(find.text('日常行动'), findsOneWidget);
    expect(find.text('今日突发'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-daily-action-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-event-actions')), findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-action-slot-0')), findsNothing);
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
    await tester.tap(find.text('小卖部'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-page')), findsOneWidget);
    expect(find.text('小卖部本周上新'), findsOneWidget);
    expect(find.text('正在佩戴（最多 3 件）'), findsNothing);
    expect(find.text('背包小物'), findsNothing);
    expect(find.text('校园成就'), findsNothing);
    expect(find.text('人际关系'), findsNothing);
    await tester.tap(find.text('收藏'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('achievement-network-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('collection-section-switcher')),
        findsOneWidget);
    expect(find.text('正在佩戴 3 槽'), findsOneWidget);
    expect(find.byKey(const ValueKey('collection-course-entry')), findsNothing);
    expect(find.text('人际关系'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('collection-section-people')));
    await tester.pumpAndSettle();
    expect(find.text('人际关系'), findsOneWidget);
    expect(find.text('同学'), findsOneWidget);
    expect(find.text('教授'), findsOneWidget);
    expect(find.byType(CampusContactAvatar), findsWidgets);
    expect(find.byType(CampusPortrait), findsNothing);
    expect(find.byKey(const ValueKey('campus-relationship-progress')),
        findsNothing);
    await tester.tap(find.byKey(const ValueKey('collection-section-badges')));
    await tester.pumpAndSettle();
    expect(find.text('校园成就'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('collection-section-endings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ending-gallery')), findsOneWidget);
    expect(find.text('常规结局 · 7'), findsOneWidget);
    expect(find.text('隐藏 IF · 12'), findsOneWidget);
    await tester.tap(find.text('课表'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('session-course-selection')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('campus-course-close')));
    await tester.pumpAndSettle();
    expect(find.text('1 AP'), findsNothing);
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
    expect(find.text('快速吃一顿'), findsOneWidget);
    expect(find.text('约人吃饭与邀约'), findsOneWidget);
    expect(find.text('约同学或心动对象'), findsOneWidget);
    expect(find.text('约同学吃饭'), findsNothing);
    expect(find.text('邀请心动对象'), findsNothing);
    expect(find.byKey(const ValueKey('roguelike-social-noodlePickup')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('roguelike-social-peerMeal')),
        findsOneWidget);
  });

  test('network recent labels never expose raw IDs', () {
    for (final id in campusNetworkInteractionLabels.keys) {
      final zh = campusNetworkInteractionLabel(id, isChinese: true);
      final en = campusNetworkInteractionLabel(id, isChinese: false);
      expect(zh, isNot(id), reason: id);
      expect(en, isNot(id), reason: id);
    }
    expect(
      campusNetworkInteractionLabel(
        'network_milestone:study_partner:2',
        isChinese: true,
      ),
      '熟络度升至 Lv2',
    );
    expect(
      campusNetworkInteractionLabel(
        'network_milestone:roommate:2',
        isChinese: false,
      ),
      'Reached Lv2',
    );
    expect(
      campusNetworkInteractionLabel('unknownRawKey:2', isChinese: false),
      'Shared a campus moment',
    );
  });

  testWidgets('English social sheet has exactly two merged light entries',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(8)
      ..majorId = 'media_arts'
      ..enrolledCourseIds = ['MEDIART101', 'MEDIART102'];
    await tester.pumpWidget(_app(
      CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('en'),
    ));
    final socialCard = find.byKey(const ValueKey('weekly-action-card-social'));
    await tester.scrollUntilVisible(
      socialCard,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(socialCard);
    await tester.pumpAndSettle();

    expect(find.text('Meals & Hangouts'), findsOneWidget);
    expect(find.text('Grab Canteen Food'), findsOneWidget);
    expect(find.text('Quick meal'), findsOneWidget);
    expect(find.text('Eat Out & Hang Out'), findsOneWidget);
    expect(find.text('Friends or your crush'), findsOneWidget);
    expect(find.text('Invite a classmate'), findsNothing);
    expect(find.text('Invite your crush'), findsNothing);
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
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('session-course-selection')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(writing);
    await tester.pumpAndSettle();
    await tester.tap(writing.hitTestable());
    await tester.pump();
    expect(
      tester
          .widget<Checkbox>(
            find.descendant(of: writing, matching: find.byType(Checkbox)),
          )
          .value,
      isTrue,
    );
    final creditTotal =
        find.byKey(const ValueKey('session-course-credit-total'));
    await tester.scrollUntilVisible(
      creditTotal,
      -250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('session-course-selection')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('10 / 10 学分'), findsOneWidget);
    final confirm = find.byKey(const ValueKey('session-course-confirm'));
    await tester.scrollUntilVisible(
      confirm,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('session-course-selection')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(run.enrolledCourseIds, containsAll(['MATH105', 'CS101', 'WRIT101']));
    expect(run.roguelikeCounters['courseSelectionRequired'], isNull);
  });

  test('a stale foreign-major event is replaced by the current major pool', () {
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['behavior_replication_check'];
    final projects = campusMajorProjectsForDirection(run, 'research');
    expect(
        projects.map((event) => event.id), contains('amcs_solver_divergence'));
    expect(projects.every((event) => event.majorIds.contains('amcs')), isTrue);
    expect(
        campusExtraEventsForWeek(run).every((event) =>
            event.majorIds.isEmpty || event.majorIds.contains('amcs')),
        isTrue);
    expect(run.scheduledRandomEventIds,
        isNot(contains('behavior_replication_check')));
  });

  testWidgets('research direction lists current-major projects before playback',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['behavior_replication_check'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    final card = find.byKey(const ValueKey('weekly-action-card-research'));
    await tester.scrollUntilVisible(card, 140,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('campus-action-event-picker')),
        findsOneWidget);
    expect(find.text('数值迭代突然发散'), findsOneWidget);
    expect(find.text('行为实验复现核对'), findsNothing);
    expect(find.byType(CampusEventScene), findsNothing);
  });

  test('dialogue and roster share the same stable appearance', () {
    final run = CampusRun.fresh(306);
    final person = campusPeers['maya']!.name;
    final roster = campusPersonStyle(run, 'peer:maya');
    expect(campusDialogueSpeakerStyle(run, person.$1, person.$2), roster);
    final anonymous =
        campusDialogueSpeakerStyle(run, 'Student on site', '现场同学');
    expect(campusDialogueSpeakerStyle(run, ' student on site ', '另一句标题'),
        anonymous);
    expect(anonymous.faculty, isFalse);
  });

  testWidgets('dialogue overlay renders and accepts the stage-three choice',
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
    expect(find.text(route.stage3Scene.choices.first.labelZh), findsOneWidget);
    expect(tester.getCenter(find.byType(CampusContactAvatar)).dx,
        greaterThan(tester.getCenter(find.byType(CampusDialogueOverlay)).dx));
    final avatar =
        tester.widget<CampusContactAvatar>(find.byType(CampusContactAvatar));
    expect(avatar.facingLeft, isTrue);
    expect(avatar.expressionTag, route.stage3Scene.expressionTag);

    final enterChoice = find.byKey(const ValueKey('if_stage3_enter:advent'));
    await tester.ensureVisible(enterChoice);
    await tester.tap(enterChoice);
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

    expect(find.text('有点冒险'), findsNothing);
    expect(find.text('冒险推进'), findsOneWidget);
    expect(find.text('用 1 个「临时打印券」看胜率'), findsOneWidget);
    expect(find.textContaining('成功率'), findsNothing);
    final reveal = find.byKey(const ValueKey('reveal-risk-widget-risk'));
    await tester.ensureVisible(reveal);
    await tester.tap(reveal);
    await tester.pump();
    expect(find.textContaining('成功率 58%'), findsOneWidget);
    expect(find.text('有点冒险'), findsNothing);
    expect(run.consumables['printing_voucher'], isNull);

    final riskyButton = find.byKey(const ValueKey('widget-risk'));
    await tester.ensureVisible(riskyButton);
    await tester.tap(riskyButton);
    await tester.pump(const Duration(milliseconds: 500));
    expect(selectedRisk, isNotNull);
    expect(selectedRisk!.insightBoosted, isTrue);
  });

  testWidgets(
      'direction previews the event and settlement reports saved stat differences',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 40
      ..academic = 40;
    final settled = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 32
      ..academic = 47;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      readSettledRun: () => settled,
    )));
    expect(find.byKey(const ValueKey('campus-action-points')), findsNothing);
    expect(find.byKey(const ValueKey('campus-action-delta')), findsNothing);
    final rest = find.byKey(const ValueKey('weekly-action-card-rest'));
    await tester.scrollUntilVisible(rest, 160,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(rest);
    await tester.pumpAndSettle();
    final scene = find.byType(CampusEventScene);
    expect(scene, findsNothing);
    final event = find.byKey(const ValueKey('campus-event-preview-rest'));
    expect(find.byKey(const ValueKey('campus-action-event-picker')),
        findsOneWidget);
    expect(find.descendant(of: event, matching: find.text('回宿舍补个觉，恢复精力。')),
        findsOneWidget);
    await tester.tap(event);
    await tester.pumpAndSettle();
    expect(scene, findsOneWidget);
    expect(tester.widget<CampusEventScene>(scene).reward, isEmpty);
    expect(find.byKey(const ValueKey('campus-action-stripe-rest')),
        findsOneWidget);
    tester.widget<CampusEventScene>(scene).onEnd();
    await tester.pump();
    final overlay = find.byType(CampusDialogueOverlay);
    final dialogue = tester.widget<CampusDialogueOverlay>(overlay);
    await dialogue.onChoice(dialogue.scene.choices.first, null);
    await tester.pump();
    final receipt = find.byKey(const ValueKey('campus-action-delta'));
    expect(receipt, findsOneWidget);
    expect(find.descendant(of: receipt, matching: find.text('+7')),
        findsOneWidget);
    expect(find.descendant(of: receipt, matching: find.text('-8')),
        findsOneWidget);
    final restored = CampusRun.fromJson(run.toJson());
    final history = restored.studentHistory.values.expand((rows) => rows);
    expect(
        history.where((row) => row.id.startsWith('encounter:')), hasLength(1));
    expect(history.last.contact.$1, isNot('Student on site'));
    expect(history.last.action.$1, isNotEmpty);
  });

  testWidgets('settled week prompts for the weekend shop', (tester) async {
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['actionSlot'] =
        CampusRoguelikeEngine.actionSlotsPerWeek;
    CampusRoguelikeEngine.performAction(run, 'rest');
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);

    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      onWeekendShopPromptSeen: () async {
        run.roguelikeCounters.remove('weekendShopPromptPending');
        return true;
      },
    )));
    await tester.pumpAndSettle();

    expect(find.text('周末晚间 · 小卖部上新了'), findsOneWidget);
    expect(find.text('这周刚过完，顺路挑两件趁手的家伙？'), findsOneWidget);
    expect(find.text('去逛逛'), findsOneWidget);
    expect(find.text('先回寝室'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('weekend-shop-go')));
    await tester.pumpAndSettle();
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(find.byKey(const ValueKey('shop-page')), findsOneWidget);
    expect(find.text('小卖部本周上新'), findsOneWidget);
    expect(find.text('正在佩戴（最多 3 件）'), findsNothing);
    expect(find.text('背包小物'), findsNothing);
  });

  testWidgets('mini shop purchase moves an item into the bag', (tester) async {
    final item = purchasablePermanentCampusItems.first;
    final run = CampusRun.fresh(11)
      ..money = 1000
      ..weeklyShopOfferIds = [item.id];
    await tester.pumpWidget(_app(Scaffold(
      body: CampusMiniShopSheet(run: run),
    )));
    expect(find.text('本周 1 件消耗品 + 2 件佩戴品'), findsNothing);
    expect(find.text('Available this week.'), findsNothing);
    expect(find.text('+10%'), findsOneWidget);
    expect(find.byTooltip('学业 +10%'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('shop-item-${item.id}')));
    await tester.pumpAndSettle();
    expect(find.text(item.flavorTextZh), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();
    expect(run.ownedItemIds, contains(item.id));
    expect(run.equippedItemIds, contains(item.id));
    expect(run.money, 1000 - item.price);
  });

  testWidgets('permanent AP upgrades show their effect and raise the HUD cap',
      (tester) async {
    final run = CampusRun.fresh(121)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..weeklyShopOfferIds = ['time_block_planner'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    expect(find.text('5 / 5 AP'), findsNothing);
    await tester.tap(find.text('小卖部'));
    await tester.pumpAndSettle();
    final bonuses =
        find.byKey(const ValueKey('shop-item-bonuses-time_block_planner'));
    expect(find.descendant(of: bonuses, matching: find.text('+1')),
        findsOneWidget);
    expect(find.byTooltip('每周额外行动 +1'), findsOneWidget);
    final card = tester.widget<Card>(
        find.byKey(const ValueKey('shop-item-time_block_planner')));
    expect(card.color, panelInk);
    await tester.tap(find.byKey(const ValueKey('buy-time_block_planner')));
    await tester.pumpAndSettle();
    expect(run.ownedItemIds, contains('time_block_planner'));
    expect(run.equippedItemIds, isNot(contains('time_block_planner')));
    await tester.tap(find.text('校园'));
    await tester.pumpAndSettle();
    expect(find.text('6 / 6 AP'), findsNothing);
    expect(CampusRoguelikeEngine.weeklyActionPointLimit(run), 6);
  });

  testWidgets('shop purchase can be equipped and removed without leaving',
      (tester) async {
    final item = purchasablePermanentCampusItems.first;
    final run = CampusRun.fresh(31)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..weeklyShopOfferIds = [item.id];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.tap(find.text('小卖部'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pumpAndSettle();
    expect(run.ownedItemIds, contains(item.id));
    expect(run.equippedItemIds, contains(item.id));

    await tester.tap(find.text('收藏'));
    await tester.pumpAndSettle();
    final slot = find.byKey(const ValueKey('achievement-item-slot-0'));
    await tester.ensureVisible(slot);
    await tester.tap(slot);
    await tester.pump();
    expect(run.equippedItemIds, isNot(contains(item.id)));

    final ownedCard = find.byKey(ValueKey('achievement-item-${item.id}'));
    await tester.ensureVisible(ownedCard);
    await tester.tap(ownedCard);
    await tester.pump();
    expect(run.equippedItemIds, contains(item.id));
    expect(
        find.byKey(const ValueKey('achievement-network-page')), findsOneWidget);
  });

  testWidgets('achievement wall renders only the immediate next tier',
      (tester) async {
    final state = AchievementState(
      unlockedLevels: const {'deadline_master': 1},
    );
    await tester.pumpWidget(_app(CampusAchievementPage(state: state)));
    final card = find.byKey(const ValueKey('achievement-deadline_master'));
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('累计完成 5 次极限卡点'),
      findsOneWidget,
    );
    expect(
      find.textContaining('累计完成 12 次极限卡点'),
      findsNothing,
    );
  });
}
