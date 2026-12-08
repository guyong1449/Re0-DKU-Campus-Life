import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/main.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_home_profile.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('old save repairs reached tiers and persists them once',
      (tester) async {
    const channel = MethodChannel('edu.dku.cs306/storage');
    final messenger = tester.binding.defaultBinaryMessenger;
    final directory =
        Directory.systemTemp.createTempSync('campus-achievements-');
    final path = '${directory.path}/amcs-save.json';
    messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
    final controller = GameController();
    addTearDown(controller.dispose);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    addTearDown(() => directory.deleteSync(recursive: true));
    await tester.runAsync(() async {
      final legacy = GameSave()
        ..campus = (CampusRun.fresh(306)
          ..ownedItemIds = [
            'energy_drink',
            'iced_americano',
            'time_block_planner',
          ])
        ..campusAchievementState = {
          'progressValues': {'money_maker': 1, 'treasure_bag': 3},
          'runSnapshots': {
            'seed:306': {'money_maker': 1}
          },
        };
      await StorageWorker.write(path, legacy);
      await controller.boot();
      expect(controller.loadError, isNull);
      final saved = await StorageWorker.load(path);
      expect(saved.campusAchievementState['unlockedLevels'],
          containsPair('money_maker', 1));
      expect(saved.campusAchievementState['unlockedLevels'],
          containsPair('treasure_bag', 1));
      expect(saved.campusAchievementState['progressValues'],
          containsPair('money_maker', 1));
    });
  });

  testWidgets(
      'empty home keeps all four shortcuts and shows feedback for locked access',
      (tester) async {
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync())
      ..save = (GameSave()..seenAiNotice = true);
    addTearDown(controller.dispose);
    await tester.pumpWidget(DkuAmcsApp(controller: controller));
    await tester.pump();
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    await tester
        .tap(find.byType(NavigationDestination).at(CampusTab.collection.index));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-home-navigation')), findsOneWidget);
    expect(controller.save!.campus, isNull);
    expect(find.byKey(const ValueKey('campus-play-navigation')), findsNothing);
  });

  testWidgets('headshot briefly reverses the eye pose of the chosen idle face',
      (tester) async {
    const look = CampusPortraitLook.f03;
    const open = CampusPortraitFrame.a;
    const closed = CampusPortraitFrame.h;
    Widget portrait(CampusPortraitFrame frame) => MaterialApp(
          home: Scaffold(
            body: CampusHalfPortrait(
              appearance:
                  CampusAppearance(portraitLook: look, idleFaceFrame: frame),
              size: 100,
              headshot: true,
            ),
          ),
        );
    String visibleAsset() =>
        (tester.widget<Image>(find.byType(Image)).image as AssetImage)
            .assetName;

    await tester.pumpWidget(portrait(open));
    await tester.pump();
    expect(visibleAsset(), look.asset(open));
    await tester.pump(const Duration(milliseconds: 2890));
    expect(visibleAsset(), look.asset(look.idleBlinkFrame!));
    await tester.pump(const Duration(milliseconds: 110));
    expect(visibleAsset(), look.asset(open));

    await tester.pumpWidget(portrait(closed));
    await tester.pump();
    expect(visibleAsset(), look.asset(closed));
    await tester.pump(const Duration(milliseconds: 2890));
    expect(visibleAsset(), look.asset(look.openSmileFrame));
    await tester.pump(const Duration(milliseconds: 2310));
    expect(visibleAsset(), look.asset(closed));
  });

  testWidgets('idle portrait blinks and changes expression on a timer',
      (tester) async {
    const m16 = CampusAppearance();
    const f04 = CampusAppearance(portraitLook: CampusPortraitLook.f04);
    Widget shell(bool reduced) => MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: const Scaffold(
              body: Row(children: [
            CampusHalfPortrait(size: 100, appearance: m16),
            CampusHalfPortrait(size: 100, appearance: f04),
          ])),
        );
    Finder frame(CampusPortraitFrame frame) =>
        find.byWidgetPredicate((widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                m16.look.resultAsset(frame));
    const fallback = ValueKey('campus-portrait-painted-blink');
    await tester.pumpWidget(shell(false));
    await tester.pump();
    expect(frame(CampusPortraitFrame.f), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2890));
    expect(frame(CampusPortraitFrame.h), findsOneWidget);
    expect(frame(CampusPortraitFrame.f), findsNothing);
    expect(find.byKey(fallback), findsNothing);
    expect(find.byType(Image), findsNWidgets(2)); // one image per character
    await tester.pump(const Duration(milliseconds: 110)); // 3.00 s
    expect(frame(CampusPortraitFrame.h), findsNothing);
    expect(frame(CampusPortraitFrame.f), findsNothing);
    expect(frame(CampusPortraitFrame.b), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2050)); // 5.05 s
    expect(frame(CampusPortraitFrame.h), findsOneWidget);
    expect(frame(CampusPortraitFrame.g), findsNothing);
    await tester.pump(const Duration(milliseconds: 150)); // 5.2 s
    expect(frame(CampusPortraitFrame.g), findsOneWidget);
    expect(frame(CampusPortraitFrame.b), findsNothing);
    await tester.pump(const Duration(milliseconds: 1600)); // 6.8 s
    expect(frame(CampusPortraitFrame.b), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 5700)); // 12.5 s
    expect(frame(CampusPortraitFrame.b), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 10000)); // 22.5 s
    expect(frame(CampusPortraitFrame.e), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 17200)); // 39.7 s
    expect(frame(CampusPortraitFrame.a), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 17200)); // 56.9 s
    expect(frame(CampusPortraitFrame.f), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 11900)); // 68.8 s, loop
    expect(frame(CampusPortraitFrame.b), findsOneWidget);
    expect(frame(CampusPortraitFrame.f), findsNothing);
    await tester.pumpWidget(shell(true));
    await tester.pump(const Duration(seconds: 12));
    expect(frame(CampusPortraitFrame.f), findsOneWidget);
    expect(find.byKey(fallback), findsNothing);
  });

  testWidgets(
      'profile pencil edits the name, previews a default face, and opens course editing',
      (tester) async {
    final run = CampusRun.fresh(1, campaignWeeks: 7)
      ..studentName = 'Alex'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..completedCourseIds = {'EAP101A'};
    final controller = _ProfileController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync())
      ..save = (GameSave()
        ..campus = run
        ..seenAiNotice = true);
    addTearDown(controller.dispose);
    await tester.pumpWidget(DkuAmcsApp(controller: controller));
    await tester.pump();
    final pencil = find.byKey(const ValueKey('campus-home-edit-profile'));
    await tester.scrollUntilVisible(pencil, 100);
    await tester.tap(pencil);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    final name = find.byKey(const ValueKey('campus-profile-name'));
    expect(name, findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-profile-character')), findsOneWidget);
    await tester.enterText(name, 'Robin');
    final picker =
        find.byKey(const ValueKey('campus-profile-idle-face-picker'));
    expect(find.text('Default Expression'), findsOneWidget);
    expect(find.descendant(of: picker, matching: find.text('Calm')),
        findsOneWidget);
    final smile = find.byKey(const ValueKey('campus-profile-idle-face:g'));
    await tester.ensureVisible(smile);
    await tester.tap(smile);
    await tester.pump(const Duration(milliseconds: 350));
    final preview = find.byKey(const ValueKey('campus-profile-face-preview'));
    expect(tester.widget<CampusPortrait>(preview).frame, CampusPortraitFrame.g);
    expect(find.byKey(const ValueKey('campus-profile-courses')), findsNothing);
    final saveProfile = find.byKey(const ValueKey('campus-profile-save'));
    await tester.tap(saveProfile);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.save?.campus?.studentName, 'Robin');
    expect(
        controller.save?.appearance.preferredIdleFace, CampusPortraitFrame.g);
    final courses = find.byKey(const ValueKey('campus-home-edit-courses'));
    final heading = find.byKey(const ValueKey('campus-home-course-heading'));
    await tester.ensureVisible(heading);
    await tester.pump();
    expect(tester.getTopLeft(courses).dx,
        greaterThanOrEqualTo(tester.getTopRight(heading).dx));
    expect(tester.getCenter(courses).dy,
        closeTo(tester.getCenter(heading).dy, .1));
    await tester.tap(courses);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    expect(
        find.byKey(const ValueKey('session-course-confirm')), findsOneWidget);
    final cancel = find.byKey(const ValueKey('campus-course-edit-toggle'));
    await tester.tap(cancel);
    await tester.pump();
    expect(find.byKey(const ValueKey('session-course-confirm')), findsNothing);
    await tester.tap(cancel);
    await tester.pump();
    expect(
        find.byKey(const ValueKey('session-course-confirm')), findsOneWidget);
    await controller.dispatch(GameAction.campus, {
      'action': 'roguelikeEditCourses',
      'courseIds': ['MATH105'],
    });
    expect(controller.save!.campus!.enrolledCourseIds, ['MATH105']);
    expect(controller.save!.campus!.completedCourseIds, {'EAP101A'});
  });

  testWidgets('four English shortcuts fit a 360dp screen at 1.3x text',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    CampusTab? selected;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Scaffold(
          bottomNavigationBar: CampusBottomNavigation(
        onSelect: (tab) => selected = tab,
      )),
    ));
    final bar = tester.getRect(find.byType(NavigationBar));
    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(CampusTab.values.length));
    for (final destination
        in tester.widgetList<NavigationDestination>(destinations)) {
      final text = find.text(destination.label);
      expect(text, findsOneWidget);
      final bounds = tester.getRect(text);
      expect(bounds.left, greaterThanOrEqualTo(bar.left));
      expect(bounds.right, lessThanOrEqualTo(bar.right));
    }
    await tester.tap(destinations.at(CampusTab.collection.index));
    expect(selected, CampusTab.collection);
    expect(tester.takeException(), isNull);
  });

  testWidgets('app exposes only the campus home and four-tab play shell',
      (tester) async {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final run = CampusRun.fresh(73, campaignWeeks: 7)
      ..studentName = 'Ruo'
      ..majorId = 'amcs'
      ..sessionIndex = 3
      ..totalWeekPlayed = 4
      ..roguelikeCounters['weeklyClassDoneWeek'] = 4
      ..roguelikeCounters['autoFestivalShownWeek'] = 4
      ..energy = 18
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    final save = GameSave()
      ..language = 'zh'
      ..seenAiNotice = true
      ..campus = run;
    save.syncActiveCampusSlot();
    save.campusSlots['slot_3'] = CampusRun.fresh(333)
      ..studentName = 'Other run';
    final controller = GameController()
      ..catalog = catalog
      ..save = save;
    addTearDown(controller.dispose);

    await tester.pumpWidget(DkuAmcsApp(controller: controller));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final language = find.byKey(const ValueKey('campus-language-toggle'));
    await tester.scrollUntilVisible(language, 180);
    expect(language, findsOneWidget);
    final mode = find.byKey(const ValueKey('campus-mode-selector'));
    await tester.scrollUntilVisible(mode, 180);
    expect(mode, findsOneWidget);
    final shortcuts = find.byKey(const ValueKey('campus-home-navigation'));
    expect(shortcuts, findsOneWidget);
    expect(
        find.descendant(
            of: shortcuts, matching: find.byType(NavigationDestination)),
        findsNWidgets(4));
    final profile = find.byKey(const ValueKey('campus-home-character-profile'));
    await tester.scrollUntilVisible(profile, 240);
    expect(profile, findsOneWidget);
    final portrait =
        find.descendant(of: profile, matching: find.byType(CampusHalfPortrait));
    final name = find.descendant(of: profile, matching: find.text('Ruo'));
    expect(portrait, findsOneWidget);
    expect(tester.getBottomRight(portrait).dy,
        closeTo(tester.getBottomRight(profile).dy, 1.1));
    expect(
        tester.getCenter(portrait).dx, greaterThan(tester.getCenter(name).dx));
    expect(find.descendant(of: profile, matching: find.text('应用数学与计算科学')),
        findsNothing);
    final courseHeading = find.descendant(
      of: profile,
      matching: find.byKey(const ValueKey('campus-home-course-heading')),
    );
    expect(courseHeading, findsOneWidget);

    expect(tester.widget<Text>(courseHeading).data,
        allOf(contains('在读课程'), matches(r'\b8\s*学分')));
    for (final id in ['MATH105', 'CS101']) {
      expect(tester.widget<Text>(find.byKey(ValueKey('home-course-$id'))).data,
          courseCode(id));
    }
    expect(find.byKey(const ValueKey('campus-home-profile-sprite')),
        findsOneWidget);
    for (var i = 1; i <= 3; i++) {
      final number = find.byKey(ValueKey('campus-slot-number-slot_$i'));
      if (number.evaluate().isEmpty) {
        await tester.scrollUntilVisible(number, 120);
      }
      expect(tester.widget<Text>(number).data, '$i');
      final slot = find.byKey(ValueKey('campus-save-slot-slot_$i'));
      if (i == 1) {
        expect(find.descendant(of: slot, matching: find.text('Ruo')),
            findsOneWidget);
        expect(
            find.descendant(
                of: slot, matching: find.textContaining('Week 4/7')),
            findsOneWidget);
      } else if (i == 2) {
        expect(
            find.descendant(
                of: slot, matching: find.byIcon(Icons.save_outlined)),
            findsOneWidget);
        expect(save.campusSlots['slot_2'], isNull);
      }
    }

    final restart = find.byKey(const ValueKey('campus-restart-slot-slot_3'));
    await tester.scrollUntilVisible(restart, 180);
    await Scrollable.ensureVisible(tester.element(restart), alignment: .5);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final divider =
        find.byKey(const ValueKey('campus-slot-actions-divider-slot_3'));
    final delete = find.byKey(const ValueKey('campus-delete-slot-slot_3'));
    expect(tester.getCenter(divider).dx,
        greaterThan(tester.getCenter(restart).dx));
    expect(tester.getCenter(divider).dx, lessThan(tester.getCenter(delete).dx));
    expect(find.byKey(const ValueKey('campus-slot-actions-divider-slot_2')),
        findsNothing);
    await tester.tap(restart.hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final confirmation =
        find.byKey(const ValueKey('campus-restart-slot-confirmation'));
    expect(confirmation, findsOneWidget);
    final title = tester.widget<AlertDialog>(confirmation).title! as Text;
    expect(title.data, contains('3'));
    await tester.tap(
        find.descendant(of: confirmation, matching: find.byType(TextButton)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(save.activeCampusSlot, 'slot_1');
    expect(save.campusSlots['slot_3']?.seed, 333);
    final primary = find.byKey(const ValueKey('campus-home-primary'));
    final scroller = find.byType(Scrollable).first;
    tester.state<ScrollableState>(scroller).position.jumpTo(0);
    await tester.pump();
    await tester.scrollUntilVisible(primary, 160, scrollable: scroller);
    await Scrollable.ensureVisible(tester.element(primary), alignment: .35);
    await tester.pump();
    await tester.tap(primary.hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final navigation = find.byKey(const ValueKey('campus-play-navigation'));
    expect(navigation, findsOneWidget);
    expect(find.byKey(const ValueKey('campus-in-game-home')), findsOneWidget);
    final statusPortrait = find.byKey(const ValueKey('campus-status-portrait'));
    expect(statusPortrait, findsOneWidget);
    final activity = find.byKey(const ValueKey('campus-activity-player'));
    if (activity.evaluate().isEmpty) {
      await tester.scrollUntilVisible(activity, 120,
          scrollable: find.byType(Scrollable).first);
    }
    expect(tester.getSize(activity).width, greaterThan(0));

    expect(find.byKey(const ValueKey('campus-in-game-language-toggle')),
        findsNothing);
    expect(
      find.descendant(
        of: navigation,
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );
    final destinations = find.descendant(
        of: navigation, matching: find.byType(NavigationDestination));
    await tester.tap(destinations.at(CampusTab.courses.index));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
        find.byKey(const ValueKey('session-course-selection')), findsOneWidget);
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 1);
    await tester.tap(destinations.at(CampusTab.campus.index));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 0);

    expect(find.byKey(const ValueKey('campus-home-action')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('campus-in-game-home')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(mode, 180);
    expect(mode, findsOneWidget);
    expect(shortcuts, findsOneWidget);
    final homeDestinations = find.descendant(
        of: shortcuts, matching: find.byType(NavigationDestination));
    await tester.tap(homeDestinations.at(CampusTab.courses.index));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1);
    expect(
        find.byKey(const ValueKey('session-course-selection')), findsOneWidget);
  });
}

class _ProfileController extends GameController {
  @override
  Future<bool> dispatch(GameAction action, [Json args = const {}]) async {
    save = GameEngine(catalog, 0)
        .apply(GameSave.fromJson(save!.toJson()), action, args);
    notifyListeners();
    return true;
  }
}
