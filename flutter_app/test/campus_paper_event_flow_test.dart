import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/events/scheduled_story.dart'
    show approvedPaperFlow;
import 'package:dku_amcs_os_simulator/domain/models/campus_action_error.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

Json _open(ScheduledCampusStory story, CampusRun run, {String? source}) => {
      'action': 'roguelikeDiscoverScene',
      'actionId': 'research',
      'source': source ?? 'approved:${story.id}',
      'eventId': story.id,
      'sceneKey': story.sceneKeyFor(run),
      'week': run.totalWeekPlayed,
    };

void main() {
  final catalog = GameCatalog('{"courses":[]}', '[]');

  test(
      'each paper step opens and settles without changing the regular lab queue',
      () async {
    final initial = CampusRun.fresh(306, campaignWeeks: 7)
      ..enrolledCourseIds = ['MATH105']
      ..totalWeekPlayed = 4;
    var save = GameSave()..campus = initial;

    Future<void> dispatch(Json args, {CampusRun? draft}) async {
      final result = await SchedulerWorker.execute(
        catalog,
        save,
        GameAction.campus,
        args,
        0,
        campusDraft: draft,
      );
      save = result.save;
    }

    final lab =
        selectApprovedCampusEvent(initial, 'research', sceneSource: 'lab')!;
    await dispatch(_open(lab, initial, source: 'lab'));
    for (final (index, id) in approvedPaperFlow.indexed) {
      final before = save.campus!;
      before.counters.researchActionCount = (index + 1) * 2;
      before.energy = 100;
      final paper = nextApprovedPaperEvent(before)!;
      expect(paper.id, id);
      await dispatch(_open(paper, before));
      final opened = save.campus!;
      expect(opened.sceneSeenCount(id), 1);
      expect(opened.memories, isNot(contains('approvedCompleted:$id')));
      expect(
          selectApprovedCampusEvent(opened, 'research', sceneSource: 'lab')?.id,
          lab.id);

      final scene = paper.dialogueFor(opened);
      final choice = scene.choices.first;
      final prepared =
          CampusActionCoordinator.prepareChoice(CampusActionRequest(
        previousRun: opened,
        actionId: 'research',
        scene: scene,
        choice: choice,
        sceneSource: paper.sceneKeyFor(opened),
      ))!;
      await dispatch({
        'action': 'roguelikeAction',
        'taskId': 'research',
        'settlement': prepared.settlement,
      }, draft: prepared.draft);
      expect(save.campus!.memories, contains('approvedCompleted:$id'));
      expect(save.campus!.counters.researchActionCount, (index + 1) * 2 + 1);
      expect(
          selectApprovedCampusEvent(save.campus!, 'research',
                  sceneSource: 'lab')
              ?.id,
          lab.id);
    }
    expect(nextApprovedPaperEvent(save.campus!), isNull);
  });

  test('the paper preview uses its authored reward even with stat bonuses',
      () async {
    final run = CampusRun.fresh(306, campaignWeeks: 7)
      ..enrolledCourseIds = ['MATH105']
      ..totalWeekPlayed = 4
      ..energy = 100
      ..traitId = 'tech_lover'
      ..currentSeasonPlan = 'grind_hard'
      ..counters.researchActionCount = 2;
    final paper = nextApprovedPaperEvent(run)!;
    final source = paper.sceneKeyFor(run);
    final scene = paper.dialogueFor(run);
    final choice = scene.choices.first;
    final forecast = CampusStatPreviewEngine.previewChoice(run, scene, choice,
        actionId: 'research', sceneSource: source, includeBaseAction: true);
    final prepared =
        CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: run,
      scene: scene,
      choice: choice,
      actionId: 'research',
      sceneSource: source,
    ))!;
    final result = await SchedulerWorker.execute(
      catalog,
      GameSave()..campus = run,
      GameAction.campus,
      {
        'action': 'roguelikeAction',
        'taskId': 'research',
        'settlement': prepared.settlement,
      },
      0,
      campusDraft: prepared.draft,
    );

    expect(forecast.guaranteed['tech'], choice.statDeltas['tech']);
    expect(result.save.campus!.tech - run.tech, forecast.guaranteed['tech']);
    expect(result.save.campus!.energy - run.energy, forecast.guaranteed['energy']);
  });

  test(
      'paper discovery rejects a stale week, locked steps and open registration',
      () {
    final run = CampusRun.fresh(306, campaignWeeks: 7)
      ..enrolledCourseIds = ['MATH105']
      ..totalWeekPlayed = 4;
    final save = GameSave()..campus = run;
    void open(Json args) =>
        GameEngine(catalog, 0).apply(save, GameAction.campus, args);
    final first = approvedCampusEventsById[approvedPaperFlow.first]!;
    final next = approvedCampusEventsById[approvedPaperFlow[1]]!;
    final reject = throwsA(isA<CampusActionError>());
    expect(() => open(_open(first, run)), reject);
    run.counters.researchActionCount = 4;
    expect(() => open(_open(next, run)), reject);
    expect(() => open({..._open(first, run), 'week': 3}), reject);
    run.counters
      ..actionSlot = 1
      ..courseSelectionRequired = true;
    expect(() => open(_open(first, run)), reject);
    expect(run.sceneSeenCount(first.id), 0);
  });
}
