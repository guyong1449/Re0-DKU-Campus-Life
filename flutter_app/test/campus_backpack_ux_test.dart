import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_backpack.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_nav_fx.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_view.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_character_fx_palette.dart'
    show campusCharacterFxTriad;
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_rarity.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_rewards_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DialogueScene lockedSocialScene() => DialogueScene(
        sceneId: 'test:pumpkin_carving',
        speakerNameZh: '社团朋友',
        speakerNameEn: 'Club Friend',
        expressionTag: 'social',
        linesZh: const ['今晚摆廊道用的南瓜，刻个啥表情？'],
        linesEn: const ['What face should we carve into tonight’s pumpkin?'],
        choices: [
          DialogueChoice(
            choiceId: 'safe_smile',
            labelZh: '老老实实刻个经典三角眼笑脸',
            labelEn: 'Carve a classic smile',
            statDeltas: const {'social': 2, 'energy': 9},
            resultTextZh: '很快刻好了。',
            resultTextEn: 'Finished cleanly.',
          ),
          DialogueChoice(
            choiceId: 'coop_double_face',
            labelZh: '和朋友一人刻一半拼成双面南瓜灯',
            labelEn: 'Carve a double-sided pumpkin together',
            requiredStats: const {'social': 55},
            statDeltas: const {'social': 3, 'energy': 9},
            resultTextZh: '双面南瓜灯大受好评。',
            resultTextEn: 'Everyone loved the double-sided lantern.',
          ),
        ],
      );

  CampusTask dummyTask() => const CampusTask(
        'test_pumpkin',
        ('Halloween Pumpkin', '万圣节刻南瓜'),
        ('Carve a pumpkin.', '活动室刻南瓜。'),
        'social',
        1,
        1,
      );

  testWidgets(
      'CampusDialogueOverlay no longer shows bottom supply chips for unlock items',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..social = 50
      ..energy = 19
      ..consumables = {'cat_treat_stick': 1, 'energy_drink': 1};

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      home: Scaffold(
        body: CampusDialogueOverlay(
          scene: lockedSocialScene(),
          run: run,
          appearance: const CampusAppearance(),
          castResolved: true,
          sparkSuppliesAvailable: true,
          onUseItem: (_) async => true,
          onChoice: (_) async => null,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('campus-event-use-cat_treat_stick')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('campus-event-use-energy_drink')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('useful-supply-glow')),
      findsNothing,
    );
  });

  testWidgets(
      'backpack hides misleading energy hint and only pulses items that truly unlock using rarity accent',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..social = 50
      ..energy = 19
      ..consumables = {'energy_drink': 1};
    final chromeSession = CampusDashboardChromeSession()
      ..selectedTab = CampusTab.campus
      ..backpackOpen = false;
    final sceneSession = CampusDashboardSceneSession((_) {})
      ..open(CampusDashboardActiveScene.action(
        task: dummyTask(),
        dialogue: lockedSocialScene(),
        actionId: 'clubs',
        occurrence: 1,
      ));

    Widget buildHost() => MaterialApp(
          locale: const Locale('zh'),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                final backpack = CampusDashboardBackpack(
                  appearance: () => const CampusAppearance(),
                  busy: () => false,
                  chromeSession: chromeSession,
                  context: context,
                  run: () => run,
                  sceneSession: sceneSession,
                  shopAction: (_, __, {itemFeedback = true}) async => true,
                  updateDashboard: (fn) => setState(fn),
                );
                return Stack(
                  children: [
                    backpack.dockedBackpackHandle(context),
                    Align(
                      alignment: Alignment.topRight,
                      child: backpack.inlineBackpackSideRail(context),
                    ),
                  ],
                );
              },
            ),
          ),
        );

    // 1. Only energy_drink (cannot unlock social: 55): handle must NOT sparkle.
    await tester.pumpWidget(buildHost());
    await tester.pump();
    final idlePulse = tester.widget<CampusSyncGlowPulse>(
      find.byKey(const ValueKey('campus-docked-backpack-pulse')),
    );
    expect(idlePulse.active, isFalse);

    // Open backpack: no "当前可用 · 补精力" text and energy_drink is not pulsing.
    chromeSession.backpackOpen = true;
    await tester.pumpWidget(buildHost());
    await tester.pump();
    expect(find.text('当前可用 · 补精力'), findsNothing);
    expect(find.text('Usable now · Energy'), findsNothing);
    final energyPulse = tester.widget<CampusSyncGlowPulse>(
      find.byKey(const ValueKey('dashboard-backpack-pulse-energy_drink')),
    );
    expect(energyPulse.active, isFalse);

    // 2. Add cat_treat_stick (common, +5 social -> unlocks social: 55).
    final catTreat = campusItemsById['cat_treat_stick']!;
    run.consumables = {'energy_drink': 1, 'cat_treat_stick': 1};
    chromeSession.backpackOpen = false;
    await tester.pumpWidget(buildHost());
    await tester.pump();

    final expectedHandleAccent = Color.lerp(
      campusCharacterFxTriad(const CampusAppearance().look).first,
      gameInk,
      0.32,
    )!;
    final activeHandlePulse = tester.widget<CampusSyncGlowPulse>(
      find.byKey(const ValueKey('campus-docked-backpack-pulse')),
    );
    expect(activeHandlePulse.active, isTrue);
    expect(activeHandlePulse.color, expectedHandleAccent);

    // Open backpack: cat_treat_stick is pinned above energy_drink and pulses with its rarity accent.
    chromeSession.backpackOpen = true;
    await tester.pumpWidget(buildHost());
    await tester.pump();

    final catPulse = tester.widget<CampusSyncGlowPulse>(
      find.byKey(const ValueKey('dashboard-backpack-pulse-cat_treat_stick')),
    );
    expect(catPulse.active, isTrue);
    expect(catPulse.color, campusItemRarityAccent(catTreat.rarity));
    expect(
      tester
          .widget<CampusSyncGlowPulse>(
            find.byKey(const ValueKey('dashboard-backpack-pulse-energy_drink')),
          )
          .active,
      isFalse,
    );

    final catTop = tester
        .getTopLeft(
            find.byKey(const ValueKey('dashboard-backpack-use-cat_treat_stick')))
        .dy;
    final drinkTop = tester
        .getTopLeft(
            find.byKey(const ValueKey('dashboard-backpack-use-energy_drink')))
        .dy;
    expect(catTop, lessThan(drinkTop));

    // 3. On main activity page: backpack pulses only when a consumable matches the
    //    currently selected activity area, using the item's rarity accent.
    final energyDrink = campusItemsById['energy_drink']!;
    sceneSession.close();
    run.consumables = {'energy_drink': 1};
    chromeSession
      ..backpackOpen = false
      ..selectedActivityArea = 'study';
    await tester.pumpWidget(buildHost());
    await tester.pump();
    expect(
      tester
          .widget<CampusSyncGlowPulse>(
            find.byKey(const ValueKey('campus-docked-backpack-pulse')),
          )
          .active,
      isFalse,
    );

    chromeSession.selectedActivityArea = 'food';
    await tester.pumpWidget(buildHost());
    await tester.pump();

    final taskHandlePulse = tester.widget<CampusSyncGlowPulse>(
      find.byKey(const ValueKey('campus-docked-backpack-pulse')),
    );
    expect(taskHandlePulse.active, isTrue);
    expect(
      taskHandlePulse.color,
      expectedHandleAccent,
    );

    chromeSession.backpackOpen = true;
    await tester.pumpWidget(buildHost());
    await tester.pump();

    final taskItemPulse = tester.widget<CampusSyncGlowPulse>(
      find.byKey(const ValueKey('dashboard-backpack-pulse-energy_drink')),
    );
    expect(taskItemPulse.active, isTrue);
    expect(
      taskItemPulse.color,
      campusItemRarityAccent(energyDrink.rarity),
    );
  });

  testWidgets(
      'tapping outside backpack auto-collapses it and clears armed item while tapping inside keeps it open',
      (tester) async {
    final run = CampusRun.fresh(42, campaignWeeks: 24)
      ..energy = 60
      ..consumables = {'energy_drink': 1};
    final chromeSession = CampusDashboardChromeSession()
      ..selectedTab = CampusTab.campus
      ..backpackOpen = true;
    final sceneSession = CampusDashboardSceneSession((_) {});
    final weekNotices = CampusWeekNotices();
    addTearDown(weekNotices.dispose);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      home: StatefulBuilder(
        builder: (context, setState) {
          final backpack = CampusDashboardBackpack(
            appearance: () => const CampusAppearance(),
            busy: () => false,
            chromeSession: chromeSession,
            context: context,
            run: () => run,
            sceneSession: sceneSession,
            shopAction: (_, __, {itemFeedback = true}) async => true,
            updateDashboard: (fn) => setState(fn),
          );
          return buildCampusDashboardView(
            context,
            readRun: () => run,
            chromeSession: chromeSession,
            sceneSession: sceneSession,
            weekNotices: weekNotices,
            busy: () => false,
            courseSelectionRequired: () => false,
            onHome: () {},
            timeLabel: () => 'Y1 · W1',
            onToggleStats: () {},
            onEnergyGuide: () {},
            onToggleCourseEdit: () {},
            onSaveCourses: (_) async {},
            buildCampusPage: () => const ColoredBox(
              color: Colors.transparent,
              child: Center(child: Text('Campus Activity Area')),
            ),
            buildShopPage: () => const SizedBox.shrink(),
            buildCollectionPage: () => const SizedBox.shrink(),
            buildBackpackRail: backpack.inlineBackpackSideRail,
            buildBackpackHandle: backpack.dockedBackpackHandle,
            onCloseBackpack: () => setState(() {
              chromeSession.backpackOpen = false;
              chromeSession.armedBackpackItemId = null;
            }),
            onSelectTab: (_) {},
          );
        },
      ),
    ));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('campus-inline-backpack-rail')),
      findsOneWidget,
    );

    // Tapping inside backpack arms the item and keeps the drawer open.
    await tester.tap(
      find.byKey(const ValueKey('dashboard-backpack-use-energy_drink')),
    );
    await tester.pump();
    expect(chromeSession.backpackOpen, isTrue);
    expect(chromeSession.armedBackpackItemId, 'energy_drink');
    expect(
      find.byKey(const ValueKey('campus-inline-backpack-rail')),
      findsOneWidget,
    );

    // Tapping outside backpack (left side / HUD area) closes it and clears armed item.
    await tester.tapAt(const Offset(24, 24));
    await tester.pump();
    expect(chromeSession.backpackOpen, isFalse);
    expect(chromeSession.armedBackpackItemId, isNull);
    expect(
      find.byKey(const ValueKey('campus-inline-backpack-rail')),
      findsNothing,
    );
  });
}
