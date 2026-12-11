import 'dart:async';

import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_nav_fx.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/campus_tree.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in [const Locale('en'), const Locale('zh')]) {
    testWidgets('dashboard course entry can cancel or save in $locale',
        (tester) async {
      final wasMuted = CampusAudio.muted;
      CampusAudio.mutedNotifier.value = true;
      addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const originalCourses = ['MATH105', 'EAP101A'];
      final run = CampusRun.fresh(42)
        ..enrolledCourseIds = List.of(originalCourses)
        ..totalWeekPlayed = 2
        ..weekInSession = 2;
      run.roguelikeCounters['weeklyClassDoneWeek'] = 2;
      final saveResult = Completer<void>();
      final submissions = <List<String>>[];
      Future<void> openCourses({required bool edit}) async {
        await tester.pumpWidget(MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('zh')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: CampusRoguelikeDashboard(
            key: UniqueKey(),
            run: run,
            initialTab: CampusTab.courses,
            editCoursesOnOpen: edit,
            appearance: const CampusAppearance(),
            onHome: () {},
            onAction: (_) async => false,
            onCourses: (ids) async {
              submissions.add(ids);
              await saveResult.future;
              run.enrolledCourseIds = List.of(ids);
              return true;
            },
          ),
        ));
        await tester.pump();
        await tester
            .tap(find.byKey(const ValueKey('session-course-filter-toggle')));
        await tester.pump();
        await tester.enterText(
            find.byKey(const ValueKey('session-course-search')), 'EAP101A');
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();
      }

      final confirm = find.byKey(const ValueKey('session-course-confirm'));
      final cancel = find.byKey(const ValueKey('campus-course-cancel-edit'));
      final course = find.byKey(const ValueKey('session-course-EAP101A'));
      final checkbox =
          find.descendant(of: course, matching: find.byType(Checkbox));
      Future<void> removeCourse() async {
        expect(confirm.hitTestable(), findsOneWidget);
        expect(cancel.hitTestable(), findsOneWidget);
        await tester.ensureVisible(checkbox);
        await tester.pump();
        expect(tester.widget<Checkbox>(checkbox).value, isTrue);
        await tester.tap(checkbox);
        await tester.pump();
        expect(tester.widget<Checkbox>(checkbox).value, isFalse);
      }

      await openCourses(edit: false);
      expect(confirm, findsNothing);
      expect(cancel, findsNothing);
      expect(checkbox, findsNothing);
      await tester.ensureVisible(course);
      await tester.pump();
      await tester.tap(course);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(CampusTree), findsOneWidget);
      expect(submissions, isEmpty);
      Navigator.of(tester.element(find.byType(CampusTree))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await openCourses(edit: true);
      await removeCourse();
      await tester.tap(cancel);
      await tester.pump();
      expect(confirm, findsNothing);
      expect(cancel, findsNothing);
      expect(submissions, isEmpty);
      expect(run.enrolledCourseIds, originalCourses);

      await openCourses(edit: true);
      await removeCourse();
      await tester.tap(confirm);
      await tester.pump();
      expect(submissions, [
        const ['MATH105']
      ]);
      expect(
          isValidCourseSelection(run.majorId, submissions.single,
              sessionIndex: run.sessionIndex, progress: run),
          isTrue);
      expect(tester.widget<TextButton>(cancel).onPressed, isNull);
      saveResult.complete();
      await tester.pump();
      expect(run.enrolledCourseIds, ['MATH105']);
      expect(confirm, findsNothing);
      expect(cancel, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
