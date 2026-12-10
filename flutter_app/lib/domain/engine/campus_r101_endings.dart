part of 'campus_requirements.dart';

final Map<String, dynamic> _endingsData =
    jsonDecode(campusEndingsJson) as Map<String, dynamic>;

RoguelikeEnding _decodeEnding(Map<String, dynamic> raw) => RoguelikeEnding(
      id: raw['id'] as String,
      titleZh: raw['titleZh'] as String,
      titleEn: raw['titleEn'] as String,
      monologueZh: raw['monologueZh'] as String,
      monologueEn: raw['monologueEn'] as String,
      posterQuoteZh: raw['posterQuoteZh'] as String? ?? '',
      posterQuoteEn: raw['posterQuoteEn'] as String? ?? '',
      posterQuoteSourceZh: raw['posterQuoteSourceZh'] as String? ?? '',
      posterQuoteSourceEn: raw['posterQuoteSourceEn'] as String? ?? '',
      isHiddenIf: raw['isHiddenIf'] == true,
    );

final roguelikeEndingCatalog = Map<String, RoguelikeEnding>.unmodifiable({
  for (final entry
      in (_endingsData['endings'] as Map<String, dynamic>).entries)
    entry.key: _decodeEnding(Map<String, dynamic>.from(entry.value as Map)),
});

final Map<String, String> _endingVariants = Map<String, String>.unmodifiable({
  for (final entry
      in (_endingsData['variants'] as Map<String, dynamic>).entries)
    entry.key: entry.value as String,
});

String get _slothStreamMonologue => _endingVariants['slothStreamMonologue']!;
String get _slothSleepMonologue => _endingVariants['slothSleepMonologue']!;
String get _vaingloryBMonologue => _endingVariants['vaingloryBMonologue']!;
String get _galaxyStreamerMonologue =>
    _endingVariants['galaxyStreamerMonologue']!;
String get _wandererLightMonologue => _endingVariants['wandererLightMonologue']!;
String get _slothStreamMonologueEn =>
    _endingVariants['slothStreamMonologueEn']!;
String get _slothSleepMonologueEn => _endingVariants['slothSleepMonologueEn']!;
String get _vaingloryBMonologueEn => _endingVariants['vaingloryBMonologueEn']!;
String get _galaxyStreamerMonologueEn =>
    _endingVariants['galaxyStreamerMonologueEn']!;
String get _wandererLightMonologueEn =>
    _endingVariants['wandererLightMonologueEn']!;

typedef CampusEpigraph = ({
  String quoteZh,
  String quoteEn,
  String sourceZh,
  String sourceEn,
});

const _r101PosterQuotes = <String, CampusEpigraph>{};

final _campusEventEpigraphs = Map<String, CampusEpigraph>.unmodifiable({
  for (final entry
      in (_endingsData['eventEpigraphs'] as Map<String, dynamic>).entries)
    entry.key: (
      quoteZh: (entry.value as Map)['quoteZh'] as String,
      quoteEn: (entry.value as Map)['quoteEn'] as String,
      sourceZh: (entry.value as Map)['sourceZh'] as String,
      sourceEn: (entry.value as Map)['sourceEn'] as String,
    ),
});

CampusEpigraph? campusEventEpigraphFor(String sceneId) =>
    _campusEventEpigraphs[sceneId];

final sprintUnfinishedEnding = _decodeEnding(
  Map<String, dynamic>.from(_endingsData['sprintUnfinished'] as Map),
);

String _adaptCampaignSpanZh(String text, CampusRun? run) {
  if (run == null || run.campaignWeeks <= 7) return text;
  return text
      .replaceAll('第七周', '第二十四周')
      .replaceAll('这七周', '这二十四周')
      .replaceAll('七周', '二十四周');
}

String _adaptCampaignSpanEn(String text, CampusRun? run) {
  if (run == null || run.campaignWeeks <= 7) return text;
  return text
      .replaceAll('Seven weeks', 'Twenty-four weeks')
      .replaceAll('seven weeks', 'twenty-four weeks')
      .replaceAll('week-seven', 'week-twenty-four')
      .replaceAll('week seven', 'week twenty-four');
}

RoguelikeEnding r101EndingFor(String id, CampusRun? run) {
  if (id == sprintUnfinishedEnding.id) return sprintUnfinishedEnding;
  final base = roguelikeEndingCatalog[id]!;
  var title = base.titleZh;
  var titleEn = base.titleEn;
  var monologue = base.monologueZh;
  var monologueEn = base.monologueEn;
  final quote = _r101PosterQuotes[id];
  var posterQuoteZh =
      base.posterQuoteZh.isNotEmpty ? base.posterQuoteZh : (quote?.quoteZh ?? '');
  var posterQuoteEn =
      base.posterQuoteEn.isNotEmpty ? base.posterQuoteEn : (quote?.quoteEn ?? '');
  final posterQuoteSourceZh = base.posterQuoteSourceZh.isNotEmpty
      ? base.posterQuoteSourceZh
      : (quote?.sourceZh ?? '');
  final posterQuoteSourceEn = base.posterQuoteSourceEn.isNotEmpty
      ? base.posterQuoteSourceEn
      : (quote?.sourceEn ?? '');
  if (run != null) {
    if (id == 'college_daily_life') {
      title = switch (run.gender) {
        'man' => '男子大学生的日常',
        'woman' => '女子大学生的日常',
        _ => base.titleZh,
      };
    } else if (id == 'if_sloth') {
      final variant = campusResolveIfVariant(run, 'sloth');
      if (variant == 'sloth_stream') {
        monologue = _slothStreamMonologue;
        monologueEn = _slothStreamMonologueEn;
      } else if (variant == 'sloth_sleep') {
        monologue = _slothSleepMonologue;
        monologueEn = _slothSleepMonologueEn;
      }
    } else if (id == 'if_vainglory' &&
        campusResolveIfVariant(run, 'vainglory') == 'vainglory_data') {
      monologue = _vaingloryBMonologue;
      monologueEn = _vaingloryBMonologueEn;
    } else if (id == 'galaxy_railway' &&
        campusResolveIfVariant(run, 'galaxy_railway') == 'galaxy_stream') {
      monologue = _galaxyStreamerMonologue;
      monologueEn = _galaxyStreamerMonologueEn;
    } else if (id == 'wanderer' &&
        campusResolveIfVariant(run, 'wanderer') == 'wanderer_light') {
      monologue = _wandererLightMonologue;
      monologueEn = _wandererLightMonologueEn;
    }
  }
  monologue = _adaptCampaignSpanZh(monologue, run);
  posterQuoteZh = _adaptCampaignSpanZh(posterQuoteZh, run);
  monologueEn = _adaptCampaignSpanEn(monologueEn, run);
  posterQuoteEn = _adaptCampaignSpanEn(posterQuoteEn, run);
  return RoguelikeEnding(
    id: base.id,
    titleZh: title,
    titleEn: titleEn,
    monologueZh: monologue,
    monologueEn: monologueEn,
    posterQuoteZh: posterQuoteZh,
    posterQuoteEn: posterQuoteEn,
    posterQuoteSourceZh: posterQuoteSourceZh,
    posterQuoteSourceEn: posterQuoteSourceEn,
    isHiddenIf: base.isHiddenIf,
  );
}

const _endingMemoryTags = <String, Set<String>>{
  'meeting_you': {
    'mem:rescheduled_date',
    'mem:friend_dinner',
    'mem:made_it_up',
    'extraEvent:ev_thursday_clash',
    'extraEvent:two_crushes_table',
    'extraEvent:dayuwan_sunset_bike',
    'extraEvent:library_opposite_seat',
    'extraEvent:extra_iced_coffee',
    'extraEvent:familymart_oden_midnight',
    'approvedCompleted:outing:gardenWalk',
    'approvedCompleted:outing:pianoRoom',
    'approvedCompleted:outing:galleryTour',
    'approvedCompleted:festival:baySpringFireworks',
    'approvedCompleted:festival:midAutumnRiddle',
    'approvedCompleted:festival:springPicnic',
  },
  'this_war_of_mine': {
    'mem:perfected_draft',
    'mem:gpa_anxiety_push',
    'mem:shared_study',
    'extraEvent:course_reg_freeze',
    'extraEvent:library_closing_security',
    'extraEvent:ev_canteen_gpa_anxiety',
    'extraEvent:ev_presentation_2am',
    'extraEvent:print_corner_reverse',
    'extraEvent:wifi_ddl',
    'extraEvent:teammate_missing',
    'extraEvent:amcs_counterexample',
    'extraEvent:finance_margin_call',
    'extraEvent:archive_manuscript',
    'extraEvent:ppe_argument_map',
    'extraEvent:ppe_policy_clinic',
    'extraEvent:governance_hearing_minutes',
    'extraEvent:humanities_footnote_trail',
    'extraEvent:top_student_notes_share',
    'extraEvent:ai_bluff_report',
    'approvedCompleted:workshop:reading',
    'approvedCompleted:workshop:code',
    'approvedCompleted:acad:algoRelay',
    'approvedCompleted:acad:mathModel',
    'approvedCompleted:acad:guestLecture',
    'approvedCompleted:acad:ecoHumanities',
    'approvedCompleted:acad:cctTheaterTalk',
  },
  'dream_within_dream': {
    'mem:kept_outlier',
    'mem:shared_research',
    'extraEvent:ev_outlier',
    'extraEvent:sem_grid_drop',
    'extraEvent:senior_group_meeting_invite',
    'extraEvent:lab_gpu_queue',
    'extraEvent:local_model_todo',
    'extraEvent:local_model_breakthrough',
    'extraEvent:semester_notes_rag',
    'extraEvent:ai_fake_library',
    'extraEvent:reaction_time_calibration',
    'extraEvent:bio_culture_crash',
    'extraEvent:bio_faint_band',
    'extraEvent:materials_sem_queue',
    'extraEvent:materials_sample_crack',
    'extraEvent:dayuwan_water_sample',
    'extraEvent:environment_sensor_drift',
    'extraEvent:econometrics_sign_flip',
    'extraEvent:amcs_solver_divergence',
    'extraEvent:ds_label_leakage',
    'extraEvent:ds_missing_data_audit',
    'extraEvent:behavior_replication_check',
    'extraEvent:fieldwork_dialect',
    'extraEvent:fieldwork_consent_rewrite',
    'extraEvent:health_community_survey',
    'extraEvent:health_question_translation',
    'extraEvent:china_oral_history',
    'extraEvent:china_place_name_bridge',
    'extraEvent:governance_implementation_map',
    'extraEvent:parametric_model_fail',
    'extraEvent:interactive_installation',
    'extraEvent:design_user_misclick',
    'extraEvent:dorm_voiceover_noise',
    'approvedCompleted:workshop:research',
    'approvedCompleted:acad:paperDraft',
    'approvedCompleted:acad:paperSubmit',
    'approvedCompleted:acad:paperReply',
    'approvedCompleted:acad:paperDecision',
    'approvedCompleted:acad:srsPoster',
    'approvedCompleted:acad:ballroomConference',
    'approvedCompleted:acad:profCoffee',
    'approvedCompleted:acad:profLunch',
  },
  'trade_time_for_world': {
    'mem:prototype_user',
    'extraEvent:ev_midnight_dm',
    'extraEvent:showcase_topic_clash',
    'extraEvent:kunshan_parent_tutoring',
    'extraEvent:offcampus_shoot_referral',
    'extraEvent:miniprogram_rush',
    'extraEvent:club_trailer_edit',
    'extraEvent:hrc_reimbursement',
    'extraEvent:curation_labels',
    'extraEvent:model_un_debate',
    'approvedCompleted:workshop:interview',
    'approvedCompleted:workshop:code',
    'approvedCompleted:workshop:film',
    'approvedCompleted:workshop:photo',
    'approvedCompleted:acad:majorMixer',
    'approvedCompleted:acad:makerShow',
    'approvedCompleted:acad:ballroomConference',
    'approvedCompleted:outing:nyuQiantan',
    'approvedCompleted:outing:podcastLive',
  },
  'dance_hall': {
    'mem:livehouse_pack',
    'mem:held_everyone_together',
    'mem:shared_social',
    'extraEvent:campus_livehouse_encore',
    'extraEvent:gym_badminton_deuce',
    'extraEvent:badminton_court_opening',
    'extraEvent:ev_dayuwan_new_spot',
    'extraEvent:ev_silent_group_chat',
    'extraEvent:dorm_mahjong_after_midterm',
    'extraEvent:roommate_game_queue',
    'extraEvent:roommate_late_night_takeout',
    'extraEvent:track_night_run',
    'extraEvent:pool_lane_checkin',
    'extraEvent:dayuwan_evening_ride',
    'extraEvent:library_tea_room',
    'extraEvent:piano_room_open_slot',
    'extraEvent:late_night_campus_radio',
    'approvedCompleted:outing:cultureFest',
    'approvedCompleted:outing:bayBoardGame',
    'approvedCompleted:outing:kunquOpera',
    'approvedCompleted:outing:theatreBackstage',
    'approvedCompleted:outing:xjtluCup',
    'approvedCompleted:outing:mammamiaPizza',
    'approvedCompleted:outing:goobneChicken',
    'approvedCompleted:outing:arcadePlay',
    'approvedCompleted:outing:nightRun',
    'approvedCompleted:outing:poolSwim',
    'approvedCompleted:festival:mooncake',
    'approvedCompleted:festival:halloweenPumpkin',
    'approvedCompleted:festival:thanksgivingKitchen',
    'approvedCompleted:festival:newYearDumpling',
    'approvedCompleted:festival:earthDay',
    'approvedCompleted:festival:hauntedHouse',
    'approvedCompleted:festival:mayDayTrip',
    'approvedCompleted:festival:nationalDay',
  },
  'campus_tycoon': {
    'mem:shared_work',
    'mem:side_hustle_paid',
    'mem:tutoring_shift',
    'extraEvent:peer_tutoring',
    'extraEvent:kunshan_parent_tutoring',
    'extraEvent:miniprogram_rush',
    'extraEvent:club_trailer_edit',
    'extraEvent:hrc_reimbursement',
    'extraEvent:food_vlog_ad',
    'extraEvent:esports_boosting',
    'extraEvent:used_monitor_meetup',
    'extraEvent:bike_bell_repair_shift',
    'extraEvent:offcampus_shoot_referral',
    'extraEvent:podcast_comment_dm',
    'extraEvent:late_study_stream_first',
  },
};

int _endingMemoryScore(CampusRun run, String id) =>
    (_endingMemoryTags[id]?.where(run.memories.contains).length ?? 0) * 3;
