import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_activity.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('activity tags keep legacy ids while exposing shared domains', () {
    expect(
      campusActivityDomainFor('meal', sceneSource: 'peerMeal'),
      CampusActivityDomain.social,
    );
    expect(
      campusActivityDomainFor('meal', sceneSource: 'campusBreakfast'),
      CampusActivityDomain.life,
    );
    expect(
      campusActivityDomainFor('meal', sceneSource: 'noodlePickup'),
      CampusActivityDomain.life,
    );
    expect(campusActivityDomainFor('dateMeet'), CampusActivityDomain.social);
    expect(campusActivityTagFor(actionId: 'research').labelZh, '日常');
    expect(
      campusActivityTagFor(actionId: 'research', isStory: true).labelZh,
      '剧情推进',
    );
  });

  test('academic year gates advanced events while experience boosts weight', () {
    final run = CampusRun.fresh(231, campaignWeeks: 7)
      ..totalWeekPlayed = 1;
    final invite = campusExtraEventsById['reaction_time_calibration']!;
    final research = campusExtraEventsById['ev_outlier']!;
    expect(invite.isEligible(run), isFalse);
    expect(research.isEligible(run), isFalse);
    final inviteWeight = campusEventDrawWeight(run, invite);
    final researchWeight = campusEventDrawWeight(run, research);
    run.roguelikeCounters['socialActionCount'] = 1;
    expect(invite.isEligible(run), isFalse);
    expect(campusEventDrawWeight(run, invite), greaterThan(inviteWeight));
    run.totalWeekPlayed = 3;
    expect(invite.isEligible(run), isTrue);
    run.roguelikeCounters['researchActionCount'] = 1;
    expect(research.isEligible(run), isFalse);
    expect(campusEventDrawWeight(run, research), greaterThan(researchWeight));
    run.totalWeekPlayed = 5;
    expect(research.isEligible(run), isTrue);
  });

  test('daily activity does not consume a ready network milestone', () {
    final run = CampusRun.fresh(232)
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    recordCampusNetworkInteraction(run, 'dormCoop', points: 25);
    final daily = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'class',
      sceneSource: 'gcc',
      suppressStoryMilestone: true,
    );
    expect(daily.sceneId, 'regular:gcc');
    final story = resolvePostAnimationDialogue(
      CampusRun.fromJson(run.toJson()),
      'social',
      sceneSource: 'peerMeal',
      forceIfOpportunity: true,
    );
    expect(story.sceneId, startsWith('network_milestone:'));
  });
}
