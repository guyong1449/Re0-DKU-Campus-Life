import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_nav_fx.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_courses_tab.dart';

Widget _wrap({
  required Locale locale,
  required double textScale,
  required Widget child,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('zh')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: appTheme,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: inner!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('session 4 finds MATH 201 and keeps its prerequisite gate',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(201)
      ..majorId = 'amcs'
      ..sessionIndex = 4
      ..totalWeekPlayed = 11
      ..completedCourseIds = {'EAP101B'};
    run.counters
      ..courseSelectionRequired = true
      ..actionSlot = 1;
    List<String>? submitted;
    late StateSetter updateCourseProgress;
    await tester.pumpWidget(StatefulBuilder(
      builder: (context, setState) {
        updateCourseProgress = setState;
        return _wrap(
          locale: const Locale('zh'),
          textScale: 1.3,
          child: CampusCourseSelectionPanel(
            run: run,
            majorId: run.majorId,
            sessionIndex: 4,
            initialCourseIds: const ['EAP102A', 'CCORE101'],
            onComplete: (ids) async => submitted = ids,
          ),
        );
      },
    ));
    await tester.tap(find.byKey(const ValueKey('session-course-filter-toggle')));
    await tester.pump();
    final search = find.byKey(const ValueKey('session-course-search'));
    final course = find.byKey(const ValueKey('session-course-MATH201'));
    for (final query in ['math201', 'MATH 201', 'ＭＡＴＨ－２０１', 'math-201 多元']) {
      await tester.enterText(search, query);
      await tester.pump();
      expect(course, findsOneWidget, reason: query);
      expect(find.byKey(const ValueKey('campus-course-empty-state')), findsNothing);
    }
    expect(find.descendant(
      of: course,
      matching: find.byIcon(Icons.lock_outline_rounded),
    ), findsOneWidget);

    updateCourseProgress(() => run.completedCourseIds.add('MATH105'));
    await tester.pump();
    await tester.ensureVisible(course);
    await tester.tap(course);
    await tester.pump();
    expect(find.text('10 / 10 学分'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('session-course-confirm')));
    await tester.pump();
    expect(submitted, unorderedEquals(['EAP102A', 'CCORE101', 'MATH201']));
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Prereq Tree button uses serif font, icon, localized label, and stops glowing after first tap',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = CampusRun.fresh(42)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105'];
    var opened = false;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _wrap(
          locale: const Locale('zh'),
          textScale: 1.3,
          child: CampusDashboardCoursesTab(
            run: run,
            canClose: true,
            busy: false,
            editing: false,
            selectionRequired: false,
            prereqTreeOpened: opened,
            onPrereqTreeOpened: () => setState(() => opened = true),
            onToggleEdit: () {},
            onSave: (_) async {},
          ),
        ),
      ),
    );
    await tester.pump();

    final treeBtn = find.byKey(const ValueKey('session-course-tree'));
    final filterBtn = find.byKey(const ValueKey('session-course-filter-toggle'));
    expect(treeBtn, findsOneWidget);
    expect(filterBtn, findsOneWidget);
    expect(find.descendant(of: treeBtn, matching: find.text('前置树')),
        findsOneWidget);
    expect(
      find.descendant(
        of: treeBtn,
        matching: find.byIcon(Icons.account_tree_outlined),
      ),
      findsOneWidget,
    );
    expect(find.descendant(of: filterBtn, matching: find.text('筛选')),
        findsOneWidget);

    final treeLabel = tester.widget<Text>(
      find.descendant(of: treeBtn, matching: find.text('前置树')),
    );
    expect(treeLabel.style?.fontFamily, 'CampusTitle');

    final glowFinder = find.byKey(const ValueKey('campus-course-tree-glow'));
    expect(tester.widget<CampusSyncGlowPulse>(glowFinder).active, isTrue);

    await tester.tap(treeBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(opened, isTrue);

    // Pop back from CampusTree and verify sparkle stays off.
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<CampusSyncGlowPulse>(glowFinder).active, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Filter toggle works cleanly at 360dp 1.3x scale including undecided major, preserves search query, and resets empty results',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = CampusRun.fresh(99)
      ..majorId = 'undecided'
      ..enrolledCourseIds = ['MATH105'];

    await tester.pumpWidget(
      _wrap(
        locale: const Locale('en'),
        textScale: 1.3,
        child: CampusCourseSelectionPanel(
          run: run,
          majorId: 'undecided',
          sessionIndex: 1,
          initialCourseIds: const ['MATH105'],
          onComplete: (_) async {},
        ),
      ),
    );
    await tester.pump();

    final filterBtn = find.byKey(const ValueKey('session-course-filter-toggle'));
    expect(find.text('Prereq Tree'), findsOneWidget);
    expect(find.text('Filter'), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-course-filter-panel')),
        findsNothing);
    expect(find.byKey(const ValueKey('campus-course-active-filter-bar')),
        findsNothing);

    // Filters start collapsed even on undecided major; expand to search.
    await tester.tap(filterBtn);
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-course-filter-panel')),
        findsOneWidget);

    // Type a query that yields no matches and verify empty state appears.
    final searchField = find.byKey(const ValueKey('session-course-search'));
    await tester.enterText(searchField, 'ZZZZ_NO_MATCH');
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-course-empty-state')),
        findsOneWidget);

    // Collapse filters even on undecided major -> panel hides, active bar shows.
    await tester.tap(filterBtn);
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-course-filter-panel')),
        findsNothing);
    expect(find.byKey(const ValueKey('campus-course-active-filter-bar')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-course-filter-active-dot')),
        findsOneWidget);

    // Reopen filters -> search text is preserved in TextField.
    await tester.tap(filterBtn);
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-course-filter-panel')),
        findsOneWidget);
    expect(
      tester.widget<TextField>(searchField).controller?.text,
      'ZZZZ_NO_MATCH',
    );

    // Reset from empty state -> courses return.
    await tester.tap(find.byKey(const ValueKey('campus-course-empty-reset')));
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-course-empty-state')),
        findsNothing);
    expect(tester.widget<TextField>(searchField).controller?.text, isEmpty);

    // Collapse filters with no active filter -> neither panel nor active bar shows.
    await tester.tap(filterBtn);
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-course-filter-panel')),
        findsNothing);
    expect(find.byKey(const ValueKey('campus-course-active-filter-bar')),
        findsNothing);
    expect(tester.takeException(), isNull);
  });
}
