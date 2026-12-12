part of '../campus_event_scene.dart';

// Authored staging is keyed once by the same stable ID as the scene. It
// runs before reusable activity drawing; an authored callback cannot fall
// through into another painter. Activity-only scenes intentionally omit it.
enum _AuthoredBackdrop { setting, staged, afterStage, venueSequence }

typedef _AuthoredSceneDrawer = void Function(
    _EventPainter painter, Canvas canvas, double progress, double phase);

typedef _RetainedSceneDrawer = bool Function(
    _EventPainter painter, Canvas canvas, double progress);

(_AuthoredBackdrop, _AuthoredSceneDrawer) _afterStaging(
    void Function(_EventPainter, Canvas, double) draw) =>
    (_AuthoredBackdrop.afterStage, (painter, canvas, progress, _) {
      draw(painter, canvas, progress);
      painter._drawAmbientCat(canvas);
    });

// Explicit variants are keyed by (stable ID, exact source), in the same table.
// Existing photo compositions and venue-changing sequences own their
// shot transitions. This is an explicit registration, never a fallback.
(_AuthoredBackdrop, _AuthoredSceneDrawer) _venueSequence(
    _RetainedSceneDrawer draw) =>
    (_AuthoredBackdrop.venueSequence, (painter, canvas, progress, _) {
      if (!draw(painter, canvas, progress)) {
        throw StateError('Registered sequence did not draw: ${painter.id}');
      }
    });

final _tabletopScene = (
  _AuthoredBackdrop.afterStage,
  (_EventPainter p, Canvas c, double t, double _) =>
      p._fixedMahjong(c, p.sceneAmbientPhase ?? t, tabletopRpg: true),
);

final _sceneDrawers = <String, (_AuthoredBackdrop, _AuthoredSceneDrawer)>{
  'diceThesis': _tabletopScene,
  'bayBoardGame': _tabletopScene,
  'boardgameTeach': _tabletopScene,
  'dateTogether': (_AuthoredBackdrop.staged, (p, c, t, phase) => p._drawAbWaterCourtCast(c)),
  'fieldTripWanxiang': _venueSequence((p, c, t) => p._drawCourseFieldTrip(c, t, 'fieldTripWanxiang')),
  'fieldTripFilmArchive': _venueSequence((p, c, t) => p._drawCourseFieldTrip(c, t, 'fieldTripFilmArchive')),
  'fieldTripYipuGarden': _venueSequence((p, c, t) => p._drawCourseFieldTrip(c, t, 'fieldTripYipuGarden')),
  'fieldTripMuseumOfWu': _venueSequence((p, c, t) => p._drawCourseFieldTrip(c, t, 'fieldTripMuseumOfWu')),
  'orientation:key': _venueSequence((p, c, t) => p._drawDkuOrientation(c, t)),
  'orientation:class': _venueSequence((p, c, t) => p._drawDkuOrientation(c, t)),
  'orientation:walk': _venueSequence((p, c, t) => p._drawDkuOrientation(c, t)),
  'orientation:poster': _venueSequence((p, c, t) => p._drawDkuOrientation(c, t)),
  'orientation:show': _venueSequence((p, c, t) => p._drawDkuOrientation(c, t)),
  'orientation:finale': _venueSequence((p, c, t) => p._drawDkuOrientation(c, t)),
  'boothShift': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'boothShift')),
  'volunteer': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'volunteer')),
  'gradPhoto': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'gradPhoto')),
  'wuhanVisit': (_AuthoredBackdrop.staged, (a, c, _, __) => a._visitCherryAvenue(c)),
  'nyuChallenge': (_AuthoredBackdrop.staged, (a, c, _, __) => a._rehearseExchangePrototype(c)),
  'xjtluCup': _venueSequence((a, c, _) {
    a._xjtluMeetThenWatch(c);
    return true;
  }),
  'outing:xjtluCup': (_AuthoredBackdrop.staged, (a, c, _, phase) {
    a._xjtluMatchSideline(c, phase);
  }),
  'baySpringFireworks': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'baySpringFireworks')),
  'paperSubmit': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'paperSubmit')),
  'paperDecision': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'paperDecision')),
  'visitorDay': _venueSequence((p, c, t) => p._drawDkuPhotoEvent(c, t, 'visitorDay')),
  'ballroomConference': _venueSequence((p, c, t) => p._drawPhotoAcademicEvent(c, t, 'ballroomConference')),
  'cctTheaterTalk': _venueSequence((p, c, t) => p._drawPhotoAcademicEvent(c, t, 'cctTheaterTalk')),
  'srsPoster': _venueSequence((p, c, t) => p._drawPhotoAcademicEvent(c, t, 'srsPoster')),
  'rest': (
    _AuthoredBackdrop.staged,
    (a, c, _, __) {
      a._drawReturnToDorm(c);
      a._drawAmbientCat(c);
    },
  ),
  'ev_sleepless_friday': _afterStaging(_lateNightDesk),
  'lateNightMicStream': _streamingDeskDrawer,
  'podcastLive': _afterStaging((a, c, _) => a._drawCompactRecordingStation(c)),
  'boardLost': _afterStaging((a, c, _) => a._drawMissingSkateboard(c)),
  'dryer': _afterStaging((a, c, _) => a._drawDampHoodie(c)),
  'ev_midnight_dm': _afterStaging((a, c, _) => a._drawLateNightDm(c)),
  'mock': _afterStaging((a, c, t) => a._drawSeatedMockInterview(c, t)),
  'relationship:rival:dating': _afterStaging((a, c, t) {
    a._drawAmbientDetail(c);
    a._drawCafeRelationshipDate(c, (t / _resultStart).clamp(0.0, 1.0));
    a._drawActivityAccent(c);
  }),
  'dateMeet:teachBack': _afterStaging(_studyWhiteboard),
  'amcs_counterexample': _afterStaging(_studyWhiteboard),
  'sortRush': _afterStaging(_gardenSearch),
  'commonsMaze': _afterStaging(_gardenSearch),
  'ev_ai_neuro_quip': _ifStoryBeat(_IfStoryBeat.unexpectedLine),
  'if_advent_stage1': _ifStoryBeat(_IfStoryBeat.unexpectedLine),
  'if_advent_stage2': _ifStoryBeat(_IfStoryBeat.aheadOfThePrompt),
  'if_envy_stage2': _ifStoryBeat(_IfStoryBeat.oneWeekBack),
  'if_greed_stage1': _ifStoryBeat(_IfStoryBeat.nextWeeksReading),
  'if_greed_stage2': _ifStoryBeat(_IfStoryBeat.emptyHour),
  'if_sloth_stage1': _ifStoryBeat(_IfStoryBeat.stalledLecture),
  'if_wanderer_stage3': _ifStoryBeat(_IfStoryBeat.travelAlbum),
  'if_vainglory_stage1': _ifStoryBeat(_IfStoryBeat.resaleTicket),
  'if_vainglory_stage2': _ifStoryBeat(_IfStoryBeat.restaurantBill),
  'if_vainglory_stage3': _ifStoryBeat(_IfStoryBeat.dismissReminder),
  'if_pride_stage1': _ifStoryBeat(_IfStoryBeat.lastSlide),
  'if_greed_stage3': _ifStoryBeat(_IfStoryBeat.libraryReflection),
  'if_sloth_stage3': _ifStoryBeat(_IfStoryBeat.alarmGoesQuiet),
  'if_pride_stage2': (
    _AuthoredBackdrop.setting,
    (a, c, _, __) => a._rewriteSharedDocument(c),
  ),
  'if_galaxy_railway_stage1': (
    _AuthoredBackdrop.setting,
    (a, c, _, __) => a._submitThenListen(c),
  ),
  'if_pride_stage3': (
    _AuthoredBackdrop.setting,
    (a, c, _, __) => a._turnFromCrossing(c),
  ),
  'if_sloth_stage2': (
    _AuthoredBackdrop.setting,
    (a, c, _, __) => a._lieByRainWindow(c),
  ),
  'if_galaxy_railway_stage3': (
    _AuthoredBackdrop.setting,
    (a, c, _, __) => a._watchOverpass(c),
  ),
  'if_wanderer_stage1': _railGateDrawer,
  'network_milestone:roommate:2': _milestoneMotion(_MilestoneBeat.roommateSoda),
  'network_milestone:study_partner:1': _milestoneMotion(_MilestoneBeat.compareDrafts),
  'network_milestone:study_partner:2': _milestoneMotion(_MilestoneBeat.sharedOutline),
  'network_milestone:study_partner:3': _milestoneMotion(_MilestoneBeat.quizEachOther),
  'network_milestone:senior:1': _milestoneMotion(_MilestoneBeat.findClassroom),
  'network_milestone:senior:3': _milestoneMotion(_MilestoneBeat.applicationDraft),
  'network_milestone:rival:2': _milestoneMotion(_MilestoneBeat.noisyBenchmark),
  'network_milestone:rival:3': _milestoneMotion(_MilestoneBeat.correctLegend),
  'network_milestone:rival:4': _milestoneMotion(_MilestoneBeat.meetingNotebooks),
  'network_milestone:crush_1:1': _milestoneMotion(_MilestoneBeat.lakeWalk),
  'network_milestone:crush_1:3': _milestoneMotion(_MilestoneBeat.outdoorMovie),
  'network_milestone:crush_2:1': _milestoneMotion(_MilestoneBeat.cafePlaylist),
  'network_milestone:crush_2:2': _milestoneMotion(_MilestoneBeat.warmFood),
  'network_milestone:crush_3:1': _milestoneMotion(_MilestoneBeat.shareUmbrella),
  'network_milestone:roommate:1': (
    _AuthoredBackdrop.staged,
    (a, c, _, __) => a._roommateParcels(c, a.sceneAmbientPhase ?? .5),
  ),
  'network_milestone:roommate:4': (
    _AuthoredBackdrop.staged,
    (a, c, _, __) => a._roommatePacking(c, a.sceneAmbientPhase ?? .5),
  ),
  'ending:meeting_you': _endingMotion(_EndingBeat.warmDrink),
  'ending:this_war_of_mine': _endingMotion(_EndingBeat.silenceAlarm),
  'ending:dream_within_dream': _endingMotion(_EndingBeat.labCurve),
  'ending:trade_time_for_world': _endingMotion(_EndingBeat.stayAfterPresentation),
  'ending:dance_hall': _endingMotion(_EndingBeat.pinGroupPhoto),
  'ending:unresolvable': _endingMotion(_EndingBeat.stretchAndLeave),
  'ending:college_daily_life': _endingMotion(_EndingBeat.lawnPicnicCat),
  'ending:if_pride': _endingMotion(_EndingBeat.headphonesWalk),
  'ending:if_greed': _endingMotion(_EndingBeat.newPaper),
  'ending:if_sloth': _endingMotion(_EndingBeat.slothRainWindow),
  'ending:if_sloth:sloth_game': _endingMotion(_EndingBeat.slothGameDesk),
  'ending:if_sloth:sloth_stream': _endingMotion(_EndingBeat.slothStream),
  'ending:if_sloth:sloth_sleep': _endingMotion(_EndingBeat.slothSleepWindow),
  'ending:if_vainglory': _endingMotion(_EndingBeat.replyWithSmile),
  'ending:if_vainglory:vainglory_data': _endingMotion(_EndingBeat.stayAfterPresentation),
  'ending:if_gluttony': _endingMotion(_EndingBeat.draftFirstPaper),
  'ending:if_wrath': _endingMotion(_EndingBeat.scarfWalk),
  'ending:if_envy': _endingMotion(_EndingBeat.saveGroupPhoto),
  'ending:advent': _endingMotion(_EndingBeat.typeNextQuestion),
  'ending:galaxy_railway': _endingMotion(_EndingBeat.distantLights),
  'ending:galaxy_railway:galaxy_stream': _endingMotion(_EndingBeat.streamerSunsetWalk),
  'ending:esports': _endingMotion(_EndingBeat.hearTeammate),
  'ending:wanderer': _endingMotion(_EndingBeat.carrySuitcase),
  'ending:wanderer:wanderer_light': _endingMotion(_EndingBeat.carryBackpack),
  'ending:sprint_unfinished': _endingMotion(_EndingBeat.sprintClose),
  'ending:campus_tycoon': _endingMotion(_EndingBeat.carryDrinks),
  'ending:broke_survivor': _endingMotion(_EndingBeat.checkBalance),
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
          a._wrathIcedAmericanoHandoff(c, a._highlightProgress(.62)),
  ),
  'if_wrath_stage3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._quietMeeting(c, p),
  ),
  'if_envy_stage1': (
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
    (a, c, t, p) => a._dormEsportsTrial(c, p, notice: 3, withRoommate: true),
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
  'network_milestone:senior:4': _venueSequence((a, c, t) => a._drawDkuPhotoEvent(c, t, 'gradPhoto')),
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
  'network_milestone:crush_2:3': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._walkBeside(c, a.sceneAmbientPhase ?? .56, pushBike: true),
  ),
  'network_milestone:crush_2:4': _milestoneMotion(_MilestoneBeat.cafeTiramisu),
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
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._kunquRehearsal(c, p),
  ),
  'kunquWalk': (
    _AuthoredBackdrop.staged,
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
    _AuthoredBackdrop.staged,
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
          a._drawRoommateLateNightTakeoutDesk(c, t);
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
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawInPersonLabMeeting(c, p),
  ),
  'crisis_rainy_door': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawLibraryDisagreement(c),
  ),
  'late_study_stream_first': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'podcast_comment_dm': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'top_student_notes_share': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'copy_mentor_schedule': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'library_opposite_seat': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'extra_iced_coffee': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'local_model_breakthrough': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'semester_notes_rag': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) {
      a._drawAuthoredAnchor(c, t);
      a._drawAmbientCat(c);
    },
  ),
  'friday_suzhou_impulse': (
    _AuthoredBackdrop.staged,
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
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._drawRailWaitingStory(c, p, working: true),
  ),
  'shanghai_weekend_last_train': (
    _AuthoredBackdrop.staged,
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
    _AuthoredBackdrop.staged,
    (a, c, t, p) => a._researchSurvey(c, p),
  ),
  'reaction_time_calibration': (
    _AuthoredBackdrop.staged,
    (a, c, t, p) =>
          a._researchBehavior(c, p, reactionTimeTrial: true),
  ),
  'materials_sample_crack': _afterStaging((p, c, t) => p._drawMaterialsSampleCrack(c, t)),
  'bike_bell_repair_shift': _afterStaging((p, c, t) => p._drawBikeBellRepairShift(c, t)),
  'cat_on_keyboard': _afterStaging((p, c, t) => p._drawCatOnKeyboard(c, t)),
  'canteen_last_dumplings': _afterStaging((p, c, t) => p._drawCanteenLastDumplings(c, t)),
  'library_tea_room': _afterStaging((p, c, t) => p._drawLibraryTeaRoom(c, t)),
  'parametric_model_fail': _afterStaging((p, c, t) => p._drawParametricModelFail(c, t)),
  'familymart_professor': _afterStaging((p, c, t) => p._drawFamilymartProfessor(c, t)),
  'arcadeDate': _afterStaging((p, c, _) => p._drawArcadeDate(c)),
  'intern': _afterStaging((p, c, _) => p._drawInternDesk(c)),
  'personal': _afterStaging((p, c, _) => p._drawPersonalNap(c)),
  'dormReplay': _afterStaging((p, c, _) => p._drawDormReplay(c)),
  'late_night_campus_radio': _afterStaging((p, c, _) => p._drawLateNightCampusRadio(c)),
  'teammate_missing': _afterStaging((p, c, _) => p._drawTeammateMissing(c)),
  'source': _afterStaging((p, c, _) => p._drawInterviewGroup(c, p.sceneAmbientPhase ?? .28, interview: true)),
  'audioEdit': _afterStaging((p, c, _) => p._drawInterviewGroup(c, p.sceneAmbientPhase ?? .28, interview: false)),
  'environment_sensor_drift': _afterStaging((p, c, _) => p._drawEnvironmentSensorDrift(c)),
  'amcs_solver_divergence': _afterStaging((p, c, _) => p._drawDataAuditScreen(c, mode: 'divergence')),
  'ds_label_leakage': _afterStaging((p, c, _) => p._drawDataAuditScreen(c, mode: 'leakage')),
  'ds_missing_data_audit': _afterStaging((p, c, _) => p._drawDataAuditScreen(c, mode: 'missing')),
  'econometrics_sign_flip': _afterStaging(
      (p, c, _) => p._drawRegressionCheck(c, p.sceneAmbientPhase ?? .28)),
  'track_night_run': _afterStaging((p, c, _) {
    p.dot(c, 258, 50, 5.5, const Color(0xfff2e5b4));
    p._drawOneWayTrackRun(c);
  }),
  'pool_lane_checkin': _afterStaging((p, c, t) => p._drawSwimmers(c, t)),
  'interactive_installation': _afterStaging((p, c, t) => p._researchRobot(c, p._researchScenePhase(t))),
  'archive_manuscript': _afterStaging((p, c, t) => p._researchArchive(c, p._researchScenePhase(t))),
  'behavior_replication_check': _afterStaging((p, c, t) => p._drawBehaviorReplicationCheck(c, p._researchScenePhase(t))),
  'ppe_argument_map': _afterStaging((p, c, t) => p._researchArgument(c, p._researchScenePhase(t))),
  'encrypted_usb': _afterStaging((p, c, t) => p._drawEncryptedUsb(c, t)),
  'library_rain_walk': _afterStaging((p, c, t) => p._drawLibraryRainWalk(c, t)),
  'ai_bluff_report': _afterStaging((p, c, t) => p._drawAiBluffReport(c, t)),
  'ev_album_full': _afterStaging((p, c, t) => p._drawPhoneStoryScene(c, t, variant: 0)),
  'phoneStorageAlbum': _afterStaging((p, c, t) => p._drawPhoneStoryScene(c, t, variant: 0)),
  'anonymous_treehole': _afterStaging((p, c, t) => p._drawPhoneStoryScene(c, t, variant: 1)),
  'concert_ticket_scam': _afterStaging((p, c, t) => p._drawPhoneStoryScene(c, t, variant: 2)),
  'campus_livehouse_encore': _afterStaging((p, c, t) => p._fixedSoundCheck(c, p._storyActivityPhase(t))),
  'dorm_mahjong_after_midterm': _afterStaging((p, c, t) => p._fixedMahjong(c, p._storyActivityPhase(t))),
  'library_closing_security': _afterStaging((p, c, t) => p._fixedClosingTime(c, p._storyActivityPhase(t))),
  'sem_grid_drop': _afterStaging((p, c, t) => p._fixedSpecimen(c, p._storyActivityPhase(t))),
  'offcampus_shoot_referral': _afterStaging((p, c, t) => p._fixedCommercialShoot(c, p._storyActivityPhase(t))),
  'bio_culture_crash': _afterStaging((p, c, t) => p._fixedLabBench(c, p._storyActivityPhase(t), microscope: false)),
  'materials_sem_queue': _afterStaging((p, c, t) => p._fixedLabBench(c, p._storyActivityPhase(t), microscope: true)),
  'print_corner_reverse': _afterStaging((p, c, t) => p._fixedFloorPrinter(c, p._printCornerPhase(t))),
  'finance_margin_call': _afterStaging((p, c, t) => p._drawMarginCall(
      c, p.sceneAmbientPhase ?? (t / _resultStart).clamp(0.0, 1.0))),
  'fieldwork_dialect': _afterStaging((p, c, t) => p._fixedDialectInterview(c, p._storyActivityPhase(t))),
  'kunshan_parent_tutoring': (
    _AuthoredBackdrop.venueSequence,
    (p, c, t, phase) => p._drawKunshanParentTutoring(c),
  ),
  'dayuwan_water_sample': _afterStaging((p, c, t) => p._drawDayuwanWaterSample(c, t)),
  'curation_labels': _afterStaging((p, c, _) => p._drawFoldedGallery(c)),
  'dayuwan_sunset_bike': _afterStaging((p, c, _) => p._drawOneWayBayRide(c)),
  'laundry_rain_tumble': _afterStaging((p, c, _) => p._drawAirDryShirt(c)),
  'roommate_late_lamp': _afterStaging((p, c, _) => p._drawRoommateTurns(c)),
  'course_reg_freeze': _afterStaging((p, c, _) => p._drawRegistrationSpinner(c)),
};

(_AuthoredBackdrop, _AuthoredSceneDrawer) _ifStoryBeat(_IfStoryBeat beat) => (
  _AuthoredBackdrop.setting,
  (a, c, _, __) => a._drawIfStoryBeat(c, beat),
);

(_AuthoredBackdrop, _AuthoredSceneDrawer) _milestoneMotion(_MilestoneBeat beat) => (
  beat == _MilestoneBeat.shareUmbrella
      ? _AuthoredBackdrop.staged : _AuthoredBackdrop.setting,
  (a, c, _, __) => a._drawMilestoneMotion(c, beat),
);

(_AuthoredBackdrop, _AuthoredSceneDrawer) _endingMotion(_EndingBeat beat) => (
  _AuthoredBackdrop.setting,
  (a, c, _, __) => a._drawEndingMotion(c, beat),
);

final _railGateDrawer = (
  _AuthoredBackdrop.setting,
  (_EventPainter a, Canvas c, double _, double phase) => a._passRailGate(c),
);
final _streamingDeskDrawer = _afterStaging(_lateNightDesk);
final _dormExitDrawer = (
  _AuthoredBackdrop.setting,
  (_EventPainter a, Canvas c, double _, double phase) => a._leaveDormOnce(c),
);

/// Resolves the drawer for [spec] without letting a base event's authored
/// drawer hijack a choice-outcome or variant spec whose setting/activity/act
/// has switched away from the registered base scene.
(_AuthoredBackdrop, _AuthoredSceneDrawer)? _resolveSceneDrawer(
  String sceneId,
  CampusSceneSpec spec,
) =>
    switch (spec.drawer) {
      CampusSceneDrawer.scene =>
        campusSpecMatchesAuthoredScene(sceneId, spec)
            ? _sceneDrawers[sceneId]
            : null,
      CampusSceneDrawer.shared => null,
      CampusSceneDrawer.railGate => _railGateDrawer,
      CampusSceneDrawer.streamingDesk => _streamingDeskDrawer,
      CampusSceneDrawer.dormExit => _dormExitDrawer,
      CampusSceneDrawer.footballSubstitution => _footballSubstitutionDrawer,
    };

/// Returns true when painting [sceneId] with [spec] dispatches to the authored
/// scene drawer registered under [sceneId].
bool campusUsesAuthoredSceneDrawerForSpec(
  String sceneId,
  CampusSceneSpec spec,
) =>
    spec.drawer == CampusSceneDrawer.scene &&
    campusSpecMatchesAuthoredScene(sceneId, spec) &&
    _sceneDrawers.containsKey(sceneId);

final _footballSubstitutionDrawer = (
  _AuthoredBackdrop.staged,
  (_EventPainter a, Canvas c, double _, double phase) => a._xjtluSubstitution(c),
);
