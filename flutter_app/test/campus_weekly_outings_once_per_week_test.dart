import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_activity_tab_map.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_local_outings.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CampusRun makeRun({int week = 5, int energy = 80}) {
    final run = CampusRun.fresh(4242, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..enrolledCourseIds = majorPack('amcs').coreCourseIds.take(2).toList()
      ..totalWeekPlayed = week
      ..sessionIndex = 2
      ..weekInSession = 1
      ..energy = energy
      ..money = 500;
    run.roguelikeCounters['actionSlot'] = 2;
    return run;
  }

  test('triggered weekly outing disappears for the rest of the week without replacement', () {
    final run = makeRun(week: 5);
    final before = campusWeeklyOutings(run).map((t) => t.id).toList();
    expect(before, isNotEmpty);

    final targetId = before.first;
    final route = routeForOutingOrInvitation(targetId);
    final scene = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      route.actionId,
      sceneSource: targetId,
      suppressStoryMilestone: true,
      includeIfRoutes: false,
      includeMilestones: false,
      includeStageOne: false,
    );
    final prepared = CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: run,
      actionId: route.actionId,
      scene: scene,
      choice: scene.choices.first,
      sceneSource: targetId,
    ));
    expect(prepared, isNotNull);
    expect(prepared!.exhaustedBeforeAction, isFalse);

    final after = campusWeeklyOutings(prepared.draft).map((t) => t.id).toList();
    expect(after, isNot(contains(targetId)));
    expect(after.length, before.length - 1);
  });

  test('triggered weekly invitation disappears for the rest of the week without replacement', () {
    final run = makeRun(week: 5);
    final before = campusWeeklyInvitations(run).map((t) => t.id).toList();
    expect(before.length, 4);

    final targetId = before.first;
    final route = routeForOutingOrInvitation(targetId);
    final scene = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      route.actionId,
      sceneSource: targetId,
      suppressStoryMilestone: true,
      includeIfRoutes: false,
      includeMilestones: false,
      includeStageOne: false,
    );
    final prepared = CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: run,
      actionId: route.actionId,
      scene: scene,
      choice: scene.choices.first,
      sceneSource: targetId,
    ));
    expect(prepared, isNotNull);
    expect(prepared!.exhaustedBeforeAction, isFalse);

    final after = campusWeeklyInvitations(prepared.draft).map((t) => t.id).toList();
    expect(after, isNot(contains(targetId)));
    expect(after.length, before.length - 1);
  });

  test('exhausted energy still completes a weekly outing and marks exhaustion', () {
    final run = makeRun(week: 5, energy: 0);
    final before = campusWeeklyOutings(run).map((t) => t.id).toList();
    final targetId = before.first;
    final route = routeForOutingOrInvitation(targetId);
    final scene = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      route.actionId,
      sceneSource: targetId,
      suppressStoryMilestone: true,
      includeIfRoutes: false,
      includeMilestones: false,
      includeStageOne: false,
    );
    final prepared = CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: run,
      actionId: route.actionId,
      scene: scene,
      choice: scene.choices.first,
      sceneSource: targetId,
    ));
    expect(prepared, isNotNull);
    expect(prepared!.exhaustedBeforeAction, isTrue);
    final after = campusWeeklyOutings(prepared.draft).map((t) => t.id).toList();
    expect(after, isNot(contains(targetId)));
    expect(after.length, before.length - 1);
  });
}
