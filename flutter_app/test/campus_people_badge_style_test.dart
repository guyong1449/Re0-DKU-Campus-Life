import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_relationship_panel.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_role_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _zhApp(Widget child) => MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: child),
    );

void _expectNotBold(FontWeight? weight) {
  expect(weight, isNotNull);
  expect(weight!.value, lessThan(FontWeight.w700.value));
}

void main() {
  testWidgets(
      'CampusRoleBadge, CampusInviteBadge and CampusAffinityBadge use English labels and non-bold weight in Chinese locale',
      (tester) async {
    await tester.pumpWidget(_zhApp(
      Wrap(
        spacing: 8,
        children: [
          CampusRoleBadge.classmate(id: 'roommate', isCrush: false),
          CampusRoleBadge.classmate(id: 'crush_1', isCrush: true),
          CampusRoleBadge.classmate(
            id: 'peer_1',
            isCrush: false,
            customRole: '实验室搭子',
          ),
          const CampusRoleBadge(kind: CampusRoleKind.mentor),
          const CampusInviteBadge(),
          const CampusAffinityBadge(points: 28, suffix: '/40'),
        ],
      ),
    ));

    for (final text in ['Roommate', 'Crush', '实验室搭子', 'Mentor', 'Invite']) {
      final widget = tester.widget<Text>(find.text(text));
      _expectNotBold(widget.style?.fontWeight);
    }
    _expectNotBold(tester.widget<Text>(find.text('28')).style?.fontWeight);
    _expectNotBold(tester.widget<Text>(find.text('/40')).style?.fontWeight);
  });

  testWidgets(
      'CampusNetworkSheet uses fixed English filter tags and non-bold person badges in Chinese locale',
      (tester) async {
    final run = CampusRun.fresh(306)
      ..crushIds.add('crush_1')
      ..contactRoles['maya'] = '科研搭子'
      ..socialNetwork['roommate'] =
          CampusNetworkNode(level: 2, familiarityPoints: 18)
      ..socialNetwork['crush_1'] =
          CampusNetworkNode(level: 1, familiarityPoints: 10)
      ..socialNetwork['maya'] =
          CampusNetworkNode(level: 1, familiarityPoints: 8)
      ..studentHistory['roommate'] = []
      ..studentHistory['crush_1'] = []
      ..studentHistory['maya'] = [];

    await tester.pumpWidget(_zhApp(CampusNetworkSheet(run: run)));
    await tester.pumpAndSettle();

    // Filter tags reuse fixed English labels like Achievements, not Chinese.
    for (final chipLabel in ['All', 'Roommate', 'Club', 'Peers', 'Crush']) {
      final chipFinder = find.widgetWithText(ChoiceChip, chipLabel);
      expect(chipFinder, findsOneWidget);
      final chip = tester.widget<ChoiceChip>(chipFinder);
      _expectNotBold(chip.labelStyle?.fontWeight);
    }
    for (final zhTag in ['全部', '室友', '社团', '心动']) {
      expect(find.widgetWithText(ChoiceChip, zhTag), findsNothing);
    }

    // Role badges preserve custom role and use English defaults with non-bold weight.
    expect(find.text('科研搭子'), findsOneWidget);
    _expectNotBold(tester.widget<Text>(find.text('科研搭子')).style?.fontWeight);
    expect(find.text('Lv.2'), findsOneWidget);
    _expectNotBold(tester.widget<Text>(find.text('Lv.2')).style?.fontWeight);
  });

  testWidgets(
      'CampusRelationshipPanel renders English non-bold role badges in Chinese locale',
      (tester) async {
    final run = CampusRun(42)
      ..memories.addAll(['bond:friendship', 'bond:romance'])
      ..courses = ['CS306']
      ..mentorCourse = 'CS306';
    final controller = GameController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_zhApp(
      ListView(children: [
        CampusRelationshipPanel(run: run, controller: controller),
      ]),
    ));
    await tester.pumpAndSettle();

    for (final label in ['Classmate', 'Crush']) {
      final finder = find.descendant(
        of: find.byType(CampusRoleBadge),
        matching: find.text(label),
      );
      expect(finder, findsOneWidget);
      _expectNotBold(tester.widget<Text>(finder).style?.fontWeight);
    }
    expect(find.text('同班同学'), findsNothing);
    expect(find.text('心动对象'), findsNothing);
  });

  testWidgets(
      'CampusDialogueOverlay renders non-bold English role badge and fallback speaker tag',
      (tester) async {
    final run = CampusRun.fresh(306);
    final scene = DialogueScene(
      sceneId: 'test_badge_scene',
      speakerNameEn: 'Lin',
      speakerNameZh: '林同学',
      linesEn: const ['Hi there.'],
      linesZh: const ['你好呀。'],
      expressionTag: 'warm',
      choices: [
        DialogueChoice(
          choiceId: 'a',
          labelEn: 'Say hi',
          labelZh: '打招呼',
          resultTextEn: 'Nice.',
          resultTextZh: '不错。',
        ),
      ],
    );
    const CampusEventContact contact = (
      id: 'roommate',
      bond: CampusBond.friendship,
      name: ('Lin', '林同学'),
      styleKey: 'contact-roommate',
    );

    await tester.pumpWidget(_zhApp(
      CampusDialogueOverlay(
        scene: scene,
        run: run,
        appearance: const CampusAppearance(),
        contact: contact,
        castResolved: true,
        onChoice: (_) async => null,
      ),
    ));
    await tester.pumpAndSettle();

    final roleBadge = find.byKey(const ValueKey('campus-dialogue-speaker-role'));
    expect(roleBadge, findsOneWidget);
    final roleText = tester.widget<Text>(
      find.descendant(of: roleBadge, matching: find.text('Roommate')),
    );
    _expectNotBold(roleText.style?.fontWeight);
  });
}
