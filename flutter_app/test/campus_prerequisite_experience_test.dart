import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/campus_tree.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Locale locale = const Locale('zh')}) => MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: appTheme,
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: child,
        ),
      ),
    );

void main() {

  test('only the start of a session accepts course changes', () {
    final engine = CampusEngine(
      GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync(),
      ),
      0,
    );
    final run = CampusRun.fresh(31)
      ..sessionIndex = 2
      ..totalWeekPlayed = 5
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    final save = GameSave()..campus = run;
    final change = {
      'action': 'roguelikeCourses',
      'courseIds': ['MATH105', 'WRIT101'],
    };

    expect(() => engine.apply(save, change), throwsFormatException);
    run.roguelikeCounters['courseSelectionRequired'] = 1;
    run.weekInSession = 2;
    expect(() => engine.apply(save, change), throwsFormatException);
    run.weekInSession = 1;
    run.roguelikeCounters['actionSlot'] = 2;
    expect(() => engine.apply(save, change), throwsFormatException);
    expect(run.enrolledCourseIds, ['MATH105', 'CS101']);

    run.roguelikeCounters['actionSlot'] = 1;
    expect(run.courseSelectionOpen, isTrue);
    expect(
      () => engine.apply(save, {'action': 'roguelikeAction', 'taskId': 'rest'}),
      throwsFormatException,
    );
    engine.apply(save, change);
    expect(run.enrolledCourseIds, ['MATH105', 'WRIT101']);
    expect(run.courseSelectionOpen, isFalse);
    expect(() => engine.apply(save, change), throwsFormatException);
  });

  test('new runs reject two four-credit courses without altering old saves', () {
    final engine = CampusEngine(
      GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync(),
      ),
      0,
    );
    final args = <String, dynamic>{
      'action': 'start',
      'seed': 31,
      'majorId': 'amcs',
      'traitId': 'tech_lover',
    };
    for (final weeks in [7, 24]) {
      final save = GameSave();
      expect(
        () => engine.apply(save, {
          ...args,
          'campaignWeeks': weeks,
          'courseIds': ['MATH105', 'CS101'],
        }),
        throwsFormatException,
      );
      expect(save.campus, isNull);
      engine.apply(save, {
        ...args,
        'campaignWeeks': weeks,
        'courseIds': ['MATH105', 'EAP101A', 'WRIT101'],
      });
      expect(save.campus!.enrolledCourseIds,
          ['MATH105', 'EAP101A', 'WRIT101']);
    }
    final legacy = CampusRun.fresh(31)
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    expect(CampusRun.fromJson(legacy.toJson()).enrolledCourseIds,
        ['MATH105', 'CS101']);
  });

  testWidgets('Session 1 prerequisite map directly switches the four-credit course',
      (tester) async {
    List<String>? selected;
    await tester.pumpWidget(_app(CampusTree(
      run: CampusRun.fresh(61)..majorId = 'global_china',
      courseIds: const ['GCHINA108', 'ARHU101'],
      startAt: 'ARHU101',
      selectedCourseIds: const ['GCHINA108'],
      selectionSessionIndex: 1,
      onSelectionChanged: (courses) => selected = courses,
    )));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('course-tree-toggle-course'));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(selected, ['ARHU101']);
  });

  testWidgets('Session 1 course row swaps the four-credit slot and keeps the rest',
      (tester) async {
    final run = CampusRun.fresh(30)..majorId = 'amcs';
    await tester.pumpWidget(_app(CampusCourseSelectionPanel(
      run: run,
      majorId: run.majorId,
      sessionIndex: 1,
      initialCourseIds: const ['MATH105', 'WRIT101'],
      allowEdits: true,
      onComplete: (_) async {},
    )));
    final candidate = find.byKey(const ValueKey('session-course-CS101'));
    await tester.scrollUntilVisible(candidate, 100,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(candidate);
    await tester.tap(candidate);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('session-selected-course-list')), -100,
        scrollable: find.byType(Scrollable).first);
    final selected = tester.widget<Text>(
        find.byKey(const ValueKey('session-selected-course-list'))).data;
    expect(selected, contains('COMPSCI 101'));
    expect(selected, contains('WRIT'));
    expect(selected, isNot(contains('MATH 105')));
  });

  testWidgets('in-session courses have rounded locks and no editing controls',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(31)
      ..weekInSession = 3
      ..totalWeekPlayed = 3
      ..enrolledCourseIds = ['MATH105', 'WRIT101'];
    await tester.pumpWidget(_app(
      CampusCourseSelectionPanel(
        run: run,
        majorId: run.majorId,
        sessionIndex: run.sessionIndex,
        initialCourseIds: run.enrolledCourseIds,
        onComplete: (_) async => fail('read-only course list attempted a save'),
      ),
      locale: const Locale('en'),
    ));

    expect(find.byKey(const ValueKey('session-course-confirm')), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    final selected = find.byKey(const ValueKey('session-course-MATH105'));
    final available = find.byKey(const ValueKey('session-course-CS101'));
    expect(tester.widget<ListTile>(selected).tileColor, const Color(0xffe3eddf));
    expect(tester.widget<ListTile>(available).tileColor, isNull);
    final locked = find.byKey(const ValueKey('session-course-MATH202'));
    await tester.ensureVisible(locked);
    await tester.pumpAndSettle();
    final tile = tester.widget<ListTile>(locked);
    expect(tile.tileColor, courseLockedFill);
    expect(tile.shape, isA<RoundedRectangleBorder>());
    await tester.tap(locked);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-tree-details')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-tree-toggle-course')), findsNothing);
    expect(run.enrolledCourseIds, ['MATH105', 'WRIT101']);
    expect(tester.takeException(), isNull);
  });

  test('all 15 majors expose a linked core-course route', () {
    final majors =
        majorPacks.values.where((pack) => pack.id != 'undecided').toList();
    expect(majors, hasLength(15));
    for (final major in majors) {
      final linked = major.coreCourseIds.where((id) {
        final rule = campusRules[id];
        return rule != null &&
            (rule.before.isNotEmpty || rule.withCourse.isNotEmpty);
      });
      expect(linked, isNotEmpty, reason: major.id);
    }
  });

  test('finishing a session records courses and unlocks downstream courses',
      () {
    final run = CampusRun.fresh(31)
      ..majorId = 'mol_bio'
      ..sessionIndex = 1
      ..weekInSession = 4
      ..totalWeekPlayed = 4
      ..enrolledCourseIds = ['BIOL110', 'CHEM110'];
    run.roguelikeCounters['actionSlot'] = 6;

    expect(campusGates(run, 'BIOL201'), isNotEmpty);
    expect(
      isValidCourseSelection(
        'mol_bio',
        const ['BIOL201', 'BIOL202'],
        sessionIndex: 2,
        progress: run,
      ),
      isFalse,
    );

    final result = CampusRoguelikeEngine.performAction(run, 'rest');

    expect(result.requiresCourseSelection, isTrue);
    expect(run.completedCourseIds, containsAll(['BIOL110', 'CHEM110']));
    expect(campusGates(run, 'BIOL201'), isEmpty);
    expect(
      isValidCourseSelection(
        'mol_bio',
        const ['BIOL201', 'BIOL202'],
        sessionIndex: 2,
        progress: run,
      ),
      isTrue,
    );
  });

  test('first and later sessions enforce distinct course loads',
      () {
    final run = CampusRun.fresh(44)..majorId = 'undecided';
    const twoCourses = ['GCHINA108', 'ARHU101'];
    const threeCourses = ['GCHINA108', 'ARHU101', 'WRIT101'];

    expect(selectedCourseCredits(twoCourses), 8);
    expect(
      isValidCourseSelection(
        run.majorId,
        twoCourses,
        sessionIndex: 1,
        progress: run,
      ),
      isFalse,
    );
    expect(selectedCourseCredits(threeCourses), 10);
    expect(
      isValidCourseSelection(
        run.majorId,
        threeCourses,
        sessionIndex: 2,
        progress: run,
      ),
      isTrue,
    );
    expect(
      isValidCourseSelection(
        run.majorId,
        threeCourses,
        sessionIndex: 1,
        progress: run,
      ),
      isFalse,
    );
  });

  for (final locale in const [Locale('zh'), Locale('en')]) {
    testWidgets('home omits defensive AI disclaimer in ${locale.languageCode}',
        (tester) async {
      final controller = GameController()
        ..catalog = GameCatalog(
          File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync(),
        )
        ..save = GameSave();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(
        CampusHome(
          controller: controller,
          onPlay: (_) {},
        ),
        locale: locale,
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('campus-ai-collaboration-notice')),
          findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('all 15 major prerequisite maps render on a narrow screen',
      (tester) async {
    final majors =
        majorPacks.values.where((pack) => pack.id != 'undecided').toList();
    final run = CampusRun.fresh(52)..majorId = 'global_china';
    await tester.pumpWidget(_app(CampusTree(run: run)));
    await tester.pumpAndSettle();

    final selector = tester.widget<DropdownButton<String>>(
        find.byKey(const ValueKey('course-tree-major-selector')));
    expect(selector.value, run.majorId);
    expect(selector.items, hasLength(15));
    for (final major in majors) {
      selector.onChanged!(major.id);
      await tester.pump();
      expect(
        find.byKey(ValueKey('course-node:${major.coreCourseIds.first}')),
        findsOneWidget,
        reason: major.id,
      );
      expect(tester.takeException(), isNull, reason: major.id);
    }
  });

  testWidgets(
      'course browsing has no history-back button and selected nodes '
      'use a deep solid fill', (tester) async {
    final run = CampusRun.fresh(61)..majorId = 'global_china';
    await tester.pumpWidget(_app(CampusTree(
      run: run,
      selectedCourseIds: const ['GCHINA108'],
      creditLimit: 10,
      onSelectionChanged: (_) {},
    )));
    await tester.pumpAndSettle();

    final selected = tester
        .widget<Material>(find.byKey(const ValueKey('course-node:GCHINA108')));
    final unselected = tester
        .widget<Material>(find.byKey(const ValueKey('course-node:ARHU101')));
    expect(selected.color, isNot(unselected.color));
    expect(selected.color!.computeLuminance(),
        lessThan(unselected.color!.computeLuminance() - .3));

    final nextNode = find.byKey(const ValueKey('course-node:GCHINA205'));
    await Scrollable.ensureVisible(tester.element(nextNode), alignment: .4);
    await tester.pumpAndSettle();
    await tester.tap(nextNode);
    await tester.pump();
    expect(find.byIcon(Icons.undo_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('zh'), Locale('en')]) {
    testWidgets(
        'course map shows details only after tapping and adds or removes one course in ${locale.languageCode}',
        (tester) async {
      final run = CampusRun.fresh(52)..majorId = 'global_china';
      var selected = <String>[];
      await tester.pumpWidget(_app(
        CampusTree(
          run: run,
          courseIds: const ['GCHINA108', 'GCHINA205', 'WRIT101'],
          selectedCourseIds: const [],
          creditLimit: 10,
          onSelectionChanged: (courseIds) => selected = courseIds,
        ),
        locale: locale,
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('course-tree-compact-view')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('course-tree-details')),
          findsNothing);
      expect(find.text('100'), findsWidgets);
      expect(find.text(locale.languageCode == 'zh' ? '通识' : 'General'),
          findsOneWidget);
      expect(
          find.byKey(const ValueKey('course-node:GCHINA108')), findsOneWidget);

      final focusNode = find.byKey(const ValueKey('course-node:GCHINA108'));
      tester.widget<InkWell>(
        find.descendant(of: focusNode, matching: find.byType(InkWell)),
      ).onTap!();
      await tester.pump();
      expect(find.byKey(const ValueKey('course-tree-details')), findsOneWidget);

      final toggle = find.byKey(const ValueKey('course-tree-toggle-course'));
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pump();
      expect(selected, ['GCHINA108']);
      await tester.tap(toggle);
      await tester.pump();
      expect(selected, isEmpty);

      expect(find.byType(InteractiveViewer), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'locked courses explain prerequisites and unlock after completion in ${locale.languageCode}',
        (tester) async {
      final run = CampusRun.fresh(73)
        ..majorId = 'mol_bio'
        ..sessionIndex = 2
        ..enrolledCourseIds = ['BIOL110', 'CHEM110'];
      run.roguelikeCounters['courseSelectionRequired'] = 1;

      Future<void> showPanel(Key key) => tester.pumpWidget(_app(
            CampusCourseSelectionPanel(
              key: key,
              run: run,
              majorId: run.majorId,
              sessionIndex: run.sessionIndex,
              initialCourseIds: const [],
              onComplete: (_) async {},
            ),
            locale: locale,
          ));

      await showPanel(const ValueKey('locked-panel'));
      await tester.pumpAndSettle();

      final treeButton = find.byKey(const ValueKey('session-course-tree'));
      await tester.ensureVisible(treeButton);
      await tester.tap(treeButton);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('course-tree-details')), findsNothing);
      expect(find.byKey(const ValueKey('session-use-major-preset')), findsNothing);
      Navigator.of(tester.element(find.byType(CampusTree))).pop();
      await tester.pumpAndSettle();

      await tester
          .tap(find.byKey(const ValueKey('session-course-filter-toggle')));
      await tester.pumpAndSettle();
      final search = find.byKey(const ValueKey('session-course-search'));
      await tester.ensureVisible(search);
      await tester.enterText(search, 'BIOL 201');
      await tester.pump();
      final lockedCourse = find.byKey(const ValueKey('session-course-BIOL201'));
      await tester.ensureVisible(lockedCourse);
      expect(tester.widget<ListTile>(lockedCourse).tileColor,
          courseLockedFill);
      expect(find.descendant(of: lockedCourse, matching: find.byType(Checkbox)),
          findsNothing);
      expect(
        find.descendant(
          of: lockedCourse,
          matching: find.textContaining('BIOL 110 + CHEM 110'),
        ),
        findsOneWidget,
      );
      await tester.tap(lockedCourse);
      await tester.pumpAndSettle();
      final details = find.byKey(const ValueKey('course-tree-details'));
      expect(
        find.descendant(
          of: details,
          matching: find.textContaining('BIOL 110 + CHEM 110'),
        ),
        findsOneWidget,
      );
      Navigator.of(tester.element(find.byType(CampusTree))).pop();
      await tester.pumpAndSettle();

      run.completedCourseIds.addAll(['BIOL110', 'CHEM110']);
      await showPanel(const ValueKey('unlocked-panel'));
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const ValueKey('session-course-filter-toggle')));
      await tester.pumpAndSettle();
      final unlockedSearch =
          find.byKey(const ValueKey('session-course-search'));
      await tester.enterText(unlockedSearch, 'BIOL 201');
      await tester.pump();
      final unlockedCourse =
          find.byKey(const ValueKey('session-course-BIOL201'));
      await tester.ensureVisible(unlockedCourse);
      expect(tester.widget<ListTile>(unlockedCourse).enabled, isTrue);

      await tester.enterText(unlockedSearch, '');
      await tester.pump();
      final unlockedTreeButton =
          find.byKey(const ValueKey('session-course-tree'));
      await tester.ensureVisible(unlockedTreeButton);
      await tester.tap(unlockedTreeButton);
      await tester.pumpAndSettle();
      expect(find.byType(CourseUnlockMark), findsWidgets);
      final target = find.byKey(const ValueKey('course-node:BIOL201'));
      tester.widget<InkWell>(
        find.descendant(of: target, matching: find.byType(InkWell)),
      ).onTap!();
      await tester.pump();
      final treeToggle =
          find.byKey(const ValueKey('course-tree-toggle-course'));
      await tester.ensureVisible(treeToggle);
      await tester.tap(treeToggle);
      await tester.pump();
      Navigator.of(tester.element(find.byType(CampusTree))).pop();
      await tester.pumpAndSettle();
      final selectedSearch =
          find.byKey(const ValueKey('session-course-search'));
      if (selectedSearch.evaluate().isEmpty) {
        await tester
            .tap(find.byKey(const ValueKey('session-course-filter-toggle')));
        await tester.pumpAndSettle();
      }
      await tester.enterText(selectedSearch, 'BIOL 201');
      await tester.pump();
      final selectedCourse =
          find.byKey(const ValueKey('session-course-BIOL201'));
      await tester.ensureVisible(selectedCourse);
      expect(
        tester
            .widget<Checkbox>(
              find.descendant(
                  of: selectedCourse, matching: find.byType(Checkbox)),
            )
            .value,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
