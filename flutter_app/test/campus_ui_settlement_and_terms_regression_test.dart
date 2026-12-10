import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart'
    show CampusTask;
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_stat_preview.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dashboard_scene_presentation.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_choice_widgets.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_outcome_details.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_outcome_settlement.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_settlement_view_data.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_scene_registry.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_scene_spec.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {bool chinese = true}) => MaterialApp(
      theme: appTheme,
      locale: Locale(chinese ? 'zh' : 'en'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets(
      'weekly class skipSocial switches scene away from professor classroom and attributes affinity to mentor_club',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..enrolledCourseIds.add('CS101')
      ..energy = 80;
    final session = CampusWeeklyClassEngine.buildSession(run);
    final task = CampusTask(
      CampusWeeklyClassEngine.sceneKey(session.courseId),
      session.title,
      ('', ''),
      'academic',
      1,
      0,
      course: session.courseId,
    );
    final active = CampusDashboardActiveScene.weeklyClass(
      task: task,
      session: session,
      occurrence: 1,
    );
    final sceneSession = CampusDashboardSceneSession((_) {})..open(active);
    final presentation = CampusDashboardScenePresentation(
      run: () => run,
      playerIsWoman: () => false,
      sceneSession: sceneSession,
      weekSession: CampusDashboardWeekSession(),
    );

    final opening = presentation.eventPresentation(active);
    expect(opening.contact, isNotNull);
    expect(opening.contact!.id, startsWith('professor:'));

    // Snapshot socialNetwork before skipSocial settlement.
    final beforeAffinity = <String, int>{
      for (final entry in run.socialNetwork.entries)
        entry.key: entry.value.familiarityPoints,
    };
    final metrics =
        CampusWeeklyClassEngine.settle(run, WeeklyClassBuff.skipSocial);
    expect(metrics, isNotNull);

    final contactAffinity = <((String, String), int)>[];
    var affinityChange = 0;
    for (final entry in run.socialNetwork.entries) {
      final delta =
          entry.value.familiarityPoints - (beforeAffinity[entry.key] ?? 0);
      if (delta != 0) {
        contactAffinity.add((campusContactById(run, entry.key).name, delta));
        affinityChange += delta;
      }
    }
    expect(contactAffinity, hasLength(1));
    expect(affinityChange, greaterThan(0));

    final settlement = CampusDialogueSettlement(
      choiceId: WeeklyClassBuff.skipSocial.choiceId,
      statChanges: const {'social': 2, 'academic': -1},
      weeklyClassBuff: WeeklyClassBuff.skipSocial.label(run),
      weeklyClassBuffKind: WeeklyClassBuff.skipSocial,
      affinityChange: affinityChange,
      contactAffinity: contactAffinity,
      rewardsRun: run,
    );
    active.finishSettlement(settlement, run, afterEvent: () {});

    // Scene presentation switches away from classroom/professor to cafe + mentor_club.
    final settledPresentation = presentation.eventPresentation(active);
    expect(settledPresentation.spec.setting, CampusSetting.cafe);
    expect(settledPresentation.spec.activity, CampusSceneActivity.drink);
    expect(settledPresentation.spec.isSolo, isFalse);
    expect(settledPresentation.contact?.id, 'mentor_club');
    expect(settledPresentation.contact?.id, isNot(opening.contact!.id));

    // Also verify skip & skipWork specs leave classroom and become solo.
    final skipSpec = campusWeeklyClassSceneSpec(
      session,
      choiceId: WeeklyClassBuff.skip.choiceId,
    );
    expect(skipSpec.setting, CampusSetting.dorm);
    expect(skipSpec.activity, CampusSceneActivity.sleep);
    expect(skipSpec.isSolo, isTrue);

    final skipWorkSpec = campusWeeklyClassSceneSpec(
      session,
      choiceId: WeeklyClassBuff.skipWork.choiceId,
    );
    expect(skipWorkSpec.setting, isNot(opening.spec.setting));
    expect(skipWorkSpec.isSolo, isTrue);

    // Settlement widget displays mentor_club name (not professor name).
    final mentorClubName = campusContactDisplayName(
      campusContactById(run, 'mentor_club').name,
      true,
    );
    final professorName = campusContactDisplayName(opening.contact!.name, true);
    expect(mentorClubName, isNot(professorName));

    await tester.pumpWidget(_wrap(
      CampusDialogueOutcomeSettlement(
        settlement: settlement,
        contact: opening.contact,
        run: run,
      ),
      chinese: true,
    ));
    await tester.pumpAndSettle();

    final affinityPill = find.byKey(const ValueKey('campus-event-affinity'));
    expect(affinityPill, findsOneWidget);
    expect(
      find.descendant(of: affinityPill, matching: find.text(mentorClubName)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: affinityPill, matching: find.text(professorName)),
      findsNothing,
    );
  });

  testWidgets(
      'CampusDialogueOutcomeSettlement fails fast when affinityChange != 0 without contactAffinity',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24);
    final roommate = campusContactById(run, 'roommate');

    await tester.pumpWidget(_wrap(
      CampusDialogueOutcomeSettlement(
        settlement: const CampusDialogueSettlement(
          affinityChange: 3,
        ),
        contact: roommate,
        run: run,
      ),
    ));

    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets(
      'Chinese mode option card shows English Cost/Success and third-party affinity target, and state bar shows CampusTerms',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)..energy = 80;
    final session = CampusWeeklyClassEngine.buildSession(run);
    final skipSocialChoice = session.dialogue.choices.firstWhere(
      (c) => c.choiceId == WeeklyClassBuff.skipSocial.choiceId,
    );
    final professorId = session.dialogue.contactId!;
    final skipSocialPreview = CampusStatPreviewEngine.previewChoice(
      run,
      session.dialogue,
      skipSocialChoice,
      weeklyClassBuff: WeeklyClassBuff.skipSocial,
      actorContactId: professorId,
    );
    final mentorClubName = campusContactDisplayName(
      campusContactById(run, 'mentor_club').name,
      true,
    );

    final riskyChoice = DialogueChoice(
      choiceId: 'zh_terms_risky',
      labelZh: '冒险一试',
      labelEn: 'Take a chance',
      riskStat: 'tech',
      riskBaseChance: 0.65,
      statDeltas: const {'energy': -5, 'tech': 4},
      resultTextZh: '成了',
      resultTextEn: 'Worked',
    );
    final riskyScene = DialogueScene(
      sceneId: 'zh_terms_scene',
      contactId: 'roommate',
      speakerNameZh: '室友',
      speakerNameEn: 'Roommate',
      expressionTag: 'smile',
      linesZh: const ['试试看？'],
      linesEn: const ['Try it?'],
      choices: [riskyChoice],
    );
    final riskyPreview = CampusStatPreviewEngine.previewChoice(
      run,
      riskyScene,
      riskyChoice,
      actorContactId: 'roommate',
    );

    await tester.pumpWidget(_wrap(
      Column(
        children: [
          CampusDialogueChoiceButton(
            scene: session.dialogue,
            choice: skipSocialChoice,
            run: run,
            preview: skipSocialPreview,
            actorContactId: professorId,
            chance: null,
            onPressed: () {},
          ),
          CampusDialogueChoiceButton(
            scene: riskyScene,
            choice: riskyChoice,
            run: run,
            preview: riskyPreview,
            actorContactId: 'roommate',
            chance: 0.65,
            onPressed: () {},
          ),
          const CampusDialogueOutcomeStateBar(
              outcome: DialogueRiskOutcome.success),
          const CampusDialogueOutcomeStateBar(
              outcome: DialogueRiskOutcome.nearMiss),
          const CampusDialogueOutcomeStateBar(
              outcome: DialogueRiskOutcome.miss),
          const CampusDialogueOutcomeStateBar(outcome: null),
        ],
      ),
      chinese: true,
    ));

    // skipSocial attributes affinity to mentor_club while option card stays icon-only.
    expect(skipSocialPreview.guaranteedAffinity['mentor_club'],
        skipSocialChoice.contactDelta);
    final skipCard = find.byKey(ValueKey(skipSocialChoice.choiceId));
    expect(
      find.descendant(of: skipCard, matching: find.text(mentorClubName)),
      findsNothing,
    );
    expect(
      find.descendant(
          of: skipCard, matching: find.text('+${skipSocialChoice.contactDelta}')),
      findsOneWidget,
    );

    // Risky option card uses English CampusTerms Cost & Success in Chinese mode.
    final riskyCard = find.byKey(ValueKey(riskyChoice.choiceId));
    expect(
      find.descendant(of: riskyCard, matching: find.text(CampusTerms.cost)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: riskyCard, matching: find.text(CampusTerms.success)),
      findsOneWidget,
    );
    expect(find.descendant(of: riskyCard, matching: find.text('消耗')),
        findsNothing);
    expect(find.descendant(of: riskyCard, matching: find.text('成功')),
        findsNothing);

    // State bars in Chinese mode use English CampusTerms.
    expect(find.text(CampusTerms.success), findsNWidgets(2));
    expect(find.text(CampusTerms.closeCall), findsOneWidget);
    expect(find.text(CampusTerms.missed), findsOneWidget);
    expect(find.text(CampusTerms.completed), findsOneWidget);
    expect(find.text('险胜'), findsNothing);
    expect(find.text('失手'), findsNothing);
    expect(find.text('已完成'), findsNothing);
  });

  testWidgets(
      'weekChanges uses week-delta key prefix without colliding with dialogue-delta keys',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24);
    await tester.pumpWidget(_wrap(
      CampusDialogueOutcomeSettlement(
        settlement: const CampusDialogueSettlement(
          statChanges: {'energy': -5, 'money': -20},
          weekChanges: {'energy': 30, 'money': 100},
        ),
        contact: null,
        run: run,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('dialogue-delta-energy')), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-delta-money')), findsOneWidget);
    expect(find.byKey(const ValueKey('week-delta-energy')), findsOneWidget);
    expect(find.byKey(const ValueKey('week-delta-money')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
