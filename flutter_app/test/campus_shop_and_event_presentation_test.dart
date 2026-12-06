import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _narrow(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child) => MaterialApp(
      theme: appTheme,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: page!,
      ),
      home: child,
    );

void main() {
  testWidgets('campus opens on compact recommendations with an inline avatar',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(203)
      ..energy = 80
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final avatar = find.byKey(const ValueKey('campus-avatar-status-summary'));
    final mini = find.byKey(const ValueKey('campus-dashboard-player-stage'));
    expect(find.descendant(of: avatar, matching: mini), findsOneWidget);
    expect(tester.getSize(mini).width, 66);
    final forYou = find.byKey(const ValueKey('campus-action-view-for-you'));
    final filters = tester.widget<OutlinedButton>(forYou);
    expect(filters.style?.backgroundColor?.resolve({}), seafoam);
    final suggestions = find.byKey(const ValueKey('campus-quick-suggestions'));
    await tester.scrollUntilVisible(suggestions, 130,
        scrollable: find.byType(Scrollable).first);
    expect(suggestions, findsOneWidget);
    expect(
        find.byKey(const ValueKey('campus-all-actions-panel')), findsNothing);

    final all = find.byKey(const ValueKey('campus-action-view-all'));
    await Scrollable.ensureVisible(tester.element(all), alignment: .35);
    await tester.pumpAndSettle();
    await tester.tap(all.hitTestable());
    await tester.pumpAndSettle();
    final demo = find.byKey(const ValueKey('weekly-action-card-offlineDemo'));
    await tester.scrollUntilVisible(demo, 160,
        scrollable: find.byType(Scrollable).first);
    final demoTouch = find.descendant(of: demo, matching: find.byType(InkWell));
    expect(tester.widget<InkWell>(demoTouch).onTap, isNull);
    expect(find.textContaining('Needs Local Open Model'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
    _narrow(tester);
    final run = CampusRun.fresh(7)
      ..energy = 80
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..totalWeekPlayed = 3
      ..scheduledRandomEventWeek = 3
      ..scheduledRandomEventIds = ['signature_topic_collision'];
    const appearance = CampusAppearance(character: CampusCharacter.blond);
    var calls = 0;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: appearance,
      onHome: () {},
      onAction: (_) async {
        calls++;
        return true;
      },
    )));
    final event = find
        .byKey(const ValueKey('weekly-event-card-signature_topic_collision'));
    final target = event.evaluate().isNotEmpty
        ? event
        : find.text('Signature Work topic collision');
    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(target, 180, scrollable: scroll);
    await Scrollable.ensureVisible(tester.element(target), alignment: .35);
    await tester.pumpAndSettle();
    await tester.tap(target.hitTestable());
    await tester.pumpAndSettle();
    final playback = tester.widget<CampusEventScene>(
      find.byType(CampusEventScene),
    );
    final speaker = tester.widget<CampusContactAvatar>(
      find.byType(CampusContactAvatar),
    );
    final stripe = find.byKey(const ValueKey('campus-action-stripe-research'));
    expect(tester.getSize(stripe).height,
        tester.getSize(find.byType(CampusEventScene)).height);
    expect(playback.npc, isNotNull);
    expect(playback.npc, speaker.npc);
    final scripted =
        find.text('Separate the two projects by research boundary');
    await tester.scrollUntilVisible(scripted, 150, scrollable: scroll);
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
    expect(calls, 0);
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
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    final first = find.byKey(const ValueKey('shop-item-energy_drink'));
    final long = find.byKey(const ValueKey('shop-item-literature_manager'));
    expect(tester.getTopLeft(first).dx, tester.getTopLeft(long).dx);
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(long).dy));
    expect(find.byKey(const ValueKey('campus-item-sources')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
