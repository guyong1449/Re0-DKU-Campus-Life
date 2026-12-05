import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('41 events keep the requested 15/10/8/8 bilingual split', () {
    expect(campusExtraEvents, hasLength(41));
    expect(campusExtraEvents.map((event) => event.id).toSet(), hasLength(41));
    expect(campusExtraEvents.where((event) => event.group == 'major'),
        hasLength(15));
    expect(campusExtraEvents.where((event) => event.group == 'daily'),
        hasLength(10));
    expect(campusExtraEvents.where((event) => event.group == 'side_hustle'),
        hasLength(8));
    expect(campusExtraEvents.where((event) => event.group == 'tension'),
        hasLength(8));

    final existingSceneSources = {
      ...campusProgrammes.values
          .map((task) => task.sceneSource)
          .whereType<String>(),
      ...campusDialogueTaskIdsByCategory.values.expand((ids) => ids),
    };
    for (final event in campusExtraEvents) {
      expect(event.lineZh.runes.length, inInclusiveRange(15, 35),
          reason: event.id);
      expect(event.lineEn, isNotEmpty, reason: event.id);
      expect(event.dialogue.linesZh, [event.lineZh]);
      expect(event.dialogue.linesEn, [event.lineEn]);
      expect(event.dialogue.choices.length, inInclusiveRange(2, 3),
          reason: event.id);
      expect(existingSceneSources, contains(event.sceneSource),
          reason: '${event.id} must reuse an existing CampusEventScene source');
      expect(
        const {'class', 'research', 'club', 'meal', 'work', 'rest'},
        contains(event.actionId),
      );
    }
  });

  test('major, item, contact, money and IF links are all represented', () {
    expect(
      campusExtraEvents.where((event) => event.majorIds.isNotEmpty),
      hasLength(greaterThanOrEqualTo(15)),
    );
    final choices = campusExtraEvents.expand((event) => event.dialogue.choices);
    expect(
        choices.where((choice) => choice.requiredItemId != null), isNotEmpty);
    expect(choices.where((choice) => choice.requiredContactId != null),
        isNotEmpty);
    expect(choices.where((choice) => choice.moneyDelta > 0), isNotEmpty);
    expect(choices.where((choice) => choice.isIfHook), isNotEmpty);

    final run = CampusRun(7);
    final itemEvent = campusExtraEventsById['ai_fake_library']!;
    expect(itemEvent.dialogueFor(run).choices, hasLength(2));
    run.ownedItemIds.add('ai_coding_assistant');
    expect(itemEvent.dialogueFor(run).choices, hasLength(3));
  });

  test('selectors expose the whole event pool and prefer matching majors', () {
    final seen = <String>{};
    for (var seed = 1; seed <= 200; seed++) {
      final run = CampusRun(seed)..majorId = 'amcs';
      for (var week = 1; week <= 24; week++) {
        seen.add(campusExtraEventFor(run, week: week).id);
      }
    }
    expect(seen, campusExtraEventsById.keys.toSet());

    final behavioral = CampusRun(9)..majorId = 'behavioral';
    for (final week in [4, 8, 12, 16, 20, 24]) {
      expect(
        campusExtraEventFor(behavioral, week: week).majorIds,
        contains('behavioral'),
      );
    }
  });

  test('event choices apply money, contacts and an IF stage-one hook', () {
    final run = CampusRun(13);
    const success = DialogueRiskResolution(
      outcome: DialogueRiskOutcome.success,
      successChance: 1,
      insightBoosted: false,
      feedbackZh: '成功',
      feedbackEn: 'Success',
    );
    final tutoring = campusExtraEventsById['peer_tutoring']!;
    final paid = tutoring.dialogue.choices
        .singleWhere((choice) => choice.moneyDelta > 0);
    applyDialogueChoice(run, tutoring.dialogue, paid, riskResolution: success);
    expect(run.money, 420);
    expect(run.totalMoneyEarned, 120);

    final survey = campusExtraEventsById['health_community_survey']!;
    final contact = survey.dialogue.choices
        .singleWhere((choice) => choice.requiredContactId != null);
    applyDialogueChoice(run, survey.dialogue, contact, riskResolution: success);
    expect(run.socialNetwork['mentor_club']?.familiarityPoints, 6);

    final localModel = campusExtraEventsById['local_model_todo']!;
    final hook =
        localModel.dialogue.choices.singleWhere((choice) => choice.isIfHook);
    applyDialogueChoice(run, localModel.dialogue, hook,
        riskResolution: success);
    expect(run.ifProgress['advent']?.stage, 1);
  });
}
