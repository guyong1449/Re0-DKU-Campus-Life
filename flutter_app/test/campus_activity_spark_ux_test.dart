import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: child,
      ),
    );

void main() {
  testWidgets(
      'Activities orders special, Food / Rest, academics and HUD owns Spark help',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final semantics = tester.ensureSemantics();
    final run = CampusRun.fresh(71)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;

    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('campus-task-spark-help')), findsNothing);
    expect(find.byKey(const ValueKey('campus-inspiration-rate')), findsNothing);
    final spark = find.byKey(const ValueKey('campus-spark-stat'));
    expect(spark, findsOneWidget);
    expect(tester.getSemantics(spark).hasFlag(SemanticsFlag.isButton), isTrue);
    expect(tester.getSemantics(spark).label, contains('查看火花规则'));
    semantics.dispose();

    await tester.tap(spark);
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('campus-spark-help-dialog')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-spark-help-lead')), findsOneWidget);
    final chance = tester.widget<Text>(
      find.byKey(const ValueKey('campus-spark-help-chance')),
    );
    expect(chance.data, contains('基础 ${(CampusSparkAndTaskBalance.baseInspirationChance * 100).round()}%'));
    expect(find.textContaining('保底 1 件道具'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();

    final scrollable = find
        .descendant(
          of: find.byKey(const ValueKey('campus-daily-page')),
          matching: find.byType(Scrollable),
        )
        .first;
    Future<double> contentY(Finder finder) async {
      await tester.scrollUntilVisible(finder, 120, scrollable: scrollable);
      await tester.pumpAndSettle();
      final offset = tester.state<ScrollableState>(scrollable).position.pixels;
      return offset + tester.getTopLeft(finder).dy;
    }

    final activitiesY =
        await contentY(find.byKey(const ValueKey('campus-activity-heading')));
    final specialY = await contentY(
        find.byKey(const ValueKey('campus-weekly-special-section')));
    final recoveryY =
        await contentY(find.byKey(const ValueKey('campus-recovery-panel')));
    final academicsTab =
        find.byKey(const ValueKey('activity-area-tab-research-academic'));
    await contentY(academicsTab);
    await tester.tap(academicsTab);
    await tester.pumpAndSettle();
    final academicsY = await contentY(
        find.byKey(const ValueKey('campus-action-group-research-academic')));
    expect(activitiesY, lessThan(specialY));
    expect(specialY, lessThan(recoveryY));
    expect(recoveryY, closeTo(academicsY, 1));

    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    final energyGuide =
        find.byKey(const ValueKey('campus-energy-guide-toggle'));
    await tester.ensureVisible(energyGuide);
    await tester.tap(energyGuide.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('精力 / 火花小贴士'), findsOneWidget);
    expect(find.textContaining('近期任务 / 早休 / 连续未触发'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
