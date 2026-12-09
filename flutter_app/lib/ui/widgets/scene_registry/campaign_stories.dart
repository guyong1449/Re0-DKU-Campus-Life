import '../scene/campus_scene_spec.dart';

const campaignStories = <String, CampusSceneSpec>{
  // The current campaign catalog, authored by event ID.
  'reaction_time_calibration': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Xiao Lin', '小林')),
  'model_un_debate': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Debate teammate', '辩论队友')),
  'bio_culture_crash': CampusSceneSpec(
      CampusSetting.biologyLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Lab group', '实验组员')),
  'materials_sem_queue': CampusSceneSpec(
      CampusSetting.materialsLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'dayuwan_water_sample': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.record, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening,
      speaker: ('Xiao Li', '小李')),
  'curation_labels': CampusSceneSpec(
      CampusSetting.gallery, CampusSceneActivity.hangPhoto, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Xiao Chen', '小陈')),
  'dorm_voiceover_noise': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.record, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Xiao Wang', '小王')),
  'finance_margin_call': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Groupmate', '组员')),
  'fieldwork_dialect': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Resident', '当地居民')),
  'interactive_installation': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.debug, EventAct.repair,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Xiao Lin', '小林')),
  'parametric_model_fail': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'health_community_survey': CampusSceneSpec(
      CampusSetting.garden, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Resident', '社区居民')),
  'archive_manuscript': CampusSceneSpec(
      CampusSetting.library, CampusSceneActivity.find, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'china_oral_history': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Local resident', '老街坊')),
  'behavior_replication_check': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Lab partner', '实验搭档')),
  'ppe_argument_map': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'ppe_policy_clinic': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.ask, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Instructor', '带队老师')),
  'governance_hearing_minutes': CampusSceneSpec(
      CampusSetting.tieredHall, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'governance_implementation_map': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.compare, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Instructor', '带队老师')),
  'bio_faint_band': CampusSceneSpec(
      CampusSetting.biologyLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Senior student', '学姐')),
  'materials_sample_crack': CampusSceneSpec(
      CampusSetting.innovationStudio, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Lab partner', '实验搭档')),
  'environment_sensor_drift': CampusSceneSpec(
      CampusSetting.bayBalcony, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'econometrics_sign_flip': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Groupmate', '组员')),
  'fieldwork_consent_rewrite': CampusSceneSpec(CampusSetting.fieldwork,
      CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Interviewee', '受访者')),
  'amcs_solver_divergence': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'amcs_counterexample': CampusSceneSpec(
      CampusSetting.seminarRoom, CampusSceneActivity.present, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同班同学')),
  'ds_label_leakage': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ds_missing_data_audit': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'design_user_misclick': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Test participant', '受试同学')),
  'health_question_translation': CampusSceneSpec(CampusSetting.mediaBooth,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Groupmate', '组员')),
  'humanities_footnote_trail': CampusSceneSpec(CampusSetting.readingWindows,
      CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'china_place_name_bridge': CampusSceneSpec(
      CampusSetting.fieldwork, CampusSceneActivity.interview, EventAct.talk,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Senior student', '学长')),
  'wifi_ddl': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.submit, EventAct.walk,
      isSolo: true, lighting: CampusSceneLighting.midnight, ambientLoop: CampusAmbientLoop.working),
  'lab_gpu_queue': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'roommate_game_queue': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      lighting: CampusSceneLighting.evening,
      speaker: ("Roommate", "室友")),
  'roommate_late_night_takeout': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight, speaker: ('Roommate', '室友'),
      cueMode: CampusSceneCueMode.phoneMessage),
  'badminton_court_opening': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ('Badminton partner', '羽毛球搭档')),
  'track_night_run': CampusSceneSpec(
      CampusSetting.track, CampusSceneActivity.jog, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.midnight,
      speaker: ('Running partner', '夜跑搭档')),
  'pool_lane_checkin': CampusSceneSpec(
      CampusSetting.pool, CampusSceneActivity.swim, EventAct.walk,
      isSolo: false,
      speaker: ('Lane partner', '同泳道同学'),
      ambientLoop: CampusAmbientLoop.breathing),
  'dayuwan_evening_ride': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: false, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ('Riding buddy', '骑行搭档')),
  'used_monitor_meetup': CampusSceneSpec(
      CampusSetting.campusGate, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Seller', '卖家')),
  'ai_fake_library': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'takeout_mystery': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'familymart_professor': CampusSceneSpec(
      CampusSetting.convenienceStore, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ('Professor', '教授')),
  'library_tea_room': CampusSceneSpec(
      CampusSetting.teaRoom, CampusSceneActivity.drink, EventAct.chat,
      isSolo: false, ambientLoop: CampusAmbientLoop.working, speaker: ('Study partner', '学习搭档')),
  'cat_on_keyboard': CampusSceneSpec(
      CampusSetting.convenienceStore, CampusSceneActivity.catMeet, EventAct.cat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'peer_tutoring': CampusSceneSpec(CampusSetting.seminarRoom,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Classmate', '同学')),
  'club_trailer_edit': CampusSceneSpec(
      CampusSetting.mediaClass, CampusSceneActivity.debug, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'hrc_reimbursement': CampusSceneSpec(
      CampusSetting.cubicles, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'esports_boosting': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'food_vlog_ad': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.record, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'miniprogram_rush': CampusSceneSpec(CampusSetting.innovationStudio,
      CampusSceneActivity.prototype, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'late_night_campus_radio': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'teammate_missing': CampusSceneSpec(
      CampusSetting.readingWindows, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'local_model_todo': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.morning),
  'crisis_rainy_door': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.meet, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ('Project partner', '项目搭档')),
  'crisis_midnight_call': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'crisis_autumn_crossroad': CampusSceneSpec(
      CampusSetting.treeAvenue, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'canteen_microwave_rewind': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.microwave, EventAct.repair,
      isSolo: true, ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.midnight),
  'ev_outlier': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_presentation_2am': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_825_morning': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.wakeRush, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.morning),
  'ev_thursday_clash': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.evening),
  'ev_midnight_dm': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      cueMode: CampusSceneCueMode.phoneMessage),
  'ev_ai_neuro_quip': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_sleepless_friday': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight),
  'ev_dayuwan_new_spot': CampusSceneSpec(
      CampusSetting.bayBistro, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening),
  'ev_silent_group_chat': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ev_album_full': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ev_canteen_gpa_anxiety': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: true,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening),
  'anonymous_treehole': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.phone, EventAct.chat,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'two_crushes_table': CampusSceneSpec(
      CampusSetting.dining, CampusSceneActivity.eat, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening,
      speaker: ("Classmate", "同学")),
  'showcase_topic_clash': CampusSceneSpec(
      CampusSetting.posterHall, CampusSceneActivity.present, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Classmate", "同学")),
  'encrypted_usb': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.compute, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'library_rain_walk': CampusSceneSpec(
      CampusSetting.coveredWalk, CampusSceneActivity.doorRain, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.rain, lighting: CampusSceneLighting.midnight,
      speaker: ("Someone special", "心动对象")),
  'concert_ticket_scam': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'ai_bluff_report': CampusSceneSpec(
      CampusSetting.digitalHub, CampusSceneActivity.write, EventAct.homework,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'esports_scrim_invite': CampusSceneSpec(
      CampusSetting.dormGaming, CampusSceneActivity.arcadePlay, EventAct.game,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing),
  'dayuwan_sunset_bike': CampusSceneSpec(
      CampusSetting.bayBikePath, CampusSceneActivity.ride, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.walking, lighting: CampusSceneLighting.evening,
      speaker: ("Friend", "朋友")),
  'familymart_oden_midnight': CampusSceneSpec(CampusSetting.convenienceStore,
      CampusSceneActivity.serveOden, EventAct.meal,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.appliance, lighting: CampusSceneLighting.evening,
      speaker: ('Friend', '朋友')),
  'gym_badminton_deuce': CampusSceneSpec(CampusSetting.badmintonHall,
      CampusSceneActivity.sportsWatch, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Partner", "球友")),
  'campus_livehouse_encore': CampusSceneSpec(
      CampusSetting.backstage, CampusSceneActivity.soundcheck, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Bandmate", "乐队同伴")),
  'dorm_mahjong_after_midterm': CampusSceneSpec(
      CampusSetting.dormLounge, CampusSceneActivity.gameTable, EventAct.game,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Roommate", "室友")),
  'course_reg_freeze': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.debug, EventAct.repair,
      isSolo: false, ambientLoop: CampusAmbientLoop.working,
      speaker: ('Roommate', '室友')),
  'library_closing_security': CampusSceneSpec(
      CampusSetting.quietCarrels, CampusSceneActivity.write, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working, lighting: CampusSceneLighting.midnight,
      speaker: ("Security guard", "保安")),
  'sem_grid_drop': CampusSceneSpec(
      CampusSetting.materialsLab, CampusSceneActivity.compute, EventAct.lab,
      isSolo: true, ambientLoop: CampusAmbientLoop.working),
  'senior_group_meeting_invite': CampusSceneSpec(
      CampusSetting.teamStudy, CampusSceneActivity.listen, EventAct.talk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ("Senior student", "学长")),
  'kunshan_parent_tutoring': CampusSceneSpec(CampusSetting.seminarRoom,
      CampusSceneActivity.peerReview, EventAct.homework,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing,
      speaker: ('Parent', '学生家长')),
  'offcampus_shoot_referral': CampusSceneSpec(
      CampusSetting.cafe, CampusSceneActivity.record, EventAct.walk,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.working,
      speaker: ('Café owner', '咖啡馆店主')),
  'locker_wrong_meal_code': CampusSceneSpec(
      CampusSetting.deliveryLocker, CampusSceneActivity.pickup, EventAct.walk,
      isSolo: true, ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.evening),
  'laundry_rain_tumble': CampusSceneSpec(
      CampusSetting.laundry, CampusSceneActivity.dry, EventAct.laundry,
      isSolo: true, lighting: CampusSceneLighting.evening, ambientLoop: CampusAmbientLoop.breathing,
      playbackOverride: CampusScenePlayback.pingPong),
  'roommate_late_lamp': CampusSceneSpec(
      CampusSetting.dorm, CampusSceneActivity.meet, EventAct.chat,
      isSolo: false,
      ambientLoop: CampusAmbientLoop.breathing, lighting: CampusSceneLighting.midnight,
      speaker: ("Roommate", "室友")),
  'shanghai_weekend_last_train': CampusSceneSpec(
      CampusSetting.shanghai, CampusSceneActivity.phone, EventAct.walk,
      isSolo: true, lighting: CampusSceneLighting.evening, ambientLoop: CampusAmbientLoop.working),
};
