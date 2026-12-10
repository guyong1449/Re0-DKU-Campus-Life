import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_settlement.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_item.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_task_card.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final event = campusExtraEventsById['used_monitor_meetup']!;
  CampusRun runWithTasks(int money) => CampusRun.fresh(42, campaignWeeks: 24)
    ..money = money
    ..energy = 85
    ..taskBoard = [
      const CampusTaskCard(
        id: 1,
        templateId: 'weekly_work',
        actionId: 'work',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
      const CampusTaskCard(
        id: 2,
        templateId: 'weekly_life',
        actionId: 'life',
        rarity: CampusItemRarity.common,
        offeredWeek: 1,
      ),
    ];

  test('monitor payment and walking away match the preview and do not pay wages', () {
    for (final (option, expected) in [(0, -45), (1, 0)]) {
      final run = runWithTasks(200);
      final scene = event.dialogueFor(run);
      final choice = scene.choices[option];
      final preview = CampusStatPreviewEngine.previewChoice(
        run, scene, choice,
        actionId: event.actionId,
        sceneSource: event.sceneSource,
        includeBaseAction: true,
      );
      expect(preview.guaranteed['money'] ?? 0, expected);
      expect(preview.extraNotes, isEmpty);

      final prepared = CampusActionCoordinator.prepareChoice(
        CampusActionRequest(
          previousRun: run, actionId: event.actionId, scene: scene, choice: choice,
          sceneSource: event.sceneSource, pendingEventId: event.id,
        ),
      )!;
      final outcome = performCampusAction(
        prepared.draft, event.actionId, settlement: prepared.settlement,
      );
      expect(prepared.draft.money - run.money, expected);
      expect(outcome.metrics.actionGain, 0);
      expect(prepared.draft.flowCombo, run.flowCombo);
    }
  });

  test('monitor purchase cannot settle when the player is one yuan short', () {
    final run = runWithTasks(44);
    final scene = event.dialogueFor(run);
    expect(CampusActionCoordinator.prepareChoice(
      CampusActionRequest(
        previousRun: run, actionId: event.actionId, scene: scene,
        choice: scene.choices.first, sceneSource: event.sceneSource,
      ),
    ), isNull);
    expect(run.money, 44);
    final exactRun = runWithTasks(45);
    final exactScene = event.dialogueFor(exactRun);
    final exactPrepared = CampusActionCoordinator.prepareChoice(
      CampusActionRequest(
        previousRun: exactRun, actionId: event.actionId, scene: exactScene,
        choice: exactScene.choices.first, sceneSource: event.sceneSource,
        pendingEventId: event.id,
      ),
    )!;
    final exactOutcome = performCampusAction(
      exactPrepared.draft, event.actionId, settlement: exactPrepared.settlement,
    );
    expect(exactPrepared.draft.money, 0);
    expect(exactOutcome.metrics.actionGain, 0);
  });

  testWidgets('the monitor price is displayed using the shared Money badge', (tester) async {
    final run = runWithTasks(200);
    final scene = event.dialogueFor(run);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CampusDialogueOverlay(
        scene: scene,
        run: run,
        appearance: const CampusAppearance(),
        castResolved: true,
        previewForChoice: (choice) => CampusStatPreviewEngine.previewChoice(
          run, scene, choice, actionId: event.actionId,
          sceneSource: event.sceneSource, includeBaseAction: true,
        ),
        onChoice: (_) async => null,
      )),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Task: Money +¥10'), findsNothing);
    final amount = find.text('−¥45');
    expect(amount, findsOneWidget);
    expect(tester.widget<Text>(amount).style?.color, CampusStatMark.money.color);
    expect(find.byIcon(CampusStatMark.money.icon), findsOneWidget);
  });
}
