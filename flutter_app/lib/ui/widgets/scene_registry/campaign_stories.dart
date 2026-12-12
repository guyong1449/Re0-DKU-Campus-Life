import '../scene/campus_scene_spec.dart';
import '../scene/campus_walk_motion.dart';

const campaignStories = <String, CampusSceneSpec>{
  // The current campaign catalog, authored by event ID.
  'reaction_time_calibration': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Lab partner', '实验搭档'), playback: CampusScenePlayback.pingPong),
  'model_un_debate': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Debate teammate', '辩论队友'), playback: CampusScenePlayback.pingPong),
  'bio_culture_crash': CampusSceneSpec(
      CampusSetting.biologyLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Lab group', '实验组员'), playback: CampusScenePlayback.pingPong),
  'materials_sem_queue': CampusSceneSpec(
      CampusSetting.materialsLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'dayuwan_water_sample': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.record, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('Field partner', '采样搭档'), playback: CampusScenePlayback.pingPong),
  'curation_labels': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Exhibition partner', '策展同学'), playback: CampusScenePlayback.forward),
  'dorm_voiceover_noise': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.record, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Recording partner', '配音搭档'), playback: CampusScenePlayback.pingPong),
  'finance_margin_call': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'fieldwork_dialect': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Resident', '当地居民'), playback: CampusScenePlayback.pingPong),
  'interactive_installation': CampusSceneSpec(CampusSetting.gallery,
      CampusSceneActivity.debug, EventAct.repair,
      isSolo: false, galleryArtwork: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Exhibition partner', '展厅搭档'), playback: CampusScenePlayback.pingPong),
  'parametric_model_fail': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'health_community_survey': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Resident', '社区居民'), playback: CampusScenePlayback.pingPong),
  'archive_manuscript': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.find, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'china_oral_history': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Local resident', '老街坊'), playback: CampusScenePlayback.pingPong),
  'behavior_replication_check': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Lab partner', '实验搭档'), playback: CampusScenePlayback.pingPong),
  'ppe_argument_map': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'ppe_policy_clinic': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.ask, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Instructor', '带队老师'), playback: CampusScenePlayback.pingPong),
  'governance_hearing_minutes': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working,
      playback: CampusScenePlayback.pingPong),
  'governance_implementation_map': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Instructor', '带队老师'), playback: CampusScenePlayback.pingPong),
  'bio_faint_band': CampusSceneSpec(
      CampusSetting.biologyLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Senior student', '学姐'), playback: CampusScenePlayback.pingPong),
  'materials_sample_crack': CampusSceneSpec(
      CampusSetting.innovationStudio, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Lab partner', '实验搭档'), playback: CampusScenePlayback.pingPong),
  'environment_sensor_drift': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'econometrics_sign_flip': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'fieldwork_consent_rewrite': CampusSceneSpec(CampusSetting.fieldwork,
      CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Interviewee', '受访者'), playback: CampusScenePlayback.pingPong),
  'amcs_solver_divergence': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'amcs_counterexample': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同班同学'), playback: CampusScenePlayback.pingPong),
  'ds_label_leakage': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'ds_missing_data_audit': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'design_user_misclick': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Test participant', '受试同学'), playback: CampusScenePlayback.pingPong),
  'health_question_translation': CampusSceneSpec(CampusSetting.mediaBooth,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员'), playback: CampusScenePlayback.pingPong),
  'humanities_footnote_trail': CampusSceneSpec(CampusSetting.readingWindows,
      CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'china_place_name_bridge': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长'), playback: CampusScenePlayback.pingPong),
  'wifi_ddl': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.submit, EventAct.walk,
      isSolo: true, lighting: CampusSceneLighting.midnight, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'lab_gpu_queue': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'roommate_game_queue': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening,
      speaker: ("Roommate", "室友"), playback: CampusScenePlayback.pingPong),
  'roommate_late_night_takeout': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, speaker: ('Roommate', '室友'),
      cueMode: CampusSceneCueMode.phoneMessage, playback: CampusScenePlayback.pingPong),
  'badminton_court_opening': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Badminton partner', '羽毛球搭档'), playback: CampusScenePlayback.pingPong),
  'track_night_run': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.midnight,
      speaker: ('Running partner', '夜跑搭档'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.track),
  'pool_lane_checkin': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: false,
      speaker: ('Lane partner', '同泳道同学'),
      ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.swimming),
  'dayuwan_evening_ride': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ('Riding buddy', '骑行搭档'), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.cycling),
  'used_monitor_meetup': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Seller', '卖家'), playback: CampusScenePlayback.pingPong),
  'ai_fake_library': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'familymart_professor': CampusSceneSpec(
      CampusSetting.convenienceStore, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Professor', '教授'), playback: CampusScenePlayback.pingPong),
  'library_tea_room': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Study partner', '学习搭档'), playback: CampusScenePlayback.pingPong),
  'cat_on_keyboard': CampusSceneSpec(
      CampusSetting.convenienceStore, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, convenienceStoreExterior: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'peer_tutoring': CampusSceneSpec(CampusSetting.seminarRoom,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学'), playback: CampusScenePlayback.pingPong),
  'club_trailer_edit': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'hrc_reimbursement': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'esports_boosting': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'food_vlog_ad': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'miniprogram_rush': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, playback: CampusScenePlayback.pingPong),
  'late_night_campus_radio': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'teammate_missing': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'local_model_todo': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.morning, playback: CampusScenePlayback.pingPong),
  'crisis_rainy_door': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.meet, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ('Project partner', '项目搭档'), playback: CampusScenePlayback.forward),
  'crisis_midnight_call': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'crisis_autumn_crossroad': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'canteen_microwave_rewind': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'ev_outlier': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'ev_presentation_2am': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'ev_825_morning': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.wakeRush, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.morning, playback: CampusScenePlayback.forward),
  'ev_thursday_clash': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'ev_midnight_dm': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      cueMode: CampusSceneCueMode.phoneMessage, playback: CampusScenePlayback.pingPong),
  'ev_ai_neuro_quip': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'ev_sleepless_friday': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, playback: CampusScenePlayback.pingPong),
  'ev_dayuwan_new_spot': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Friends', '同学'), playback: CampusScenePlayback.pingPong),
  'ev_silent_group_chat': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'ev_album_full': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'ev_canteen_gpa_anxiety': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'anonymous_treehole': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'two_crushes_table': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ("Classmate", "同学"), playback: CampusScenePlayback.pingPong),
  'showcase_topic_clash': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Classmate", "同学"), playback: CampusScenePlayback.pingPong),
  'encrypted_usb': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.compute, EventAct.homework,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.working,
      playback: CampusScenePlayback.forward,
      motionMilliseconds: 6500),
  'library_rain_walk': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ("Someone special", "心动对象"), playback: CampusScenePlayback.forward),
  'concert_ticket_scam': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'ai_bluff_report': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'esports_scrim_invite': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false, visualContactId: 'roommate',
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Xiao Zhao', '小赵'), playback: CampusScenePlayback.pingPong),
  'dayuwan_sunset_bike': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ("Friend", "朋友"), playback: CampusScenePlayback.offscreenWrap, travelLoop: CampusTravelLoop.cycling),
  'familymart_oden_midnight': CampusSceneSpec(CampusSetting.convenienceStore,
      CampusSceneActivity.serveOden, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友'), playback: CampusScenePlayback.forward),
  'gym_badminton_deuce': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Partner", "球友"), playback: CampusScenePlayback.pingPong),
  'campus_livehouse_encore': CampusSceneSpec(
      CampusSetting.backstage, CampusSceneActivity.soundcheck, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Bandmate", "乐队同伴"), playback: CampusScenePlayback.pingPong),
  'dorm_mahjong_after_midterm': CampusSceneSpec(
      CampusSetting.dormLounge, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Roommate", "室友"), playback: CampusScenePlayback.pingPong),
  'course_reg_freeze': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.debug, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Roommate', '室友'), playback: CampusScenePlayback.pingPong),
  'library_closing_security': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.write, EventAct.homework,
      isSolo: false, visualContactId: 'npc:guard',
      ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      speaker: ("Security guard", "保安"), playback: CampusScenePlayback.pingPong),
  'sem_grid_drop': CampusSceneSpec(
      CampusSetting.materialsLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
  'senior_group_meeting_invite': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Senior student", "学长"), playback: CampusScenePlayback.pingPong),
  'kunshan_parent_tutoring': CampusSceneSpec(CampusSetting.seminarRoom,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Parent', '学生家长'), playback: CampusScenePlayback.forward),
  'offcampus_shoot_referral': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.record, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Café owner', '咖啡馆店主'), playback: CampusScenePlayback.pingPong),
  'locker_wrong_meal_code': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening, playback: CampusScenePlayback.pingPong),
  'laundry_rain_tumble': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.dry, EventAct.laundry,
      isSolo: true, lighting: CampusSceneLighting.evening, ambientLoop: CampusAmbientLoop.breathing,
      playback: CampusScenePlayback.pingPong),
  'roommate_late_lamp': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ("Roommate", "室友"), playback: CampusScenePlayback.pingPong),
  'shanghai_weekend_last_train': CampusSceneSpec(
      CampusSetting.railStation, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, lighting: CampusSceneLighting.evening, ambientLoop: CampusAmbientLoop.working, playback: CampusScenePlayback.pingPong),
};
