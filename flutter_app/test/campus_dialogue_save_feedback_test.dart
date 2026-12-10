import 'dart:async';

import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_option_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'choices stay visible and cannot be submitted twice during saving',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)..energy = 70;
    final scene = DialogueScene(
      sceneId: 'regular:gcc',
      speakerNameZh: '同班同学',
      speakerNameEn: 'Classmate',
      expressionTag: 'academic',
      linesZh: const ['作业后面还有两道选做题。'],
      linesEn: const ['Two optional problems remain.'],
      choices: [
        DialogueChoice(
          choiceId: 'extra_problem',
          labelZh: '加做两道练习题',
          labelEn: 'Do extra problems',
          statDeltas: const {'academic': 5, 'tech': 1},
          resultTextZh: '做完了。',
          resultTextEn: 'Done.',
        ),
      ],
    );

    final write = Completer<CampusDialogueSettlement?>();
    var submissions = 0;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: CampusDialogueOverlay(
            run: run,
            scene: scene,
            appearance: const CampusAppearance(),
            castResolved: true,
            onChoice: (_) {
              submissions++;
              return write.future;
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final choice = find.byKey(const ValueKey('extra_problem'));
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pump();
    expect(choice, findsOneWidget);
    expect(find.byKey(const ValueKey('campus-dialogue-saving')), findsNothing);
    expect(
      find.byKey(const ValueKey('campus-choice-locked-extra_problem')),
      findsNothing,
    );
    expect(tester.widget<CampusOptionCard>(choice).locked, isFalse);
    expect(
      tester
          .widget<CampusStatDeltaRow>(
              find.byKey(const ValueKey('campus-choice-cost-extra_problem')))
          .muted,
      isFalse,
    );
    await tester.tap(choice);
    expect(submissions, 1);
    write.complete(null);
    await tester.pump();
    expect(choice, findsOneWidget);
    expect(find.text('Result could not be saved. Choose again to retry.'),
        findsOneWidget);
  });

}
