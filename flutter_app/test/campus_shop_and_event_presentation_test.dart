import 'package:audioplayers/audioplayers.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart'
    show CampusCourseSelectionPanel;
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_home_profile.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_weekly_routine_intro.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestAudioCache extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => fileName;
}

void _narrow(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child,
        {bool reduceMotion = true, Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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

Future<void> _selectActivityArea(WidgetTester tester, String id) async {
  final scroll = find
      .descendant(
        of: find.byKey(const ValueKey('campus-daily-page')),
        matching: find.byType(Scrollable),
      )
      .first;
  final position = tester.state<ScrollableState>(scroll).position;
  position.jumpTo(position.minScrollExtent);
  await tester.pump();
  final tab = find.byKey(ValueKey('activity-area-tab-$id'));
  await tester.scrollUntilVisible(tab, 100, scrollable: scroll);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('activity pills play the normal tap and course editing is silent',
      (tester) async {
    const player = MethodChannel('xyz.luan/audioplayers');
    const global = MethodChannel('xyz.luan/audioplayers.global');
    const globalEvents = MethodChannel('xyz.luan/audioplayers.global/events');
    final messenger = tester.binding.defaultBinaryMessenger;
    final previousCache = AudioCache.instance;
    final eventChannels = <MethodChannel>[];
    final played = <String>[];
    AudioCache.instance = _TestAudioCache();
    messenger.setMockMethodCallHandler(global, (_) async => null);
    messenger.setMockMethodCallHandler(globalEvents, (_) async => null);
    messenger.setMockMethodCallHandler(player, (call) async {
      final args = call.arguments as Map<Object?, Object?>;
      final channel =
          MethodChannel('xyz.luan/audioplayers/events/${args['playerId']}');
      if (call.method == 'create') {
        eventChannels.add(channel);
        messenger.setMockMethodCallHandler(channel, (_) async => null);
      } else if (call.method == 'setSourceUrl') {
        played.add(args['url'] as String);
        await messenger.handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeSuccessEnvelope({
            'event': 'audio.onPrepared',
            'value': true,
          }),
          null,
        );
      }
      return null;
    });
    addTearDown(() async {
      for (final channel in eventChannels) {
        await messenger.handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeSuccessEnvelope({
            'event': 'audio.onComplete',
          }),
          null,
        );
      }
      AudioCache.instance = previousCache;
      for (final channel in [global, globalEvents, player, ...eventChannels]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });

    _narrow(tester);
    final run = CampusRun.fresh(206)..enrolledCourseIds = ['MATH105'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final scroll = find
        .descendant(
          of: find.byKey(const ValueKey('campus-daily-page')),
          matching: find.byType(Scrollable),
        )
        .first;
    final work = find.byKey(const ValueKey('activity-area-tab-work'));
    await tester.scrollUntilVisible(work, 100, scrollable: scroll);
    await tester.ensureVisible(work);
    await tester.pump(const Duration(milliseconds: 240));
    await tester.tap(work.hitTestable());
    await tester.pump(const Duration(milliseconds: 240));
    await tester.tap(work.hitTestable());
    await tester.pump(const Duration(milliseconds: 240));
    for (final channel in eventChannels) {
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeSuccessEnvelope({
          'event': 'audio.onComplete',
        }),
        null,
      );
    }
    await tester.pumpAndSettle();
    final pos = tester.state<ScrollableState>(scroll).position;
    pos.jumpTo(pos.minScrollExtent);
    await tester.pumpAndSettle();
    final edit = find.byKey(const ValueKey('campus-status-edit-courses'));
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(edit).enableFeedback, isFalse);
    await tester.tap(edit.hitTestable());
    await tester.pump(const Duration(milliseconds: 240));
    expect(played, [
      'audio/sfx_soft_tap.ogg',
      'audio/sfx_soft_tap.ogg',
    ]);
    final coursePanel = find.byType(CampusCourseSelectionPanel);
    expect(tester.widget<CampusCourseSelectionPanel>(coursePanel).allowEdits,
        isTrue);
    for (final channel in eventChannels) {
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeSuccessEnvelope({
          'event': 'audio.onComplete',
        }),
        null,
      );
    }
    await tester.pump();
  });

  testWidgets('weekly routine keeps the enter button reachable in a short area',
      (tester) async {
    _narrow(tester);
    var entered = false;
    await tester.pumpWidget(_app(Scaffold(
      body: Center(
        child: SizedBox(
          height: 200,
          child: CampusWeeklyRoutineIntroCard(
            week: 1,
            courseCodes: 'MATH 105 and COMPSCI 101',
            preEventTitle:
                List.filled(12, 'Research and career fair').join(' '),
            onEnter: () => entered = true,
          ),
        ),
      ),
    )));
    final enter = find.byKey(const ValueKey('weekly-routine-enter'));
    await tester.ensureVisible(enter);
    await tester.pumpAndSettle();
    await tester.tap(enter.hitTestable());
    expect(entered, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('week 1 intro opens before class with a neutral first tab frame',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(214)..enrolledCourseIds = ['MATH105', 'CS101'];
    await tester.pumpWidget(_app(
      CampusRoguelikeDashboard(
        run: run,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      reduceMotion: false,
    ));

    expect(find.byKey(const ValueKey('campus-weekly-routine-intro')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-daily-page')), findsNothing);
    expect(
      tester
          .widget<FractionalTranslation>(
              find.byKey(const ValueKey('tab-translation-0')))
          .translation,
      Offset.zero,
    );
    expect(
      tester
          .widget<Opacity>(find.byKey(const ValueKey('tab-opacity-0')))
          .opacity,
      1,
    );

    final enter = find.byKey(const ValueKey('weekly-routine-enter'));
    await tester.ensureVisible(enter);
    await tester.pump();
    await tester.tap(enter.hitTestable());
    await tester.pump();
    expect(find.byKey(const ValueKey('campus-weekly-routine-intro')),
        findsNothing);
    expect(find.byKey(const ValueKey('campus-active-event')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('course page header keeps the shared pageInk surface',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(215)..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      initialTab: CampusTab.courses,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));

    final header = find.byKey(const ValueKey('campus-course-page-header'));
    expect(header, findsOneWidget);
    expect(tester.widget<Material>(header).color, pageInk);
    expect(tester.takeException(), isNull);
  });

  testWidgets('five shared HUD stats can be expanded on every narrow tab',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(128)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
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
      final statGrid = find.descendant(
        of: hud,
        matching: find.byKey(const ValueKey('campus-hud-stat-grid')),
      );
      if (statGrid.evaluate().isEmpty) {
        await tester.tap(find.byKey(const ValueKey('campus-hud-stats-toggle')));
        await tester.pumpAndSettle();
      }
      expect(statGrid, findsOneWidget, reason: tab.name);
      for (final label in ['Academic', 'Skill', 'Social', 'Money', 'Energy']) {
        expect(find.descendant(of: hud, matching: find.text(label)),
            findsOneWidget,
            reason: tab.name);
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
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    final avatar = find.byKey(const ValueKey('campus-avatar-status-summary'));
    final portrait = find.descendant(
      of: avatar,
      matching: find.byType(CampusHalfPortrait),
    );
    final name = find.byKey(const ValueKey('campus-status-summary'));
    expect(portrait, findsOneWidget);
    expect(tester.widget<CampusHalfPortrait>(portrait).size, greaterThan(0));
    expect(
        tester.getCenter(portrait).dx, greaterThan(tester.getCenter(name).dx));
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
    expect(find.byKey(const ValueKey('campus-dashboard-player-stage')),
        findsOneWidget);
    expect(
        find.descendant(
          of: actionHeader,
          matching: find.byKey(const ValueKey('campus-activity-player')),
        ),
        findsOneWidget);
    await _selectActivityArea(tester, 'work');
    final workCard = find.byKey(const ValueKey('weekly-action-card-work'));
    expect(workCard, findsOneWidget);
    final workCost = find.descendant(
      of: workCard,
      matching: find.byKey(const ValueKey('weekly-action-cost-work')),
    );
    expect(workCost, findsOneWidget);
    expect(
        find.descendant(
            of: workCost, matching: find.byIcon(Icons.bolt_rounded)),
        findsOneWidget);
    expect(
      find.descendant(
        of: workCost,
        matching: find.textContaining(RegExp(r'^−\d+$')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: workCost,
        matching: find.textContaining(RegExp(r'^\+¥\d+(~\d+)?$')),
      ),
      findsOneWidget,
    );
    await _selectActivityArea(tester, 'research-academic');
    final demo = find.byKey(const ValueKey('weekly-action-card-offlineDemo'));
    expect(demo, findsNothing);
    expect(
        find.byKey(const ValueKey('campus-drop-pool-preview')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('campus profile follows the Chinese locale', (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(205)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    await tester.pumpWidget(_app(
      CampusRoguelikeDashboard(
        run: run
          ..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
        appearance: const CampusAppearance(),
        onHome: () {},
        onAction: (_) async => true,
      ),
      locale: const Locale('zh'),
    ));
    await tester.pumpAndSettle();

    final card = find.byKey(const ValueKey('campus-avatar-status-summary'));
    expect(Localizations.localeOf(tester.element(card)), const Locale('zh'));
    for (final label in [
      '应用数学与计算科学',
      'Route · Academic focus',
      '在读课程 · 8 学分',
    ]) {
      expect(find.descendant(of: card, matching: find.text(label)),
          findsOneWidget);
    }
    final edit = find.byKey(const ValueKey('campus-status-edit-courses'));
    expect(tester.widget<IconButton>(edit).tooltip, '编辑在读课程');
    await tester.ensureVisible(edit);
    await tester.tap(edit.hitTestable());
    await tester.pumpAndSettle();
    final coursePanel = find.byType(CampusCourseSelectionPanel);
    expect(tester.widget<CampusCourseSelectionPanel>(coursePanel).allowEdits,
        isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline GPU action opens from research and quota in year one',
      (tester) async {
    _narrow(tester);
    final run = CampusRun.fresh(204)
      ..energy = 80
      ..tech = 40
      ..sessionIndex = 1
      ..totalWeekPlayed = 3
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..roguelikeCounters['researchActionCount'] = 1
      ..roguelikeCounters['autoFestivalShownWeek'] = 3
      ..ownedItemIds.add('local_open_model');
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run..roguelikeCounters['weeklyClassDoneWeek'] = run.totalWeekPlayed,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    await tester.pumpAndSettle();
    await _selectActivityArea(tester, 'research-academic');
    final demo = find.byKey(const ValueKey('weekly-action-card-offlineDemo'));
    await tester.scrollUntilVisible(demo, 100,
        scrollable: find.byType(Scrollable).first);
    expect(demo, findsOneWidget);
    final touch = find.descendant(of: demo, matching: find.byType(InkWell));
    expect(tester.widget<InkWell>(touch).onTap, isNotNull);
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
    final longName = tester.widget<Text>(
      find.byKey(const ValueKey('shop-item-name-literature_manager')),
    );
    expect(longName.maxLines, isNull);
    expect(longName.overflow, isNull);
    expect(find.byKey(const ValueKey('campus-item-sources')), findsNothing);
    final layoutError = tester.takeException();
    expect(layoutError, isNull);
  });
}
