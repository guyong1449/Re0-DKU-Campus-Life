import 'dart:ui' as ui;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'dart:io';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_relationship_panel.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';

import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/campus_onboarding_flow.dart';
import 'package:dku_amcs_os_simulator/ui/campus_orientation_week.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/language.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_export.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _SceneController extends GameController {
  final calls = <Json>[];
  @override
  Future<bool> dispatch(GameAction action, [Json args = const {}]) async {
    calls.add(args);
    return true;
  }
}

void main() {
  testWidgets('campus status shows the ending report only after the finale',
      (tester) async {
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(controller.dispose);
    final run = CampusRun.fresh(42)..goal = 'balanced';
    for (final phase in [CampusPhase.plan, CampusPhase.finale]) {
      run.phase = phase;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
            body: SingleChildScrollView(
          child: CampusStatus(controller: controller, run: run, inline: true),
        )),
      ));
      await tester.pumpAndSettle();
      final ending =
          phase == CampusPhase.finale ? findsOneWidget : findsNothing;
      expect(find.byType(CampusCareerReport), ending);
      expect(find.byType(CampusEndingExportView), ending);
    }
  });

  testWidgets(
      'the ending shows weekly milestones and summers in order without opening a panel',
      (tester) async {
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(controller.dispose);
    final run = CampusRun.fresh(42)..phase = CampusPhase.finale;
    for (final n in [8, 9, 20]) {
      run.careerWeeks[n] =
          CampusCareerWeek(round: n, actions: [], rest: 7, switches: 0);
    }
    run.careerWeeks[8] = CampusCareerWeek(
        round: 8,
        actions: [],
        rest: 7,
        switches: 0,
        eventId: 'skipped',
        eventEn: 'Declined invitation',
        eventZh: '已经婉拒的邀请',
        reply: 'skip');
    run.careerWeeks[20] = CampusCareerWeek(
        round: 20,
        actions: [],
        rest: 7,
        switches: 0,
        eventId: 'accepted',
        eventEn: 'Evening gig',
        eventZh: '今晚的演出',
        reply: 'take');
    run.careerWeeks[9]!.grades['CS306'] = 90;
    run.summerPaths[1] = (path: 'intern', showcase: true);
    await tester.pumpWidget(MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
            body: SingleChildScrollView(
                child: CampusStatus(
                    controller: controller, run: run, inline: true)))));
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile), findsNothing);
    final recapTitle = find.text('回顾');
    final anecdote = find.textContaining('接下了「今晚的演出」', findRichText: true);
    expect(
        find.textContaining('接下了「已经婉拒的邀请」', findRichText: true), findsNothing);
    expect(tester.getTopLeft(recapTitle).dy,
        lessThan(tester.getTopLeft(anecdote).dy));
    expect(tester.getTopLeft(anecdote).dy,
        lessThan(tester.getTopLeft(find.text('完整时间线')).dy));
    final summer = find.text('大一暑假 · 2027');
    final grade = find.textContaining('COMPSCI 306 · 4 学分 · 结课考核');
    expect(tester.getTopLeft(find.text('第 08 周')).dy,
        lessThan(tester.getTopLeft(summer).dy));
    expect(tester.getTopLeft(summer).dy, lessThan(tester.getTopLeft(grade).dy));
    expect(tester.getTopLeft(grade).dy,
        lessThan(tester.getTopLeft(find.text('第 20 周')).dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('starting goal sets the recap focus even when the ending differs',
      (tester) async {
    final c = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(c.dispose);
    final r = CampusRun.fresh(21)
      ..phase = CampusPhase.finale
      ..goal = 'research'
      ..researchTopic = '湖水酸碱度';
    for (final goal in [
      'research',
      'gpa',
      'life',
      'romance',
      'balanced',
      'open'
    ]) {
      r.goal = goal;
      await tester.pumpWidget(MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: const [Locale('zh')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
              body: SingleChildScrollView(
                  child: CampusStatus(controller: c, run: r, inline: true)))));
      await tester.pumpAndSettle();
      final lead = switch (goal) {
        'research' => '亲手做一项研究',
        'gpa' => '稳住绩点',
        'life' => '课表之外',
        'romance' => '开局时想在校园里谈一场恋爱',
        'balanced' => '功课和课外生活',
        _ => '一周周的选择'
      };
      expect(find.textContaining(lead), findsOneWidget);
      expect(find.textContaining('「${r.researchTopic!}」'),
          goal == 'research' ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  test(
      'all entrances stay in view and meet their action marks before the result',
      () {
    final starts = <(Offset, Offset)>{};
    for (final route in CampusEntrance.values) {
      const hero = Offset(113, 142), friend = Offset(188, 139);
      starts.add((
        route.position(0, target: hero, companion: false),
        route.position(0, target: friend, companion: true)
      ));
      for (final companion in [false, true]) {
        final target = companion ? friend : hero;
        for (var frame = 0; frame <= 70; frame++) {
          final time = frame / 100;
          final point =
              route.position(time, target: target, companion: companion);
          expect(point.dx, inInclusiveRange(18, 282));
          expect(point.dy, inInclusiveRange(108, 151));
          if (time >= campusEntranceEnd) expect(point, target);
        }
      }
    }
    expect(starts, hasLength(CampusEntrance.values.length));
    for (final (id, setting) in [
      ('nyuChallenge', CampusSetting.nyuQiantan),
      ('xjtluCup', CampusSetting.xjtluCentral),
      ('shanghaiDay', CampusSetting.shanghai),
      ('hangzhouDay', CampusSetting.hangzhou)
    ]) {
      expect(eventSetting(campusVisits[id]!), setting);
    }
  });
  test(
      'shoes and shadows stay on the near side of scenery and dining furniture',
      () {
    for (final setting in CampusSetting.values) {
      final floor = campusFloorFor(setting);
      for (final route in CampusEntrance.values) {
        for (final other in [false, true]) {
          for (var tick = 0; tick <= 70; tick++) {
            final foot = route.footPosition(tick / 100,
                target: Offset(other ? 188 : 113, other ? 139 : 142),
                companion: other,
                seated: false,
                floor: floor);
            expect(foot.dy - 5, greaterThanOrEqualTo(floor.edge));
            expect(foot.dy + 5, lessThanOrEqualTo(162));
            if (setting == CampusSetting.hangzhou ||
                setting == CampusSetting.shanghai) {
              expect(foot.dy - 5,
                  greaterThan(125)); // front of the waterfront curb
              expect((foot.dx - (other ? 188 : 113)).abs(), lessThan(53));
            }
            final seated = route.footPosition(tick / 100,
                target: Offset(other ? 198 : 101, 142),
                companion: other,
                seated: true,
                floor: floor);
            expect(other ? seated.dx >= 198 : seated.dx <= 101, isTrue);
          }
        }
      }
    }
  });
  test(
      'spring Wuhan visit uses Cherry Blossom Avenue and repeat scenes shorten',
      () {
    for (final id in ['wuhanVisit']) {
      expect(eventSetting(campusVisits[id]!), CampusSetting.wuhanCherryLane);
    }
    expect(campusEventDuration(4400), const Duration(milliseconds: 3000));
    expect(campusEventDuration(550).inMicroseconds, 458333);
    for (final (visit, duration) in [
      (1, const Duration(milliseconds: 3000)),
      (2, const Duration(milliseconds: 2000)),
      (3, const Duration(milliseconds: 1500)),
      (6, const Duration(milliseconds: 1500)),
    ]) {
      expect(campusEventDuration(4400, occurrence: visit), duration);
    }
    expect(campusEventTotalDuration(4400), const Duration(seconds: 4));
    expect(campusEventTotalDuration(4400, occurrence: 2),
        const Duration(microseconds: 2666667));
    expect(campusEventTotalDuration(4400, occurrence: 3),
        const Duration(seconds: 2));
  });

  test('cast stays distinct across peers and instructors and survives reload',
      () {
    final run = CampusRun.fresh(417);
    final peerLooks = campusPeers.keys
        .map((id) => campusPersonStyle(run, 'peer:$id'))
        .toSet();
    expect(peerLooks.length, campusPeers.length);
    expect(peerLooks.map((s) => s.isWoman).toSet(), {true, false});
    final names = [for (var i = 0; i < 24; i++) run.instructor('COURSE$i').$2];
    final profs =
        names.map((n) => campusPersonStyle(run, 'professor:$n')).toSet();
    expect(profs.length, names.length);
    expect(profs.every((s) => s.faculty), isTrue);
    expect(profs.map((s) => s.isWoman).toSet(), {true, false});
    final copy = CampusRun.fromJson(run.toJson());
    for (final name in names) {
      expect(campusPersonStyle(copy, 'professor:$name'),
          campusPersonStyle(run, 'professor:$name'));
    }
    const peerMeal =
        CampusTask('peerMeal:2:zhou:goobne', ('', ''), ('', ''), 'life', 1, 1);
    expect(campusSceneNpc(run, peerMeal), campusPersonStyle(run, 'peer:zhou'));
  });

  testWidgets(
      'festival scenery stays inside the design viewport at both aspect ratios',
      (tester) async {
    for (final width in [220.0, 530.0]) {
      final key = GlobalKey();
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Center(
                  child: SizedBox(
                      width: width,
                      child: RepaintBoundary(
                          key: key,
                          child: CampusEventScene(
                              task: festivalTasks['midAutumn']!,
                              title: 'Festival',
                              reward: 'Done',
                              appearance: const CampusAppearance(),
                              index: 0,
                              total: 1,
                              reduced: false,
                              onEnd: () {},
                              onSkip: () {})))))));
      await tester.pump(const Duration(milliseconds: 500));
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        final scale = width < 300 ? width / 300 : 1.0;
        final top = image.height - 128 + (128 - 128 * scale) / 2;
        final left = (width - 300 * scale) / 2;
        final y = width > 300 ? (top + 50).round() : (top - 2).round();
        for (final x in (width > 300
            ? [left.floor() - 2, (width - left).ceil() + 2]
            : [90, 130])) {
          final p = (y * image.width + x) * 4;
          expect(x, inInclusiveRange(0, image.width - 1));
          expect(y, inInclusiveRange(0, image.height - 1));
          expect(data.getUint8(p + 3), 255);
        }
        image.dispose();
      });
      await tester.pump(const Duration(seconds: 8));
    }
  });

  testWidgets(
      'the person card lets the player answer a pending relationship question',
      (tester) async {
    final run = CampusRun.fresh(1)..phase = CampusPhase.plan;
    final name = campusPeers['maya']!.name;
    run.studentHistory['maya'] = [
      CampusRelationshipEpisode(
          id: 'peerInvite:4:maya:theatre',
          bond: CampusBond.club,
          contact: name,
          title: ('An evening at the musical', '去看音乐剧'),
          message: ('', ''),
          action: ('', ''),
          success: ('', ''),
          affinity: 1)
    ];
    final controller = _SceneController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
        theme: appTheme,
        home: Scaffold(
            body: CampusRelationshipPanel(controller: controller, run: run))));
    await tester.tap(find.byKey(const ValueKey('peer:maya')));
    await tester.pumpAndSettle();
    final options = find.descendant(
      of: find.byType(PeerRelationshipChoice),
      matching: find.byType(TextButton),
    );
    expect(options, findsNWidgets(2));
    await tester.tap(options.last);
    await tester.pumpAndSettle();
    expect(controller.calls.single,
        {'action': 'peerRelationship', 'person': 'maya', 'choice': 'friends'});
  });
  test('chats keep their meeting place and dinners remember their restaurant',
      () {
    CampusTask task(String id, {String? from}) =>
        CampusTask(id, ('', ''), ('', ''), 'life', 1, 1, sceneSource: from);
    expect(eventSetting(task('peerChat', from: 'clubMusical')),
        CampusSetting.theatre);
    expect(eventSetting(task('peerMeal:3:maya:goobne')), CampusSetting.chicken);
    expect(eventSetting(task('outing:3:friendship:1', from: 'mammamia')),
        CampusSetting.pizzeria);
    expect(eventSetting(task('peerChat', from: 'hackTeam')),
        CampusSetting.digitalHub);
    expect(eventSetting(task('midAutumn')), CampusSetting.lanterns);
    expect(eventAct(task('midAutumn')), EventAct.readRiddle);
    expect(eventSetting(task('gardenClub')), CampusSetting.garden);
    for (final t in [
      task('peerMeal:4:maya:stalls'),
      task('outing:4:friendship:3'),
      task('peerInvite:4:maya:stalls', from: 'stalls'),
      task('shareTable'),
      task('peerChat', from: 'shareTable')
    ]) {
      expect(eventSetting(t), CampusSetting.foodCart);
    }
    expect(eventSetting(task('cultureBooth')), CampusSetting.market);
    expect(eventSetting(task('peerInvite:3:maya:lake', from: 'lake')),
        CampusSetting.bayBalcony);
  });

  test('laundry, showcase and picnic scenes keep their own places', () {
    CampusTask task(String id, {String? from}) =>
        CampusTask(id, ('', ''), ('', ''), 'life', 1, 1, sceneSource: from);
    // Each laundry message stays in a laundry room, including the repeat prompt.
    for (final id in ['washer', 'dryer', 'washerUnion']) {
      expect(eventSetting(task(id)), CampusSetting.laundry);
      expect(eventAct(task(id)), EventAct.laundry);
    }
    // A club showcase belongs to the club room, not to a lecture hall.
    expect(eventSetting(task('clubShowcase')), CampusSetting.clubroom);
    expect(eventSetting(task('guestLecture')), CampusSetting.tieredHall);
    // The jogging club keeps the clock-tower path, the track keeps laps.
    expect(eventSetting(task('fridayRun')), CampusSetting.treeAvenue);
    expect(eventSetting(task('trackLaps')), CampusSetting.track);
  });

  testWidgets(
      'contacts at 360 dp show completed invitations and preserve a full name in both languages',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GameController();
    addTearDown(controller.dispose);
    final run = CampusRun(42)
      ..memories.addAll([
        'event:friendTea',
        'met:friendTea',
        'event:profCoffee',
        'inviteLater:profCoffee:4'
      ]);
    const name = 'A classmate with a very long name';
    run.relationships.contacts[CampusBond.friendship] = name;
    run.relationships.affinity[CampusBond.friendship] = 2;
    for (final zh in [true, false]) {
      await tester.pumpWidget(MaterialApp(
          theme: appTheme,
          locale: Locale(zh ? 'zh' : 'en'),
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!),
          home: Scaffold(
              body: ListView(children: [
            CampusRelationshipPanel(run: run, controller: controller)
          ]))));
      await tester.pumpAndSettle();
      expect(find.byType(CampusContactAvatar), findsOneWidget);
      expect(find.byKey(const ValueKey('contact-mentor')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('contact-friendship')));
      await tester.pumpAndSettle();
      expect(find.text(zh ? '同班同学' : 'Classmate'), findsWidgets);
      final title =
          campusSharedEpisodes(run, CampusBond.friendship).single.title;
      expect(find.text(zh ? title.$2 : title.$1), findsOneWidget);
      final label = tester.widgetList<Text>(find.text(name)).last;
      expect(label.maxLines, isNull);
      Navigator.of(tester.element(find.text(zh ? title.$2 : title.$1))).pop();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'course instructors persist and other professors appear after their event',
      (tester) async {
    final run = CampusRun(5)
      ..courses = ['CS306']
      ..mentorCourse = 'CS306'
      ..mentorName = 'Research Tutor';
    final controller = GameController();
    addTearDown(controller.dispose);
    Future<void> show(CampusRun state) => tester.pumpWidget(MaterialApp(
        theme: appTheme,
        home: Scaffold(
            body:
                CampusRelationshipPanel(run: state, controller: controller))));
    run.relationships.contacts[CampusBond.mentor] = 'Visiting professor';
    await show(run);
    expect(find.text('Research Tutor'), findsOneWidget);
    expect(find.text('Visiting professor'), findsNothing);
    run.transcript['CS306'] = 85;
    run.courses.clear();
    run.recordProfessor(const CampusRelationshipEpisode(
        id: 'profCoffee',
        bond: CampusBond.mentor,
        contact: ('Visiting professor', 'Visiting professor'),
        title: ('Coffee', '咖啡'),
        message: ('', ''),
        action: ('', ''),
        success: ('', ''),
        affinity: 2));
    run.relationships.contacts[CampusBond.mentor] = 'Another instructor';
    await show(CampusRun.fromJson(run.toJson()));
    expect(find.text('Research Tutor'), findsOneWidget);
    expect(find.text('Visiting professor'), findsOneWidget);
    expect(find.text('Another instructor'), findsNothing);
    expect(find.text('0'), findsNWidgets(2));
  });

  testWidgets('event scenes play through and settle once without choices',
      (tester) async {
    expect(campusEventTotalDuration(4400) - campusEventDuration(4400),
        const Duration(milliseconds: 1000));
    expect(campusEventTotalDuration(550, reduced: true),
        const Duration(milliseconds: 180));
    expect(
        campusEventTotalDuration(7600, occurrence: 6) -
            campusEventDuration(7600, occurrence: 6),
        const Duration(milliseconds: 500));
    for (final reduced in [false, true]) {
      for (final id in [
        'commonsMaze',
        'sortRush',
        'micEncore',
        'arcadeSnake',
        'demoLab',
      ]) {
        var completed = 0;
        await tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: CampusEventScene(
          key: ValueKey((id, reduced)),
          task: CampusTask(id, ('Task', '行动'), ('', ''), 'life', 1, 5),
          title: 'Event',
          reward: 'Handled',
          appearance: const CampusAppearance(),
          occurrence: 6,
          index: 0,
          total: 1,
          reduced: reduced,
          onEnd: () => completed++,
          onSkip: () {},
        ))));
        if (!reduced && id == 'arcadeSnake') {
          final duration = campusEventTotalDuration(7600, occurrence: 6);
          await tester.pump(duration *
              (.70 *
                  campusEventDuration(7600, occurrence: 6).inMicroseconds /
                  duration.inMicroseconds));
          expect(find.byKey(const ValueKey('event-completion')), findsNothing);
          await tester.pump(const Duration(milliseconds: 480));
          expect(find.byKey(const ValueKey('event-completion')), findsNothing);
          await tester.pump(const Duration(milliseconds: 40));
          final portrait = find.byType(CampusPortrait);
          final label = find.text('Handled');
          final overlay = find.byKey(const ValueKey('event-completion'));
          final openingPortrait = tester.getBottomLeft(portrait);
          final openingBottom = tester.getBottomLeft(overlay);
          final openingLabel = tester.getCenter(label);
          await tester.pump(const Duration(milliseconds: 160));
          final finalPortrait = tester.getBottomLeft(portrait);
          final finalLabel = tester.getCenter(label);
          expect(finalPortrait.dx, lessThan(openingPortrait.dx));
          expect(finalLabel.dx, greaterThan(openingLabel.dx));
          expect(openingPortrait.dy, closeTo(openingBottom.dy, .01));
          expect(
              finalPortrait.dy, closeTo(tester.getBottomLeft(overlay).dy, .01));
        }
        await tester.pump(const Duration(seconds: 9));
        expect(completed, 1);
        expect(find.byKey(const ValueKey('event-completion')), findsOneWidget);
        expect(find.byKey(const ValueKey('event-option-0')), findsNothing);
        await tester.pump(const Duration(seconds: 1));
        expect(completed, 1);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('event result portraits vary their smiles by scene and repeat',
      (tester) async {
    const look = CampusPortraitLook.f03;
    Future<Set<CampusPortraitFrame>> frames(String id,
        {int? change, CampusPortraitLook cast = look}) async {
      final appearance = CampusAppearance(portraitLook: cast);
      final seen = <CampusPortraitFrame>{};
      for (var occurrence = 1; occurrence <= 3; occurrence++) {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: CampusEventScene(
              task: CampusTask(id, ('Task', '行动'), ('', ''), 'life', 1, 5),
              title: 'Task',
              reward: 'Handled',
              appearance: appearance,
              scoreChange: change,
              occurrence: occurrence,
              index: 0,
              total: 1,
              reduced: true,
              onEnd: () {},
              onSkip: () {},
            ),
          ),
        ));
        await tester.pumpAndSettle();
        final result =
            tester.widget<CampusPortrait>(find.byType(CampusPortrait));
        final frame =
            result.frame ?? result.appearance.frameFor(result.expression);
        expect(frame, isNot(appearance.frameFor()));
        expect(
            find.byKey(ValueKey('wata-result:${cast.name}')), findsOneWidget);
        seen.add(frame);
      }
      return seen;
    }

    final labFrames = await frames('lab', change: 0);
    expect(labFrames, hasLength(2));
    expect(labFrames, contains(look.softSmileFrame));
    expect(
        labFrames,
        everyElement(isIn([
          look.softSmileFrame,
          look.openSmileFrame,
          look.openLaughFrame,
        ])));
    expect(await frames('dateTogether', change: 3),
        {look.openLaughFrame, look.frameForMood(CampusPortraitMood.joy)});
    const playfulLook = CampusPortraitLook.m05;
    expect(await frames('arcadeSnake', cast: playfulLook),
        {playfulLook.openSmileFrame, playfulLook.openLaughFrame});
    expect(await frames('arcadeSnake', change: -5), {look.softSmileFrame});
  });

  test('English covers the gameplay catalogs and embedded course notes', () {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final entries = [
      for (final course in catalog.courses.values) course.name,
      for (final card in catalog.events.values) ...[
        card.name,
        card.effect,
        card.concept,
      ],
      for (final work in campusCoursework.values) ...[
        work.first.$1,
        work.second.$1,
        work.classroom.$1
      ],
    ];
    final han = RegExp(r'[\u3400-\u9fff]');
    for (final entry in entries) {
      expect(englishText(entry), isNot(matches(han)), reason: entry);
    }
    expect(englishText('大一上 · 第 1 / 8 学期'), 'Year 1 · Fall · Term 1 of 8');
    expect(GameSave.fromJson({}).language, 'en');
    final saved = GameSave()..language = 'zh';
    expect(GameSave.fromJson(saved.toJson()).language, 'zh');
  });

  testWidgets('new-game setup opens full-page character step with defaults',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GameController()
      ..save = (GameSave()..seenAiNotice = true);
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!),
      home: Scaffold(
          body: CampusHome(
        controller: controller,
        onPlay: (_) {},
        onSession: () {},
      )),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24 weeks'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('campus-home-primary')));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    expect(find.byKey(const ValueKey('onboarding-character-step')),
        findsOneWidget);
    expect(tester.getSize(find.byType(CampusOnboardingFlow)),
        const Size(360, 640));
    expect(
      tester
          .widget<TextField>(
              find.byKey(const ValueKey('onboarding-student-name')))
          .controller!
          .text,
      'Alex',
    );
    await tester.enterText(
        find.byKey(const ValueKey('onboarding-student-name')), '林小满');
    final look = find.byKey(const ValueKey('onboarding-look:f03'));
    await tester.ensureVisible(look);
    await tester.tap(look.hitTestable());
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        find.byKey(const ValueKey('onboarding-preview:f03')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-next-0')));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    for (final _ in campusOrientationScenes) {
      final next = find.byKey(const ValueKey('orientation-next'));
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next.hitTestable());
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding-major-step')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
