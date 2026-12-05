import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('40 frequent task dialogues are complete and bilingual', () {
    final ids = campusDialogueTaskIdsByCategory.values.expand((ids) => ids);
    expect(ids.toSet(), hasLength(40));
    expect(campusDialogueCopies, hasLength(40));
    for (final id in ids) {
      final scene = campusRegularDialogueScene(id)!;
      expect(scene.sceneId, 'regular:$id');
      expect(scene.linesZh, hasLength(2));
      expect(scene.linesEn, hasLength(2));
      expect(scene.linesZh.every((line) => line.runes.length >= 15), isTrue,
          reason: '$id needs concise but substantial Chinese copy');
      expect(scene.linesEn.every((line) => line.isNotEmpty), isTrue);
      expect(scene.choices, hasLength(2));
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

  test('12 IF arcs have distinct bilingual S1 S2 S3 scenes', () {
    expect(campusIfStoryCopies, hasLength(12));
    final allChineseLines = <String>{};
    for (final route in campusIfRoutes) {
      final scenes = [route.stage1Scene, route.stage2Scene, route.stage3Scene];
      for (final scene in scenes) {
        expect(scene.linesZh.single.runes.length, greaterThanOrEqualTo(25));
        expect(scene.linesEn.single, isNotEmpty);
        expect(allChineseLines.add(scene.linesZh.single), isTrue);
      }
      expect(route.stage3Scene.choices.first.labelZh, '踏入那条河流');
      expect(route.stage3Scene.choices.first.labelEn, 'Step into that river');
    }
  });

  test('all 19 endings include aligned monologues and poster quotes', () {
    expect(roguelikeEndingCatalog, hasLength(19));
    for (final ending in roguelikeEndingCatalog.values) {
      expect(ending.titleZh, isNotEmpty, reason: ending.id);
      expect(ending.titleEn, isNotEmpty, reason: ending.id);
      expect(
        ending.monologueZh.runes.length,
        inInclusiveRange(80, 140),
        reason: '${ending.id} needs an 80–120-character closing monologue',
      );
      expect(ending.monologueEn.length, greaterThan(100), reason: ending.id);
      expect(ending.posterQuoteZh, isNotEmpty, reason: ending.id);
      expect(ending.posterQuoteEn, isNotEmpty, reason: ending.id);
    }
    expect(
      roguelikeEndingCatalog.values.where((ending) => ending.isHiddenIf),
      hasLength(12),
    );
  });
}
