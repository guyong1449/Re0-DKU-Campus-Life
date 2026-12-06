import '../../domain/engine/campus_extra_events.dart';
import '../../domain/models/campus_dialogue.dart';

const _dinnerId = 'ev_dayuwan_new_spot';
const _dinnerTitle = 'A new restaurant in Dayuwan';
const _dinnerIntro =
    'Your friends want to try the new place in Dayuwan. The menu is pricier than you expected.';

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
      'Order the house specialties and cover the table',
      'Everyone thanks you. You check your bank balance on the walk home.',
    ),
    '$_dinnerId:b': (
      'Order what you like and pay your share',
      'You finish dinner and keep talking outside in the evening breeze.',
    ),
    '$_dinnerId:c': (
      'Quietly cover one friend’s share',
      'They thank you on the way out. You stop for oden at Lawson.',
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
