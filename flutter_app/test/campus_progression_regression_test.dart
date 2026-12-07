import 'package:dku_amcs_os_simulator/domain/engine/campus_approved_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the authored evening boardwalk always shows its black cat', () {
    const task = CampusTask('baySunset', ('', ''), ('', ''), 'life', 1, 1);
    final spec = campusSceneSpec(task);
    expect(spec.isSolo, isTrue);
    expect(campusSceneLighting(task), CampusSceneLighting.evening);
    for (var occurrence = 1; occurrence <= 12; occurrence++) {
      expect(campusAmbientCatCoat(task.id, spec.setting, occurrence),
          CampusAmbientCatCoat.black);
    }
  });

  test('all playable risk choices provide explicit bilingual results', () {
    final run = CampusRun.fresh(2);
    final scenes = [
      for (final id in CampusRoutineCopyCatalog.byId.keys)
        if (campusRegularDialogueScene(id) case final scene?) scene,
      for (final event in campusExtraEvents) event.dialogue,
      for (final event in approvedCampusEventsById.values) event.dialogueFor(run),
    ];
    final missing = <String>[];
    for (final scene in scenes) {
      for (final choice in scene.choices.where((choice) => choice.isRisky)) {
        final results = [
          choice.resultTextZh, choice.resultTextEn, choice.riskNearTextZh,
          choice.riskNearTextEn, choice.riskMissTextZh, choice.riskMissTextEn,
        ];
        if (results.any((value) => value == null || value.trim().isEmpty)) {
          missing.add('${scene.sceneId}/${choice.choiceId}');
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('core action routes resolve authored scenes without a generic template', () {
    for (final (action, scene) in [
      ('class', 'gcc'), ('research', 'lab'), ('social', 'peerMeal'),
      ('meal', 'noodlePickup'), ('club', 'expo'), ('life', 'baySunset'),
      ('work', 'fair'), ('rest', 'rest'), ('life', 'dormCoop'), ('life', 'travel'),
      ('research', 'offlineDemo'), ('meal', 'campusBreakfast'), ('meal', 'dateMeet'),
    ]) {
      final run = CampusRun.fresh(1);
      expect(resolvePostAnimationDialogue(run, action, sceneSource: scene).sceneId,
          'regular:$scene');
      if (action != 'life' || scene == 'baySunset') {
        final canonical = resolvePostAnimationDialogue(run, action);
        expect(campusRegularDialogueScene(canonical.sceneId.split(':').last),
            isNotNull);
      }
    }
    expect(() => resolvePostAnimationDialogue(CampusRun.fresh(1), 'class',
        sceneSource: 'missing-scene'), throwsStateError);
  });

  test('a cross-major draw survives repeated previews, scheduling and load',
      () {
    CampusRun? original;
    CampusExtraEvent? crossMajor;
    for (var seed = 1; seed <= 2000 && crossMajor == null; seed++) {
      final run = CampusRun.fresh(seed, campaignWeeks: 7)
        ..majorId = 'amcs'
        ..totalWeekPlayed = 1;
      for (final event in ensureWeeklyExtraEventsScheduled(run)) {
        if (event.majorIds.length > 1 &&
            !event.majorIds.contains(run.majorId)) {
          original = run;
          crossMajor = event;
          break;
        }
      }
    }
    expect(crossMajor, isNotNull,
        reason: 'fixture must draw a non-major event');
    final id = crossMajor!.id;
    for (final run in [original!, CampusRun.fromJson(original.toJson())]) {
      expect(peekCampusExtraEventsForWeek(run).map((event) => event.id),
          contains(id));
      expect(ensureWeeklyExtraEventsScheduled(run).map((event) => event.id),
          contains(id));
      expect(peekCampusExtraEventsForWeek(run).map((event) => event.id),
          contains(id));
      run.memories.add('completedWeeklyEvent:${run.totalWeekPlayed}:$id');
      expect(peekCampusExtraEventsForWeek(run).map((event) => event.id),
          isNot(contains(id)));
    }
  });

  test('club activities credit the mentor rather than the senior', () {
    final run = CampusRun.fresh(1);
    expect(campusNetworkNodeForAction('fair'), 'mentor_club');
    expect(campusNetworkNodeForAction('officeMap'), 'mentor_club');
    expect(campusNetworkNodeForAction('baseline'), 'senior');
    recordCampusNetworkInteraction(run, 'fair');
    expect(run.socialNetwork['mentor_club']!.familiarityPoints, 15);
    expect(run.socialNetwork['senior']?.familiarityPoints ?? 0, 0);
    final actions = campusNetworkTaskIds.values.expand((ids) => ids).toList();
    expect(actions.toSet(), hasLength(actions.length));
  });

  for (final stage in [2, 3]) {
    test('Stage $stage prefers combined progress over earlier catalog order',
        () {
      final run = CampusRun.fresh(32, campaignWeeks: 7)
        ..totalWeekPlayed = stage == 2 ? 3 : 6
        ..academic = 90
        ..social = 30
        ..ifProgress = {
          'pride': IfRouteProgress(stage: stage - 1),
          'gluttony': IfRouteProgress(stage: stage - 1),
        }
        ..roguelikeCounters.addAll({
          'prideCount': 3,
          'imitationCount': 1,
          'gluttonyCount': 4,
        });
      final scene = resolvePostAnimationDialogue(
        run,
        'class',
        forceIfOpportunity: true,
      );
      expect(scene.sceneId, 'if_gluttony_stage$stage');
    });
  }

  test('equipped affinity breaks equal scores and unmodified ties are stable',
      () {
    CampusRun setup() => CampusRun.fresh(33, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 1),
        'advent': IfRouteProgress(stage: 1),
      }
      ..roguelikeCounters.addAll({'prideCount': 2, 'adventCount': 2});
    final stable = setup();
    expect(
        resolvePostAnimationDialogue(stable, 'class', forceIfOpportunity: true)
            .sceneId,
        'if_pride_stage2');
    final equipped = setup()..equippedItemIds = ['ai_membership'];
    expect(
        resolvePostAnimationDialogue(equipped, 'class',
                forceIfOpportunity: true)
            .sceneId,
        'if_advent_stage2');
  });

  test('planner boost takes precedence over higher progress and affinity', () {
    final run = CampusRun.fresh(34, campaignWeeks: 7)
      ..totalWeekPlayed = 3
      ..energy = 35
      ..ownedItemIds = ['time_block_planner', 'noise_cancelling_headphones']
      ..equippedItemIds = ['noise_cancelling_headphones']
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 1),
        'greed': IfRouteProgress(stage: 1),
      }
      ..roguelikeCounters.addAll({
        'prideCount': 8,
        'plannerAcademicWeeks': 1,
      });
    expect(campusPlannerIfBoost(run, 'greed'), isTrue);
    expect(
        resolvePostAnimationDialogue(run, 'class', forceIfOpportunity: true)
            .sceneId,
        'if_greed_stage2');
  });

  test('IF affinities have valid route IDs and are equipment-only', () {
    final run = CampusRun.fresh(2);
    for (final item in campusItemsById.values) {
      final route = item.ifAffinityRouteId;
      if (route == null) continue;
      expect(campusIfRoutesById, contains(route), reason: item.id);
      expect(item.isConsumable, isFalse, reason: item.id);
      run.ownedItemIds.add(item.id);
      run.equippedItemIds = [];
      expect(ItemModifierPipeline.forRun(run).ifAffinityMultiplier(route), 1);
      run.equippedItemIds = [item.id];
      expect(ItemModifierPipeline.forRun(run).ifAffinityMultiplier(route),
          closeTo(1.15, .001),
          reason: item.id);
    }
    run.equippedItemIds = ['campus_skateboard', 'electric_scooter'];
    expect(ItemModifierPipeline.forRun(run).ifAffinityMultiplier('wanderer'),
        closeTo(1.30, .001));
  });
}
