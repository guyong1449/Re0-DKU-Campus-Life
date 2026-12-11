import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    final wasMuted = CampusAudio.muted;
    CampusAudio.mutedNotifier.value = true;
    addTearDown(() => CampusAudio.mutedNotifier.value = wasMuted);
  });

  for (final (
        label,
        replacementWeek,
        runId,
        phase,
        replacementSlot,
        expectsCommit
      ) in [
    ('the next week', 4, 'original-run', CampusPhase.plan, null, false),
    (
      'a different run in the same week',
      3,
      'different-run',
      CampusPhase.plan,
      null,
      false
    ),
    ('the finale starts', 3, 'original-run', CampusPhase.finale, null, false),
    (
      'switching to a copied save in another slot',
      3,
      'original-run',
      CampusPhase.plan,
      'slot2',
      false
    ),
    (
      'a new snapshot of the same run and week',
      3,
      'original-run',
      CampusPhase.plan,
      'slot1',
      true
    ),
    (
      'a new snapshot of the same legacy run and week',
      3,
      null,
      CampusPhase.plan,
      null,
      true
    ),
  ]) {
    testWidgets('an open festival choice is submitted correctly after $label',
        (tester) async {
      final original = CampusRun.fresh(71, campaignWeeks: 7)
        ..achievementRunId = runId == null ? null : 'original-run'
        ..majorId = 'amcs'
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..totalWeekPlayed = 3
        ..weekInSession = 3
        ..money = 300
        ..energy = 60;
      original.roguelikeCounters['weeklyClassDoneWeek'] = 3;

      var dashboardRun = original;
      var settledRun = original;
      var activeSlot = 'slot1';
      var commits = 0;
      CampusRun? expectedRun;
      CampusRun? committedDraft;
      Widget dashboard() => MaterialApp(
            home: CampusRoguelikeDashboard(
              run: dashboardRun,
              appearance: const CampusAppearance(),
              onHome: () {},
              onAction: (_) async => false,
              readActiveCampusSlot:
                  replacementSlot == null ? null : () => activeSlot,
              readSettledRun: () => settledRun,
              onSettleAction: (_, previous, draft, __) async {
                commits++;
                expectedRun = previous;
                committedDraft = draft;
                settledRun = draft;
                return emptyCampusActionMetrics;
              },
            ),
          );
      await tester.pumpWidget(dashboard());
      await tester.pump();

      final overlay = find.byType(CampusDialogueOverlay);
      final scene = tester.widget<CampusDialogueOverlay>(overlay).scene;
      final choice = find.byKey(ValueKey(scene.choices.first.choiceId));
      expect(choice, findsOneWidget);

      settledRun = CampusRun.fromJson(original.toJson())
        ..achievementRunId = runId
        ..phase = phase
        ..totalWeekPlayed = replacementWeek
        ..weekInSession = replacementWeek;
      activeSlot = replacementSlot ?? activeSlot;
      settledRun.roguelikeCounters['weeklyClassDoneWeek'] = replacementWeek;
      if (!expectsCommit) {
        settledRun.roguelikeCounters['autoFestivalShownWeek'] = replacementWeek;
      }
      if (phase == CampusPhase.plan) {
        dashboardRun = settledRun;
        await tester.pumpWidget(dashboard());
      } else {
        // The controller may have committed the finale before the next rebuild.
        original.roguelikeCounters['autoFestivalShownWeek'] = replacementWeek;
      }
      expect(choice, findsOneWidget);

      await tester.ensureVisible(choice);
      await tester.tap(choice);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      if (expectsCommit) {
        expect(commits, 1);
        expect(expectedRun, same(dashboardRun));
        expect(committedDraft!.roguelikeCounters['autoFestivalShownWeek'],
            replacementWeek);
      } else {
        expect(commits, 0);
        expect(settledRun.sceneSeenCount(scene.sceneId), 0);
        expect(overlay, findsNothing);
        expect(find.byKey(const ValueKey('campus-stale-scene-notice')),
            findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
