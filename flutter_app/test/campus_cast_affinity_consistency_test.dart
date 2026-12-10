import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_social.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoSparkRandom implements Random {
  const _NoSparkRandom();
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0.99;
  @override
  int nextInt(int max) => 0;
}

void main() {
  group('Stage 1B cast, choice target, and affinity consistency', () {
    test(
      'ordinary/random event binds stage cast, preview, settlement, and history to the same person even when scene.contactId is null',
      () {
        final run = CampusRun.fresh(1001)..energy = 80;
        final partnerName = run.classmateName('study_partner');
        final scene = DialogueScene(
          sceneId: 'random_study_check',
          contactId: null,
          speakerNameEn: partnerName.$1,
          speakerNameZh: partnerName.$2,
          expressionTag: 'warm',
          linesEn: const ['Want to compare our derivations before class?'],
          linesZh: const ['上课前要不要把推导过程对一遍？'],
          choices: [
            DialogueChoice(
              choiceId: 'random_study_check:pair',
              labelEn: 'Compare notes together',
              labelZh: '一起对笔记',
              contactDelta: 3,
              statDeltas: {'academic': 2},
              resultTextEn: 'You spot a sign slip together.',
              resultTextZh: '你们一起揪出了一个符号错误。',
            ),
          ],
        );

        final stageContact = campusEventContact(run, scene);
        expect(stageContact, isNotNull);
        expect(stageContact!.id, 'study_partner');

        final choice = scene.choices.single;
        final target = campusResolveChoiceAffinityTarget(
          run,
          scene,
          choice,
          actorId: stageContact.id,
        );
        expect(target.sceneActorContactId, 'study_partner');
        expect(target.choiceContactId, 'study_partner');
        expect(target.isExplicitThirdParty, isFalse);

        final preview = CampusStatPreviewEngine.previewChoice(
          run,
          scene,
          choice,
          actionId: 'class',
          sceneSource: 'gcc',
          actorContactId: stageContact.id,
        );
        expect(preview.affinityContactId, 'study_partner');
        expect(preview.guaranteed['affinity'], 3);

        final prepared = CampusActionCoordinator.prepareChoice(
          CampusActionRequest(
            previousRun: run,
            actionId: 'class',
            scene: scene,
            choice: choice,
            sceneSource: 'gcc',
            rng: const _NoSparkRandom(),
            contact: CampusEncounterContact(
              id: stageContact.id,
              bond: stageContact.bond,
              name: stageContact.name,
            ),
          ),
        );
        expect(prepared, isNotNull);
        expect(prepared!.affinityByContact, {'study_partner': 3});
        expect(
          prepared.draft.socialNetwork['study_partner']?.familiarityPoints,
          3,
        );
        expect(prepared.episode, isNotNull);
        expect(prepared.episode!.affinity, 3);
        expect(prepared.draft.studentHistory['study_partner'], hasLength(1));
        expect(
          prepared.draft.studentHistory['study_partner']!.single.affinity,
          3,
        );
      },
    );

    test(
      'explicit third-party choice.requiredContactId directs affinity and preview to the third party without crediting stage actor episode.affinity',
      () {
        final run = CampusRun.fresh(1002)..energy = 80;
        final stageContact = campusContactById(run, 'roommate');
        final scene = DialogueScene(
          sceneId: 'dorm_referral_story',
          contactId: 'roommate',
          speakerNameEn: 'Roommate',
          speakerNameZh: '室友',
          expressionTag: 'warm',
          linesEn: ['Should we message the senior for lab advice?'],
          linesZh: ['要不要发消息问问学长实验室的事？'],
          choices: [
            DialogueChoice(
              choiceId: 'dorm_referral_story:ask_senior',
              labelEn: 'Message the senior directly',
              labelZh: '直接找学长请教',
              requiredContactId: 'senior',
              contactDelta: 4,
              statDeltas: {'social': 1},
              resultTextEn: 'The senior replies with helpful notes.',
              resultTextZh: '学长很快回了一长串实用建议。',
            ),
          ],
        );

        final choice = scene.choices.single;
        final target = campusResolveChoiceAffinityTarget(
          run,
          scene,
          choice,
          actorId: stageContact.id,
        );
        expect(target.sceneActorContactId, 'roommate');
        expect(target.choiceContactId, 'senior');
        expect(target.isExplicitThirdParty, isTrue);

        final preview = CampusStatPreviewEngine.previewChoice(
          run,
          scene,
          choice,
          actionId: 'social',
          sceneSource: 'dormCoop',
          actorContactId: stageContact.id,
        );
        expect(preview.affinityContactId, 'senior');
        expect(preview.guaranteed['affinity'], 4);

        final prepared = CampusActionCoordinator.prepareChoice(
          CampusActionRequest(
            previousRun: run,
            actionId: 'social',
            scene: scene,
            choice: choice,
            sceneSource: 'dormCoop',
            rng: const _NoSparkRandom(),
            contact: CampusEncounterContact(
              id: stageContact.id,
              bond: stageContact.bond,
              name: stageContact.name,
            ),
          ),
        );
        expect(prepared, isNotNull);
        expect(prepared!.affinityByContact, {'senior': 4});
        expect(prepared.draft.socialNetwork['senior']?.familiarityPoints, 4);
        expect(prepared.draft.socialNetwork['roommate'], isNull);
        expect(prepared.episode, isNotNull);
        expect(prepared.episode!.affinity, 0);
      },
    );

    test(
      'explicit untracked choice.requiredContactId never silently falls back to the stage actor',
      () {
        final run = CampusRun.fresh(1003)..energy = 80;
        final scene = DialogueScene(
          sceneId: 'no_silent_fallback_story',
          contactId: 'roommate',
          speakerNameEn: 'Roommate',
          speakerNameZh: '室友',
          expressionTag: 'warm',
          linesEn: ['Line'],
          linesZh: ['台词'],
          choices: [
            DialogueChoice(
              choiceId: 'no_silent_fallback_story:untracked',
              labelEn: 'Talk to a one-off guest',
              labelZh: '和路人聊两句',
              requiredContactId: 'role:one_off_guest',
              contactDelta: 3,
              resultTextEn: 'Done.',
              resultTextZh: '完成。',
            ),
          ],
        );

        final choice = scene.choices.single;
        final target = campusResolveChoiceAffinityTarget(
          run,
          scene,
          choice,
          actorId: 'roommate',
        );
        expect(target.sceneActorContactId, 'roommate');
        expect(target.choiceContactId, isNull);
        expect(target.isExplicitThirdParty, isFalse);

        final preview = CampusStatPreviewEngine.previewChoice(
          run,
          scene,
          choice,
          actorContactId: 'roommate',
        );
        expect(preview.guaranteed['affinity'], isNull);
        expect(preview.affinityContactId, isNull);

        applyDialogueChoice(run, scene, choice, targetContactId: 'roommate');
        expect(run.socialNetwork, isEmpty);
      },
    );

    test(
      'regular: event with targetContactId (including peer: prefix) keeps interaction points, choice delta, preview, and affinityByContact strictly aligned',
      () {
        final run = CampusRun.fresh(1004)..energy = 80;
        final peerId = campusPeers.keys.first;
        final stageContact = campusTrackedTargetContact(run, 'peer:$peerId');
        expect(stageContact, isNotNull);
        expect(stageContact!.id, peerId);

        final scene = DialogueScene(
          sceneId: 'regular:peerMeal',
          contactId: null,
          speakerNameEn: 'Classmate',
          speakerNameZh: '同学',
          expressionTag: 'warm',
          linesEn: ['Grab dinner together after class?'],
          linesZh: ['下课一起去吃个饭？'],
          choices: [
            DialogueChoice(
              choiceId: 'regular_meal:chat',
              labelEn: 'Stay and chat over dinner',
              labelZh: '边吃边聊',
              contactDelta: 2,
              statDeltas: {'social': 1},
              resultTextEn: 'Dinner flies by.',
              resultTextZh: '这顿饭聊得很投机。',
            ),
          ],
        );

        final choice = scene.choices.single;
        final expectedRegularPoints = campusNetworkInteractionPoints(peerId);
        final expectedTotal = expectedRegularPoints + choice.contactDelta;

        final target = campusResolveChoiceAffinityTarget(
          run,
          scene,
          choice,
          actorId: 'peer:$peerId',
        );
        expect(target.sceneActorContactId, peerId);
        expect(target.regularNetworkContactId, peerId);
        expect(target.choiceContactId, peerId);

        final preview = CampusStatPreviewEngine.previewChoice(
          run,
          scene,
          choice,
          actionId: 'social',
          sceneSource: 'peerMeal',
          actorContactId: 'peer:$peerId',
        );
        expect(preview.affinityContactId, peerId);
        expect(preview.guaranteed['affinity'], expectedTotal);

        final prepared = CampusActionCoordinator.prepareChoice(
          CampusActionRequest(
            previousRun: run,
            actionId: 'social',
            scene: scene,
            choice: choice,
            sceneSource: 'peerMeal',
            pendingTargetContactId: 'peer:$peerId',
            rng: const _NoSparkRandom(),
            contact: CampusEncounterContact(
              id: stageContact.id,
              bond: stageContact.bond,
              name: stageContact.name,
            ),
          ),
        );
        expect(prepared, isNotNull);
        expect(prepared!.affinityByContact, {peerId: expectedTotal});
        expect(
          prepared.draft.socialNetwork[peerId]?.familiarityPoints,
          expectedTotal,
        );
        expect(prepared.draft.socialNetwork['roommate'], isNull);
        expect(prepared.episode, isNotNull);
        expect(prepared.episode!.affinity, expectedTotal);
        expect(prepared.draft.studentHistory[peerId], hasLength(1));
      },
    );

    test(
      'regular: event with an untracked role actor does not corrupt socialNetwork or silently credit default node',
      () {
        final run = CampusRun.fresh(1005)..energy = 80;
        final scene = DialogueScene(
          sceneId: 'regular:peerMeal',
          contactId: null,
          speakerNameEn: 'Clerk',
          speakerNameZh: '店员',
          expressionTag: 'neutral',
          linesEn: ['Here is your order.'],
          linesZh: ['您的餐好了。'],
          choices: [
            DialogueChoice(
              choiceId: 'regular_meal:pickup',
              labelEn: 'Say thanks',
              labelZh: '道谢取餐',
              contactDelta: 1,
              resultTextEn: 'You pick up the tray.',
              resultTextZh: '你端起餐盘。',
            ),
          ],
        );

        final choice = scene.choices.single;
        final target = campusResolveChoiceAffinityTarget(
          run,
          scene,
          choice,
          actorId: 'role:regular:peerMeal:Clerk',
        );
        expect(target.sceneActorContactId, isNull);
        expect(target.regularNetworkContactId, isNull);
        expect(target.choiceContactId, isNull);

        final preview = CampusStatPreviewEngine.previewChoice(
          run,
          scene,
          choice,
          actorContactId: 'role:regular:peerMeal:Clerk',
        );
        expect(preview.guaranteed['affinity'], isNull);
        expect(preview.affinityContactId, isNull);

        applyDialogueChoice(
          run,
          scene,
          choice,
          targetContactId: 'role:regular:peerMeal:Clerk',
        );
        expect(run.socialNetwork, isEmpty);
      },
    );
  });
}
