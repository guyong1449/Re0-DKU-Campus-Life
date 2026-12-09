import 'dart:async';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart'
    show campusPeers, recordCampusNetworkInteraction;
import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart'
    show CampusBond, CampusRelationshipEpisode;
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_items_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/campus_orientation_week.dart'
    show campusOrientationScenes;
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_step_progress.dart';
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

Future<void> _selectActivityArea(WidgetTester tester, String id) async {
  final scroll = find
      .descendant(
        of: find.byKey(const ValueKey('campus-daily-page')),
        matching: find.byType(Scrollable),
      )
      .first;
  final position = tester.state<ScrollableState>(scroll).position;
  position.jumpTo(position.minScrollExtent);
  await tester.pump();
  final tab = find.byKey(ValueKey('activity-area-tab-$id'));
  await tester.scrollUntilVisible(tab, 100, scrollable: scroll);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('esports scene shares its roommate and waits for a saved choice',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final wasMuted = CampusAudio.muted;
    CampusAudio.mutedNotifier.value = true;
    addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
    final run = CampusRun(19, campaignWeeks: 7)
      ..totalWeekPlayed = 6
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 72
      ..ifProgress['esports'] = IfRouteProgress(stage: 2);
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    run.roguelikeCounters['gameCount'] = 2;
    run.memories.add('mem:network_referral:roommate');
    var save = Completer<bool>();
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) => save.future,
    )));
    await tester.pumpAndSettle();
    final story = find.descendant(
        of: find.byKey(const ValueKey('campus-weekly-special-section')),
        matching: find.byIcon(Icons.auto_stories_outlined));
    await tester.scrollUntilVisible(story, 100,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(story);
    await tester.pumpAndSettle();
    await tester.tap(story.hitTestable());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 180)));
    await tester.pump();
    await tester.tap(story.hitTestable());
    await tester.pumpAndSettle();
    final viewportFinder = find.byType(CampusLiveEventViewport);
    CampusLiveEventViewport viewport() =>
        tester.widget<CampusLiveEventViewport>(viewportFinder);
    final overlay = tester.widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    expect(overlay.scene.sceneId, 'if_esports_stage3');
    expect(overlay.contact?.id, 'roommate');
    expect(viewport().npc, same(overlay.contactStyle));
    expect(viewport().settledChoiceId, isNull);

    final trial = find.byKey(const ValueKey('if_stage3_enter:esports'));
    await tester.ensureVisible(trial);
    await tester.tap(trial);
    await tester.pump();
    expect(viewport().settledChoiceId, isNull);
    save.complete(false);
    await tester.pumpAndSettle();
    expect(viewport().settledChoiceId, isNull);

    save = Completer<bool>();
    await tester.ensureVisible(trial);
    await tester.tap(trial);
    await tester.pump();
    save.complete(true);
    await tester.pumpAndSettle();
    expect(viewport().settledChoiceId, 'if_stage3_enter:esports');
    expect(tester.takeException(), isNull);
  });

  testWidgets('character setup shows a headshot and the expression label',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: CampusOnboardingFlow(
        initialAppearance:
            const CampusAppearance(portraitLook: CampusPortraitLook.f03),
        onComplete: (_) {},
      ),
    ));

    final name = find.byKey(const ValueKey('onboarding-student-name'));
    final label = find.text('Default Expression');
    final picker = find.byKey(const ValueKey('onboarding-idle-face-picker'));
    final next = find.byKey(const ValueKey('onboarding-next-0'));
    final preview = find.byKey(const ValueKey('onboarding-preview:f03'));
    final image = find.descendant(of: preview, matching: find.byType(Image));
    final portraitAsset = tester.widget<Image>(image).image as AssetImage;

    expect(portraitAsset.assetName, isNot(contains('/full/')));
    expect(portraitAsset.assetName, isNot(contains('/result/')));
    expect(
        tester.getBottomLeft(preview).dy, lessThan(tester.getTopLeft(name).dy));
    expect(tester.getTopLeft(label).dy - tester.getBottomLeft(name).dy,
        greaterThanOrEqualTo(16));
    expect(
        tester.getBottomLeft(label).dy, lessThan(tester.getTopLeft(picker).dy));
    expect(next.hitTestable(), findsOneWidget);
    expect(
        find.descendant(of: next, matching: find.text('Next')), findsOneWidget);

    const look = CampusPortraitLook.f03;
    final expressions = look.idleFaceChoices;
    for (final (english, chinese) in expressions.values) {
      expect(find.text(english), findsOneWidget);
      expect(find.text(chinese), findsNothing);
    }
    final newFace = expressions.keys.firstWhere(
      (frame) => frame != look.welcomeSmileFrame,
    );
    final optionKey = ValueKey('onboarding-idle-face:${newFace.name}');
    await tester.tap(find.byKey(optionKey));
    await tester.pump();
    final optionMaterial = tester.widget<Material>(find.descendant(
      of: picker,
      matching: find.byWidgetPredicate(
        (widget) => widget is Material && widget.child?.key == optionKey,
      ),
    ));
    expect(optionMaterial.color, Color.lerp(panelInk, seafoam, .20));
    expect(
        (optionMaterial.shape as RoundedRectangleBorder).side, BorderSide.none);
    expect(
        tester.widget<Text>(find.text(expressions[newFace]!.$1)).style?.color,
        seafoam);
    expect((tester.widget<Image>(image).image as AssetImage).assetName,
        look.asset(newFace));
    await tester.tap(find.byKey(const ValueKey('onboarding-look:f03')));
    await tester.pump();
    expect((tester.widget<Image>(image).image as AssetImage).assetName,
        look.asset(newFace));
    await tester.enterText(name, 'Ray');

    await tester.tap(next);
    await tester.pump();
    final greeting =
        find.byKey(const ValueKey('onboarding-character-greeting'));
    expect(find.descendant(of: greeting, matching: find.byType(CampusPortrait)),
        findsOneWidget);
    final fullBody = tester.widget<CampusPortrait>(
        find.descendant(of: greeting, matching: find.byType(CampusPortrait)));
    expect(fullBody.fullBody, isTrue);
    expect(fullBody.appearance.look, look);
    expect(fullBody.frame, look.welcomeSmileFrame);
    await tester.pump(const Duration(milliseconds: 1100));

    final progress = find.byKey(const ValueKey('orientation-progress'));
    expect(tester.widget<CampusStepProgress>(progress).steps, 6);
    final firstSceneFinder = find.byKey(const ValueKey('orientation:key'));
    final firstScene = tester.widget<CampusEventScene>(firstSceneFinder);
    expect(firstScene.orientationTravel, 0);
    expect(
      find.ancestor(
          of: firstSceneFinder, matching: find.byType(AnimatedSwitcher)),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('orientation-next')));
    await tester.pump();
    expect(tester.widget<CampusStepProgress>(progress).current, 1);
    await tester.tap(find.byKey(const ValueKey('orientation-previous')));
    await tester.pump();
    expect(tester.widget<CampusStepProgress>(progress).current, 0);
    await tester
        .tap(find.byKey(const ValueKey('orientation-back-to-character')));
    await tester.pump();
    expect(tester.widget<TextField>(name).controller?.text, 'Ray');
    expect((tester.widget<Image>(image).image as AssetImage).assetName,
        look.asset(newFace));

    final cardigan = find.byKey(const ValueKey('onboarding-look:m16'));
    final characterGrid =
        find.byKey(const ValueKey('onboarding-character-grid'));
    await tester.scrollUntilVisible(cardigan, 75,
        scrollable:
            find.descendant(of: characterGrid, matching: find.byType(Scrollable)));
    await Scrollable.ensureVisible(tester.element(cardigan), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(cardigan.hitTestable());
    await tester.pump();
    expect(find.byKey(const ValueKey('onboarding-preview:m16')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'four-step onboarding switches all divisions and presets 8 credits',
      (tester) async {
    CampusOnboardingSelection? result;
    await tester.pumpWidget(_app(CampusOnboardingFlow(
      onComplete: (value) => result = value,
    )));

    expect(find.byKey(const ValueKey('onboarding-character-step')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-look:f03')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        find.byKey(const ValueKey('onboarding-preview:f03')), findsOneWidget);
    final defaultFace = CampusPortraitLook.f03.idleNeutralFrame;
    await tester
        .tap(find.byKey(ValueKey('onboarding-idle-face:${defaultFace.name}')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    for (final _ in campusOrientationScenes) {
      final next = find.byKey(const ValueKey('orientation-next'));
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next.hitTestable());
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();

    expect(majorPacks, hasLength(16));
    expect(find.byKey(const ValueKey('major-amcs')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('division-social_sciences')));
    await tester.pump();
    expect(
      find.byKey(
          ValueKey('major-${majorDivisionIds['social_sciences']!.first}')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('division-arts_humanities')));
    await tester.pump();
    expect(
      find.byKey(
          ValueKey('major-${majorDivisionIds['arts_humanities']!.first}')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('division-natural_applied')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('trait-tech_lover')));
    final hints = find.byKey(const ValueKey('onboarding-ending-hints'));
    await tester.ensureVisible(hints);
    await tester.tap(hints);
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-3')));
    expect(result?.majorId, 'amcs');
    expect(result?.traitId, 'tech_lover');
    expect(result?.studentName, 'Alex');
    expect(result?.appearance.look, CampusPortraitLook.f03);
    expect(
        CampusAppearance.fromJson(result!.appearance.toJson())
            .preferredIdleFace,
        defaultFace);
    expect(result?.courseIds, hasLength(3));
    expect(result?.endingHintsEnabled, isFalse);
    expect(selectedCourseCredits(result!.courseIds), 8);
  });

  testWidgets('undecided onboarding searches and manually selects courses',
      (tester) async {
    CampusOnboardingSelection? result;
    await tester.pumpWidget(_app(CampusOnboardingFlow(
      onComplete: (value) => result = value,
    )));

    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    for (final _ in campusOrientationScenes) {
      final next = find.byKey(const ValueKey('orientation-next'));
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next.hitTestable());
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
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
    expect(find.text('0 / 8 credits'), findsOneWidget);
    final search = find.byKey(const ValueKey('onboarding-course-search'));
    await tester.enterText(search, 'GCHINA 108');
    await tester.pump();
    expect(find.byKey(const ValueKey('course-GCHINA108')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-CS101')), findsNothing);

    await tester.tap(
        find.byKey(const ValueKey('onboarding-course-filter-arts_humanities')));
    await tester.pump();
    for (final id in ['GCHINA108', 'ARHU101', 'EAP101A', 'WRIT101']) {
      if (id == 'EAP101A') {
        final general =
            find.byKey(const ValueKey('onboarding-course-filter-general'));
        await tester.ensureVisible(general);
        await tester.tap(general);
        await tester.pump();
      }
      await tester.ensureVisible(search);
      await tester.enterText(search, id);
      await tester.pump();
      final course = find.byKey(ValueKey('course-$id'));
      await tester.ensureVisible(course);
      await tester.tap(course);
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('onboarding-next-3')));
    expect(result?.majorId, 'undecided');
    expect(result?.courseIds, ['ARHU101', 'EAP101A', 'WRIT101']);
    expect(selectedCourseCredits(result!.courseIds), 8);
  });

  testWidgets(
      'English onboarding shows the major step and course search without Han text',
      (tester) async {
    await tester.pumpWidget(_app(
      CampusOnboardingFlow(onComplete: (_) {}),
      locale: const Locale('en'),
    ));

    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    for (final _ in campusOrientationScenes) {
      final next = find.byKey(const ValueKey('orientation-next'));
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next.hitTestable());
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    final majorStep = find.byKey(const ValueKey('onboarding-major-step'));
    expect(majorStep, findsOneWidget);
    final han = RegExp(r'[㐀-鿿]');
    for (final text in tester.widgetList<Text>(
        find.descendant(of: majorStep, matching: find.byType(Text)))) {
      expect(
          text.data ?? text.textSpan?.toPlainText() ?? '', isNot(matches(han)));
    }
    await tester.tap(find.byKey(const ValueKey('major-undecided')));
    await tester.tap(find.byKey(const ValueKey('onboarding-next-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-next-2')));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('onboarding-course-search'));
    final hint = tester.widget<TextField>(search).decoration?.hintText;
    expect(hint, isNotEmpty);
    expect(hint, isNot(matches(han)));
  });

  testWidgets('all tabs keep English HUD labels at 360dp and 1.3x',
      (tester) async {
    const viewport = Size(360, 640);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const labels = ['Academic', 'Skill', 'Social', 'Money', 'Energy', 'Spark'];
    const tabLabels = ['Campus', 'Courses', 'Shop', 'Collection'];
    for (final locale in const [Locale('zh'), Locale('en')]) {
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(locale),
        theme: appTheme,
        locale: locale,
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, page) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: const TextScaler.linear(1.3),
          ),
          child: page!,
        ),
        home: CampusRoguelikeDashboard(
          run: CampusRun.fresh(7)..majorId = 'media_arts',
          appearance: const CampusAppearance(),
          onHome: () {},
          onAction: (_) async => true,
        ),
      ));
      await tester.pumpAndSettle();
      final hud = find.byKey(const ValueKey('roguelike-double-hud'));
      final navigation = find.byKey(const ValueKey('campus-play-navigation'));
      for (final tab in CampusTab.values) {
        final destination = find
            .descendant(
              of: navigation,
              matching: find.byType(NavigationDestination),
            )
            .at(tab.index);
        expect(tester.widget<NavigationDestination>(destination).label,
            tabLabels[tab.index]);
        await tester.tap(destination);
        await tester.pumpAndSettle();
        expect(tester.getBottomLeft(hud).dy,
            lessThan(tester.getTopLeft(navigation).dy));
        final statGrid = find.descendant(
          of: hud,
          matching: find.byKey(const ValueKey('campus-hud-stat-grid')),
        );
        if (statGrid.evaluate().isEmpty) {
          await tester
              .tap(find.byKey(const ValueKey('campus-hud-stats-toggle')));
          await tester.pumpAndSettle();
        }
        expect(statGrid, findsOneWidget);
        for (final label in labels) {
          expect(find.descendant(of: hud, matching: find.text(label)),
              findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    }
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
      ]
      ..crushIds.add('crush_1')
      ..socialNetwork['crush_1'] = CampusNetworkNode(level: 1);
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();

    final hud = find.byKey(const ValueKey('roguelike-double-hud'));
    Future<void> expectHud() async {
      expect(hud, findsOneWidget);
      final statGrid = find.descendant(
        of: hud,
        matching: find.byKey(const ValueKey('campus-hud-stat-grid')),
      );
      if (statGrid.evaluate().isEmpty) {
        await tester.tap(find.byKey(const ValueKey('campus-hud-stats-toggle')));
        await tester.pumpAndSettle();
      }
      expect(statGrid, findsOneWidget);
      for (final label in ['Academic', 'Skill', 'Social', 'Money', 'Energy']) {
        expect(find.descendant(of: hud, matching: find.text(label)),
            findsOneWidget);
      }
    }

    await expectHud();
    expect(
        find.byKey(const ValueKey('campus-play-navigation')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-top-course-entry')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('campus-play-navigation')),
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );
    expect(find.byKey(const ValueKey('campus-avatar-status-summary')),
        findsOneWidget);
    final portrait = find.byKey(const ValueKey('campus-status-portrait'));
    expect(portrait, findsOneWidget);
    expect(find.byKey(const ValueKey('campus-status-summary')), findsOneWidget);
    expect(find.text('媒体与艺术'), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-equipped-items')), findsNothing);
    expect(find.byKey(const ValueKey('campus-energy-stat')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-ap-counter')), findsNothing);
    expect(find.byKey(const ValueKey('campus-well-rested-status')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('ap-unused')), findsNothing);
    expect(find.text('S1 · Week 1/24'), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-system-push-feed')), findsNothing);
    expect(find.byKey(const ValueKey('weekly-action-slot-0')), findsNothing);
    final sparkStat = find.byKey(const ValueKey('campus-spark-stat'));
    expect(sparkStat, findsOneWidget);
    expect(tester.getSemantics(sparkStat).label, contains('查看 Spark 规则'));
    await tester.tap(sparkStat);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('campus-spark-help-dialog')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-spark-help-lead')), findsOneWidget);
    expect(
        find.textContaining(
            '基础 ${(CampusSparkAndTaskBalance.baseInspirationChance * 100).round()}%'),
        findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-spark-help-chance')), findsOneWidget);
    await tester.tap(find.text(CampusTerms.gotIt));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('campus-weekly-special-section')),
      140,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('campus-weekly-special-section')),
        findsOneWidget);
    final taskBoard = find.byKey(const ValueKey('campus-task-board'));
    final specials =
        find.byKey(const ValueKey('campus-weekly-special-section'));
    expect(taskBoard, findsOneWidget);
    expect(
        find.descendant(
            of: specials,
            matching: find.byWidgetPredicate((widget) =>
                widget.key is ValueKey &&
                (widget.key as ValueKey)
                    .value
                    .toString()
                    .startsWith('campus-task-card-'))),
        findsNothing);
    expect(find.byKey(const ValueKey('campus-task-dynamics')), findsNothing);
    expect(find.byKey(const ValueKey('campus-inspiration-rate')), findsNothing);
    final activities = find.byKey(const ValueKey('campus-activity-heading'));
    final recovery = find.byKey(const ValueKey('campus-recovery-panel'));
    final academics = find.byKey(
      const ValueKey('activity-area-tab-research-academic'),
    );
    expect(find.byKey(const ValueKey('campus-dashboard-player-stage')),
        findsOneWidget);
    expect(tester.getTopLeft(activities).dy,
        lessThan(tester.getTopLeft(specials).dy));
    final campusScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(recovery, 120, scrollable: campusScroll);
    await tester.scrollUntilVisible(academics, -100, scrollable: campusScroll);
    expect(tester.getTopLeft(academics).dy,
        lessThan(tester.getTopLeft(recovery).dy));
    tester.state<ScrollableState>(campusScroll).position.jumpTo(0);
    await tester.pump();
    final extraEvents = peekCampusExtraEventsForWeek(run);
    expect(extraEvents, isNotEmpty);
    for (final event in extraEvents) {
      final eventCard = find.text(event.titleZh);
      await tester.scrollUntilVisible(
        eventCard,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(eventCard, findsOneWidget);
      expect(
        find.byKey(ValueKey('weekly-deadline-${event.id}')),
        findsOneWidget,
      );
    }
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.shop.index));
    await tester.pumpAndSettle();
    await expectHud();
    expect(find.byKey(const ValueKey('shop-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('mini-shop-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('achievement-badge-grid')), findsNothing);
    expect(find.byKey(const ValueKey('collection-people-page')), findsNothing);
    final slots = find.byKey(const ValueKey('campus-equipped-items'));
    await tester.scrollUntilVisible(slots, 180,
        scrollable: find
            .descendant(
                of: find.byKey(const ValueKey('shop-page')),
                matching: find.byType(Scrollable))
            .first);
    expect(slots, findsOneWidget);
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.collection.index));
    await tester.pumpAndSettle();
    await expectHud();
    expect(
        find.byKey(const ValueKey('achievement-network-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('collection-section-switcher')),
        findsOneWidget);
    expect(
        find.byKey(const ValueKey('collection-section-items')), findsNothing);
    expect(find.byKey(const ValueKey('collection-section-people')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('collection-section-badges')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('collection-section-endings')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('collection-course-entry')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('collection-section-people')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('embedded-campus-network')), findsOneWidget);
    expect(find.byType(CampusContactAvatar), findsWidgets);
    expect(find.byType(CampusPortrait), findsNothing);
    expect(find.byKey(const ValueKey('campus-relationship-progress')),
        findsNothing);
    await tester.tap(find.byKey(const ValueKey('collection-section-badges')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('achievement-badge-grid')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('collection-section-endings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ending-gallery')), findsOneWidget);
    expect(find.textContaining('常规结局 ·'), findsOneWidget);
    expect(find.textContaining('隐藏 IF ·'), findsOneWidget);
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.courses.index));
    await tester.pumpAndSettle();
    await expectHud();
    expect(
        find.byKey(const ValueKey('session-course-selection')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-course-close')), findsNothing);
    expect(
        find.byKey(const ValueKey('session-use-major-preset')), findsNothing);
    expect(find.byKey(const ValueKey('session-selected-course-list')),
        findsOneWidget);
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.campus.index));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('campus-daily-page')), findsOneWidget);
    await _selectActivityArea(tester, 'meal');
    expect(find.byKey(const ValueKey('weekly-action-card-meal-noodlePickup')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-action-card-meal-peerMeal')),
        findsOneWidget);
    await _selectActivityArea(tester, 'social-friends');
    expect(find.byKey(const ValueKey('weekly-action-card-meal-dateMeet')),
        findsOneWidget);
    await _selectActivityArea(tester, 'clubs');
    expect(find.byKey(const ValueKey('weekly-action-card-club')), findsWidgets);
    await _selectActivityArea(tester, 'around-campus');
    expect(
        find.byKey(const ValueKey('weekly-action-card-life')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-action-event-picker')), findsNothing);
  });

  testWidgets('network shows only classmates with records', (tester) async {
    final run = CampusRun.fresh(208);
    recordCampusNetworkInteraction(run, 'dormCoop', points: 25);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CampusNetworkSheet(run: run, embedded: true)),
    ));
    expect(find.byKey(const ValueKey('campus-classmate-roommate')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-classmate-zhou')), findsNothing);
    expect(find.byKey(const ValueKey('campus-network-toggle-unmet')),
        findsNothing);
  });

  testWidgets('network keeps short labels and localizes interaction counts',
      (tester) async {
    final run = CampusRun.fresh(208);
    run.studentHistory['roommate'] = [
      for (var i = 0; i < 3; i++)
        CampusRelationshipEpisode(
          id: 'meeting-$i',
          bond: CampusBond.friendship,
          contact: ('Maya', '玛雅'),
          title: ('Study together', '一起学习'),
          message: ('', ''),
          action: ('', ''),
          success: ('', ''),
          affinity: 1,
        ),
    ];
    for (final (locale, count) in const [
      (Locale('zh'), '3 次互动'),
      (Locale('en'), '3 interactions'),
    ]) {
      await tester.pumpWidget(_app(
        Scaffold(body: CampusNetworkSheet(run: run, embedded: true)),
        locale: locale,
      ));
      await tester.pumpAndSettle();
      expect(find.text('Classmates'), findsOneWidget);
      expect(find.text('Faculty'), findsOneWidget);
      expect(find.textContaining(count), findsOneWidget);
    }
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

  testWidgets('random event leaves the queued network story in system picks',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(208)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['ev_dayuwan_new_spot'];
    recordCampusNetworkInteraction(run, 'dormCoop', points: 25);

    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final event =
        find.byKey(const ValueKey('weekly-event-card-ev_dayuwan_new_spot'));
    final campusPage = find.byKey(const ValueKey('campus-daily-page'));
    final scroll = find
        .descendant(
          of: campusPage,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(event, 100, scrollable: scroll);
    await Scrollable.ensureVisible(tester.element(event), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(event);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.tap(event.hitTestable());
    await tester.pumpAndSettle();
    final eventOverlay = tester
        .widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    await tester
        .tap(find.byKey(ValueKey(eventOverlay.scene.choices.first.choiceId)));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('dialogue-continue')));
    await tester.pumpAndSettle();

    final push =
        find.byKey(const ValueKey('weekly-system-push-card-peerMeal'));
    await tester.scrollUntilVisible(push, 130, scrollable: scroll);
    expect(push, findsOneWidget);
    await Scrollable.ensureVisible(tester.element(push), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(push);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.tap(push.hitTestable());
    await tester.pumpAndSettle();
    final pushedOverlay = tester
        .widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    expect(pushedOverlay.scene.sceneId, startsWith('network_milestone:'));
  });

  testWidgets('English all-actions view exposes two independent meal entries',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(8)
      ..majorId = 'media_arts'
      ..enrolledCourseIds = ['MEDIART101', 'MEDIART102'];
    await tester.pumpWidget(_app(
      CampusRoguelikeDashboard(
        run: run
          ..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('en'),
    ));
    await _selectActivityArea(tester, 'meal');
    expect(find.byKey(const ValueKey('weekly-action-card-meal-noodlePickup')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-action-card-meal-peerMeal')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-action-card-meal-dateMeet')),
        findsNothing);
    expect(
        find.byKey(const ValueKey('campus-action-event-picker')), findsNothing);
  });

  testWidgets('later sessions show selected credits against the 10-credit cap',
      (tester) async {
    final run = CampusRun.fresh(9)
      ..majorId = 'amcs'
      ..sessionIndex = 2
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['courseSelectionRequired'] = 1;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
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
    expect(confirm.hitTestable(), findsOneWidget);
    await tester.tap(confirm.hitTestable());
    await tester.pumpAndSettle();
    expect(run.enrolledCourseIds, containsAll(['MATH105', 'CS101', 'WRIT101']));
    expect(run.roguelikeCounters['courseSelectionRequired'], isNull);
  });

  test('an ineligible foreign-major draw stays hidden without rerolling', () {
    final run = CampusRun.fresh(27)
      ..majorId = 'humanities'
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['amcs_solver_divergence'];
    expect(
        campusMajorProjectsForDirection(run, 'research')
            .map((event) => event.id),
        isNot(contains('amcs_solver_divergence')));
    expect(ensureWeeklyExtraEventsScheduled(run), isEmpty);
    expect(run.scheduledRandomEventIds, ['amcs_solver_divergence']);
    expect(peekCampusExtraEventsForWeek(run), isEmpty);
  });

  testWidgets('fresh research group shows basics without advanced entries',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['behavior_replication_check'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    await _selectActivityArea(tester, 'research-academic');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('campus-action-group-research-academic')),
        matching: find.byKey(
            const ValueKey('weekly-event-card-behavior_replication_check')),
      ),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('weekly-action-card-offlineDemo')),
        findsNothing);
  });

  testWidgets(
      'humanities project appears under Study without duplicating the weekly draw',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(28)
      ..majorId = 'humanities'
      ..enrolledCourseIds = ['WRIT101']
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['archive_manuscript']
      ..roguelikeCounters['weeklyClassDoneWeek'] = 1;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final project =
        find.byKey(const ValueKey('weekly-event-card-archive_manuscript'));
    expect(project, findsNothing);
    await _selectActivityArea(tester, 'research-academic');
    expect(project, findsOneWidget);
  });

  testWidgets('research projects and offline demo unlock in three stages',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final yearTwo = CampusRun.fresh(28)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..sessionIndex = 5
      ..totalWeekPlayed = 9
      ..scheduledRandomEventWeek = 9
      ..scheduledRandomEventIds = ['amcs_solver_divergence']
      ..roguelikeCounters['researchActionCount'] = 1;
    yearTwo.roguelikeCounters['autoFestivalShownWeek'] =
        yearTwo.totalWeekPlayed;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: yearTwo
        ..roguelikeCounters['weeklyClassDoneWeek'] = yearTwo.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    await _selectActivityArea(tester, 'research-academic');
    expect(
      find.byKey(const ValueKey('weekly-event-card-amcs_solver_divergence')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('weekly-action-card-offlineDemo')),
        findsNothing);

    final yearThree = CampusRun.fresh(29)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..sessionIndex = 6
      ..totalWeekPlayed = 13
      ..roguelikeCounters['researchActionCount'] = 1
      ..ownedItemIds = ['local_open_model'];
    yearThree.roguelikeCounters['autoFestivalShownWeek'] =
        yearThree.totalWeekPlayed;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: yearThree
        ..roguelikeCounters['weeklyClassDoneWeek'] = yearThree.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    await _selectActivityArea(tester, 'research-academic');
    final demo = find.byKey(const ValueKey('weekly-action-card-offlineDemo'));
    await tester.scrollUntilVisible(demo, 120,
        scrollable: find.byType(Scrollable).first);
    expect(demo, findsOneWidget);
    expect(
      tester
          .widget<InkWell>(
            find.descendant(of: demo, matching: find.byType(InkWell)),
          )
          .onTap,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  test('dialogue and roster share the same stable appearance', () {
    final run = CampusRun.fresh(306);
    final person = campusPeers['maya']!.name;
    final roster = campusPersonStyle(run, 'peer:maya');
    CampusNpcStyle style(String en, String zh, {String? contactId}) {
      final scene = DialogueScene(
        sceneId: 'regular:peerChat',
        speakerNameEn: en,
        speakerNameZh: zh,
        expressionTag: 'daily',
        contactId: contactId,
      );
      return campusPersonStyle(
        run, campusAuthoredEventContact(run, scene, null)!.styleKey,
      );
    }
    final dialogue = style(person.$1, person.$2, contactId: 'peer:maya');
    expect(dialogue.code, roster.code);
    expect(dialogue.portrait, roster.portrait);
    expect(dialogue.heritage, roster.heritage);
    expect(dialogue.classmateShirt, roster.classmateShirt);
    final anonymous = style('Student on site', '现场同学');
    expect(style('Student on site', '另一句标题'),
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
        onChoice: (choice) async {
          selected = choice.choiceId;
          return const CampusDialogueSettlement();
        },
      ),
    ])));
    await tester.pump();
    // Advent is mediated by a screen, not a second person beside the player.
    expect(find.byType(CampusContactAvatar), findsNothing);
    for (final line in route.stage3Scene.linesZh) {
      expect(find.text(line), findsOneWidget);
    }

    final enterChoice = find.byKey(const ValueKey('if_stage3_enter:advent'));
    await tester.ensureVisible(enterChoice);
    await tester.pump();
    await tester.tap(enterChoice);
    await tester.pump(const Duration(milliseconds: 500));
    expect(selected, 'if_stage3_enter:advent');
    expect(
        find.byKey(const ValueKey('dialogue-feedback-card')), findsOneWidget);
  });

  testWidgets('risky choice displays and settles with the same odds',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    DialogueRiskResolution? selectedRisk;
    final run = CampusRun.fresh(23)
      ..tech = 50
      ..energy = 50
      ..consumables['pocket_mint_tin'] = 1;
    final risky = DialogueChoice(
      choiceId: 'widget-risk',
      labelZh: '冒险推进',
      labelEn: 'Risky push',
      statDeltas: const {'tech': 3},
      riskStat: 'tech',
      riskBaseChance: .50,
      resultTextZh: '成功了。',
      resultTextEn: 'It works.',
      riskNearTextZh: '差一点。',
      riskNearTextEn: 'It almost works.',
      riskMissTextZh: '没成功。',
      riskMissTextEn: 'It did not work.',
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
        onChoice: (choice) async {
          selectedRisk = resolveDialogueRisk(run, choice);
          return CampusDialogueSettlement(risk: selectedRisk);
        },
      ),
    ])));
    await tester.pumpAndSettle();

    final riskyButton = find.byKey(ValueKey(risky.choiceId));
    expect(riskyButton, findsOneWidget);
    final chance = dialogueRiskSuccessChance(run, risky);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dialogue-risk-hint-widget-risk')),
        matching: find.textContaining('${(chance * 100).round()}%'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(riskyButton);
    await tester.tap(riskyButton);
    await tester.pump(const Duration(milliseconds: 500));
    expect(
        find.byKey(const ValueKey('dialogue-feedback-card')), findsOneWidget);
    expect(selectedRisk, isNotNull);
    expect(selectedRisk!.successChance, chance);
    expect(run.consumables['pocket_mint_tin'], 1);
  });

  testWidgets('return to dorm previews early-rest Spark only while eligible',
      (tester) async {
    final run = CampusRun.fresh(25)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 20;
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;

    Widget dashboard() => _app(CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          onHome: () {},
          onAction: (_) async => true,
        ));

    await tester.pumpWidget(dashboard());
    await tester.pumpAndSettle();
    await _selectActivityArea(tester, 'meal');
    var rest = find.byKey(const ValueKey('weekly-action-card-rest'));
    expect(find.byKey(const ValueKey('campus-early-rest-spark-bonus')),
        findsOneWidget);
    expect(find.descendant(of: rest, matching: find.text('直接结束本周')),
        findsOneWidget);
    expect(
        find.descendant(of: rest, matching: find.text('回满')), findsOneWidget);

    run.roguelikeCounters['actionSlot'] = 3;
    final partialGain =
        CampusWeekSettlement.restEnergyPreview(run) - run.energy;
    await tester.pumpWidget(dashboard());
    await tester.pumpAndSettle();
    await _selectActivityArea(tester, 'meal');
    rest = find.byKey(const ValueKey('weekly-action-card-rest'));
    expect(find.byKey(const ValueKey('campus-early-rest-spark-bonus')),
        findsNothing);
    expect(find.descendant(of: rest, matching: find.text('直接结束本周')),
        findsOneWidget);
    expect(find.descendant(of: rest, matching: find.text('+$partialGain')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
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
      ..academic = 47
      ..consumables['familymart_oden'] = 1
      ..lastSurpriseDropItemId = 'familymart_oden';
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      readSettledRun: () => settled,
    )));
    expect(find.byKey(const ValueKey('campus-action-points')), findsNothing);
    expect(find.byKey(const ValueKey('campus-action-delta')), findsNothing);
    await _selectActivityArea(tester, 'meal');
    final rest = find.byKey(const ValueKey('weekly-action-card-rest'));
    await tester.scrollUntilVisible(rest, 120,
        scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(rest), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(rest.hitTestable());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 180)),
    );
    await tester.pump();
    await tester.tap(rest.hitTestable());
    await tester.pumpAndSettle();
    final scene = find.byType(CampusLiveEventViewport);
    expect(
        find.byKey(const ValueKey('campus-action-event-picker')), findsNothing);
    await tester.scrollUntilVisible(scene, 180,
        scrollable: find
            .descendant(
                of: find.byKey(const ValueKey('campus-active-event')),
                matching: find.byType(Scrollable))
            .first);
    expect(scene, findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-action-stripe-rest')), findsNothing);
    final dialogue = tester
        .widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    final choice = find.byKey(ValueKey(dialogue.scene.choices.first.choiceId));
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    expect(find.byType(CampusMiniWalk), findsNothing);
    expect(
        find.byKey(const ValueKey('campus-item-drop-dialog')), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byKey(const ValueKey('campus-item-drop-dialog')),
        matching: find.text(CampusTerms.gotIt),
    ));
    await tester.pumpAndSettle();
    final receipt = find.byKey(const ValueKey('campus-action-delta'));
    expect(receipt, findsOneWidget);
    final receiptTexts = tester
        .widgetList<Text>(
            find.descendant(of: receipt, matching: find.byType(Text)))
        .map((text) => text.data)
        .whereType<String>()
        .toList();
    expect(receiptTexts, contains('40 + 7'));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dialogue-delta-energy')),
        matching: find.text('40 − 8'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('campus-surprise-drop')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-event-drop-familymart_oden')),
        findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    final eventScroll = find
        .descendant(
          of: find.byKey(const ValueKey('campus-active-event')),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(eventScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(tester.widget<CampusLiveEventViewport>(scene).resultExpression,
        isNotNull);
    final restored = CampusRun.fromJson(run.toJson());
    final history = restored.studentHistory.values.expand((rows) => rows);
    // Rest is solo: receipt is saved without fabricating a social encounter.
    expect(history.where((row) => row.id.startsWith('encounter:')), isEmpty);
  });

  testWidgets('invited classmate is the one recorded in encounter history',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..energy = 90;
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    CampusRun? saved;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      initialTab: CampusTab.collection,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      onSettleAction: (_, draft, __) async {
        saved = CampusRun.fromJson(draft.toJson());
        return (actionEnergyCost: 0, actionGain: 0);
      },
    )));
    await tester.pumpAndSettle();
    final collection = tester.widget<CampusAchievementItemsPage>(
        find.byType(CampusAchievementItemsPage));
    const invitedId = 'maya';
    collection.onInviteContact!(
        invitedId, run.classmateName(invitedId).$2, false);
    await tester.pumpAndSettle();
    final eventPage = find.byKey(const ValueKey('campus-active-event'));
    expect(eventPage, findsOneWidget);
    final scroll =
        find.descendant(of: eventPage, matching: find.byType(Scrollable)).first;
    final dialogue = find.byType(CampusDialogueOverlay);
    await tester.scrollUntilVisible(dialogue, 150, scrollable: scroll);
    final overlay = tester
        .widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    expect(overlay.contact?.id, invitedId);
    final choice = find.byKey(ValueKey(overlay.scene.choices.first.choiceId));
    await tester.scrollUntilVisible(choice, 130, scrollable: scroll);
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();

    expect(run.studentHistory[invitedId], isNull);
    final restored = saved!;
    final encounters = restored.studentHistory.entries.expand((entry) => entry
        .value
        .where((row) => row.id.startsWith('encounter:'))
        .map((_) => entry.key));
    expect(encounters, [invitedId]);
  });

  testWidgets('weekly achievements close into the saved next-week shop',
      (tester) async {
    final run = CampusRun.fresh(27)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['actionSlot'] =
        CampusRoguelikeEngine.actionSlotsPerWeek;
    CampusRoguelikeEngine.performAction(run, 'rest');
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
    run.roguelikeCounters['weeklyAchievementPending:academic_evergreen:1'] = 1;
    run.roguelikeCounters['weeklyAchievementPending:academic_evergreen:2'] = 1;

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

    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsOneWidget);
    expect(
        find.byKey(const ValueKey('weekend-settlement-dialog')), findsNothing);
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
    expect(find.byKey(const ValueKey('shop-page')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('weekend-achievements-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('weekend-achievements-dialog')),
        findsNothing);
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(find.byKey(const ValueKey('shop-page')), findsOneWidget);
    final nextWeek = find.byKey(const ValueKey('shop-next-week-button'));
    expect(nextWeek, findsOneWidget);
    await tester.tap(nextWeek);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shop-page')), findsNothing);
    expect(find.byKey(const ValueKey('weekly_class:notes')), findsOneWidget);
    final scene = tester
        .widget<CampusLiveEventViewport>(find.byType(CampusLiveEventViewport));
    expect(scene.npc, isNotNull);
    expect(scene.spec!.ambientLoop, CampusAmbientLoop.working);
    expect(
        find.byKey(const ValueKey('weekend-settlement-dialog')), findsNothing);
    expect(find.byKey(const ValueKey('campus-collection-unread-badge')),
        findsWidgets);
  });

  testWidgets('finale shows the export report and never redirects to Shop',
      (tester) async {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final run = CampusRun.fresh(88, campaignWeeks: 7)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..totalWeekPlayed = 7
      ..phase = CampusPhase.finale;
    run.roguelikeCounters['weekendShopPromptPending'] = 1;
    var wentHome = false;
    var startedNewRun = false;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      catalog: catalog,
      onHome: () => wentHome = true,
      onNewRun: () async => startedNewRun = true,
      onAction: (_) async => true,
      onWeekendShopPromptSeen: () async {
        run.roguelikeCounters.remove('weekendShopPromptPending');
        return true;
      },
    )));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('campus-finale-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-finale-report-scroll')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-play-navigation')), findsNothing);
    expect(find.byKey(const ValueKey('shop-page')), findsNothing);
    expect(find.byKey(const ValueKey('campus-finale-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-finale-new-run')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('campus-finale-home')));
    await tester.tap(find.byKey(const ValueKey('campus-finale-new-run')));
    await tester.pump();
    expect(wentHome, isTrue);
    expect(startedNewRun, isTrue);
  });

  testWidgets('mini shop purchase moves an item into the bag', (tester) async {
    final item = purchasablePermanentCampusItems.first;
    final run = CampusRun.fresh(11)
      ..money = 1000
      ..weeklyShopOfferIds = [item.id];
    await tester.pumpWidget(_app(Scaffold(
      body: CampusMiniShopSheet(run: run),
    )));
    final academicPercent = item.statModifiers['academicPercent']!;
    expect(find.text('+$academicPercent%'), findsWidgets);
    expect(find.byTooltip('学业 +$academicPercent%'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('shop-item-${item.id}')));
    await tester.pumpAndSettle();
    final detail = find.byKey(ValueKey('shop-item-detail-${item.id}'));
    expect(
        find.descendant(of: detail, matching: find.byType(Text)), findsWidgets);
    expect(detail, findsOneWidget);
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();
    expect(run.ownedItemIds, contains(item.id));
    expect(run.equippedItemIds, contains(item.id));
    expect(run.money, 1000 - item.price);
  });

  testWidgets('permanent energy upgrades show their effect and raise the cap',
      (tester) async {
    final run = CampusRun.fresh(121)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..weeklyShopOfferIds = ['time_block_planner'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('campus-ap-counter')), findsNothing);
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.shop.index));
    await tester.pumpAndSettle();
    final bonuses =
        find.byKey(const ValueKey('shop-item-bonuses-time_block_planner'));
    expect(find.descendant(of: bonuses, matching: find.text('+15')),
        findsOneWidget);
    expect(find.byTooltip('精力上限 +15'), findsOneWidget);
    final card = tester.widget<Card>(
        find.byKey(const ValueKey('shop-item-time_block_planner')));
    expect(card.color, panelInk);
    expect(card.elevation, 0);
    await tester.tap(find.byKey(const ValueKey('buy-time_block_planner')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('buy-time_block_planner')));
    await tester.pumpAndSettle();
    expect(run.ownedItemIds, contains('time_block_planner'));
    expect(run.equippedItemIds, contains('time_block_planner'));
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.campus.index));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('campus-ap-counter')), findsNothing);
    expect(find.textContaining('/ 115'), findsOneWidget);
    expect(CampusRoguelikeEngine.energyMaxForRun(run), 115);
  });

  testWidgets('shop purchase can be equipped and removed without leaving',
      (tester) async {
    final item = purchasablePermanentCampusItems.first;
    final persistedActions = <String>[];
    final run = CampusRun.fresh(31)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..weeklyShopOfferIds = [item.id];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      onShopAction: (action, id) async {
        persistedActions.add('$action:$id');
        return switch (action) {
          'roguelikePurchase' => CampusShopEngine.purchase(run, id),
          'roguelikeEquip' => CampusShopEngine.equip(run, id),
          'roguelikeUnequip' => CampusShopEngine.unequip(run, id),
          'roguelikeUseItem' => CampusShopEngine.useConsumable(run, id),
          _ => false,
        };
      },
    )));
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.shop.index));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('buy-${item.id}')));
    await tester.pumpAndSettle();
    expect(run.ownedItemIds, contains(item.id));
    expect(run.equippedItemIds, contains(item.id));

    final slot = find.byKey(const ValueKey('campus-equipped-item-slot-0'));
    await tester.ensureVisible(slot);
    await tester.tap(slot);
    await tester.pump();
    expect(run.equippedItemIds, isNot(contains(item.id)));

    final ownedCard = find.byKey(ValueKey('shop-owned-equipment-${item.id}'));
    await tester.ensureVisible(ownedCard);
    await tester.tap(ownedCard);
    await tester.pumpAndSettle();
    expect(run.equippedItemIds, isNot(contains(item.id)));
    final equip = find.byKey(ValueKey('equip-${item.id}'));
    await tester.ensureVisible(equip);
    await tester.tap(equip);
    await tester.pumpAndSettle();
    expect(run.equippedItemIds, contains(item.id));
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.collection.index));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('collection-people-page')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('collection-section-items')), findsNothing);
    expect(
      persistedActions,
      containsAll([
        'roguelikePurchase:${item.id}',
        'roguelikeUnequip:${item.id}',
        'roguelikeEquip:${item.id}',
      ]),
    );
  });

  testWidgets('achievement wall previews the next tier and expands all rewards',
      (tester) async {
    final state = AchievementState(
      unlockedLevels: const {'deadline_master': 1},
    );
    await tester.pumpWidget(_app(CampusAchievementPage(state: state)));
    const id = 'deadline_master';
    final card = find.byKey(const ValueKey('achievement-$id'));
    final detail = find.byKey(const ValueKey('achievement-detail-$id'));
    final tiers = campusAchievementTracksById[id]!.tiers;
    expect(detail, findsNothing);
    expect(
        find.descendant(
            of: card, matching: find.text('0 / ${tiers[1].targetValue}')),
        findsOneWidget);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(detail, findsOneWidget);
    for (final tier in tiers) {
      final tierLabel = find.descendant(
          of: detail, matching: find.textContaining('Lv.${tier.level} ·'));
      expect(tierLabel, findsOneWidget);
      expect(tester.widget<Text>(tierLabel).data,
          matches(RegExp(r'\b' '${tier.targetValue}' r'\b')));
    }
    expect(
        find.descendant(of: detail, matching: find.byIcon(Icons.check_circle)),
        findsOneWidget);
    expect(
        find.descendant(of: detail, matching: find.byIcon(Icons.lock_outline)),
        findsNWidgets(tiers.length - 1));
  });
}
