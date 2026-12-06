import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_rewards.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _strip = ValueKey('weekly-rewards-strip');
const _welcome = ValueKey('campus-next-week-strip');
const _nav = ValueKey('campus-play-navigation');
const _fade = ValueKey('campus-notice-fade');
const _shop = ValueKey('shop-page');

Widget _app(
  CampusRun run, {
  bool chinese = true,
  bool reduce = false,
  Future<bool> Function()? acknowledge,
}) =>
    MaterialApp(
      theme: appTheme,
      locale: Locale(chinese ? 'zh' : 'en'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: reduce,
        ),
        child: child!,
      ),
      home: CampusRoguelikeDashboard(
        run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
        onWeekendShopPromptSeen: acknowledge,
      ),
    );

CampusRun _pending({bool academic = false, bool tech = false}) {
  final run = CampusRun.fresh(71)
    ..majorId = 'amcs'
    ..enrolledCourseIds = ['MATH105', 'CS101']
    ..academic = 74
    ..tech = 74
    ..energy = 60
    ..totalWeekPlayed = 2;
  final save = GameSave()
    ..campusAchievementState = {
      'unlockedLevels': {'money_maker': 1, 'code_sleepless': 1},
    };
  initializeWeeklyRewardTracking(run);
  if (academic) run.academic = 75;
  if (tech) run.tech = 75;
  settleWeeklyRewards(save, run);
  run.roguelikeCounters['weekendShopPromptPending'] = 1;
  return run;
}

int _tab(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byKey(_nav)).selectedIndex;

Finder _destination(CampusTab tab) => find
    .descendant(
      of: find.byKey(_nav),
      matching: find.byType(NavigationDestination),
    )
    .at(tab.index);

void main() {
  testWidgets('accented compact reward strips auto-open Shop',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = _pending(academic: true);
    await tester.pumpWidget(_app(run));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 360));

    final strip = find.byKey(_strip);
    expect(strip, findsOneWidget);
    expect(
      find.descendant(of: strip, matching: find.byIcon(Icons.school_rounded)),
      findsOneWidget,
    );
    expect(
        find.descendant(
            of: strip, matching: find.byIcon(Icons.trending_up_rounded)),
        findsOneWidget);
    expect(
        find.descendant(
            of: strip, matching: find.textContaining(RegExp(r'\b75\b'))),
        findsOneWidget);
    expect(
        find.descendant(of: strip, matching: find.textContaining('学业火花率 +2%')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-celebration-confetti')),
        findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.descendant(of: strip, matching: find.byType(DecoratedBox)),
        findsWidgets);
    expect(find.descendant(of: strip, matching: find.textContaining('累计')),
        findsNothing);
    expect(
      tester.widget<FadeTransition>(find.byKey(_fade)).opacity.value,
      1,
    );
    expect(_tab(tester), 0);
    expect(tester.takeException(), isNull);

    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byKey(_strip), findsNothing);
    expect(_tab(tester), 2);
    expect(find.byKey(_shop), findsOneWidget);
    expect(run.roguelikeCounters['weekendShopPromptPending'], isNull);
    expect(pendingWeeklyAchievementUnlocks(run), isEmpty);
  });

  testWidgets('no rewards auto-open Shop and first Campus return animates week',
      (tester) async {
    final run = _pending();
    await tester.pumpWidget(_app(run, chinese: false));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byKey(_strip), findsNothing);
    expect(_tab(tester), 2);
    expect(find.byKey(_welcome), findsNothing);

    await tester.tap(_destination(CampusTab.campus));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_tab(tester), 0);
    expect(find.byKey(_welcome), findsOneWidget);
    final weekNumber = RegExp('\\b${run.totalWeekPlayed}\\b');
    expect(
      find.descendant(
        of: find.byKey(_welcome),
        matching: find.textContaining(weekNumber),
      ),
      findsOneWidget,
    );
    expect(find.byKey(_fade), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(_welcome), findsNothing);
    await tester.tap(_destination(CampusTab.shop));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.tap(_destination(CampusTab.campus));
    await tester.pump();
    expect(find.byKey(_welcome), findsNothing);
  });

  testWidgets('English strips wrap and reduced motion shows plain static text',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester
        .pumpWidget(_app(_pending(tech: true), chinese: false, reduce: true));
    await tester.pump();
    final strip = find.byKey(_strip);
    expect(strip, findsOneWidget);
    expect(
        find.descendant(
            of: strip, matching: find.byIcon(Icons.trending_up_rounded)),
        findsOneWidget);
    expect(
        find.descendant(
            of: strip, matching: find.textContaining(RegExp(r'\b75\b'))),
        findsWidgets);
    expect(find.byKey(_fade), findsNothing);
    for (final node
        in find.descendant(of: strip, matching: find.byType(Text)).evaluate()) {
      final text = node.widget as Text;
      expect(text.data, isNot(matches(RegExp(r'[\u3400-\u9fff]'))));
      expect(text.maxLines, isNull);
    }
    expect(tester.takeException(), isNull);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(_tab(tester), 2);
  });

  testWidgets('failed save does not move the player or discard pending rewards',
      (tester) async {
    final run = _pending();
    var attempted = 0;
    await tester.pumpWidget(_app(run, acknowledge: () async {
      attempted++;
      return false;
    }));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(attempted, 1);
    expect(_tab(tester), 0);
    expect(run.roguelikeCounters['weekendShopPromptPending'], 1);
  });
}
