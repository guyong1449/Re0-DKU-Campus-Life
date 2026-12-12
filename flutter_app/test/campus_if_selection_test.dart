import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_action_rules.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IF route selection rules', () {
    test('settled IF phases share a weekly limit across save and reload', () {
      const source = 'if_greed_stage2';
      const nextSource = 'if_greed_stage3';
      final run = CampusRun.fresh(42, campaignWeeks: 7)
        ..totalWeekPlayed = 3
        ..energy = 50
        ..ifProgress['greed'] = IfRouteProgress(stage: 1)
        ..ifProgress['pride'] = IfRouteProgress(stage: 1);
      final scene =
          resolvePostAnimationDialogue(run, 'class', sceneSource: source);
      final choice = scene.choices.firstWhere(
          (choice) => choice.choiceId == 'if_stage2_follow:greed');
      CampusPreparedAction? settle(CampusRun current) =>
          CampusActionCoordinator.prepareChoice(CampusActionRequest(
            previousRun: current,
            actionId: 'class',
            scene: scene,
            choice: choice,
            sceneSource: source,
          ));

      final saved = CampusRun.fromJson(settle(run)!.draft.toJson());
      expect(saved.ifProgress['greed']!.stage, 2);
      expect(campusNextIfStage(saved, 'greed'), isNull);
      expect(campusNextIfStage(saved, 'pride'), 2);
      expect(eligibleIfOpportunitiesForRun(saved).map((entry) => entry.route.id),
          isNot(contains('greed')));
      expect(
          () => resolvePostAnimationDialogue(saved, 'class',
              sceneSource: nextSource),
          throwsStateError);
      expect(settle(saved), isNull);
      expect(
          CampusActionCoordinator.prepareBlockedEvent(saved, scene,
              actionId: 'class', sceneSource: source),
          isNull);

      saved.totalWeekPlayed++;
      expect(campusNextIfStage(saved, 'greed'), 3);
      expect(
          resolvePostAnimationDialogue(saved, 'class', sceneSource: nextSource)
              .sceneId,
          'if_greed_stage3');
    });

    test('IF routes do not mutually exclude each other', () {
      expect(campusConflictingIfRoutes, isEmpty);

      final run = CampusRun.fresh(42);
      run.ifProgress['pride'] = IfRouteProgress(stage: 1);
      run.ifProgress['greed'] = IfRouteProgress(stage: 1);
      run.ifProgress['sloth'] = IfRouteProgress(stage: 1);
      run.roguelikeCounters['envyCount'] = 1;
      run.roguelikeCounters['imitationCount'] = 1;
      run.roguelikeCounters['esportsCount'] = 1;

      expect(campusHasConflictingIfRoute(run, 'envy'), isFalse);
      expect(campusHasConflictingIfRoute(run, 'gluttony'), isFalse);
      expect(campusHasConflictingIfRoute(run, 'esports'), isFalse);
      expect(campusHasConflictingIfRoute(run, 'sloth'), isFalse);
      expect(campusHasConflictingIfRoute(run, 'greed'), isFalse);

      expect(campusNextIfStage(run, 'envy'), 1);
      expect(campusNextIfStage(run, 'gluttony'), 1);
      expect(campusNextIfStage(run, 'esports'), 1);
      expect(campusNextIfStage(run, 'sloth'), 2);
      expect(campusNextIfStage(run, 'greed'), 2);
    });

    test('fresh default run starts locked until light Stage 1 triggers are met', () {
      final run = CampusRun.fresh(7);
      for (final route in campusIfRoutes) {
        expect(
          campusNextIfStage(run, route.id),
          isNull,
          reason: '${route.id} should not open on an untouched default run',
        );
      }
      expect(eligibleIfOpportunitiesForRun(run), isEmpty);
    });

    test('each of the 11 IF routes unlocks Stage 1 with its light trigger', () {
      void expectUnlocks(String routeId, void Function(CampusRun run) mutate) {
        final run = CampusRun.fresh(11);
        expect(campusNextIfStage(run, routeId), isNull);
        mutate(run);
        expect(
          campusNextIfStage(run, routeId),
          1,
          reason: '$routeId should unlock Stage 1 after its light trigger',
        );
      }

      expectUnlocks('pride', (r) => r.academic = CampusIfRouteBalance.prideStage1Academic);
      expectUnlocks('greed', (r) => r.roguelikeCounters['academicOnlyWeeks'] = 1);
      expectUnlocks('sloth', (r) => r.roguelikeCounters['sleepCount'] = 1);
      expectUnlocks('vainglory', (r) => r.social = CampusIfRouteBalance.vaingloryStage1Social);
      expectUnlocks('gluttony', (r) => r.socialNetwork['senior'] = CampusNetworkNode(level: 1));
      expectUnlocks('wrath', (r) => r.roguelikeCounters['consecutiveNegativeEvents'] = 1);
      expectUnlocks('envy', (r) => r.addMemory('regret:missed_deadline'));
      expectUnlocks('advent', (r) => r.tech = CampusIfRouteBalance.adventStage1Tech);
      expectUnlocks('galaxy_railway', (r) => r.addMemory('mem:listened_stream'));
      expectUnlocks('esports', (r) => r.roguelikeCounters['gameCount'] = 1);
      expectUnlocks('wanderer', (r) => r.roguelikeCounters['wandererCount'] = 1);
    });

    test('Stage 2 and Stage 3 advance unconditionally once Stage 1 is completed', () {
      final run = CampusRun.fresh(19);
      // Do not satisfy Stage 1 condition anymore (stats remain default, counters 0)
      run.ifProgress['pride'] = IfRouteProgress(stage: 1);
      run.ifProgress['wanderer'] = IfRouteProgress(stage: 2);

      expect(campusNextIfStage(run, 'pride'), 2);
      expect(campusNextIfStage(run, 'wanderer'), 3);

      // Same-week skip cooldown still works
      run.addMemory('ifSkippedStage2:pride:${run.totalWeekPlayed}');
      expect(campusNextIfStage(run, 'pride'), isNull);
    });

    test('weekly visible IF opportunities are capped at 3 and prioritize higher stages', () {
      final run = CampusRun.fresh(101);
      // Unlock many routes simultaneously
      run.academic = 80;
      run.tech = 50;
      run.social = 60;
      run.roguelikeCounters['sleepCount'] = 1;
      run.roguelikeCounters['wrathCount'] = 1;
      run.roguelikeCounters['gameCount'] = 1;
      run.roguelikeCounters['wandererCount'] = 1;
      run.addMemory('mem:started_stream');
      run.addMemory('regret:test');
      run.socialNetwork['senior'] = CampusNetworkNode(level: 1);

      // Put two routes at higher stages
      run.ifProgress['wanderer'] = IfRouteProgress(stage: 2); // next = 3
      run.ifProgress['esports'] = IfRouteProgress(stage: 1); // next = 2

      final shown = eligibleIfOpportunitiesForRun(run);
      expect(shown.length, CampusIfRouteBalance.maxWeeklyVisibleRoutes);
      expect(shown.length, 3);
      expect(shown[0].route.id, 'wanderer');
      expect(shown[0].stage, 3);
      expect(shown[1].route.id, 'esports');
      expect(shown[1].stage, 2);
      expect(shown[2].stage, 1);

      void completeOffer(int index) {
        final offer = shown[index];
        final sceneId = campusIfStageSceneId(offer.route.id, offer.stage);
        final key = CampusActionRules.weeklyEventDoneKey(offer.actionId, sceneId);
        run.roguelikeCounters[key] = run.totalWeekPlayed;
      }

      completeOffer(0);
      final afterOne = eligibleIfOpportunitiesForRun(run);
      expect(afterOne.map((e) => e.route.id), isNot(contains('wanderer')));
      expect(afterOne.length, CampusIfRouteBalance.maxWeeklyVisibleRoutes - 1);
      expect(afterOne[0].route.id, 'esports');

      completeOffer(1);
      completeOffer(2);
      expect(eligibleIfOpportunitiesForRun(run), isEmpty);

      run.totalWeekPlayed++;
      expect(eligibleIfOpportunitiesForRun(run).length,
          CampusIfRouteBalance.maxWeeklyVisibleRoutes);
    });

    test('all 5 IF stage variants resolve independent 3-stage copy and dedicated titles without fallback', () {
      final cases = <(String, String, void Function(CampusRun))>[
        ('vainglory', 'vainglory_data', (r) => r.roguelikeCounters['vaingloryBCount'] = 2),
        ('sloth', 'sloth_game', (r) => r.roguelikeCounters['gameCount'] = 2),
        ('sloth', 'sloth_stream', (r) => r.roguelikeCounters['streamCount'] = 2),
        ('galaxy_railway', 'galaxy_stream', (r) => r.addMemory('mem:started_stream')),
        ('wanderer', 'wanderer_light', (r) => r.money = 10),
      ];
      for (final (routeId, variantKey, setup) in cases) {
        final route = campusIfRoutesById[routeId]!;
        final run = CampusRun.fresh(202);
        setup(run);
        expect(route.variantKeyFor(run), variantKey);
        final base1 = route.stage1Scene;
        final s1 = route.stage1SceneFor(run);
        final s2 = route.stage2SceneFor(run);
        final s3 = route.stage3SceneFor(run);
        expect(s1.speakerNameZh, isNot(base1.speakerNameZh));
        expect(s1.speakerNameEn, isNot(base1.speakerNameEn));
        for (final scene in [s1, s2, s3]) {
          expect(scene.visualVariant, variantKey);
          expect(scene.linesZh.first.trim(), isNotEmpty);
          expect(scene.linesEn.first.trim(), isNotEmpty);
          expect(scene.choices.length, 2);
          for (final c in scene.choices) {
            expect(c.labelZh.trim(), isNotEmpty);
            expect(c.labelEn.trim(), isNotEmpty);
            expect(c.resultTextZh.trim(), isNotEmpty);
            expect(c.resultTextEn.trim(), isNotEmpty);
          }
        }
      }
    });
  });
}
