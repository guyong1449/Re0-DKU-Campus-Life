import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_bonuses.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_outcome_settlement.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_settlement_view_data.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in const [Locale('en'), Locale('zh')]) {
    testWidgets('class notes use the translucent academic colors in $locale',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const notes = WeeklyClassBuff.notes;
      final run = CampusRun.fresh(42, campaignWeeks: 24)
        ..roguelikeCounters[notes.key] = notes.uses;
      final label = notes.label(run);

      await tester.pumpWidget(MaterialApp(
        theme: appTheme,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: CampusDialogueOutcomeSettlement(
              contact: null,
              run: run,
              settlement: CampusDialogueSettlement(
                statChanges: const {'academic': 1},
                weeklyClassBuff: label,
                weeklyClassBuffKind: notes,
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      final buff = find.byKey(const ValueKey('weekly-class-settlement-buff'));
      final academicDelta =
          find.byKey(const ValueKey('dialogue-delta-academic'));
      BoxDecoration decorationFor(Finder tag) => tester
          .widget<DecoratedBox>(
              find.descendant(of: tag, matching: find.byType(DecoratedBox)))
          .decoration as BoxDecoration;

      final decoration = decorationFor(buff);
      expect(decoration, decorationFor(academicDelta));
      expect(decoration.color, academicMist.withValues(alpha: .85));
      expect(
          decoration.border, Border.all(color: seafoam.withValues(alpha: .38)));
      expect(
        find.descendant(
          of: buff,
          matching: find.byIcon(CampusStatMark.academic.icon),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: buff,
          matching: find.byIcon(CampusActionMark.research.icon),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: buff,
          matching: find.text(
            locale.languageCode == 'zh'
                ? '学业/科研 +15% ×${notes.uses}'
                : 'Study/Research +15% ×${notes.uses}',
          ),
        ),
        findsOneWidget,
      );
      final tooltip = tester.widget<Tooltip>(
        find.descendant(of: buff, matching: find.byType(Tooltip)),
      );
      expect(tooltip.message, locale.languageCode == 'zh' ? label.$2 : label.$1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('CampusScopeBadge centralizes icons across class buffs and bonuses',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CampusWeeklyClassBuffView(
              key: ValueKey('buff-notes'),
              buff: WeeklyClassBuff.notes,
              remaining: 2,
              color: seafoam,
            ),
            CampusWeeklyClassBuffView(
              key: ValueKey('buff-practice'),
              buff: WeeklyClassBuff.practice,
              color: seafoam,
            ),
            CampusWeeklyClassBuffView(
              key: ValueKey('buff-ask'),
              buff: WeeklyClassBuff.ask,
              color: seafoam,
            ),
            CampusAchievementBonusView(
              key: ValueKey('bonus-academic-spark'),
              kind: AchievementBonusKind.academicSpark,
              points: 4,
              color: sparkAccent,
            ),
          ],
        ),
      ),
    ));

    final notesFinder = find.byKey(const ValueKey('buff-notes'));
    expect(
      find.descendant(
          of: notesFinder, matching: find.byIcon(CampusStatMark.academic.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: notesFinder,
          matching: find.byIcon(CampusActionMark.research.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: notesFinder, matching: find.text('学业/科研 +15% ×2')),
      findsOneWidget,
    );

    final practiceFinder = find.byKey(const ValueKey('buff-practice'));
    expect(
      find.descendant(
          of: practiceFinder,
          matching: find.byIcon(CampusActionMark.research.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: practiceFinder, matching: find.text('科研')),
      findsOneWidget,
    );

    final askFinder = find.byKey(const ValueKey('buff-ask'));
    expect(
      find.descendant(
          of: askFinder, matching: find.byIcon(CampusStatMark.academic.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: askFinder, matching: find.byIcon(CampusActionMark.research.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: askFinder, matching: find.text('学业/科研')),
      findsOneWidget,
    );

    final academicSparkFinder =
        find.byKey(const ValueKey('bonus-academic-spark'));
    expect(
      find.descendant(
          of: academicSparkFinder,
          matching: find.byIcon(CampusStatMark.academic.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: academicSparkFinder, matching: find.text('学业')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'settlement spark, affinity, and weekly buff tags share CampusTagStyle.stat',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const skipWork = WeeklyClassBuff.skipWork;
    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..roguelikeCounters[skipWork.key] = skipWork.uses;

    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: CampusDialogueOutcomeSettlement(
            contact: null,
            run: run,
            settlement: CampusDialogueSettlement(
              statChanges: const {'money': 120},
              spark: '1.5',
              contactAffinity: const [(('Lin Qing', '林清'), 4)],
              weeklyClassBuff: skipWork.label(run),
              weeklyClassBuffKind: skipWork,
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    BoxDecoration decorationFor(Finder tag) => tester
        .widget<DecoratedBox>(
            find.descendant(of: tag, matching: find.byType(DecoratedBox)))
        .decoration as BoxDecoration;

    expect(
      decorationFor(find.byKey(const ValueKey('campus-inspired-result'))),
      CampusTagStyle.stat('spark').decoration(),
    );
    expect(
      decorationFor(find.byKey(const ValueKey('campus-event-affinity'))),
      CampusTagStyle.stat('affinity').decoration(),
    );
    expect(
      decorationFor(find.byKey(const ValueKey('weekly-class-settlement-buff'))),
      CampusTagStyle.stat('money').decoration(),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('weeklyClassBuff without weeklyClassBuffKind fails fast',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: SingleChildScrollView(
          child: CampusDialogueOutcomeSettlement(
            contact: null,
            run: run,
            settlement: const CampusDialogueSettlement(
              weeklyClassBuff: ('Missing kind', '缺少类型'),
            ),
          ),
        ),
      ),
    ));

    expect(tester.takeException(), isA<StateError>());
  });
}
