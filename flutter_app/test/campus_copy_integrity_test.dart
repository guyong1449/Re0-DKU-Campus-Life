import 'package:dku_amcs_os_simulator/domain/engine/campus_approved_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _cjk = RegExp(r'[\u4e00-\u9fff]');

const _bannedSubstrings = <String>[
  '这次没成，但后劲很大。',
  "Didn't work out this time—and it lingers.",
  '先把逻辑理清',
  '先留出余地',
  '试试专属联动',
  '让现场多出了一种新的解法',
  '现场同学',
  'Student on site',
  'You commit to the gamble',
  'Choose a gentler way out',
  'You step back before the moment',
  'You steady the moment',
];

const _unreplacedPlaceholders = <String>[
  '{对象名}',
  '{周四赴约结果}',
  '{thursdayDinnerResult}',
];

void _expectCleanText(String text,
    {required String context, bool english = false}) {
  expect(text.trim(), isNotEmpty, reason: '$context must not be blank');
  for (final banned in _bannedSubstrings) {
    expect(text, isNot(contains(banned)),
        reason: '$context contains banned fallback "$banned"');
  }
  for (final token in _unreplacedPlaceholders) {
    expect(text, isNot(contains(token)),
        reason: '$context still contains unreplaced placeholder "$token"');
  }
  if (english) {
    expect(_cjk.hasMatch(text), isFalse,
        reason: '$context (English) leaked CJK characters: "$text"');
  }
}

void _expectCleanScene(DialogueScene scene,
    {required String context, String? eventId}) {
  expect(scene.linesZh, isNotEmpty, reason: '$context linesZh empty');
  expect(scene.linesEn, hasLength(scene.linesZh.length),
      reason: '$context linesZh/linesEn length mismatch');
  for (var i = 0; i < scene.linesZh.length; i++) {
    _expectCleanText(scene.linesZh[i], context: '$context.linesZh[$i]');
    _expectCleanText(scene.linesEn[i],
        context: '$context.linesEn[$i]', english: true);
    if (eventId != null) {
      expect(scene.linesZh[i].trim(), isNot(eventId),
          reason: '$context lineZh equals raw event id');
      expect(scene.linesEn[i].trim(), isNot(eventId),
          reason: '$context lineEn equals raw event id');
    }
  }
  if (scene.speakerNameZh.isNotEmpty || scene.speakerNameEn.isNotEmpty) {
    _expectCleanText(scene.speakerNameZh, context: '$context.speakerNameZh');
    _expectCleanText(scene.speakerNameEn,
        context: '$context.speakerNameEn', english: true);
  }
  expect(scene.choices, isNotEmpty, reason: '$context has no choices');
  for (final choice in scene.choices) {
    final c = '$context.${choice.choiceId}';
    _expectCleanText(choice.labelZh, context: '$c.labelZh');
    _expectCleanText(choice.labelEn, context: '$c.labelEn', english: true);
    _expectCleanText(choice.resultTextZh, context: '$c.resultTextZh');
    _expectCleanText(choice.resultTextEn,
        context: '$c.resultTextEn', english: true);
    if (choice.isRisky) {
      _expectCleanText(choice.riskMissTextZh ?? '',
          context: '$c.riskMissTextZh');
      _expectCleanText(choice.riskMissTextEn ?? '',
          context: '$c.riskMissTextEn', english: true);
      final nearZh = choice.riskNearTextZh ?? '';
      final nearEn = choice.riskNearTextEn ?? '';
      if (nearZh.isNotEmpty || nearEn.isNotEmpty) {
        _expectCleanText(nearZh, context: '$c.riskNearTextZh');
        _expectCleanText(nearEn, context: '$c.riskNearTextEn', english: true);
      }
    }
  }
}

void main() {
  testWidgets('Dashboard peerInvite opens its paired cafe scene',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 7)..energy = 60;
    const entry = CampusTask('peerInvite', ('', ''), ('', ''), 'life', 1, 1,
        sceneSource: 'peerInvite');
    final dialogue = resolvePostAnimationDialogue(run, 'social',
        sceneSource: entry.sceneSource,
        suppressStoryMilestone: true,
        allowApproved: true);
    expect(dialogue.sceneId, 'regular:peerInvite');
    _expectCleanScene(dialogue, context: 'resolved:peerInvite');

    final task = campusVisualTaskForDialogue(entry, dialogue.sceneId);
    expect(task, same(entry));
    final spec = campusSceneSpec(task);
    expect(spec.setting, CampusSetting.cafe);
    expect(spec.activity, CampusSceneActivity.drink);
    expect(spec.isSolo, isFalse);
    expect(spec.speaker, (dialogue.speakerNameEn, dialogue.speakerNameZh));

    final contact = campusAuthoredEventContact(run, dialogue, spec.speaker);
    expect(contact, isNotNull);
    await tester.pumpWidget(MaterialApp(
      home: CampusLiveEventViewport(
        task: task,
        spec: spec,
        appearance: const CampusAppearance(),
        npc: campusPersonStyle(run, contact!.styleKey),
        active: true,
        reduced: true,
        solo: false,
        requirePairedCast: true,
      ),
    ));
    final dynamic painter =
        tester.widget<CustomPaint>(find.byType(CustomPaint).last).painter;
    expect(painter.paintedResolvedPartnerCount, greaterThan(0));
  });

  test('all routine catalog entries resolve playable dialogue and visuals', () {
    for (final id in CampusRoutineCopyCatalog.byId.keys) {
      final scene = campusRegularDialogueScene(id);
      expect(scene, isNotNull, reason: 'Routine "$id" has no dialogue');
      _expectCleanScene(scene!, context: 'routine:$id', eventId: id);
      final entry =
          CampusTask(id, ('', ''), ('', ''), 'life', 1, 1, sceneSource: id);
      final task = campusVisualTaskForDialogue(entry, scene.sceneId);
      final spec = campusSceneSpec(task);
      final registration = campusSceneRegistry[id];
      expect(registration, isNotNull, reason: id);
      expect(spec.setting, registration!.setting, reason: id);
      expect(spec.activity, registration.activity, reason: id);
    }
  });

  test(
      'all campusExtraEvents are complete, bilingual, fallback-free, and speaker-aligned',
      () {
    final runs = [
      CampusRun.fresh(11, campaignWeeks: 7)..totalWeekPlayed = 5,
      CampusRun.fresh(22, campaignWeeks: 24)..totalWeekPlayed = 10,
    ];
    for (final event in campusExtraEvents) {
      for (final run in runs) {
        final title = event.titleFor(run);
        final intro = event.introFor(run);
        _expectCleanText(title.$1,
            context: '${event.id}.titleEn', english: true);
        _expectCleanText(title.$2, context: '${event.id}.titleZh');
        expect(title.$1.trim(), isNot(event.id));
        expect(title.$2.trim(), isNot(event.id));
        _expectCleanText(intro.$1,
            context: '${event.id}.introEn', english: true);
        _expectCleanText(intro.$2, context: '${event.id}.introZh');

        final scene = event.dialogueFor(run);
        _expectCleanScene(scene,
            context: 'extra:${event.id}', eventId: event.id);
        if (event.id == 'materials_sem_queue') {
          expect(
            scene.choices
                .singleWhere((choice) =>
                    choice.choiceId == 'extra_risk:materials_sem_queue')
                .isRisky,
            isTrue,
          );
        }
        final entry = CampusTask(
          event.id,
          title,
          intro,
          switch (event.actionId) {
            'class' => 'academic',
            'research' => 'research',
            _ => 'life',
          },
          1,
          1,
          sceneSource: event.sceneSource,
        );
        final task = campusVisualTaskForDialogue(entry, scene.sceneId);
        expect(task.id, event.id, reason: scene.sceneId);
        expect(campusSceneSpec(task), same(campusSceneRegistry[event.id]),
            reason: scene.sceneId);
        expect(scene.speakerNameZh, isNot(event.titleZh),
            reason: '${event.id} speakerNameZh must not fall back to titleZh');
        expect(scene.speakerNameEn, isNot(event.titleEn),
            reason: '${event.id} speakerNameEn must not fall back to titleEn');
      }
    }
  });

  test('all approvedCampusEvents resolve bilingual dialogue and scene variants',
      () {
    final run = CampusRun.fresh(33, campaignWeeks: 7)..totalWeekPlayed = 4;
    for (final event in approvedCampusEvents) {
      final scene = event.dialogueFor(run);
      _expectCleanScene(scene,
          context: 'approved:${event.id}', eventId: event.id);
      final sceneKey = event.sceneKeyFor(run);
      final entry = CampusTask(
        sceneKey,
        event.title,
        event.bodyFor(run),
        'life',
        1,
        1,
        sceneSource: sceneKey,
      );
      final task = campusVisualTaskForDialogue(entry, scene.sceneId);
      expect(task.id, sceneKey, reason: event.id);
      expect(campusSceneSpec(task), same(campusSceneRegistry[sceneKey]),
          reason: '${event.id}:$sceneKey');
    }
  });

  test('all 16 weekly outings resolve cleanly and have scene registrations',
      () {
    const outingIds = [
      'exhibit',
      'campusCatPlay',
      'tieredShorts',
      'filmScoreRoom',
      'bayBoardGame',
      'homeMatch',
      'band',
      'clubMusical',
      'bayRide',
      'alumniCoffee',
      'fieldTripWanxiang',
      'fieldTripFilmArchive',
      'fieldTripYipuGarden',
      'fieldTripMuseumOfWu',
      'couplets',
      'dragonBoat',
    ];
    final run = CampusRun.fresh(55, campaignWeeks: 7)
      ..energy = 70
      ..money = 200;
    for (final id in outingIds) {
      final outing = campusRotatingOuting(id);
      expect(outing, isNotNull, reason: 'Missing outing $id');
      final entry = CampusTask(id, outing!.title, outing.detail, 'life', 1, 1,
          sceneSource: id);
      final scene = resolvePostAnimationDialogue(run, 'life',
          sceneSource: entry.sceneSource,
          suppressStoryMilestone: true,
          allowApproved: true);
      expect(scene.sceneId, 'regular:$id');
      _expectCleanScene(scene, context: 'outing:$id', eventId: id);
      final task = campusVisualTaskForDialogue(entry, scene.sceneId);
      expect(campusSceneSpec(task), same(campusSceneRegistry[id]), reason: id);
    }
  });

  test('faculty and regular peers gain affinity without scheduling a scene',
      () {
    const professor = 'professor:\u5468\u4ee5\u5b89';
    final run = CampusRun.fresh(306);
    final faculty = recordCampusContactInteraction(
      run.socialNetwork,
      professor,
      'class:first',
      20,
    );
    final peer = recordCampusContactInteraction(
      run.socialNetwork,
      'che',
      'meal:first',
      20,
    );
    expect(faculty.level, 2);
    expect(peer.level, 2);
    expect(faculty.pendingMilestoneLevels, isEmpty);
    expect(peer.pendingMilestoneLevels, isEmpty);
    expect(takeCampusNetworkMilestone(run), isNull);

    recordCampusNetworkInteraction(run, 'dormCoop');
    const entry = CampusTask('noodlePickup', ('', ''), ('', ''), 'life', 1, 1,
        sceneSource: 'noodlePickup');
    final scene = resolvePostAnimationDialogue(run, 'meal',
        sceneSource: entry.sceneSource);
    expect(scene.sceneId, 'network_milestone:roommate:1');
    _expectCleanScene(scene, context: scene.sceneId);
    final task = campusVisualTaskForDialogue(entry, scene.sceneId);
    expect(task.id, scene.sceneId);
    final spec = campusSceneSpec(task);
    expect(spec.setting, CampusSetting.dorm);
    expect(spec.isSolo, isFalse);
    expect(takeCampusNetworkMilestone(run), isNull);
    expect(faculty.recentInteractions, ['class:first']);
  });

  test('each authored relationship track has four distinct bilingual scenes',
      () {
    const tracks = [
      'roommate',
      'study_partner',
      'senior',
      'rival',
      'mentor_club',
      ...CampusClassmateRoster.crushSlots,
    ];
    final dialogueLines = <(String, String)>{};
    for (final nodeId in tracks) {
      for (var level = 1; level <= 4; level++) {
        final copy = CampusMilestoneCopyCatalog.forNode(nodeId, level);
        final sceneId = CampusMilestoneCopyCatalog.sceneId(nodeId, level);
        expect(
            CampusMilestoneCopyCatalog.parseSceneId(sceneId)?.nodeId, nodeId);
        expect(dialogueLines.add(copy.line), isTrue, reason: sceneId);
        for (final text in [
          copy.setup,
          copy.line,
          copy.reply,
          copy.replyResult,
          copy.keep,
          copy.keepResult,
        ]) {
          _expectCleanText(text.$1, context: sceneId, english: true);
          _expectCleanText(text.$2, context: sceneId);
        }
      }
    }
    expect(dialogueLines, hasLength(32));
    expect(
      () => CampusMilestoneCopyCatalog.forNode('unknown_node_xyz', 1),
      throwsStateError,
    );
  });

  test('three crushes can each trigger their own scene at the same level', () {
    final run = CampusRun.fresh(306);
    const entry = CampusTask('noodlePickup', ('', ''), ('', ''), 'life', 1, 1,
        sceneSource: 'noodlePickup');
    for (final nodeId in CampusClassmateRoster.crushSlots) {
      recordCampusNetworkInteraction(run, 'dateMeet', contactId: nodeId);
    }
    final names = <String>{};
    for (final nodeId in CampusClassmateRoster.crushSlots) {
      final scene = resolvePostAnimationDialogue(run, 'meal',
          sceneSource: entry.sceneSource);
      expect(scene.sceneId, 'network_milestone:$nodeId:1');
      expect(scene.contactId, nodeId);
      _expectCleanScene(scene, context: scene.sceneId);
      final task = campusVisualTaskForDialogue(entry, scene.sceneId);
      expect(task.id, scene.sceneId);
      final spec = campusSceneSpec(task);
      expect(spec.setting, switch (nodeId) {
        'crush_1' => CampusSetting.lake,
        'crush_2' => CampusSetting.cafe,
        'crush_3' => CampusSetting.coveredWalk,
        _ => throw StateError('Unexpected crush: $nodeId'),
      });
      expect(spec.isSolo, isFalse);
      final name = run.classmateName(nodeId).$1;
      expect(scene.speakerNameEn, contains(name));
      expect(names.add(name), isTrue);
      final reply = scene.choices.first;
      final before = run.crushTargets[nodeId]!.familiarityPoints;
      applyDialogueChoice(run, scene, reply);
      expect(run.crushTargets[nodeId]!.familiarityPoints, greaterThan(before));
    }
    expect(takeCampusNetworkMilestone(run), isNull);
  });

  test('all unlockedChoiceTag items have dedicated bilingual choice copy', () {
    final linked =
        campusItems.where((item) => item.unlockedChoiceTag != null).toList();
    expect(linked.length, greaterThanOrEqualTo(13));
    for (final item in linked) {
      _expectCleanText(item.choiceLabelZh ?? '',
          context: 'item:${item.id}.choiceLabelZh');
      _expectCleanText(item.choiceLabelEn ?? '',
          context: 'item:${item.id}.choiceLabelEn', english: true);
      _expectCleanText(item.choiceResultZh ?? '',
          context: 'item:${item.id}.choiceResultZh');
      _expectCleanText(item.choiceResultEn ?? '',
          context: 'item:${item.id}.choiceResultEn', english: true);
    }
  });

  test('all 11 IF routes have complete bilingual copy', () {
    expect(campusIfStoryCopies.length, greaterThanOrEqualTo(11));
    for (final entry in campusIfStoryCopies.entries) {
      final id = entry.key;
      final c = entry.value;
      _expectCleanText(c.nameEn, context: 'if:$id.nameEn', english: true);
      _expectCleanText(c.stage1Zh, context: 'if:$id.stage1Zh');
      _expectCleanText(c.stage1En, context: 'if:$id.stage1En', english: true);
      _expectCleanText(c.stage2Zh, context: 'if:$id.stage2Zh');
      _expectCleanText(c.stage2En, context: 'if:$id.stage2En', english: true);
      _expectCleanText(c.stage3Zh, context: 'if:$id.stage3Zh');
      _expectCleanText(c.stage3En, context: 'if:$id.stage3En', english: true);
      _expectCleanText(c.enterResultZh, context: 'if:$id.enterResultZh');
      _expectCleanText(c.enterResultEn,
          context: 'if:$id.enterResultEn', english: true);
      _expectCleanText(c.declineResultZh, context: 'if:$id.declineResultZh');
      _expectCleanText(c.declineResultEn,
          context: 'if:$id.declineResultEn', english: true);
    }
  });

  test('weekly class session exposes all 4 choices including practice and ask',
      () {
    final run = CampusRun.fresh(77, campaignWeeks: 7)
      ..enrolledCourseIds = ['COMPSCI 101']
      ..majorId = 'amcs';
    final session = CampusWeeklyClassEngine.buildSession(run);
    _expectCleanScene(session.dialogue, context: 'weekly_class');
    final spec = campusWeeklyClassSceneSpec(session);
    expect(spec.setting, CampusSetting.tieredHall);
    expect(spec.activity.name, session.activity.name);
    expect(spec.speaker, session.professor);
    expect(spec.isSolo, isFalse);
    final ids = session.dialogue.choices.map((c) => c.choiceId).toSet();
    expect(
      ids,
      containsAll({
        WeeklyClassBuff.notes.choiceId,
        WeeklyClassBuff.practice.choiceId,
        WeeklyClassBuff.ask.choiceId,
        WeeklyClassBuff.skip.choiceId,
      }),
    );
  });
}
