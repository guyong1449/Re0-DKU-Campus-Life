import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_home_profile.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _narrow(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child, {bool reduceMotion = true}) => MaterialApp(
      theme: appTheme,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: reduceMotion,
        ),
        child: page!,
      ),
      home: child,
    );

Future<void> _openGroup(WidgetTester tester, String id) async {
  final group = find.byKey(PageStorageKey('campus-action-group-$id'));
  final scroll = find.byType(Scrollable).first;
  final position = tester.state<ScrollableState>(scroll).position;
  position.jumpTo(position.minScrollExtent);
  await tester.pump();
  await tester.scrollUntilVisible(group, 100, scrollable: scroll);
  await Scrollable.ensureVisible(tester.element(group), alignment: .25);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 260));
  final tile =
      find.descendant(of: group, matching: find.byType(ListTile)).first;
  if (!ExpansibleController.of(tester.element(tile)).isExpanded) {
    await tester.tap(tile);
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 260));
}

void main() {
  testWidgets('five shared HUD stats stay visible on every narrow tab',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(128)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final hud = find.byKey(const ValueKey('roguelike-double-hud'));
    for (final tab in CampusTab.values) {
      await tester.tap(find.byType(NavigationDestination).at(tab.index));
      await tester.pumpAndSettle();
      for (final label in ['Academic', 'Skill', 'Social', 'Money', 'Energy']) {
        expect(find.descendant(of: hud, matching: find.text(label)),
            findsOneWidget, reason: tab.name);
      }
      expect(tester.takeException(), isNull, reason: tab.name);
    }
  });

  testWidgets('campus shows the sprite and portrait before concise action rows',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(203)
      ..energy = 80
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final avatar = find.byKey(const ValueKey('campus-avatar-status-summary'));
    final portrait = find.byKey(const ValueKey('campus-status-portrait'));
    final name = find.byKey(const ValueKey('campus-status-summary'));
    expect(find.descendant(of: avatar, matching: portrait), findsOneWidget);
    expect(tester.widget<CampusHalfPortrait>(portrait).size, 88);
    expect(
        tester.getCenter(portrait).dx, greaterThan(tester.getCenter(name).dx));
    expect(find.byKey(const ValueKey('campus-dashboard-player-stage')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-in-game-language-toggle')),
        findsNothing);
    expect(find.byKey(const ValueKey('campus-energy-stat')), findsOneWidget);
    final route = find.byKey(const ValueKey('campus-status-route'));
    expect(tester.widget<Text>(route).data, 'Route · Academic focus');
    final hud = find.byKey(const ValueKey('roguelike-double-hud'));
    final energy = find.byKey(const ValueKey('campus-energy-stat'));
    expect(tester.getTopLeft(energy).dx - tester.getTopLeft(hud).dx,
        greaterThanOrEqualTo(18));
    final actionHeader = find.byKey(const ValueKey('campus-activity-heading'));
    if (actionHeader.evaluate().isEmpty) {
      await tester.scrollUntilVisible(actionHeader, 80,
          scrollable: find.byType(Scrollable).first);
    }
    expect(actionHeader, findsOneWidget);
    expect(find.descendant(
      of: avatar, matching: find.byKey(const ValueKey('campus-activity-player')),
    ), findsOneWidget);
    await _openGroup(tester, 'work');
    expect(
        find.byKey(const ValueKey('weekly-action-card-work')), findsOneWidget);
    expect(find.textContaining(RegExp(r'Energy −\d+')), findsWidgets);
    expect(find.text('Money +45'), findsOneWidget);
    await _openGroup(tester, 'research');
    final demo = find.byKey(const ValueKey('weekly-action-card-offlineDemo'));
    expect(demo, findsNothing);
    expect(
        find.byKey(const ValueKey('campus-drop-pool-preview')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline GPU action opens from research and quota in year one',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(204)
      ..energy = 80
      ..tech = 40
      ..sessionIndex = 1
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..roguelikeCounters['researchActionCount'] = 1
      ..ownedItemIds.add('local_open_model');
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    await _openGroup(tester, 'research');
    final demo = find.byKey(const ValueKey('weekly-action-card-offlineDemo'));
    await tester.scrollUntilVisible(demo, 100,
        scrollable: find.byType(Scrollable).first);
    expect(demo, findsOneWidget);
    final touch = find.descendant(of: demo, matching: find.byType(InkWell));
    expect(tester.widget<InkWell>(touch).onTap, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('repeated events present matching cast and choices immediately',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(7, campaignWeeks: 24)
      ..energy = 80
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'EAP101A', 'WRIT101']
      ..sessionIndex = 9
      ..totalWeekPlayed = 21
      ..roguelikeCounters['researchActionCount'] = 1
      ..scheduledRandomEventWeek = 21
      ..scheduledRandomEventIds = ['signature_topic_collision'];
    await tester.pumpWidget(_app(
        CampusRoguelikeDashboard(
          run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
          appearance: const CampusAppearance(),
          onHome: () {},
          onAction: (_) async => true,
        ),
        reduceMotion: false));
    run.markSceneSeen('signature_topic_collision');
    await tester.pump();
    await _openGroup(tester, 'research');
    final event = find
        .byKey(const ValueKey('weekly-event-card-signature_topic_collision'));
    await tester.scrollUntilVisible(event.hitTestable(), 110,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(event.hitTestable());
    await tester.pump();
    final scene = find.byType(CampusEventScene);
    expect(tester.widget<CampusEventScene>(scene).reduced, isFalse);
    final choice =
        find.byKey(const ValueKey('extra_safe:signature_topic_collision'));
    expect(choice, findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-scene-cast-pair')), findsOneWidget);
    expect(find.byType(CampusContactAvatar), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 240));
    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(choice, 125, scrollable: scroll);
    expect(choice, findsOneWidget);
    await Scrollable.ensureVisible(tester.element(choice), alignment: .5);
    await tester.pump(const Duration(milliseconds: 260));
    await tester.tap(choice.hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const ValueKey('dialogue-player-smile-motion')),
        findsOneWidget);
    final story = campusExtraEventsById['signature_topic_collision']!.dialogue;
    final expected = campusReactionFace(story.sceneId, story.expressionTag,
        CampusFaceBeat.success, run.seed + run.totalWeekPlayed * 17 + 2);
    final portrait = find.byKey(const ValueKey('dialogue-player-reaction'));
    expect(tester.widget<CampusPortrait>(portrait).expression, expected);
    await tester.pump(const Duration(milliseconds: 450));
    expect(tester.widget<CampusPortrait>(portrait).expression, expected);
  });

  test('authored gifts and cash bonuses survive saving and restoring', () {
    final run = CampusRun.fresh(42);
    final gift = campusRegularDialogueScene('peerMeal')!;
    applyDialogueChoice(run, gift, gift.choices.first);
    expect(run.consumables['energy_drink'], 1);

    final shift = campusRegularDialogueScene('fair')!;
    final wallet = run.money;
    applyDialogueChoice(run, shift, shift.choices.first);
    expect(run.money - wallet, 15);
    expect(run.totalMoneyEarned, 15);

    final reopened = CampusRun.fromJson(run.toJson());
    expect(reopened.consumables['energy_drink'], 1);
    expect(reopened.money, run.money);
  });

  testWidgets(
      'topic collision shares the speaker cast and has a compact result',
      (tester) async {
    tester.view.physicalSize = const Size(360, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(7)
      ..energy = 80
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..sessionIndex = 9
      ..totalWeekPlayed = 21
      ..roguelikeCounters['researchActionCount'] = 1
      ..scheduledRandomEventWeek = 21
      ..scheduledRandomEventIds = ['signature_topic_collision'];
    const appearance = CampusAppearance(character: CampusCharacter.blond);
    var calls = 0;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: appearance,
      onHome: () {},
      onAction: (_) async {
        calls++;
        return true;
      },
    )));
    final event = find
        .byKey(const ValueKey('weekly-event-card-signature_topic_collision'));
    await tester.pumpAndSettle();
    await _openGroup(tester, 'research');
    final target = event;
    final dailyScroll = find
        .descendant(
          of: find.byKey(const ValueKey('campus-daily-page')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(target, 90, scrollable: dailyScroll);
    await Scrollable.ensureVisible(tester.element(target), alignment: .45);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    final playback = tester.widget<CampusEventScene>(
      find.byType(CampusEventScene),
    );
    final scroll = find
        .descendant(
          of: find.byKey(const ValueKey('campus-active-event')),
          matching: find.byType(Scrollable),
        )
        .first;
    final avatar = find.byKey(const ValueKey('campus-dialogue-contact-avatar'));
    await tester.scrollUntilVisible(avatar.hitTestable(), 110,
        scrollable: scroll);
    final speaker = tester.widget<CampusContactAvatar>(
      find.descendant(of: avatar, matching: find.byType(CampusContactAvatar)),
    );
    expect(find.byKey(const ValueKey('campus-action-stripe-research')),
        findsNothing);
    expect(find.byType(CampusMiniWalk), findsNothing);
    expect(playback.npc, isNotNull);
    expect(playback.npc, speaker.npc);
    final scripted =
        find.byKey(const ValueKey('extra_safe:signature_topic_collision'));
    await tester.scrollUntilVisible(scripted.hitTestable(), 100,
        scrollable: scroll);
    await Scrollable.ensureVisible(tester.element(scripted), alignment: .4);
    await tester.pumpAndSettle();
    await tester.tap(scripted.hitTestable());
    await tester.pumpAndSettle();
    final reaction = tester.widget<CampusPortrait>(
      find.byKey(const ValueKey('dialogue-player-reaction')),
    );
    expect(reaction.appearance, appearance);
    expect(reaction.resultFraming, isTrue);
    final next = find.byKey(const ValueKey('dialogue-continue'));
    expect(tester.widget(next), isA<TextButton>());
    expect(calls, 1);
    await Scrollable.ensureVisible(tester.element(next), alignment: .4);
    await tester.pumpAndSettle();
    await tester.tap(next.hitTestable());
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.byKey(const ValueKey('dialogue-continue')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow shop keeps full names and compact sage equipment',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(8)
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..money = 1000
      ..weeklyShopOfferIds = [
        'energy_drink',
        'time_block_planner',
        'literature_manager',
      ]
      ..ownedItemIds = ['bike_monthly_pass']
      ..equippedItemIds = ['bike_monthly_pass'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.tap(
      find.byType(NavigationDestination).at(CampusTab.shop.index),
    );
    await tester.pumpAndSettle();
    final first = find.byKey(const ValueKey('shop-item-energy_drink'));
    final long = find.byKey(const ValueKey('shop-item-literature_manager'));
    expect(tester.getTopLeft(first).dx, tester.getTopLeft(long).dx);
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(long).dy));
    expect(find.byKey(const ValueKey('campus-item-sources')), findsNothing);
    final layoutError = tester.takeException();
    expect(layoutError, isNull);
  });
}
