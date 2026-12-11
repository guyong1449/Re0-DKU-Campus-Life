import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_social_handler.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_relationship_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ids = ['crush_1', 'crush_2', 'crush_3'];

CampusRun runWithCrushes() => CampusRun.fresh(306)
  ..academic = 100
  ..crushIds.addAll(ids)
  ..socialNetwork.addEntries([
    for (final (i, id) in ids.indexed)
      MapEntry(id, CampusNetworkNode(level: 3, familiarityPoints: 30 + i)),
  ])
  ..studentHistory.addEntries([for (final id in ids) MapEntry(id, [])]);

void dispatch(CampusRun run, String action, Map<String, dynamic> args) =>
    CampusSocialHandler.apply(run,
        CampusSocialCommand.decode(action, args, demo: false));

void confirm(CampusRun run, String id) =>
    dispatch(run, 'peerRelationship', {'person': id, 'choice': 'dating'});

void limit(CampusRun run, int value) =>
    dispatch(run, 'setRomancePartnerLimit', {'limit': value});

void main() {
  test('dating cap is opt-in, serialized and never deletes relationships', () {
    final run = runWithCrushes()
      ..memories.add('mem:romantic_choice:crush_2');
    expect(run.romancePartnerLimit, 1);
    expect(run.romancePartnerIds, isEmpty);
    expect(evaluateRoguelikeEnding(run).id, isNot('meeting_you'));
    confirm(run, ids[0]);
    confirm(run, ids[0]); // Repeated submit does not add a second partner.
    expect(() => confirm(run, ids[1]), throwsA(isA<CampusActionError>()));
    expect(run.romancePartnerIds, [ids[0]]);
    limit(run, 2);
    confirm(run, ids[1]);
    expect(() => limit(run, 1), throwsA(isA<CampusActionError>()));
    expect(() => confirm(run, ids[2]), throwsA(isA<CampusActionError>()));
    limit(run, 3);
    confirm(run, ids[2]);
    final restored = CampusRun.fromJson(run.toJson());
    expect(restored.romancePartnerLimit, 3);
    expect(restored.romancePartnerIds.toSet(), ids.toSet());
    expect(evaluateRoguelikeEnding(restored).id, 'meeting_you');
    final legacy = CampusRun.fromJson(run.toJson()..remove('romancePartnerLimit'));
    expect(legacy.romancePartnerLimit, 1);
    expect(legacy.romancePartnerIds.toSet(), ids.toSet());
  });

  test('generic crush affinity follows the selected participant, not the first partner', () {
    final run = runWithCrushes();
    confirm(run, ids.first);
    final scene = campusExtraEventsById['library_opposite_seat']!.dialogueFor(run);
    final choice = scene.choices.singleWhere(
      (choice) => choice.choiceId == 'library_opposite_seat:b',
    );
    expect(campusDialogueAffinityTarget(run, scene, choice, actorId: ids[1]), ids[1]);
  });

  testWidgets('only the Crush filter shows the selectable dating limit', (tester) async {
    final run = runWithCrushes();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (_, refresh) => CampusNetworkSheet(
        run: run, onSocialAction: (action, args) async {
          refresh(() => dispatch(run, action, args));
          return true;
        },
      ),
    ))));
    final picker = find.byKey(const ValueKey('campus-romance-limit'));
    expect(picker, findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Crush'));
    await tester.pump();
    expect(picker, findsOneWidget);
    expect(tester.widget<DropdownButton<int>>(picker).value, 1);
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').last);
    await tester.pumpAndSettle();
    expect(tester.widget<DropdownButton<int>>(picker).value, 3);
    expect(run.romancePartnerLimit, 3);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Peers'));
    await tester.pump();
    expect(picker, findsNothing);
  });

  testWidgets('only confirmed partners are selectable in the ending', (tester) async {
    final run = runWithCrushes();
    limit(run, 2);
    confirm(run, ids[0]);
    confirm(run, ids[1]);
    run.applyContactCustomization(ids[0], lookName: CampusPortraitLook.m09.name);
    run.applyContactCustomization(ids[1], lookName: CampusPortraitLook.f07.name);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: CampusEndingScene(
      endingId: 'meeting_you', run: run, appearance: const CampusAppearance(),
    ))));
    expect(find.byKey(ValueKey('ending-partner-${ids[2]}')), findsNothing);
    CampusNpcStyle? partner() {
      final scene = find.byType(CampusSceneStill);
      final dynamic painter = tester
          .widgetList<CustomPaint>(find.descendant(
              of: scene, matching: find.byType(CustomPaint)))
          .last
          .painter;
      expect(painter.paintedResolvedPartnerCount, greaterThan(0));
      return tester.widget<CampusSceneStill>(scene).npc;
    }
    final second = find.byKey(ValueKey('ending-partner-${ids[1]}'));
    expect(tester.widget<CampusChoiceChip>(second).selected, isTrue);
    expect(partner()?.portrait, CampusPortraitLook.f07);
    final first = find.byKey(ValueKey('ending-partner-${ids[0]}'));
    await tester.tap(first);
    await tester.pump();
    expect(tester.widget<CampusChoiceChip>(first).selected, isTrue);
    expect(partner()?.portrait, CampusPortraitLook.m09);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the directory rows and details use each crush wardrobe',
      (tester) async {
    final run = runWithCrushes();
    final controller = GameController();
    addTearDown(controller.dispose);
    const looks = [
      CampusPortraitLook.m09,
      CampusPortraitLook.f07,
      CampusPortraitLook.m05,
    ];
    for (final (index, id) in ids.indexed) {
      run.applyContactCustomization(id, lookName: looks[index].name);
      run.studentHistory[id]!.add(CampusRelationshipEpisode(
        id: 'meet:$id',
        bond: CampusBond.romance,
        contact: run.classmateName(id),
        title: ('Coffee', '咖啡'),
        message: ('', ''),
        action: ('', ''),
        success: ('', ''),
        affinity: 2,
      ));
    }
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(children: [
          CampusRelationshipPanel(run: run, controller: controller),
        ]),
      ),
    ));
    for (final (index, id) in ids.indexed) {
      final row = find.byKey(ValueKey('contact-$id'));
      final avatar = find.descendant(
        of: row,
        matching: find.byType(CampusContactAvatar),
      );
      expect(tester.widget<CampusContactAvatar>(avatar).npc?.portrait,
          looks[index]);
    }
    await tester.tap(find.byKey(const ValueKey('contact-crush_3')));
    await tester.pumpAndSettle();
    final detailsAvatar = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(CampusContactAvatar),
    );
    expect(tester.widget<CampusContactAvatar>(detailsAvatar).npc?.portrait,
        looks.last);
  });
}
