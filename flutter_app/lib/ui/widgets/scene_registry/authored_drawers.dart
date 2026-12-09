part of '../campus_event_scene.dart';

// Authored staging is keyed once by the same stable ID as the scene. It
// runs before reusable activity drawing; an authored callback cannot fall
// through into another painter. Activity-only scenes intentionally omit it.
enum _AuthoredBackdrop { custom, setting, staged, afterStage }

typedef _AuthoredSceneDrawer = void Function(
    _EventPainter painter, Canvas canvas, double progress, double phase);

// A legacy drawer still runs after timed lighting, just as before migration.
typedef _RetainedSceneDrawer = bool Function(
    _EventPainter painter, Canvas canvas, double progress);

(_AuthoredBackdrop, _AuthoredSceneDrawer) _stagedScene(
    _RetainedSceneDrawer draw) =>
    _afterStaging((painter, canvas, progress) {
      if (!draw(painter, canvas, progress)) {
        throw StateError('Registered scene "${painter.id}" did not draw');
      }
    });

(_AuthoredBackdrop, _AuthoredSceneDrawer) _afterStaging(
    void Function(_EventPainter, Canvas, double) draw) =>
    (_AuthoredBackdrop.afterStage, (painter, canvas, progress, _) {
      draw(painter, canvas, progress);
      painter._drawAmbientCat(canvas);
    });

// Explicit variants are keyed by (stable ID, exact source), in the same table.
final _sceneDrawers = <Object, (_AuthoredBackdrop, _AuthoredSceneDrawer)>{
  'rest': (
    _AuthoredBackdrop.custom,
    (a, c, _, __) {
      a._drawReturnToDorm(c);
      a._drawAmbientCat(c);
    },
  ),
  'ev_sleepless_friday': _afterStaging(_lateNightDesk),
  'lateNightMicStream': _afterStaging(_lateNightDesk),
  'podcastLive': _afterStaging((a, c, _) => a._drawCompactRecordingStation(c)),
  'boardLost': _afterStaging((a, c, _) => a._drawMissingSkateboard(c)),
  'dryer': _afterStaging((a, c, _) => a._drawDampHoodie(c)),
  'ev_midnight_dm': _afterStaging((a, c, _) => a._drawLateNightDm(c)),
  'mock': _afterStaging((a, c, t) => a._drawSeatedMockInterview(c, t)),
  'relationship:zhou:dating': _afterStaging((a, c, t) {
    a._drawAmbientDetail(c);
    a._drawCafeRelationshipDate(c, (t / _resultStart).clamp(0.0, 1.0));
    a._drawActivityAccent(c);
  }),
  ('dateMeet', 'teachBack'): _afterStaging(_studyWhiteboard),
  'amcs_counterexample': _afterStaging(_studyWhiteboard),
  'sortRush': _afterStaging(_gardenSearch),
  'commonsMaze': _afterStaging(_gardenSearch),
  'if_wrath_stage1': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawWrathTaskLog(c, p),
  ),
  'if_esports_stage1': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._dormEsportsTrial(c, p, notice: 1),
  ),
  'if_esports_stage2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._dormEsportsTrial(c, p, notice: 2),
  ),
  'if_galaxy_railway_stage2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawPassingClassmates(c, p),
  ),
  'if_wrath_stage2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._handoffCoffee(c, a._highlightProgress(.62)),
  ),
  'if_wrath_stage3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._quietMeeting(c, p),
  ),
  'if_envy_stage2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._arriveBesideClassmate(c, a._highlightProgress(.79)),
  ),
  'if_envy_stage3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._edgeOfCanteen(c, p),
  ),
  'if_gluttony_stage1': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'if_gluttony_stage2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'if_gluttony_stage3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'if_advent_stage3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'if_esports_stage3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'wifi_ddl': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'lab_gpu_queue': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'local_model_todo': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._storyComputer(c, p),
  ),
  'network_milestone:roommate:3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._foldClothesAfterDark(c, a.sceneAmbientPhase ?? .72),
  ),
  'network_milestone:mentor_club:1': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._carryClubBox(c, a._highlightProgress(.55)),
  ),
  'network_milestone:mentor_club:3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._swapShowOrder(c, p),
  ),
  'if_wanderer_stage2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._returnThroughCampusGate(c, a._highlightProgress(.38)),
  ),
  'network_milestone:senior:2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._compareCourseSheets(c, p),
  ),
  'majorMixer': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._majorRoundtableBoard(c, p),
  ),
  'baySunset': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._photographBayCat(c, p),
  ),
  'network_milestone:study_partner:4': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._leadWhiteboardReview(c, a.sceneAmbientPhase ?? .56),
  ),
  'network_milestone:rival:1': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._comparePrinterPlots(c, a.sceneAmbientPhase ?? .56),
  ),
  'network_milestone:senior:4': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._graduationPhotoGap(c, a.sceneAmbientPhase ?? .56),
  ),
  'network_milestone:mentor_club:2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._clubFolder(c, a.sceneAmbientPhase ?? .56, planning: false),
  ),
  'network_milestone:mentor_club:4': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._clubFolder(c, a.sceneAmbientPhase ?? .56, planning: true),
  ),
  'network_milestone:crush_1:4': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._walkBeside(c, a.sceneAmbientPhase ?? .56, holdingHands: true),
  ),
  'network_milestone:crush_1:2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawMilkTeaArrival(c, p),
  ),
  'network_milestone:crush_3:3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._walkBeside(c, p),
  ),
  'network_milestone:crush_2:2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._walkBeside(c, a.sceneAmbientPhase ?? .56, pushBike: true),
  ),
  'network_milestone:crush_2:4': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._walkBeside(c, a.sceneAmbientPhase ?? .56, lightPath: true),
  ),
  'network_milestone:crush_3:2': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._handOverCroissant(c, a._highlightProgress(.74)),
  ),
  'network_milestone:crush_3:4': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._shareEarbuds(c, a.sceneAmbientPhase ?? .56),
  ),
  'kunquSinging': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) =>
          a._kunquRehearsal(c, p),
  ),
  'kunquWalk': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) =>
          a._kunquExhibit(c, p),
  ),
  'food_vlog_ad': (
    _AuthoredBackdrop.setting,
    (a, c, t, p) =>
          a._bistroReview(c, p),
  ),
  'bio_faint_band': (
    _AuthoredBackdrop.setting,
    (a, c, t, p) =>
          a._gelImaging(c, p),
  ),
  'cultureFestBooth': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) =>
          a._cultureFair(c, p),
  ),
  'crisis_autumn_crossroad': (
    _AuthoredBackdrop.setting,
    (a, c, t, p) => a._drawCrossroadMessages(c, p),
  ),
  'dorm_voiceover_noise': (
    _AuthoredBackdrop.setting,
    (a, c, t, p) =>
          a._recordingInterrupted(c, p),
  ),
  'roommate_late_night_takeout': (
    _AuthoredBackdrop.setting,
    (a, c, t, p) {
          a._drawTimedEnvironment(c);
          a._drawV3Scene(c, t);
          a._takeoutCartons(c);
        },
  ),
  'gym_badminton_deuce': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawDoublesRally(c, showDeuceScore: true),
  ),
  'badminton_court_opening': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawDoublesRally(c, showDeuceScore: false),
  ),
  'gym': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawStoryRally(c, p),
  ),
  'peer_tutoring': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawTutoringTable(c, p),
  ),
  'campus_scrim_sub': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawScrimAtClub(c, p),
  ),
  'esports_replay_review': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._dormEsportsTrial(c, p),
  ),
  'esports_boosting': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._dormEsportsTrial(c, p),
  ),
  'senior_group_meeting_invite': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) => a._drawInPersonLabMeeting(c, p),
  ),
  'crisis_rainy_door': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawLibraryDisagreement(c, p),
  ),
  'late_study_stream_first': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'podcast_comment_dm': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'top_student_notes_share': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'copy_mentor_schedule': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'library_opposite_seat': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'extra_iced_coffee': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'local_model_breakthrough': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'semester_notes_rag': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'friday_suzhou_impulse': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'ev_canteen_gpa_anxiety': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawNeighbouringCanteenTable(c, p),
  ),
  'roommate_game_queue': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._dormEsportsTrial(c, p, withRoommate: true),
  ),
  'fieldwork_consent_rewrite': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawFieldworkConsent(c, p),
  ),
  'station_waiting_homework': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) => a._drawRailWaitingStory(c, p, working: true),
  ),
  'shanghai_weekend_last_train': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) => a._drawRailWaitingStory(c, p, working: false),
  ),
  'esports_scrim_invite': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._dormEsportsTrial(c, p),
  ),
  'model_un_debate': (
    _AuthoredBackdrop.setting,
    (a, c, t, p) =>
          a._delegatePlacards(c, p),
  ),
  'used_monitor_meetup': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._monitorAtCampusGate(c, p),
  ),
  'governance_implementation_map': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._policyWhiteboard(c, p),
  ),
  'ppe_policy_clinic': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._policyWhiteboard(c, p, deliberation: true),
  ),
  'china_oral_history': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._communityInterview(c, p, historicalPhoto: true),
  ),
  'china_place_name_bridge': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._communityInterview(c, p, historicalPhoto: false),
  ),
  'health_community_survey': (
    _AuthoredBackdrop.custom,
    (a, c, t, p) => a._researchSurvey(c, p),
  ),
  'reaction_time_calibration': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._researchBehavior(c, p, reactionTimeTrial: true),
  ),
  'materials_sample_crack': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'bike_bell_repair_shift': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'cat_on_keyboard': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'canteen_last_dumplings': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'library_tea_room': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'parametric_model_fail': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'familymart_professor': _stagedScene((p, c, t) => p._drawV3Scene(c, t)),
  'arcadeDate': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'intern': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'personal': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'dormReplay': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'late_night_campus_radio': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'teammate_missing': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'source': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'audioEdit': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'environment_sensor_drift': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'amcs_solver_divergence': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'ds_label_leakage': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'ds_missing_data_audit': _stagedScene((p, c, t) => p._drawLocationRevamp(c, t)),
  'econometrics_sign_flip': _afterStaging(
      (p, c, _) => p._drawRegressionCheck(c, p.sceneAmbientPhase ?? .28)),
  'track_night_run': _afterStaging((p, c, _) {
    p.dot(c, 258, 50, 5.5, const Color(0xfff2e5b4));
    p._drawOneWayTrackRun(c);
  }),
  'pool_lane_checkin': _afterStaging((p, c, t) => p._drawSwimmers(c, t)),
  'interactive_installation': _stagedScene((p, c, t) => p.drawResearchSceneProps(c, t)),
  'archive_manuscript': _stagedScene((p, c, t) => p.drawResearchSceneProps(c, t)),
  'behavior_replication_check': _stagedScene((p, c, t) => p.drawResearchSceneProps(c, t)),
  'ppe_argument_map': _stagedScene((p, c, t) => p.drawResearchSceneProps(c, t)),
  'encrypted_usb': _stagedScene((p, c, t) => p.drawSpecificStoryScene(c, t)),
  'library_rain_walk': _stagedScene((p, c, t) => p.drawSpecificStoryScene(c, t)),
  'ai_bluff_report': _stagedScene((p, c, t) => p.drawSpecificStoryScene(c, t)),
  'ev_album_full': _stagedScene((p, c, t) => p.drawSpecificPhoneScene(c, t)),
  'phoneStorageAlbum': _stagedScene((p, c, t) => p.drawSpecificPhoneScene(c, t)),
  'anonymous_treehole': _stagedScene((p, c, t) => p.drawSpecificPhoneScene(c, t)),
  'concert_ticket_scam': _stagedScene((p, c, t) => p.drawSpecificPhoneScene(c, t)),
  'campus_livehouse_encore': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'dorm_mahjong_after_midterm': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'library_closing_security': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'sem_grid_drop': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'offcampus_shoot_referral': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'bio_culture_crash': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'materials_sem_queue': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'print_corner_reverse': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'finance_margin_call': _afterStaging((p, c, t) => p._drawMarginCall(
      c, p.sceneAmbientPhase ?? (t / _resultStart).clamp(0.0, 1.0))),
  'fieldwork_dialect': _stagedScene((p, c, t) => p.drawStoryActionFix(c, t)),
  'kunshan_parent_tutoring': _stagedScene((p, c, t) => p.drawTutoringArrivalScene(c, t)),
  'dayuwan_water_sample': _stagedScene((p, c, t) => p.drawLakeSceneFix(c, t)),
  'curation_labels': _afterStaging((p, c, _) => p._drawFoldedGallery(c)),
  'dayuwan_sunset_bike': _afterStaging((p, c, _) => p._drawOneWayBayRide(c)),
  'laundry_rain_tumble': _afterStaging((p, c, _) => p._drawAirDryShirt(c)),
  'roommate_late_lamp': _afterStaging((p, c, _) => p._drawRoommateTurns(c)),
  'course_reg_freeze': _afterStaging((p, c, _) => p._drawRegistrationSpinner(c)),
};
