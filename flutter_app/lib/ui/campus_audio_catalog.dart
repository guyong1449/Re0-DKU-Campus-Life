const campusAudioAssetDirectory = 'audio/';
const _campusMixGain = 1.50;

/// Lift the whole mix without changing per-cue balance or exceeding full scale.
double campusPlaybackVolume(double level) =>
    (level * _campusMixGain).clamp(0.0, 1.0);

/// Each scene owns its loop and mix level. Daily music resumes across scenes.
enum CampusBgmScene {
  daily('campus_bgm_early.mp3', 0.42),
  cafe('bgm_cafe_seaside.ogg', 0.27),
  festival('bgm_awayuki.ogg', 0.31),
  mixer('bgm_sunlit_cafe.ogg', 0.28),
  night('bgm_snowchill.ogg', 0.32),
  recap('bgm_homeward_short.ogg', 0.22),
  finale('bgm_homeward.ogg', 0.24);

  const CampusBgmScene(this.file, this.volume);

  final String file;
  final double volume;

  static CampusBgmScene forEvent(String sceneId, {required bool cafeVenue}) {
    if (sceneId == 'acad:majorMixer') return mixer;
    if (sceneId.startsWith('festival:') ||
        sceneId == 'outing:cultureFest' ||
        sceneId == 'regular:dateMeet') {
      return festival;
    }
    if (sceneId == 'outing:nightRun') return night;
    return cafeVenue ? cafe : daily;
  }
}

/// Gameplay requests a cue by purpose. File names and levels belong here.
enum CampusSoundCue {
  choiceTap('sfx_choice_bright.ogg', 0.042),
  lockedChoiceTap('sfx_choice_muffled.ogg', 0.65),
  choiceSettlement('sfx_choice_settlement.ogg', 0.28),
  enter('sfx_enter_bright.ogg', 0.165),
  choiceUnlock('sfx_choice_unlock.ogg', 0.30),
  checkSuccess('sfx_check_success.ogg', 0.42),
  checkMiss('sfx_check_miss.ogg', 0.16),
  normalPickup('sfx_pickup_bubble.ogg', 0.65),
  rarePickup('sfx_rare_pickup.ogg', 0.107),
  achievement('sfx_achievement_star.ogg', 0.24),
  weekStart('sfx_week_start.ogg', 0.21),
  weekRecap('sfx_week_recap.ogg', 0.31),
  stageComplete('sfx_stage_complete.ogg', 0.28),
  softTap('ui_tap.wav', 0.35),
  tabSwitch('tab_switch.wav', 0.36),
  spark('spark_burst.wav', 0.72),
  headPat('pat_chime_1.wav', 0.58,
      alternates: ['pat_chime_2.wav', 'pat_chime_3.wav']),
  headPatAngry('pat_angry.wav', 0.62);

  const CampusSoundCue(this.file, this.volume, {this.alternates = const []});

  final String file;
  final double volume;
  final List<String> alternates;
}
