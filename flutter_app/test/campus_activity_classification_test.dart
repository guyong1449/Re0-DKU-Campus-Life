import 'package:dku_amcs_os_simulator/domain/engine/campus_activity_tab_map.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_gameplay_models.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_if_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_audio.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_card.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_action_option.dart';
import 'package:dku_amcs_os_simulator/ui/campus_roguelike_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _byId(String id) => find.byKey(ValueKey(id));

void main() {
  test('IF stages with different themes get their authored tab', () {
    final run = CampusRun.fresh(306);
    const tabs = {
      'if_route:greed:2': CampusActivityTab.study,
      'if_route:greed:3': CampusActivityTab.research,
      'if_route:wrath:2': CampusActivityTab.clubs,
      'if_route:advent:1': CampusActivityTab.study,
      'if_route:advent:2': CampusActivityTab.research,
      'if_route:wanderer:2': CampusActivityTab.outings,
    };
    for (final entry in tabs.entries) {
      expect(campusIfActivityTabFor(run, entry.key), entry.value);
    }
  });

  test('queued story tabs are independent of actions and scene sources', () {
    final notes = campusExtraEventsById['encrypted_usb']!;
    expect(notes.sceneSource, 'dormCoop');
    expect(notes.activityTab, CampusActivityTab.study);
    expect(campusExtraEventsById['roommate_game_queue']!.activityTab,
        CampusActivityTab.social);

    final oden = campusExtraEventsById['familymart_oden_midnight']!;
    expect(oden.actionId, 'life');
    expect(oden.activityTab, CampusActivityTab.food);
    expect(campusExtraEventsById['dayuwan_evening_ride']!.activityTab,
        CampusActivityTab.outings);
    expect(() => CampusActivityTab.requireQueuedTab(null, 'test_story'),
        throwsFormatException);
    expect(() => CampusActivityTab.requireQueuedTab('life', 'test_story'),
        throwsFormatException);
  });

  for (final dataBranch in [false, true]) {
    testWidgets('vainglory branch uses its authored tab (data: $dataBranch)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final muted = CampusAudio.muted;
      CampusAudio.mutedNotifier.value = true;
      addTearDown(() => CampusAudio.mutedNotifier.value = muted);

      final week = dataBranch ? 2 : 3;
      final run = CampusRun(306, demo: true, campaignWeeks: 7)
        ..totalWeekPlayed = week
        ..weekInSession = week
        ..energy = 75
        ..enrolledCourseIds = ['CS101']
        ..scheduledRandomEventWeek = week
        ..scheduledRandomEventIds = ['piano_room_open_slot']
        ..ifProgress['vainglory'] = IfRouteProgress(stage: 1)
        ..roguelikeCounters[
            dataBranch ? 'vaingloryBCount' : 'vaingloryACount'] = 1;

      await tester.pumpWidget(MaterialApp(
        locale: dataBranch ? const Locale('en') : const Locale('zh'),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.3,
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          onHome: () {},
          onDiscoverScene: (_, __, ___, ____, _____) async => true,
          onSettleAction: (_, __, ___, ____) async => emptyCampusActionMetrics,
          onWeekendShopPromptSeen: (_) async => true,
        ),
      ));

      Future<void> selectTab(String tab) async {
        final pill = _byId('activity-area-tab-$tab');
        await Scrollable.ensureVisible(tester.element(pill), alignment: 0.5);
        await tester.tap(pill);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        final specialCount = tester
            .widgetList<CampusWeeklyActionCard>(find.descendant(
              of: _byId('campus-action-group-$tab'),
              matching: find.byType(CampusWeeklyActionCard),
            ))
            .where((card) =>
                card.option.entryKind != CampusDashboardEntryKind.ordinary)
            .length;
        final badge = _byId('activity-area-badge-$tab');
        if (specialCount == 0) {
          expect(badge, findsNothing);
        } else {
          expect(
              find.descendant(of: badge, matching: find.text('$specialCount')),
              findsOneWidget);
        }
      }

      final card = _byId('weekly-system-push-card-if-if_route:vainglory:2');
      final correctTab =
          dataBranch ? CampusActivityTab.research : CampusActivityTab.social;
      for (final tab in CampusActivityTab.all) {
        await selectTab(tab);
        expect(
          card,
          tab == correctTab || tab == CampusActivityTab.special
              ? findsOneWidget
              : findsNothing,
          reason: tab,
        );
        final piano = _byId('weekly-event-card-piano_room_open_slot');
        expect(piano,
            tab == CampusActivityTab.rest ? findsOneWidget : findsNothing);
        if (tab == CampusActivityTab.rest) {
          expect(
            find.descendant(
                of: piano, matching: find.byIcon(Icons.bedtime_outlined)),
            findsOneWidget,
          );
        }
        if (tab == correctTab) {
          expect(find.text(dataBranch ? 'Good-Looking Results' : '一份账单'),
              findsOneWidget);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
