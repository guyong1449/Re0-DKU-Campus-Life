import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('authored copy beats the action that happened to open it', () {
    for (final entryId in ['meal', 'class', 'work']) {
      final entry = CampusTask(entryId, ('', ''), ('', ''), 'life', 0, 0);
      final task =
          campusVisualTaskForDialogue(entry, 'extra:gym_badminton_deuce');
      expect(task.id, 'gym_badminton_deuce');
      expect(campusSceneSpec(task).setting, CampusSetting.badmintonHall);
    }
    const variant = CampusTask('dateMeet', ('', ''), ('', ''), 'social', 0, 0,
        sceneSource: 'fair');
    final selected = campusVisualTaskForDialogue(variant, 'regular:dateMeet');
    expect(selected, same(variant));
    expect(campusSceneSpec(selected).setting, CampusSetting.posterHall);
  });

  final run = CampusRun.fresh(306);
  const settings = {
    'roommate': CampusSetting.dorm,
    'senior': CampusSetting.academicFront,
    'rival': CampusSetting.cubicles,
    'mentor_club': CampusSetting.posterHall,
    'study_partner': CampusSetting.library,
    'crush': CampusSetting.bayBalcony,
  };

  for (final entry in settings.entries) {
    testWidgets('story gives the scene and dialogue the same ${entry.key}',
        (tester) async {
      final id = 'network_milestone:${entry.key}:2';
      final names = campusRecurringContacts[entry.key] ?? ('Companion', '同伴');
      final dialogue = DialogueScene(
        sceneId: id,
        speakerNameEn: names.$1,
        speakerNameZh: names.$2,
        expressionTag: 'bond_level_2',
      );
      final task = CampusTask(id, ('Story', '关系剧情'), ('', ''), 'social', 1, 1);
      final contact = campusEventContact(run, dialogue)!;
      final spec = campusSceneSpec(task);
      final look = campusPersonStyle(run, contact.styleKey);
      expect(contact.id, entry.key == 'crush' ? run.activeCrushId : entry.key);
      expect(spec.setting, entry.value);
      expect(spec.isSolo, isFalse);
      await tester.pumpWidget(MaterialApp(
        home: CampusLiveEventViewport(
          task: task,
          spec: spec,
          appearance: const CampusAppearance(),
          npc: look,
          active: true,
          reduced: true,
          solo: false,
          requirePairedCast: true,
        ),
      ));
      final dynamic painter =
          tester.widget<CustomPaint>(find.byType(CustomPaint).last).painter;
      expect(painter.npcStyle, same(look));
      expect(painter.paintedNonPlayerCount, greaterThan(0));
    });
  }

  test('the first Crush slot uses its authored lake scene and partner', () {
    const previous = CampusTask('meal', ('', ''), ('', ''), 'life', 1, 1);
    const sceneId = 'network_milestone:crush_1:1';
    final task = campusVisualTaskForDialogue(previous, sceneId);
    final spec = campusSceneSpec(task);
    final contact = campusEventContact(
      run,
      DialogueScene(
        sceneId: sceneId,
        speakerNameZh: '',
        expressionTag: 'bond_level_1',
      ),
    );
    expect(task.id, sceneId);
    expect(spec.setting, CampusSetting.lake);
    expect(spec.isSolo, isFalse);
    expect(contact?.styleKey, 'contact-crush_1');
    expect(campusPersonStyle(run, contact!.styleKey).code,
        campusPersonStyle(run, 'contact-crush').code);
    final other = campusContactById(run, 'crush_2');
    expect(other.name, isNot(contact.name));
    expect(campusPersonStyle(run, other.styleKey).code,
        isNot(campusPersonStyle(run, contact.styleKey).code));
  });

  test('a named story participant uses the authored name, not a preset peer',
      () {
    final scene = DialogueScene(
        sceneId: 'extra:curation_labels',
        speakerNameEn: 'Xiao Rong',
        speakerNameZh: '小绒',
        expressionTag: 'talk');
    final contact = campusEventContact(run, scene)!;
    expect(contact.name, ('Xiao Rong', '小绒'));
    expect(contact.styleKey, isNot(startsWith('peer:')));
  });

  test('an interview subject is not the mock interviewer', () {
    const task =
        CampusTask('source', ('Interview', '采访'), ('', ''), 'social', 1, 1);
    final dialogue = DialogueScene(
        sceneId: 'source',
        speakerNameEn: 'Interviewee',
        speakerNameZh: '受访者',
        expressionTag: 'talk');
    final contact = campusEventContact(run, dialogue)!;
    expect(contact.styleKey, 'npc:interview-speaker');
    expect(campusSceneSpec(task).speaker, ('Interviewee', '受访者'));
  });

  for (final id in [
    'health_community_survey',
    'interactive_installation',
    'behavior_replication_check',
    'ppe_argument_map',
  ]) {
    testWidgets('research scene $id renders the externally resolved partner',
        (tester) async {
      final task =
          CampusTask(id, ('Research', '调研'), ('', ''), 'academic', 1, 1);
      final spec = campusSceneSpec(task);
      final look = campusPersonStyle(run, 'npc:interview-speaker');
      await tester.pumpWidget(MaterialApp(
        home: CampusLiveEventViewport(
          task: task,
          spec: spec,
          appearance: const CampusAppearance(),
          npc: look,
          active: true,
          reduced: true,
          solo: false,
          requirePairedCast: true,
        ),
      ));
      final dynamic painter =
          tester.widget<CustomPaint>(find.byType(CustomPaint).last).painter;
      expect(painter.npcStyle, same(look));
      expect(painter.paintedResolvedPartnerCount, greaterThan(0));
    });
  }

  test('scene painters never hardcode raw CampusNpcStyle numeric codes', () {
    final dir = Directory('lib/ui/widgets');
    final pattern = RegExp(r'\bCampusNpcStyle\(\s*\d+');
    final offenders = <String>[];
    for (final file in dir.listSync().whereType<File>()) {
      if (!file.path.endsWith('.dart') ||
          file.path.endsWith('campus_npc_style.dart')) {
        continue;
      }
      final content = file.readAsStringSync();
      if (pattern.hasMatch(content)) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
