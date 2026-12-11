import 'dart:convert';

import '../models/campus_dialogue.dart';
import 'campus_copy_config.dart';
import 'campus_metadata.g.dart';

String? campusRoutineContactId(String actionId) => switch (actionId) {
      'dormCoop' => 'roommate',
      'gcc' => 'study_partner',
      'lab' || 'offlineDemo' => 'rival',
      'peerMeal' => 'roommate',
      'dateMeet' => 'crush',
      'expo' ||
      'fair' ||
      'hackTeam' ||
      'clubMusical' ||
      'photoCrit' ||
      'fridayRun' ||
      'bayBoardGame' =>
        'mentor_club',
      'officeMap' || 'alumniCoffee' => 'professor:@active',
      _ => null,
    };

String _routineMood(String id, String category) => switch (id) {
      'dateMeet' => 'shy',
      'hackTeam' || 'fridayRun' || 'bayBoardGame' => 'competitive',
      'lab' || 'offlineDemo' || 'officeMap' || 'gcc' => 'quiet',
      _ when category == 'academic' => 'quiet',
      _ => 'warm',
    };

DialogueScene _authoredActivity(String id, List<DialogueChoice> choices) {
  final structured = CampusRoutineCopyCatalog.byId[id];
  if (structured == null) {
    throw StateError(
      'Missing authored routine copy for "$id" in CampusRoutineCopyCatalog. '
      'Silent fallback copy is disabled.',
    );
  }
  return DialogueScene(
    sceneId: 'regular:$id',
    contactId: campusRoutineContactId(id),
    speakerNameZh: structured.speakerZh,
    speakerNameEn: structured.speakerEn,
    expressionTag: _routineMood(id, structured.category),
    linesZh: [
      structured.setupZh,
      if (structured.promptZh.trim().isNotEmpty) structured.promptZh,
    ],
    linesEn: [
      structured.setupEn,
      if (structured.promptEn.trim().isNotEmpty) structured.promptEn,
    ],
    choices: choices,
  );
}

final Map<String, List<DialogueChoice>> _routineDialogueChoices =
    Map.unmodifiable({
  for (final entry in ((jsonDecode(campusRoutineDialoguesJson)
          as Map<String, dynamic>)['choices'] as Map<String, dynamic>)
      .entries)
    entry.key: List<DialogueChoice>.unmodifiable([
      for (final raw in entry.value as List)
        DialogueChoice.fromJson(Map<String, dynamic>.from(raw as Map)),
    ]),
});

DialogueScene? campusRegularDialogueScene(String actionId) {
  final choices = _routineDialogueChoices[actionId];
  if (choices == null) return null;
  return _authoredActivity(actionId, choices);
}
