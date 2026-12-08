import 'dart:async';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(
  Widget child, {
  bool disableAnimations = false,
  double textScale = 1,
}) =>
    MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: page!,
      ),
      home: Scaffold(
        body: Stack(children: [
          const ColoredBox(color: pageInk),
          child,
        ]),
      ),
    );

DialogueScene _scene(DialogueChoice choice, {String id = 'motion-scene'}) =>
    DialogueScene(
      sceneId: id,
      speakerNameZh: '项目搭档',
      speakerNameEn: 'Project partner',
      expressionTag: 'risk',
      linesZh: const ['先停一下，看看这一步怎么走。'],
      linesEn: const ['Pause and choose the next step.'],
      choices: [choice],
    );

DialogueChoice _choice({
  required String id,
  String? riskStat,
  double riskBaseChance = .5,
  Map<String, int> requiredStats = const {},
  Map<String, int> statDeltas = const {},
  int moneyDelta = 0,
}) =>
    DialogueChoice(
      choiceId: id,
      labelZh: '现在行动',
      labelEn: 'Act now',
      requiredStats: requiredStats,
      statDeltas: statDeltas,
      moneyDelta: moneyDelta,
      riskStat: riskStat,
      riskBaseChance: riskBaseChance,
      resultTextZh: '稳住了。',
      resultTextEn: 'Held steady.',
    );

CampusDialogueOverlay _overlay({
  required CampusRun run,
  required DialogueChoice choice,
  Future<bool> Function(String)? onUseItem,
}) =>
    CampusDialogueOverlay(
      key: ValueKey('overlay-${choice.choiceId}'),
      scene: _scene(choice, id: 'scene-${choice.choiceId}'),
      run: run,
      appearance: const CampusAppearance(character: CampusCharacter.bubblegum),
      onUseItem: onUseItem,
      onChoice: (chosen) async {
        final risk = resolveDialogueRisk(run, chosen);
        return CampusDialogueSettlement(
          expression: campusReactionFace(
            'scene-${choice.choiceId}',
            'risk',
            switch (risk?.outcome) {
              DialogueRiskOutcome.nearMiss => CampusFaceBeat.nearMiss,
              DialogueRiskOutcome.miss => CampusFaceBeat.miss,
              _ => CampusFaceBeat.success,
            },
            run.seed,
          ),
          choiceChanges: {
            ...chosen.statDeltas,
            if (chosen.moneyDelta != 0) 'money': chosen.moneyDelta,
          },
          risk: risk,
        );
      },
      onContinue: () {},
    );

CampusRun _runForOutcome(
  DialogueRiskOutcome expected,
  DialogueChoice choice,
) {
  for (var seed = 0; seed < 10000; seed++) {
    final run = CampusRun.fresh(seed)
      ..tech = 50
      ..energy = 50;
    if (resolveDialogueRisk(run, choice)?.outcome == expected) return run;
  }
  throw StateError('No deterministic seed found for $expected');
}

BoxDecoration _feedbackCardDecoration(WidgetTester tester, Finder card) {
  for (final element in find
      .descendant(of: card, matching: find.byType(Container))
      .evaluate()) {
    final decoration = (element.widget as Container).decoration;
    if (decoration is BoxDecoration && decoration.border != null) {
      return decoration;
    }
  }
  throw TestFailure('Feedback card decoration was not found');
}

Finder _outcomePortrait() => find.descendant(
      of: find.byKey(const ValueKey('dialogue-player-reaction')),
      matching: find.byType(CampusPortrait),
    );

void main() {
  testWidgets(
      'settlement sprite is stationary, separate and fits 360dp at 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final choice = _choice(
      id: 'stage-choice',
      statDeltas: const {'academic': 3, 'social': 2, 'energy': -10},
      moneyDelta: 90,
    );
    await tester.pumpWidget(_app(
      _overlay(run: CampusRun.fresh(11), choice: choice),
      textScale: 1.3,
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CampusMiniWalk), findsNothing);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(tester.takeException(), isNull);

    final button = find.byKey(const ValueKey('stage-choice'));
    await tester.ensureVisible(button);
    final sprite = find.byKey(const ValueKey('dialogue-settlement-sprite'));
    expect(sprite, findsNothing);
    await tester.tap(button);
    await tester.pump();
    expect(find.byType(CampusMiniWalk), findsNothing);
    expect(sprite, findsOneWidget);
    expect(tester.widget<CampusSettlementSprite>(sprite).expression,
        tester.widget<CampusPortrait>(_outcomePortrait()).expression);
    expect(find.text('Completed'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('dialogue-outcome-deltas')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('dialogue-delta-academic')), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-delta-social')), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-delta-energy')), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-delta-money')), findsOneWidget);
    final energyText = tester.widget<Text>(find.descendant(
      of: find.byKey(const ValueKey('dialogue-delta-energy')),
      matching: find.byType(Text),
    ));
    final moneyText = tester.widget<Text>(find.descendant(
      of: find.byKey(const ValueKey('dialogue-delta-money')),
      matching: find.byType(Text),
    ));
    expect(energyText.data, matches(RegExp(r'^\d+ \u2212 10$')));
    expect(moneyText.data, matches(RegExp(r'^\u00a5\d+ \+ 90$')));
    await tester.pump(const Duration(milliseconds: 1300));
    final portrait = find.byKey(const ValueKey('dialogue-player-reaction'));
    expect(
        tester.getCenter(sprite).dx, lessThan(tester.getCenter(portrait).dx));
    final settledPosition = tester.getTopLeft(sprite);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getTopLeft(sprite), settledPosition);
    expect(
        tester.getRect(sprite).overlaps(
            tester.getRect(find.byKey(const ValueKey('dialogue-continue')))),
        isFalse);
    expect(
        tester.getRect(sprite).overlaps(tester
            .getRect(find.byKey(const ValueKey('dialogue-outcome-deltas')))),
        isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'live scene covers the action range and settles under reduced motion',
      (tester) async {
    Widget scene({bool settled = false, bool reduced = false}) => _app(
          CampusEventScene(
            task: const CampusTask(
                'lab', ('Lab', '科研'), ('', ''), 'research', 1, 1),
            title: 'Lab',
            reward: '',
            appearance: const CampusAppearance(),
            live: true,
            resultExpression: settled ? CampusExpression.dismayed : null,
            resultBeat: settled ? CampusFaceBeat.miss : null,
            index: 0,
            total: 0,
            reduced: false,
            onEnd: () {},
            onSkip: () {},
          ),
          disableAnimations: reduced,
        );
    dynamic painter() {
      final drawing = find.descendant(
        of: find.byType(CampusEventScene),
        matching: find.byType(CustomPaint),
      );
      return tester.widget<CustomPaint>(drawing.first).painter;
    }

    double pose() => painter().progress as double;

    await tester.pumpWidget(scene());
    final first = pose();
    final loop = campusSceneSpec(
            const CampusTask('lab', ('Lab', '科研'), ('', ''), 'research', 1, 1))
        .ambientLoop;
    final halfPeriod = loop.period ~/ 2;
    await tester.pump(halfPeriod);
    final middle = pose();
    expect(middle - first, greaterThan(.30));
    await tester.pump(halfPeriod);
    expect(pose(), lessThan(middle));

    await tester.pumpWidget(scene(settled: true));
    await tester.pump(const Duration(milliseconds: 850));
    final end = pose();
    expect(end, greaterThan(middle));
    expect(painter().spriteExpression(false),
        spriteExpressionFor(CampusExpression.dismayed));
    final settledAmbient = painter().sceneAmbientPhase as double;
    await tester.pump(const Duration(seconds: 6));
    expect(pose(), end);
    expect(painter().sceneAmbientPhase, isNot(settledAmbient));
    expect(painter().settledPlayerFace,
        spriteExpressionFor(CampusExpression.dismayed));

    await tester.pumpWidget(scene(reduced: true));
    await tester.pumpAndSettle();
    final still = pose();
    await tester.pump(const Duration(seconds: 6));
    expect(pose(), still);
    expect(tester.takeException(), isNull);
  });

  testWidgets('three result cards pulse and settle to the paper palette',
      (tester) async {
    const cases = DialogueRiskOutcome.values;

    for (final outcome in cases) {
      final choice = DialogueChoice(
        choiceId: 'risk-${outcome.name}',
        labelZh: '试一下',
        labelEn: 'Try it',
        riskStat: 'tech',
        riskBaseChance: .5,
        resultTextZh: '完成了。',
        resultTextEn: 'Done.',
        riskNearTextZh: '差一点。',
        riskNearTextEn: 'Almost.',
        riskMissTextZh: '没成功。',
        riskMissTextEn: 'It did not work.',
      );
      final run = _runForOutcome(outcome, choice);
      await tester.pumpWidget(_app(_overlay(run: run, choice: choice)));
      await tester.pump(const Duration(milliseconds: 300));
      final riskHint =
          find.byKey(ValueKey('dialogue-risk-hint-${choice.choiceId}'));
      expect(riskHint, findsOneWidget);
      final riskDecoration = tester
          .widget<Container>(find
              .descendant(of: riskHint, matching: find.byType(Container))
              .first)
          .decoration! as BoxDecoration;
      expect(riskDecoration.color,
          Color.alphaBlend(sky.withValues(alpha: .08), panelInk));
      expect(riskDecoration.border, isNotNull);
      final chanceLabel =
          find.descendant(of: riskHint, matching: find.textContaining('%'));
      expect(tester.widget<Text>(chanceLabel).style?.color, sky);
      await tester.tap(find.byKey(ValueKey(choice.choiceId)));
      await tester.pump();

      final card = find.byKey(const ValueKey('dialogue-feedback-card'));
      expect(card, findsOneWidget);
      expect(
          find.byKey(const ValueKey('dialogue-outcome-state')), findsOneWidget);
      double slideX(String key) => tester
          .widget<Transform>(find.byKey(ValueKey(key)))
          .transform
          .getTranslation()
          .x;
      expect(slideX('dialogue-outcome-state-slide'), lessThan(0));
      expect(slideX('dialogue-player-reaction-slide'), greaterThan(0));
      expect(find.byKey(ValueKey('dialogue-risk-stamp-${outcome.name}')),
          findsNothing);
      expect(find.byType(CampusMiniWalk), findsNothing);
      await tester.pump(const Duration(milliseconds: 1300));
      final portrait = tester.widget<CampusPortrait>(_outcomePortrait());
      expect(portrait.size, greaterThan(0));
      expect(portrait.resultFraming, isTrue);
      final image = tester.widget<Image>(find.descendant(
        of: find.byKey(const ValueKey('dialogue-player-reaction')),
        matching: find.byType(Image),
      ));
      final frame = portrait.frame!;
      expect((image.image as AssetImage).assetName,
          portrait.appearance.look.resultAsset(frame));
      expect(slideX('dialogue-outcome-state-slide'), 0);
      expect(slideX('dialogue-player-reaction-slide'), -8);

      final decoration = _feedbackCardDecoration(tester, card);
      expect(decoration.color, panelInk);
      expect((decoration.border! as Border).top.color, cardLine);
      expect(find.byKey(const ValueKey('dialogue-feedback')), findsOneWidget);
      expect(find.byKey(const ValueKey('dialogue-player-reaction')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('dialogue-continue')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'submitting hides odds immediately and a parent receipt wins the frame',
      (tester) async {
    final pending = Completer<CampusDialogueSettlement?>();
    final external = ValueNotifier<CampusDialogueSettlement?>(null);
    addTearDown(external.dispose);
    final run = CampusRun.fresh(11)..consumables['iced_americano'] = 1;
    final choice = _choice(id: 'saving-risk', riskStat: 'tech');
    const result = CampusDialogueSettlement(choiceChanges: {'tech': 4});
    await tester.pumpWidget(_app(
        ValueListenableBuilder(
          valueListenable: external,
          builder: (_, receipt, __) => CampusDialogueOverlay(
            run: run,
            scene: _scene(choice),
            appearance: const CampusAppearance(),
            settlement: receipt,
            onChoice: (choice) => pending.future,
          ),
        ),
        disableAnimations: true));
    final odds = find.byKey(const ValueKey('dialogue-risk-hint-saving-risk'));
    expect(find.descendant(of: odds, matching: find.textContaining('Skill')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('saving-risk')));
    await tester.pump();
    expect(odds, findsNothing);
    expect(find.byKey(const ValueKey('reveal-risk-saving-risk')), findsNothing);
    expect(
        find.byKey(const ValueKey('campus-dialogue-saving')), findsOneWidget);
    run.tech += 4;
    external.value = result;
    await tester.pump();
    expect(
        find.byKey(const ValueKey('dialogue-feedback-card')), findsOneWidget);
    expect(odds, findsNothing);
    expect(find.byKey(const ValueKey('campus-dialogue-saving')), findsNothing);
    pending.complete(result);
    await tester.pumpAndSettle();
  });

  testWidgets('risk hint is visible without an odds consumable',
      (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final choice = _choice(
      id: 'high-risk-hint',
      riskStat: 'academic',
      riskBaseChance: .42,
    );
    await tester.pumpWidget(_app(
      _overlay(
        run: CampusRun.fresh(21),
        choice: choice,
      ),
      textScale: 1.3,
    ));
    await tester.pump(const Duration(milliseconds: 300));

    final hint =
        find.byKey(const ValueKey('dialogue-risk-hint-high-risk-hint'));
    expect(hint, findsOneWidget);
    final decoration = tester
        .widget<Container>(
            find.descendant(of: hint, matching: find.byType(Container)).first)
        .decoration! as BoxDecoration;
    expect(decoration.color,
        Color.alphaBlend(seafoam.withValues(alpha: .08), panelInk));
    expect(decoration.border, isNotNull);
    final statLabel = find.descendant(of: hint, matching: find.byType(Text));
    expect(tester.widget<Text>(statLabel).data,
        matches(RegExp(r'^Academic · \d+%$')));
    expect(tester.widget<Text>(statLabel).style?.color, seafoam);
    expect(tester.getTopLeft(hint).dx,
        greaterThan(tester.getTopLeft(find.text(choice.labelEn)).dx));
    expect(
        find.byKey(const ValueKey('reveal-risk-high-risk-hint')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a consumable unlocks a stat choice with one slash and haptic',
      (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    const audioGlobal = MethodChannel('xyz.luan/audioplayers.global');
    const audioGlobalEvents =
        MethodChannel('xyz.luan/audioplayers.global/events');
    const audioPlayer = MethodChannel('xyz.luan/audioplayers');
    messenger.setMockMethodCallHandler(audioGlobal, (_) async => null);
    messenger.setMockMethodCallHandler(audioGlobalEvents, (_) async => null);
    messenger.setMockMethodCallHandler(audioPlayer, (_) async {
      throw PlatformException(code: 'NoAudioInWidgetTest');
    });
    addTearDown(() {
      for (final channel in [audioGlobal, audioGlobalEvents, audioPlayer]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });
    final platformCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        platformCalls.add(call);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    final run = CampusRun.fresh(17)
      ..energy = 55
      ..consumables['energy_drink'] = 1;
    final choice = _choice(
      id: 'energy-gate',
      requiredStats: const {'energy': 70},
    );
    await tester.pumpWidget(_app(_overlay(
      run: run,
      choice: choice,
      onUseItem: (id) async => CampusShopEngine.useConsumable(run, id),
    )));
    await tester.pump(const Duration(milliseconds: 300));
    InkWell choiceButton() => tester.widget<InkWell>(
          find.descendant(
            of: find.byKey(const ValueKey('energy-gate')),
            matching: find.byType(InkWell),
          ),
        );
    expect(choiceButton().onTap, isNull);

    await tester.tap(
      find.byKey(const ValueKey('campus-event-use-energy_drink')),
    );
    await tester.pump();

    expect(run.energy, 80);
    expect(find.byKey(const ValueKey('dialogue-choice-unlock-energy-gate')),
        findsOneWidget);
    expect(choiceButton().onTap, isNotNull);
    final burst = find.byKey(const ValueKey('dialogue-unlock-burst'));
    expect(burst, findsOneWidget);
    expect(find.byType(CampusMiniWalk), findsNothing);
    expect(
      platformCalls.where((call) =>
          call.method == 'HapticFeedback.vibrate' &&
          call.arguments == 'HapticFeedbackType.mediumImpact'),
      hasLength(1),
    );

    await tester.pump(const Duration(milliseconds: 420));
    expect(find.byIcon(Icons.lock_open_rounded), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    expect(burst, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'only satisfied pure attribute gates reveal on entry for exactly 900ms',
      (tester) async {
    final run = CampusRun.fresh(29)
      ..academic = 80
      ..energy = 80
      ..money = 800;
    final choices = [
      _choice(
        id: 'attribute-gate',
        requiredStats: const {'academic': 60},
      ),
      _choice(
        id: 'energy-gate-on-entry',
        requiredStats: const {'energy': 60},
      ),
      _choice(
        id: 'money-gate-on-entry',
        requiredStats: const {'money': 300},
      ),
      _choice(
        id: 'mixed-gate-on-entry',
        requiredStats: const {'academic': 60, 'energy': 60},
      ),
    ];
    final scene = DialogueScene(
      sceneId: 'initial-unlock-boundary',
      speakerNameZh: '项目搭档',
      speakerNameEn: 'Project partner',
      expressionTag: 'neutral',
      linesZh: const ['检查门槛。'],
      linesEn: const ['Check the gates.'],
      choices: choices,
    );
    await tester.pumpWidget(_app(CampusDialogueOverlay(
      scene: scene,
      run: run,
      appearance: const CampusAppearance(),
      onChoice: (_) async => const CampusDialogueSettlement(),
      onContinue: () {},
    )));

    await tester.pump(const Duration(milliseconds: 179));
    expect(find.byKey(const ValueKey('dialogue-choice-unlock-attribute-gate')),
        findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byKey(const ValueKey('dialogue-choice-unlock-attribute-gate')),
        findsOneWidget);
    for (final id in [
      'energy-gate-on-entry',
      'money-gate-on-entry',
      'mixed-gate-on-entry',
    ]) {
      expect(find.byKey(ValueKey('dialogue-choice-unlock-$id')), findsNothing);
    }

    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 330));
    expect(find.byIcon(Icons.lock_open_rounded), findsOneWidget);
    expect(find.byKey(const ValueKey('dialogue-unlock-burst')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 569));
    expect(find.byKey(const ValueKey('dialogue-unlock-burst')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2));
    expect(find.byKey(const ValueKey('dialogue-unlock-burst')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settlement shows Well Rested and early Spark guidance safely',
      (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(31);
    final choice = _choice(id: 'spark-receipt');

    Widget overlay(CampusDialogueSettlement settlement, String key) =>
        CampusDialogueOverlay(
          key: ValueKey(key),
          run: run,
          scene: _scene(choice, id: 'spark-receipt-scene'),
          appearance: const CampusAppearance(),
          onChoice: (_) async => settlement,
          onContinue: () {},
        );

    await tester.pumpWidget(_app(
      overlay(
          const CampusDialogueSettlement(
            spark: '1.15',
            wellRestedBuff: true,
            showSparkTip: true,
          ),
          'spark-tip-visible'),
      disableAnimations: true,
      textScale: 1.3,
    ));
    await tester.tap(find.byKey(const ValueKey('spark-receipt')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('well-rested-settlement-buff')),
        findsOneWidget);
    final sparkBadge = find.byKey(const ValueKey('campus-inspired-result'));
    expect(sparkBadge, findsOneWidget);
    expect(
      find.descendant(of: sparkBadge, matching: find.text('Spark ×1.15')),
      findsOneWidget,
    );
    final continueButton = find.byKey(const ValueKey('dialogue-continue'));
    expect(find.descendant(of: continueButton, matching: find.text('Continue')),
        findsOneWidget);
    expect(
      find.descendant(
          of: continueButton,
          matching: find.byIcon(Icons.arrow_forward_rounded)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
