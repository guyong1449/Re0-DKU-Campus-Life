import '../scene/campus_scene_spec.dart';

CampusSceneSpec defaultCampusSceneSpec(
  CampusSetting setting,
  CampusSceneActivity activity,
  CampusScenePlayback playback, [
  EventAct act = EventAct.walk,
  bool solo = true,
  (String, String)? speaker,
  CampusSceneLighting lighting = CampusSceneLighting.daylight,
  String? visualContactId,
]) =>
    CampusSceneSpec(setting, activity, act,
        isSolo: solo,
        lighting: lighting,
        speaker: speaker,
        visualContactId: visualContactId,
        ambientLoop: act == EventAct.walk
            ? CampusAmbientLoop.walking
            : CampusAmbientLoop.working,
        playback: playback);
