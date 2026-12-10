import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_choice_widgets.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_gallery.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {bool chinese = true}) => MaterialApp(
      theme: appTheme,
      locale: Locale(chinese ? 'zh' : 'en'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

CampusRun _baseRun() => CampusRun.fresh(42, campaignWeeks: 7)
  ..academic = 40
  ..tech = 30
  ..social = 50
  ..energy = 20
  ..money = 100;

DialogueScene _baseScene() => DialogueScene(
      sceneId: 'test_scene',
      contactId: 'roommate',
      speakerNameZh: '社团朋友',
      speakerNameEn: 'Club Friend',
      expressionTag: 'smile',
      linesZh: const ['测试对话'],
      linesEn: const ['Test dialogue'],
    );

void main() {
  testWidgets(
      'locked stat threshold pills reuse CampusStatMark icons for all stats (zh)',
      (tester) async {
    final run = _baseRun();
    final scene = _baseScene();
    final cases = <(String stat, int requiredVal, String expectedLabel)>[
      ('social', 55, '人际 50/55'),
      ('tech', 55, '技能 30/55'),
      ('academic', 60, '学业 40/60'),
      ('affinity', 3, '好感 0/3'),
      ('energy', 35, '精力 20/35'),
      ('money', 250, '资金 100/250'),
    ];

    final choices = [
      for (final (stat, req, _) in cases)
        DialogueChoice(
          choiceId: 'lock_$stat',
          labelZh: '需要 $stat',
          labelEn: 'Needs $stat',
          requiredStats: {stat: req},
          requiredContactId: stat == 'affinity' ? 'roommate' : null,
          resultTextZh: '结果',
          resultTextEn: 'Result',
        ),
    ];

    await tester.pumpWidget(_wrap(Column(
      children: [
        for (final choice in choices)
          CampusDialogueChoiceButton(
            scene: scene,
            choice: choice,
            run: run,
            preview: CampusStatPreviewEngine.previewChoice(
              run,
              scene,
              choice,
              actorContactId: scene.contactId,
            ),
            actorContactId: scene.contactId,
            chance: null,
            onPressed: () {},
          ),
      ],
    )));

    for (final (stat, req, expectedLabel) in cases) {
      final pill = find.byKey(ValueKey('campus-choice-req-lock_$stat-$stat'));
      expect(pill, findsOneWidget);

      final mark = CampusStatMark.forKey(stat)!;
      expect(
        find.descendant(of: pill, matching: find.byIcon(Icons.lock_rounded)),
        findsOneWidget,
      );
      final statIconFinder =
          find.descendant(of: pill, matching: find.byIcon(mark.icon));
      expect(statIconFinder, findsOneWidget);
      expect(tester.widget<Icon>(statIconFinder).color, lockedMetaInk);

      final current = switch (stat) {
        'social' => 50,
        'tech' => 30,
        'academic' => 40,
        'affinity' => 0,
        'energy' => 20,
        'money' => 100,
        _ => 0,
      };
      expect(
        find.descendant(of: pill, matching: find.text('$current/$req')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: pill, matching: find.textContaining(mark.zh)),
        findsNothing,
      );

      final tooltip = tester.widget<Tooltip>(
        find.descendant(of: pill, matching: find.byType(Tooltip)),
      );
      expect(tooltip.message, expectedLabel);

      final semantics = tester.widget<Semantics>(
        find.descendant(
          of: pill,
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == expectedLabel,
          ),
        ),
      );
      expect(semantics.excludeSemantics, isTrue);
    }
  });

  testWidgets(
      'risk chance pills reuse CampusStatMark icons with accessible labels (zh & en)',
      (tester) async {
    final run = _baseRun();
    final scene = _baseScene();
    final cases = <(String stat, double chance, String zhLabel, String enLabel)>[
      ('tech', 0.31, '技能胜率 31%', 'Skill success chance 31%'),
      ('social', 0.64, '人际胜率 64%', 'Social success chance 64%'),
      ('academic', 0.82, '学业胜率 82%', 'Academic success chance 82%'),
    ];

    for (final chinese in [true, false]) {
      await tester.pumpWidget(_wrap(
        Column(
          children: [
            for (final (stat, chance, _, _) in cases)
              Builder(builder: (context) {
                final riskChoice = DialogueChoice(
                  choiceId: 'risk_$stat',
                  labelZh: '风险 $stat',
                  labelEn: 'Risk $stat',
                  riskStat: stat,
                  riskBaseChance: chance,
                  resultTextZh: '成功',
                  resultTextEn: 'Success',
                );
                return CampusDialogueChoiceButton(
                  scene: scene,
                  choice: riskChoice,
                  run: run,
                  preview: CampusStatPreviewEngine.previewChoice(
                    run,
                    scene,
                    riskChoice,
                    actorContactId: scene.contactId,
                  ),
                  actorContactId: scene.contactId,
                  chance: chance,
                  onPressed: () {},
                );
              }),
          ],
        ),
        chinese: chinese,
      ));

      for (final (stat, chance, zhLabel, enLabel) in cases) {
        final pill = find.byKey(ValueKey('dialogue-risk-hint-risk_$stat'));
        expect(pill, findsOneWidget);

        final mark = CampusStatMark.forKey(stat)!;
        final percent = '${(chance * 100).round()}%';
        final expectedLabel = chinese ? zhLabel : enLabel;

        expect(
          find.descendant(
              of: pill, matching: find.byIcon(Icons.casino_outlined)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: pill, matching: find.byIcon(mark.icon)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: pill, matching: find.text('· $percent')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: pill,
            matching: find.textContaining(chinese ? mark.zh : mark.en),
          ),
          findsNothing,
        );

        final tooltip = tester.widget<Tooltip>(
          find.descendant(of: pill, matching: find.byType(Tooltip)),
        );
        expect(tooltip.message, expectedLabel);

        final semantics = tester.widget<Semantics>(
          find.descendant(
            of: pill,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.label == expectedLabel,
            ),
          ),
        );
        expect(semantics.excludeSemantics, isTrue);
      }
    }
  });

  testWidgets('CampusEndingGallery renders CampusStatMark icons for stat thresholds',
      (tester) async {
    final run = _baseRun();
    await tester.pumpWidget(_wrap(CampusEndingGallery(
      run: run,
      showFeaturedHeader: false,
    )));

    final gallery = find.byKey(const ValueKey('ending-gallery'));
    expect(gallery, findsOneWidget);
    expect(
      find.descendant(
          of: gallery, matching: find.byIcon(CampusStatMark.academic.icon)),
      findsWidgets,
    );
    expect(
      find.descendant(
          of: gallery, matching: find.byIcon(CampusStatMark.tech.icon)),
      findsWidgets,
    );
    expect(
      find.descendant(
          of: gallery, matching: find.byIcon(CampusStatMark.social.icon)),
      findsWidgets,
    );
    expect(
      find.descendant(
          of: gallery, matching: find.byIcon(CampusStatMark.money.icon)),
      findsWidgets,
    );
    expect(
      find.descendant(
          of: gallery, matching: find.byIcon(CampusStatMark.affinity.icon)),
      findsWidgets,
    );
  });

  testWidgets(
      'CampusEndingGallery uses star icons for regular endings, omits unlocked label, and restores CampusTitle serif headings',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final chinese in [true, false]) {
      final run = _baseRun()..academic = 160;
      await tester.pumpWidget(_wrap(
        CampusEndingGallery(
          run: run,
          showFeaturedHeader: false,
          unlockedEndingIds: const {'this_war_of_mine', 'if_pride'},
        ),
        chinese: chinese,
      ));

      final gallery = find.byKey(const ValueKey('ending-gallery'));
      expect(gallery, findsOneWidget);

      // Regular endings use star icons (unlocked: star_rounded, qualified: star_outline_rounded), never checkmarks.
      expect(
        find.descendant(of: gallery, matching: find.byIcon(Icons.star_rounded)),
        findsOneWidget,
      );
      expect(
        find.descendant(
            of: gallery, matching: find.byIcon(Icons.check_circle_rounded)),
        findsNothing,
      );
      expect(
        find.descendant(
            of: gallery,
            matching: find.byIcon(Icons.check_circle_outline_rounded)),
        findsNothing,
      );

      // Unlocked label text is removed in both zh and en.
      expect(
        find.descendant(of: gallery, matching: find.text('已解锁')),
        findsNothing,
      );
      expect(
        find.descendant(of: gallery, matching: find.text('Unlocked')),
        findsNothing,
      );

      // Section header and ending titles restore the bundled CampusTitle Songti font (w900).
      final headerFinder = find.descendant(
        of: gallery,
        matching: find.textContaining(chinese ? '常规结局' : 'Regular endings'),
      );
      expect(headerFinder, findsOneWidget);
      final headerStyle = tester.widget<Text>(headerFinder).style!;
      expect(headerStyle.fontFamily, 'CampusTitle');
      expect(headerStyle.fontWeight, FontWeight.w900);

      final strip = find.byKey(const ValueKey('ending-strip-this_war_of_mine'));
      expect(strip, findsOneWidget);
      final titleFinder = find.descendant(
        of: strip,
        matching: find.text(chinese ? '这是我的战争' : 'This War of Mine'),
      );
      expect(titleFinder, findsAtLeastNWidgets(1));
      final titleStyle = tester.widget<Text>(titleFinder.first).style!;
      expect(titleStyle.fontFamily, 'CampusTitle');
      expect(titleStyle.fontWeight, FontWeight.w900);
    }
  });
}
