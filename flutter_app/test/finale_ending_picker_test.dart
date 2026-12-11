import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_ending_page.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_scene.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

GameCatalog _emptyCatalog() => GameCatalog('{"courses":[]}', '[]');

Widget _wrap(
  Widget child, {
  Locale locale = const Locale('zh'),
  double textScale = 1.0,
}) =>
    MaterialApp(
      theme: appTheme,
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, home) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: home!,
      ),
      home: child,
    );

void main() {
  test('selectableEndings preserves stable order across primary switches', () {
    final run = CampusRun(701)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = CampusEndingBalance.academicPeakFull
      ..tech = CampusEndingBalance.techPeakFull
      ..social = 110
      ..memories.add('roguelike:lab')
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 3),
        'advent': IfRouteProgress(stage: 3),
      }
      ..enteredIfRouteIds = ['pride', 'advent']
      ..enteredIfRouteId = 'advent';

    final before = evaluateCompositeRoguelikeEnding(run);
    final initialOrder = before.selectableEndings.map((e) => e.id).toList();
    expect(
      initialOrder,
      containsAll(
          ['advent', 'if_pride', 'this_war_of_mine', 'dream_within_dream']),
    );

    run.primaryEndingOverrideId = 'this_war_of_mine';
    final after = evaluateCompositeRoguelikeEnding(run);
    expect(after.primaryEnding.id, 'this_war_of_mine');
    expect(after.selectableEndings.map((e) => e.id).toList(), initialOrder);
  });

  testWidgets(
      'finale gallery expands italicized copy + trigger on first tap and enters settlement on second tap without top picker',
      (tester) async {
    final catalog = _emptyCatalog();
    final run = CampusRun(702)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = CampusEndingBalance.academicPeakFull
      ..tech = CampusEndingBalance.techPeakFull
      ..social = 110
      ..memories.add('roguelike:lab')
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 3),
        'advent': IfRouteProgress(stage: 3),
      }
      ..enteredIfRouteIds = ['pride', 'advent']
      ..enteredIfRouteId = 'advent';

    var committed = run;
    final actions = <(String, String)>[];
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => CampusRoguelikeDashboard(
            run: committed,
            appearance: const CampusAppearance(),
            catalog: catalog,
            onAction: (_, {choice, settlement}) async => true,
            onHome: () {},
            onShopAction: (action, itemId) async {
              actions.add((action, itemId));
              setState(() => committed = CampusRun.fromJson(run.toJson())
                ..primaryEndingOverrideId = itemId);
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // Top ending switcher bar is removed; bottom footer keeps the sprite animation.
    expect(find.byKey(const ValueKey('campus-finale-ending-picker')),
        findsNothing);
    expect(find.text('当前查看'), findsNothing);
    expect(find.text('Viewing'), findsNothing);

    final strip = find.byKey(const ValueKey('ending-strip-this_war_of_mine'));
    await tester.scrollUntilVisible(
      strip,
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('campus-finale-report-scroll')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // First tap expands italicized copy and trigger condition without Enter button.
    await tester.tap(strip);
    await tester.pump(const Duration(milliseconds: 150));
    expect(actions, isEmpty);
    expect(
      find.byKey(const ValueKey('ending-strip-open-this_war_of_mine')),
      findsNothing,
    );
    final copyFinder =
        find.byKey(const ValueKey('ending-strip-copy-this_war_of_mine'));
    expect(copyFinder, findsOneWidget);
    expect(tester.widget<Text>(copyFinder).style?.fontStyle, FontStyle.italic);
    expect(
      find.byKey(const ValueKey('ending-strip-trigger-this_war_of_mine')),
      findsOneWidget,
    );

    // Second tap enters settlement for that ending.
    await tester.tap(strip);
    await tester.pump(const Duration(milliseconds: 300));
    expect(committed.primaryEndingOverrideId, 'this_war_of_mine');
    expect(actions, [('roguelikeSelectPrimaryEnding', 'this_war_of_mine')]);

    // Footer keeps the chibi walk sprite animation.
    final footerSprite =
        find.byKey(const ValueKey('career-report-footer-sprite'));
    await tester.scrollUntilVisible(
      footerSprite,
      300,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('campus-finale-report-scroll')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(footerSprite, findsOneWidget);
  });

  testWidgets('finale screen hides ending picker when only one ending triggers',
      (tester) async {
    final catalog = _emptyCatalog();
    final run = CampusRun(703)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = 140
      ..tech = 80
      ..social = 80;

    await tester.pumpWidget(
      _wrap(
        CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          catalog: catalog,
          onAction: (_, {choice, settlement}) async => true,
          onHome: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('campus-finale-ending-picker')),
        findsNothing);
  });

  for (final locale in const [Locale('zh'), Locale('en')]) {
    testWidgets(
      'ending preview page switches endings via two-tap gallery strip at 360dp 1.3x (${locale.languageCode})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final catalog = _emptyCatalog();
        final run = CampusRun(704)
          ..studentName = '结局-不可解'
          ..totalWeekPlayed = 24
          ..phase = CampusPhase.finale
          ..enrolledCourseIds = ['CS101']
          ..roguelikeCounters['playSeconds'] = 6527;

        await tester.pumpWidget(
          _wrap(
            CampusEndingPreviewPage(
              run: run,
              appearance: const CampusAppearance(),
              catalog: catalog,
              initialEndingId: 'this_war_of_mine',
              unlockedEndingIds: const {
                'meeting_you',
                'this_war_of_mine',
                'dream_within_dream',
                'if_pride',
              },
            ),
            locale: locale,
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text(
              locale.languageCode == 'zh' ? '结局档案' : 'Ending Archive',
            ),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('campus-ending-preview-back')),
            findsNothing);
        expect(
            find.byKey(const ValueKey('campus-export-card')), findsOneWidget);
        expect(
            find.byKey(const ValueKey('campus-export-full')), findsOneWidget);
        expect(find.text('当前查看'), findsNothing);
        expect(find.text('Viewing'), findsNothing);

        final warEnding = r101EndingFor('this_war_of_mine', run);
        final quoteText = locale.languageCode == 'zh'
            ? warEnding.posterQuoteZh
            : warEnding.posterQuoteEn;
        final quoteWidget = tester.widget<Text>(find.text(quoteText).first);
        expect(quoteWidget.style?.fontStyle, FontStyle.italic);
        final report = find.byType(CampusCareerReport);
        expect(find.descendant(of: report, matching: find.text(quoteText)),
            findsOneWidget);
        expect(tester.widget<CampusCareerReport>(report).previewEndingId,
            'this_war_of_mine');

        final ifPrideStrip =
            find.byKey(const ValueKey('ending-strip-if_pride'));
        await tester.scrollUntilVisible(
          ifPrideStrip,
          300,
          scrollable: find.descendant(
            of: find.byKey(const ValueKey('campus-ending-preview-scroll')),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(ifPrideStrip);
        await tester.pump(const Duration(milliseconds: 150));
        expect(
          find.byKey(const ValueKey('ending-strip-copy-if_pride')),
          findsOneWidget,
        );
        final ifPrideTitle = find
            .descendant(of: ifPrideStrip, matching: find.byType(Text))
            .first;
        await tester.ensureVisible(ifPrideTitle);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(ifPrideTitle);
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);

        final prideEnding = r101EndingFor('if_pride', run);
        final prideQuoteText = locale.languageCode == 'zh'
            ? prideEnding.posterQuoteZh
            : prideEnding.posterQuoteEn;
        final prideQuoteWidget =
            tester.widget<Text>(find.text(prideQuoteText).first);
        expect(prideQuoteWidget.style?.fontStyle, FontStyle.italic);
        expect(prideQuoteWidget.style?.color, quoteWidget.style?.color);
        final ifNodeBadge = tester.widget<Text>(
          find.text(locale.languageCode == 'zh' ? 'IF 节点' : 'IF Node'),
        );
        expect(ifNodeBadge.style?.color, ifRouteInk);
        expect(find.descendant(of: report, matching: find.text(prideQuoteText)),
            findsOneWidget);
        expect(tester.widget<CampusCareerReport>(report).previewEndingId,
            'if_pride');
        expect(
            tester
                .widget<CampusEndingScene>(find.byType(CampusEndingScene).first)
                .endingId,
            'if_pride');
        expect(tester.getTopLeft(report).dy, lessThan(140));
      },
    );
  }
}
