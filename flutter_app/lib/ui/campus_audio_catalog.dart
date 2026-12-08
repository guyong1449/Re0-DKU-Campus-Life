const campusAudioAssetDirectory = 'audio/';
const _campusMixGain = 1.50;

/// Lift the whole mix without changing per-cue balance or exceeding full scale.
double campusPlaybackVolume(double level) =>
    (level * _campusMixGain).clamp(0.0, 1.0);

/// Each scene owns its loop and mix level. Daily music resumes across scenes.
enum CampusBgmScene {
  daily('bgm_future_juice_daily.flac', 0.135),
  cafe('bgm_future_juice_cafe.flac', 0.135),
  festival('bgm_future_juice_festival.flac', 0.25),
  mixer('bgm_future_juice_mixer.flac', 0.23),
  night('bgm_future_juice_night.flac', 0.17),
  recap('bgm_future_juice_recap.flac', 0.12),
  finale('bgm_future_juice_finale.flac', 0.13);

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
  lockedChoiceTap('sfx_choice_muffled.ogg', 0.65),
  choiceSettlement('sfx_choice_settlement.ogg', 0.28),
  enter('sfx_enter_bright.ogg', 0.22),
  choiceUnlock('sfx_choice_unlock.ogg', 0.30),
  checkSuccess('sfx_check_success_marimba.ogg', 0.15),
  checkMiss('sfx_check_miss_down.ogg', 0.16),
  normalPickup('sfx_pickup_bubble.ogg', 0.65),
  rarePickup('sfx_rare_pickup.ogg', 0.15),
  achievement('sfx_achievement_star.ogg', 0.24),
  weekStart('sfx_week_start.ogg', 0.21),
  weekRecap('sfx_week_recap.ogg', 0.31),
  stageComplete('sfx_stage_complete.ogg', 0.28),
  softTap('sfx_soft_tap.ogg', 0.137),
  tabSwitch('tab_switch.wav', 0.42),
  spark('spark_burst.wav', 0.72),
  headPat('pat_chime_1.wav', 0.58,
      alternates: ['pat_chime_2.wav', 'pat_chime_3_lower.wav']),
  headPatAngry('pat_angry.wav', 0.62);

  const CampusSoundCue(this.file, this.volume, {this.alternates = const []});

  final String file;
  final double volume;
  final List<String> alternates;
}
