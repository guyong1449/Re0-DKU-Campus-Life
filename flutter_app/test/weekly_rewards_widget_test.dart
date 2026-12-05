import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_rewards.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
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

CampusRun _runWithAcademicRewards() {
  final run = CampusRun.fresh(71)
    ..majorId = 'amcs'
    ..enrolledCourseIds = ['MATH105', 'CS101']
    ..academic = 74
    ..energy = 60;
  initializeWeeklyRewardTracking(run);
  run.academic = 75;
  settleWeeklyRewards(GameSave(), run);
  run.roguelikeCounters['weekendShopPromptPending'] = 1;
  return run;
}

void main() {
  testWidgets('weekly achievement dialog appears before the weekend shop',
      (tester) async {
    final run = _runWithAcademicRewards();
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
      onWeekendShopPromptSeen: () async {
        run.roguelikeCounters.remove('weekendShopPromptPending');
        acknowledgeWeeklyRewards(run);
        return true;
      },
    )));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('weekly-rewards-dialog')), findsOneWidget);
    expect(find.text('本周解锁成就'), findsOneWidget);
    expect(find.text('学海常青'), findsOneWidget);
    expect(find.text('Lv.1'), findsOneWidget);
    expect(find.text('学业突破 75 分！'), findsOneWidget);
    expect(find.byKey(const ValueKey('weekend-shop-prompt')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('weekly-rewards-continue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('weekly-rewards-dialog')), findsNothing);
    expect(find.byKey(const ValueKey('weekend-shop-prompt')), findsOneWidget);
  });

  testWidgets('a week without rewards goes straight to the weekend shop',
      (tester) async {
    final run = CampusRun.fresh(72)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['weekendShopPromptPending'] = 1;

    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('weekly-rewards-dialog')), findsNothing);
    expect(find.byKey(const ValueKey('weekend-shop-prompt')), findsOneWidget);
  });

  testWidgets('English weekly rewards dialog contains no Chinese text',
      (tester) async {
    final run = CampusRun.fresh(73)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..tech = 74
      ..energy = 60;
    initializeWeeklyRewardTracking(run);
    run.tech = 75;
    settleWeeklyRewards(GameSave(), run);
    run.roguelikeCounters['weekendShopPromptPending'] = 1;

    await tester.pumpWidget(_app(
      CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('en'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Achievements unlocked this week'), findsOneWidget);
    expect(find.text('Tech hit 75!'), findsOneWidget);
    final dialog = find.byKey(const ValueKey('weekly-rewards-dialog'));
    final texts = find.descendant(of: dialog, matching: find.byType(Text));
    for (final element in texts.evaluate()) {
      final text = element.widget as Text;
      final value = text.data ?? text.textSpan?.toPlainText() ?? '';
      expect(value, isNot(matches(RegExp(r'[\u3400-\u9fff]'))));
    }
  });
}
