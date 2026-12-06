import 'package:dku_amcs_os_simulator/domain/engine/campus_achievement_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_achievement_items_page.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _mobileApp(
  Widget child, {
  Locale locale = const Locale('zh'),
  double textScale = 1,
}) =>
    MaterialApp(
      theme: appTheme,
      locale: locale,
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 800),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: child,
      ),
    );

String _visibleText(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '')
    .where((text) => text.isNotEmpty)
    .join('\n');

void _expectNoHan(WidgetTester tester) {
  final text = _visibleText(tester);
  expect(RegExp(r'[\u3400-\u9fff]').hasMatch(text), isFalse, reason: text);
}

void main() {
  testWidgets(
      '360dp campus wraps actions and uses the same collection for the quick bag',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(41)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..ownedItemIds = [
        'noise_cancelling_headphones',
        'magnetic_power_bank',
        'retro_ccd_camera',
      ]
      ..equippedItemIds = [
        'noise_cancelling_headphones',
        'magnetic_power_bank',
        'retro_ccd_camera',
      ];

    await tester.pumpWidget(_mobileApp(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('campus-avatar-status-summary')))
          .height,
      greaterThan(90),
    );
    expect(find.byKey(const ValueKey('campus-event-actions')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-daily-action-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-money-stat')), findsOneWidget);
    for (final id in ['class', 'research', 'social', 'work', 'rest']) {
      final action = find.byKey(ValueKey('weekly-action-card-$id'));
      await tester.scrollUntilVisible(action, 180,
          scrollable: find
              .descendant(
                  of: find.byKey(const ValueKey('campus-daily-page')),
                  matching: find.byType(Scrollable))
              .first);
      await tester.pumpAndSettle();
      expect(action.hitTestable(), findsOneWidget);
    }
    final eventsTop = tester
        .getTopLeft(find.byKey(const ValueKey('campus-event-actions')))
        .dy;
    final actionsTop = tester
        .getTopLeft(find.byKey(const ValueKey('campus-daily-action-grid')))
        .dy;
    expect(eventsTop, lessThan(actionsTop));

    await tester.tap(find.byKey(const ValueKey('campus-inventory-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('collection-items-page')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('achievement-item-slot-0')), findsOneWidget);
    expect(find.text('背包消耗品'), findsOneWidget);
  });

  testWidgets('collection has four stable English sections without Han leakage',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(43)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];

    await tester.pumpWidget(_mobileApp(
      CampusAchievementItemsPage(
        run: run,
        achievementState: AchievementState(),
        showNetwork: true,
        showEndings: true,
      ),
      locale: const Locale('en'),
      textScale: 1.3,
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in ['Items', 'People', 'Badges', 'Endings']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('collection-items-page')), findsOneWidget);
    _expectNoHan(tester);

    for (final section in ['people', 'badges', 'endings']) {
      await tester.tap(find.byKey(ValueKey('collection-section-$section')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('collection-$section-page')), findsOneWidget);
      _expectNoHan(tester);
    }
  });

  testWidgets('risk peek stays beside its choice and refreshes in place',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(47)
      ..tech = 50
      ..energy = 50
      ..consumables['printing_voucher'] = 1;
    final choice = DialogueChoice(
      choiceId: 'mobile-risk',
      labelZh: '冒险推进',
      labelEn: 'Risky push',
      statDeltas: const {'tech': 3},
      riskStat: 'tech',
      riskBaseChance: .50,
      resultTextZh: '成功了。',
      resultTextEn: 'It works.',
    );
    final scene = DialogueScene(
      sceneId: 'mobile-risk-scene',
      speakerNameZh: '项目搭档',
      speakerNameEn: 'Project partner',
      expressionTag: 'risk',
      linesZh: const ['要不要趁现在试一次？'],
      linesEn: const ['Try it while the timing is right?'],
      choices: [choice],
    );

    await tester.pumpWidget(_mobileApp(
      Stack(children: [
        const ColoredBox(color: pageInk),
        CampusDialogueOverlay(
          scene: scene,
          run: run,
          appearance: const CampusAppearance(),
          onChoice: (_, __) async {},
        ),
      ]),
      locale: const Locale('en'),
    ));
    await tester.pumpAndSettle();

    final option = find.byKey(const ValueKey('mobile-risk'));
    final peek = find.byKey(const ValueKey('reveal-risk-mobile-risk'));
    expect(find.text('Use 1 Emergency Printing Voucher to reveal odds'),
        findsOneWidget);
    expect(tester.getTopLeft(peek).dy - tester.getBottomLeft(option).dy,
        lessThanOrEqualTo(8));
    _expectNoHan(tester);

    await tester.ensureVisible(peek);
    await tester.tap(peek);
    await tester.pump();
    expect(peek, findsOneWidget);
    expect(find.text('58% success'), findsOneWidget);
    expect(run.consumables['printing_voucher'], isNull);
    _expectNoHan(tester);
  });
}
