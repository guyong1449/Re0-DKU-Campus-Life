import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_routine_intro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

CampusRun _dashboardRun({
  required int week,
  int actionSlot = 0,
  bool sparkIntroSeen = false,
}) {
  final run = CampusRun.fresh(83, campaignWeeks: 7)
    ..majorId = 'amcs'
    ..enrolledCourseIds = ['MATH105', 'CS101']
    ..totalWeekPlayed = week
    ..weekInSession = week
    ..money = 300
    ..energy = 80;
  run.counters.actionSlot = actionSlot;
  run.roguelikeCounters['weeklyClassDoneWeek'] = week;
  run.roguelikeCounters['autoFestivalShownWeek'] = week;
  if (sparkIntroSeen) {
    run.roguelikeCounters['sparkIntroSeen'] = 1;
  }
  return run;
}

Widget _wrapApp(Widget home, {Locale locale = const Locale('zh')}) =>
    MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.2),
        ),
        child: child!,
      ),
      home: home,
    );

void main() {
  setUp(() {
    final wasMuted = CampusAudio.muted;
    CampusAudio.mutedNotifier.value = true;
    addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
  });

  testWidgets(
      'CampusWeeklyRoutineIntroCard shows Spark & Combo quick guide only on week 1',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapApp(
      Scaffold(
        body: CampusWeeklyRoutineIntroCard(
          week: 1,
          courseCodes: 'MATH105 · CS101',
          onEnter: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('weekly-routine-spark-intro')),
      findsOneWidget,
    );
    expect(find.textContaining('Spark'), findsWidgets);
    expect(find.textContaining('Combo'), findsWidgets);
    expect(find.textContaining('3 层与 6 层自动触发里程碑奖励'), findsOneWidget);
    expect(find.textContaining('Cash Out'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrapApp(
      Scaffold(
        body: CampusWeeklyRoutineIntroCard(
          week: 2,
          courseCodes: 'MATH105 · CS101',
          onEnter: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('weekly-routine-spark-intro')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Week 1 dashboard shows Spark intro banner, opens details, and dismisses cleanly',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final run = _dashboardRun(week: 1, actionSlot: 0);
    await tester.pumpWidget(_wrapApp(
      CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final banner = find.byKey(const ValueKey('campus-spark-intro-banner'));
    final heading = find.byKey(const ValueKey('campus-activity-heading'));
    expect(banner, findsOneWidget);
    expect(heading, findsOneWidget);
    expect(
      tester.getRect(banner).bottom,
      lessThanOrEqualTo(tester.getRect(heading).top + 1),
    );

    final detailsButton =
        find.byKey(const ValueKey('campus-spark-intro-details'));
    await tester.ensureVisible(detailsButton);
    await tester.tap(detailsButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.byKey(const ValueKey('campus-spark-help-dialog')),
      findsOneWidget,
    );

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      find.byKey(const ValueKey('campus-spark-help-dialog')),
      findsNothing,
    );

    final dismissButton =
        find.byKey(const ValueKey('campus-spark-intro-dismiss'));
    await tester.ensureVisible(dismissButton);
    await tester.tap(dismissButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(banner, findsNothing);
    expect(run.roguelikeCounters['sparkIntroSeen'], 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Spark intro banner is hidden on week 2 or after any action in week 1',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final week2Run = _dashboardRun(week: 2, actionSlot: 0);
    await tester.pumpWidget(_wrapApp(
      CampusRoguelikeDashboard(
        run: week2Run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('en'),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey('campus-spark-intro-banner')),
      findsNothing,
    );

    final actedWeek1Run = _dashboardRun(week: 1, actionSlot: 1);
    await tester.pumpWidget(_wrapApp(
      CampusRoguelikeDashboard(
        run: actedWeek1Run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('en'),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey('campus-spark-intro-banner')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
