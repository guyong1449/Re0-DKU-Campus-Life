import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart' show resolvePostAnimationDialogue;
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/ui/campus_orientation_week.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_scene.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _milestones = <(String, String, List<int>)>[
  ('roommate', '室友', [1, 3, 4]),
  ('study_partner', '学习搭档', [4]),
  ('rival', '科研搭档', [1]),
  ('senior', '学长学姐', [2, 4]),
  ('mentor_club', '社团搭档', [1, 2, 3, 4]),
  ('crush_1', '心动线 1', [4]),
  ('crush_2', '心动线 2', [2, 4]),
  ('crush_3', '心动线 3', [2, 4]),
];

// Only explicitly reviewed templates omit their catalogue dimension. Course
// numbers do not change the generic classroom motion; workshop topic numbers
// change copy, not the scene spec. All other authored keys stay distinct.
String _previewTemplate(CampusTask task) {
  final parts = task.visualKey.split('/');
  if (task.visualKey == 'classroom:${task.course}' && task.course != null) {
    return 'classroom';
  }
  if (parts.length == 4 && parts.first == 'workshop' &&
      int.tryParse(parts.last) != null) {
    return parts.take(3).join('/');
  }
  return task.visualKey;
}

void main() {
  testWidgets('export current scene animation and its original copy',
      (tester) async {
    final root = Directory(Platform.environment['CAMPUS_PREVIEW_FRAMES']!);
    final focus = Platform.environment['CAMPUS_PREVIEW_ONLY'];
    const appearance = CampusAppearance();
    final run = CampusRun.fresh(306)
      ..crushIds.add('crush_1')
      ..studentHistory['crush_1'] = const [
        CampusRelationshipEpisode(
          id: 'relationship:crush_1:dating', bond: CampusBond.romance,
          contact: ('', ''), title: ('', ''), message: ('', ''),
          action: ('', ''), success: ('', ''), affinity: 0,
        ),
      ]
      ..socialNetwork['crush_1'] =
          CampusNetworkNode(level: 5, familiarityPoints: 100);
    final seen = <(String, String?, String?, String?, String?, bool)>{};
    final manifestOnly = Platform.environment['CAMPUS_PREVIEW_MANIFEST_ONLY'] == '1';
    final rows = <Map<String, Object?>>[];
    final mediaByPerformance = <String, String>{};
    final authoredCastByScene = <String, Set<String>>{};
    final previewPattern = focus == null ? null : RegExp(focus);
    bool selected(CampusTask task) => previewPattern == null ||
        previewPattern.hasMatch(task.visualKey) ||
        previewPattern.hasMatch(task.id);
    Future<void> capture(
      String group,
      CampusTask task,
      DialogueScene? copy, {
      CampusEventContact? contact,
      String? title,
      String? choice,
      String? endingId,
      String? eventId,
    }) async {
      if (!selected(task)) return;
      // Indexed first meetings already carry their own authored opening.
      final isFirstMeeting = task.id == 'dateMeet' && task.visualKey != task.id;
      final original = isFirstMeeting ? copy : copy ?? campusRegularDialogueScene(task.id);
      final variant = original?.visualVariant;
      final minigame = group == '小游戏';
      if (!seen.add((task.visualKey, task.sceneSource, choice, eventId, variant, minigame))) return;
      final spec = original == null
          ? campusSceneSpec(task, choiceId: choice)
          : campusSceneForDialogue(task, original, choiceId: choice);
      final repeats = spec.playback.loops && (choice == null || spec.loopsOnChoice);
      final route = repeats ? spec.travelLoop : null;
      if (repeats && spec.playback == CampusScenePlayback.offscreenWrap && route == null) {
        throw StateError('Missing travel clock for ${task.visualKey}');
      }
      final loopMs = route == null
          ? spec.ambientLoop.milliseconds
          : (route.cycleSeconds(spec.ambientLoop.milliseconds / 1000,
                    paired: !spec.isSolo) * 1000).round();
      final repeated = repeats && (route?.introMs ?? 0) == 0;
      const frameMs = 120;
      final length = repeated
          ? loopMs
          : repeats
              ? route!.introMs
              : spec.primaryMotionMilliseconds + frameMs;
      final holdDuration = repeated ? 0 : loopMs;
      final introFrames = (length / frameMs).round().clamp(1, length);
      final holdFrames = (holdDuration / frameMs).round();
      final id = [
        task.visualKey, if (task.sceneSource != null) task.sceneSource!,
        if (minigame) 'minigame',
        if (eventId != null && eventId != task.id) eventId,
        if (variant != null) variant,
        if (choice != null) choice,
      ].join('--').replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
      final template = _previewTemplate(task);
      // Explicitly distinct casts must not merge. An index alias with no cast
      // references the already-authored scene rather than rendering a random NPC.
      final opening = choice == null
          ? spec
          : original == null
              ? campusSceneSpec(task)
              : campusSceneForDialogue(task, original);
      final authoredCasts = authoredCastByScene.putIfAbsent(template, () => {});
      if (opening.visualContactId case final role?) {
        authoredCasts.add(role);
      } else if (contact != null && !opening.isSolo &&
          !template.startsWith('workshop/')) {
        authoredCasts.add(contact.styleKey);
      }
      String? castFor(CampusSceneSpec visuals) =>
          visuals.isSolo
              ? null
              : visuals.visualContactId ?? contact?.styleKey ??
                  (authoredCasts.length == 1
                      ? authoredCasts.single
                      : 'role:preview:$template');
      String fingerprint(CampusSceneSpec v) => jsonEncode([
        template, v.setting.name, v.activity.name, v.act.name, v.isSolo,
        v.ambientLoop.name, v.lighting.name, v.interaction?.name,
        v.cueMode.name, v.posterStyle.name,
        v.photographyWorkshop, v.galleryArtwork, v.dormLightsOut,
        v.convenienceStoreExterior, v.matchingUniformShirt?.toARGB32(),
        v.playback.name, v.primaryMotionMilliseconds, v.drawer.name,
        v.visualContactId, v.travelLoop?.name, v.loopsOnChoice, endingId, castFor(v),
      ]);
      final parentKey = fingerprint(opening);
      final performanceKey = jsonEncode([fingerprint(spec), choice, length, holdDuration, frameMs]);
      final shouldRender = !mediaByPerformance.containsKey(performanceKey);
      final mediaId = mediaByPerformance.putIfAbsent(performanceKey, () => id);
      if (!manifestOnly && shouldRender) {
        final key = GlobalKey();
        final styleKey = castFor(spec);
        final viewport = endingId != null
            ? CampusEndingScene(endingId: endingId, run: run,
                appearance: appearance, play: true)
            : CampusLiveEventViewport(
                task: task, spec: spec, appearance: appearance,
                npc: styleKey == null ? null
                    : campusPersonStyle(run, styleKey,
                        roommateIsWoman: appearance.look.isWoman),
                solo: spec.isSolo, requirePairedCast: true, settledChoiceId: choice,
              );
        await tester.pumpWidget(MaterialApp(
          home: Center(child: RepaintBoundary(key: key,
            child: SizedBox(width: 300, height: 128, child: viewport))),
        ));
        final folder = Directory('${root.path}/$id')..createSync(recursive: true);
        var lastMs = 0;
        for (var i = 0; i < introFrames + holdFrames; i++) {
          final ms = i < introFrames
              ? (length * i / introFrames).round()
              : length + (holdDuration * (i - introFrames) / holdFrames).round();
          await tester.pump(Duration(milliseconds: ms - lastMs));
          lastMs = ms;
          expect(tester.takeException(), isNull, reason: task.id);
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final frame = await boundary.toImage(pixelRatio: 1.25);
            final png = await frame.toByteData(format: ui.ImageByteFormat.png);
            frame.dispose();
            final name = i.toString().padLeft(5, '0');
            File('${folder.path}/$name.png')
                .writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
      }
      rows.add({
        'id': id,
        'key': task.visualKey,
        'mediaId': mediaId,
        'parentKey': parentKey,
        'template': template,
        'source': task.sceneSource,
        'eventId': eventId,
        'group': group,
        'title': title ?? task.title.$2,
        'duration': length,
        'frameMs': frameMs,
        'introFrames': introFrames,
        if (holdFrames > 0) 'holdDuration': holdDuration,
        'lighting': spec.lighting.name,
        'setting': spec.setting.name,
        'activity': spec.activity.name,
        'playback': repeated ? spec.playback.name : 'forward',
        'detail': [task.detail.$1, task.detail.$2],
        'copyStatus': original != null && (original.linesZh.any((line) => line.trim().isNotEmpty) ||
                original.linesEn.any((line) => line.trim().isNotEmpty) ||
                original.choices.isNotEmpty)
            ? 'dialogue'
            : task.detail.$1.trim().isNotEmpty || task.detail.$2.trim().isNotEmpty
                ? 'description'
                : group == '其他已注册场景'
                    ? 'visualOnly'
                    : 'noPublishedCopy',
        'copy': original?.toJson(),
        'choice': choice,
        if (variant != null) 'variant': variant,
      });
    }

    for (final entry in campusEventRegistry.byId.values) {
      final copy = entry.dialogueFor(run);
      final keys = entry is ScheduledCampusStory ? entry.sceneKeys : [entry.id];
      for (final key in keys) {
        final preferred = CampusTask(key, entry.title, entry.opening, 'life', 0, 0,
             sceneSource: entry is QueuedCampusStory ? entry.sceneSource : null);
        if (!selected(preferred)) continue;
        final spec = campusSceneSpec(preferred);
        final kind = entry is ScheduledCampusStory ? '定时活动' : '剧情事件';
        await capture(kind, preferred, copy,
            eventId: entry.id,
            contact: campusResolveStoryCast(run, copy, entry.cast,
                isSolo: spec.isSolo));
        for (final choice in copy.choices) {
          if (!choiceSceneSpecs
              .containsKey((preferred.visualKey, choice.choiceId))) {
            continue;
          }
          final choiceSpec =
              campusSceneSpec(preferred, run: run, choiceId: choice.choiceId);
          await capture(kind, preferred, copy,
              eventId: entry.id,
              title: '${entry.title.$2} · ${choice.labelZh}',
              choice: choice.choiceId,
              contact: campusResolveStoryCast(run, copy, entry.cast,
                  isSolo: choiceSpec.isSolo));
        }
      }
    }
    for (final route in campusIfRoutes) {
      final scenes = [
        route.stage1SceneFor(run),
        route.stage2SceneFor(run),
        route.stage3SceneFor(run)
      ];
      for (final stage in [1, 2, 3]) {
        final copy = scenes[stage - 1];
        final title = '${route.displayNameZh} · S$stage';
        final task =
            CampusTask(copy.sceneId, (title, title), ('', ''), 'life', 0, 0);
        final spec = campusSceneForDialogue(task, copy);
        final contact = spec.isSolo
            ? null
            : spec.visualContactId == null
                ? campusIfVisualContact(run, copy.sceneId, spec.speaker)
                : null;
        await capture('IF', task, copy, contact: contact);
        if (stage == 3) {
          for (final choice in copy.choices) {
            await capture('IF', task, copy,
                contact: contact,
                title: '$title · ${choice.labelZh}',
                choice: choice.choiceId);
          }
        }
      }
    }
    final ifVariantRuns = <String, List<(String, CampusRun Function())>>{
      'vainglory': [
        ('vainglory_data', () => CampusRun.fresh(306)..roguelikeCounters['vaingloryBCount'] = 2),
      ],
      'sloth': [
        ('sloth_game', () => CampusRun.fresh(306)..roguelikeCounters['gameCount'] = 2),
        ('sloth_stream', () => CampusRun.fresh(306)..roguelikeCounters['streamCount'] = 2),
      ],
      'galaxy_railway': [
        ('galaxy_stream', () => CampusRun.fresh(306)..memories.add('mem:started_stream')),
      ],
      'wanderer': [
        ('wanderer_light', () => CampusRun.fresh(306)..money = 0),
      ],
    };
    for (final route in campusIfRoutes) {
      final variants = ifVariantRuns[route.id];
      if (variants == null) continue;
      for (final (variantKey, makeRun) in variants) {
        final vRun = makeRun();
        final scenes = [
          route.stage1SceneFor(vRun),
          route.stage2SceneFor(vRun),
          route.stage3SceneFor(vRun),
        ];
        for (final stage in [1, 2, 3]) {
          final copy = scenes[stage - 1];
          final title = '${route.displayNameZh} ($variantKey) · S$stage';
          final task = CampusTask(copy.sceneId, (title, title), ('', ''), 'life', 0, 0);
          final spec = campusSceneForDialogue(task, copy);
          final contact = spec.isSolo
              ? null
              : spec.visualContactId == null
                  ? campusIfVisualContact(vRun, copy.sceneId, spec.speaker)
                  : null;
          await capture('IF', task, copy, contact: contact);
          if (stage == 3) {
            for (final choice in copy.choices) {
              await capture('IF', task, copy,
                  contact: contact,
                  title: '$title · ${choice.labelZh}',
                  choice: choice.choiceId);
            }
          }
        }
      }
    }
    for (final (node, name, _) in _milestones) {
      for (final level in [1, 2, 3, 4]) {
        final id = CampusMilestoneCopyCatalog.sceneId(node, level);
        final copy = CampusMilestoneCopyCatalog.forNode(node, level);
        final title = '$name · Lv.$level';
        final task = CampusTask(id, (title, title), copy.setup, 'social', 0, 0);
        await capture(
            '关系剧情',
            task,
            DialogueScene(
              sceneId: id,
              contactId: node,
              expressionTag: 'warm',
              speakerNameZh: name,
              speakerNameEn: '',
              linesZh: [copy.setup.$2, copy.line.$2],
              linesEn: [copy.setup.$1, copy.line.$1],
              choices: [
                DialogueChoice(
                    choiceId: 'network_reply:$node:$level',
                    labelEn: copy.reply.$1,
                    labelZh: copy.reply.$2,
                    resultTextEn: copy.replyResult.$1,
                    resultTextZh: copy.replyResult.$2),
                DialogueChoice(
                    choiceId: 'network_keep:$node:$level',
                    labelEn: copy.keep.$1,
                    labelZh: copy.keep.$2,
                    resultTextEn: copy.keepResult.$1,
                    resultTextZh: copy.keepResult.$2),
              ],
            ),
            contact: campusContactById(run, node));
      }
    }
    for (final task in campusOrientationScenes) {
      await capture('迎新', task, null,
          contact: campusContactById(run, 'peer:orientation-leader'));
    }
    for (final (group, task) in campusActivityIndex()) {
      final invitation = campusInvitationKey(task.id);
      final outingSource = group.$2 == '校园邀约' &&
              campusInvitationSceneId(invitation) != null
          ? invitation
          : group.$2 == '课程校外实践' ? task.id : null;
      final copy = outingSource != null
          ? resolvePostAnimationDialogue(CampusRun.fresh(306), 'life',
              sceneSource: outingSource, includeIfRoutes: false,
              includeMilestones: false)
          : task.id == 'dateMeet' && task.visualKey != task.id
              ? null
              : campusRegularDialogueScene(task.id);
      final openSpec = copy == null ? campusSceneSpec(task) : campusSceneForDialogue(task, copy); final autoContact = openSpec.isSolo ? null : openSpec.visualContactId != null ? campusContactById(run, openSpec.visualContactId!, fallbackName: openSpec.speaker) : task.id.startsWith('classroom:') && task.course != null ? campusContactById(run, 'professor:${run.instructor(task.course!).$2}') : copy != null ? (campusEventContact(run, copy) ?? campusAuthoredEventContact(run, copy, openSpec.speaker)) : null; await capture(group.$2, task, copy, contact: autoContact);
      if (copy == null) continue;
      final opening = campusSceneForDialogue(task, copy);
      for (final choice in copy.choices) {
        final result =
            campusSceneForDialogue(task, copy, choiceId: choice.choiceId);
        if (result == opening) continue;
        await capture(group.$2, task, copy,
            contact: autoContact, title: choice.labelZh, choice: choice.choiceId);
      }
    }
    for (final id in campusEndingSceneSources.keys) {
      final ending = r101EndingFor(id, run);
      final task = CampusTask('ending:$id',
        (ending.titleEn, ending.titleZh), (ending.monologueEn, ending.monologueZh),
        'life', 0, 0);
      await capture('结局', task, null, endingId: id);
    }
    expect(rows, isNotEmpty);
    File('${root.path}/manifest.json').writeAsStringSync(jsonEncode(rows));
  }, timeout: const Timeout(Duration(minutes: 35)));
}
