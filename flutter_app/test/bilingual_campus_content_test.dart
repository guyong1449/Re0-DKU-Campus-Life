import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('authored routine task dialogues are bilingual', () {
    final ids = CampusRoutineCopyCatalog.byId.keys;
    expect(ids, hasLength(21));
    for (final id in ids) {
      final copy = CampusRoutineCopyCatalog.byId[id]!;
      expect(copy.setupZh, isNotEmpty, reason: id);
      expect(copy.setupEn, isNotEmpty, reason: id);
      expect(copy.promptZh, isNotEmpty, reason: id);
      expect(copy.promptEn, isNotEmpty, reason: id);
      final scene = campusRegularDialogueScene(id);
      if (scene == null) continue;
      expect(scene.sceneId, 'regular:$id');
      expect(scene.linesZh, isNotEmpty);
      expect(scene.linesEn, hasLength(scene.linesZh.length));
      expect(scene.linesZh.every((line) => line.runes.length >= 10), isTrue,
          reason: '$id needs concise approved Chinese copy');
      expect(scene.linesEn.every((line) => line.isNotEmpty), isTrue);
      expect(scene.choices.length, greaterThanOrEqualTo(2), reason: id);
      for (final choice in scene.choices) {
        expect(choice.labelZh, isNotEmpty);
        expect(choice.labelEn, isNotEmpty);
        expect(choice.resultTextZh, isNotEmpty);
        expect(choice.resultTextEn, isNotEmpty);
      }
      expect(
        DialogueScene.fromJson(scene.toJson()).toJson(),
        scene.toJson(),
      );
    }
  });

  test('11 R10.1 IF arcs keep distinct frozen Chinese S1 S2 S3 scenes', () {
    expect(campusIfStoryCopies, hasLength(11));
    final allChineseLines = <String>{};
    for (final route in campusIfRoutes) {
      final scenes = [route.stage1Scene, route.stage2Scene, route.stage3Scene];
      for (final scene in scenes) {
        expect(scene.linesZh.every((line) => line.isNotEmpty), isTrue);
        expect(scene.linesEn.every((line) => line.isNotEmpty), isTrue);
      }
      expect(allChineseLines.add(route.story.stage1Zh), isTrue);
      expect(allChineseLines.add(route.story.stage2Zh), isTrue);
      expect(allChineseLines.add(route.story.stage3Zh), isTrue);
      expect(route.stage3Scene.choices.first.labelZh, route.story.enterZh);
      expect(route.stage3Scene.choices.last.labelZh, route.story.declineZh);
      expect(route.stage3Scene.choices.first.labelEn, route.story.enterEn);
      expect(route.stage3Scene.choices.last.labelEn, route.story.declineEn);
      expect(route.stage1Scene.choices.single.labelZh, isNot(contains('IF')));
      expect(route.stage1Scene.choices.single.labelEn, isNot(contains('IF')));
      final stage2Follow = route.stage2Scene.choices.singleWhere(
        (choice) => choice.choiceId == 'if_stage2_follow:${route.id}',
      );
      expect(stage2Follow.labelZh, isNot(contains('IF')));
      expect(stage2Follow.labelEn, isNot(contains('IF')));
      expect(
        stage2Follow.resultTextZh,
        isNot(route.story.stage2Zh),
      );
    }
  });

  test('all 18 endings include complete bilingual poster copy', () {
    expect(roguelikeEndingCatalog, hasLength(20));
    for (final ending in roguelikeEndingCatalog.values) {
      expect(ending.titleZh, isNotEmpty, reason: ending.id);
      expect(ending.titleEn, isNotEmpty, reason: ending.id);
      expect(ending.monologueZh.runes.length, greaterThan(50),
          reason: ending.id);
      expect(ending.monologueEn.trim(), isNotEmpty, reason: ending.id);
      expect(ending.posterQuoteZh.trim(), isEmpty, reason: ending.id);
      expect(ending.posterQuoteEn.trim(), isEmpty, reason: ending.id);
    }
    expect(
      roguelikeEndingCatalog.values.where((ending) => ending.isHiddenIf),
      hasLength(11),
    );
  });

  test('R101 events never expose internal ids as English copy', () {
    for (final event
        in campusExtraEvents.where((event) => event.group == 'r101')) {
      expect(event.titleEn.trim(), isNotEmpty, reason: event.id);
      expect(event.lineEn.trim(), isNotEmpty, reason: event.id);
      expect(event.titleEn, isNot(event.id), reason: event.id);
      expect(event.lineEn, isNot(event.id), reason: event.id);
      for (final choice in event.dialogue.choices) {
        expect(choice.labelEn.trim(), isNotEmpty, reason: choice.choiceId);
        expect(choice.resultTextEn.trim(), isNotEmpty, reason: choice.choiceId);
        expect(choice.labelEn, isNot(choice.choiceId), reason: choice.choiceId);
        expect(choice.resultTextEn, isNot(choice.choiceId),
            reason: choice.choiceId);
        expect(choice.resultTextZh, isNot(choice.labelZh),
            reason: choice.choiceId);
      }
    }
  });
}
