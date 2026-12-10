import '../../../domain/engine/campus_catalog.dart';
import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

abstract final class _WorkshopSpeakers {
  static const code = ('Groupmate', '同组同学');
  static const film = ('Editing partner', '剪辑搭档');
  static const interview = ('Interview partner', '访谈搭档');
  static const photo = ('Photography club member', '摄影社同学');
  static const reading = ('Reading group member', '读书会同学');
  static const research = ('Research partner', '科研搭档');
}

const _workshopConfigs = <(
  String theme,
  CampusSceneActivity activity,
  EventAct act,
  CampusAmbientLoop loop,
  (String, String) speaker,
  bool photo,
)>[
  (
    'code',
    CampusSceneActivity.compute,
    EventAct.homework,
    CampusAmbientLoop.working,
    _WorkshopSpeakers.code,
    false,
  ),
  (
    'film',
    CampusSceneActivity.audience,
    EventAct.music,
    CampusAmbientLoop.breathing,
    _WorkshopSpeakers.film,
    false,
  ),
  (
    'interview',
    CampusSceneActivity.interview,
    EventAct.talk,
    CampusAmbientLoop.breathing,
    _WorkshopSpeakers.interview,
    false,
  ),
  (
    'photo',
    CampusSceneActivity.viewPhoto,
    EventAct.talk,
    CampusAmbientLoop.breathing,
    _WorkshopSpeakers.photo,
    true,
  ),
  (
    'reading',
    CampusSceneActivity.peerReview,
    EventAct.chat,
    CampusAmbientLoop.breathing,
    _WorkshopSpeakers.reading,
    false,
  ),
  (
    'research',
    CampusSceneActivity.compare,
    EventAct.homework,
    CampusAmbientLoop.breathing,
    _WorkshopSpeakers.research,
    false,
  ),
];

final workshopSceneSpecs = <String, CampusSceneSpec>{
  for (final (theme, activity, act, loop, speaker, photo) in _workshopConfigs)
    for (final edition in campusWorkshopSceneEditions(theme))
      edition.key: CampusSceneSpec(
        CampusSetting.values.byName(edition.room),
        activity,
        act,
        isSolo: false,
        ambientLoop: loop,
        speaker: speaker,
        photographyWorkshop: photo,
        playback: photo ? CampusScenePlayback.offscreenWrap : CampusScenePlayback.pingPong,
        travelLoop: photo ? CampusTravelLoop.photography : null,
      ),
};
