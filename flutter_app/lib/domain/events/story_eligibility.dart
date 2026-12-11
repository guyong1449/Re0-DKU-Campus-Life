import '../engine/campus_if_catalog.dart';
import '../engine/campus_social.dart' show isCampusFriendExtraEventEligible;
import '../models/campus_run.dart';
import 'queued_story.dart' show hasRegret;

/// Behavioral rules stay in Dart; content and presentation live in JSON.
final authoredStoryEligibility =
    Map<String, bool Function(CampusRun)>.unmodifiable({
  'crisis_rainy_door': (CampusRun run) => run.totalWeekPlayed >= 2,
  'crisis_midnight_call': (CampusRun run) => run.totalWeekPlayed >= 2,
  'crisis_autumn_crossroad': (CampusRun run) =>
      run.totalWeekPlayed >= 5 &&
      (run.totalWeekPlayed <= (run.campaignWeeks == 7 ? 6 : 18) || run.pendingExtraEvents.any((p) => p.eventId == 'crisis_autumn_crossroad' && p.dueWeek >= run.totalWeekPlayed) || (run.memories.contains('mem:microwave_rewind') && run.memories.contains('regret:drifted_apart') && !run.memories.contains('mem:rewound_crossroad'))),
  'canteen_microwave_rewind': (CampusRun run) =>
      run.totalWeekPlayed >= 4 &&
      run.totalWeekPlayed <= (run.campaignWeeks == 7 ? 6 : 18) &&
      hasRegret(run) &&
      run.lv2ContactCount >= 1,
  'encrypted_usb': (CampusRun run) =>
      (run.socialNetwork['senior']?.level ?? 0) >= 2,
  'esports_scrim_invite': (CampusRun run) =>
      isCampusFriendExtraEventEligible(run, 'esports_scrim_invite') &&
      !campusHasConflictingIfRoute(run, 'esports'),
  'late_study_stream_first': (CampusRun run) =>
      !campusIsGalaxyListenerLocked(run),
  'podcast_comment_dm': (CampusRun run) =>
      !campusIsGalaxyListenerLocked(run),
  'dayuwan_sunset_bike': (CampusRun run) =>
      isCampusFriendExtraEventEligible(run, 'dayuwan_sunset_bike'),
  'campus_livehouse_encore': (CampusRun run) =>
      isCampusFriendExtraEventEligible(run, 'campus_livehouse_encore'),
  'sem_grid_drop': (CampusRun run) =>
      (run.socialNetwork['senior']?.level ?? 0) >= 2,
  'senior_group_meeting_invite': (CampusRun run) =>
      isCampusFriendExtraEventEligible(run, 'senior_group_meeting_invite'),
  'kunshan_parent_tutoring': (CampusRun run) =>
      (run.socialNetwork['senior']?.level ?? 0) >= 4 ||
      (run.socialNetwork['mentor_club']?.level ?? 0) >= 4,
  'offcampus_shoot_referral': (CampusRun run) =>
      (run.socialNetwork['yan']?.level ?? 0) >= 4 ||
      (run.socialNetwork['mentor_club']?.level ?? 0) >= 4,
});
