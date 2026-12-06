import '../../domain/engine/campus_extra_events.dart';
import '../../domain/models/campus_dialogue.dart';

const _dinnerId = 'ev_dayuwan_new_spot';
const _dinnerTitle = 'A new restaurant in Dayuwan';
const _dinnerIntro =
    'Friends book a table at a new restaurant in Dayuwan and agree to split dinner. You can stay out for dessert, take a walk, or head back to finish your assignment.';

String campusEventTitleEn(CampusExtraEvent event) =>
    event.id == _dinnerId && event.titleEn == event.id
        ? _dinnerTitle
        : event.titleEn;

String campusEventIntroEn(CampusExtraEvent event) =>
    event.id == _dinnerId && event.lineEn == event.id
        ? _dinnerIntro
        : event.lineEn;

DialogueScene campusEventDisplayDialogue(DialogueScene scene) {
  if (scene.sceneId != 'extra:$_dinnerId' ||
      !scene.linesEn.contains(_dinnerId)) {
    return scene;
  }
  const options = {
    '$_dinnerId:a': (
      'Go for dessert by the lake after dinner',
      'You pay your share and stay for dessert until closing time.',
    ),
    '$_dinnerId:b': (
      'Order what you like and pay your share',
      'You finish dinner and keep talking outside in the evening breeze.',
    ),
    '$_dinnerId:c': (
      'Head back to campus after the main course',
      'You send your share of the bill and finish your assignment back on campus.',
    ),
  };
  return DialogueScene(
    sceneId: scene.sceneId,
    speakerNameZh: scene.speakerNameZh,
    speakerNameEn: _dinnerTitle,
    expressionTag: scene.expressionTag,
    linesZh: scene.linesZh,
    linesEn: const [_dinnerIntro],
    choices: [
      for (final choice in scene.choices)
        if (options[choice.choiceId] case final copy?)
          DialogueChoice.fromJson({
            ...choice.toJson(),
            'labelEn': copy.$1,
            'resultTextEn': copy.$2,
          })
        else
          choice,
    ],
  );
}
