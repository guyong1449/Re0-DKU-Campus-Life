import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_actor_rig.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

CampusTask _task(String id, {String source = 'friendPhoto', String? sceneKey}) =>
    CampusTask(id, ('Event', '事件'), ('Details', '详情'), 'academic', 1, 0,
        sceneSource: source, sceneKey: sceneKey);

Widget _shell(Widget child, {required bool reduced}) => MaterialApp(
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
          disableAnimations: reduced,
        ),
        child: page!,
      ),
      home: Scaffold(body: child),
    );

void main() {
  test('NPC palettes are independent of nicknames, player looks and ID aliases', () {
    final run = CampusRun.fresh(42);
    const peer = 'maya';
    final style = campusPersonStyle(run, 'peer:$peer', roommateIsWoman: false);
    final name = style.isInternational ? 'Xiao Wang' : 'Amara';
    run.applyContactCustomization(peer, name: name);
    expect(run.classmateName(peer).$1, name);
    expect(campusPersonStyle(run, 'peer:$peer', roommateIsWoman: true), style);

    final crushRun = Iterable<int>.generate(50, (i) => i + 1)
        .map(CampusRun.fresh)
        .firstWhere((run) => run.classmateHeritage('crush_1').isInternational);
    final roster = campusPersonStyle(crushRun, 'contact-crush_1');
    final chosen = [CampusPortraitLook.f01, CampusPortraitLook.m06]
        .firstWhere((look) => campusSpriteSkin(look) != roster.skin);
    crushRun.contactLooks['crush'] = CampusPortraitLook.f07.name;
    expect(campusPersonStyle(crushRun, 'contact-crush_1').portrait,
        CampusPortraitLook.f07);
    crushRun.applyContactCustomization('crush_1', lookName: chosen.name);
    for (final key in ['contact-crush_1', 'contact-crush', 'peer:crush_1']) {
      final resolved = campusPersonStyle(crushRun, key);
      expect(resolved.portrait, chosen, reason: key);
      expect(resolved.heritage, roster.heritage, reason: key);
      expect(campusSpriteSkin(resolved.portrait!, style: resolved),
          campusSpriteSkin(chosen), reason: key);
    }
  });

  test('occurrence IDs never choose the venue and unbound copy fails fast', () {
    const key = 'outing:dinner:goobne';
    final initial = _task('outing:2:friendship:1', sceneKey: key);
    final renewed = _task('outing:3:club:1', sceneKey: key);
    expect(campusSceneSpec(initial), same(campusSceneSpec(renewed)));
    expect(campusSceneSpec(initial).setting, CampusSetting.chicken);
    expect(() => campusSceneSpec(_task('outing:2:friendship:1', source: 'goobne')),
        throwsStateError);
    expect(() => campusVisualTaskForDialogue(_task('rest'), 'missing_copy'),
        throwsStateError);
    expect(() => campusVisualTaskForDialogue(_task('rest'), 'regular:peerMeal'),
        throwsStateError);
  });

  test('every published and playable course has an explicit room', () {
    for (final id in {
      ...campusCourseCatalog.keys,
      ...campusCore.keys,
      ...campusCoursework.keys,
    }) {
      final spec = campusSceneSpec(campusClassTask(id));
      expect(spec.cueMode, CampusSceneCueMode.classroom, reason: id);
    }
    expect(() => campusSceneSpec(_task('classroom:BIOL9999')), throwsStateError);
    expect(() => campusSceneSpec(_task('weekly_class:CS101:unbound')),
        throwsStateError);
  });

  test('through travel is monotone with faster edges and fixed endpoints', () {
    expect(campusOneWayTravelProgress(-1), 0);
    expect(campusOneWayTravelProgress(1), 1);
    expect(campusOneWayTravelProgress(2), 1);
    for (final variation in [.10, .15, .48]) {
      double f(double p) =>
          campusOneWayTravelProgress(p, paceVariation: variation);
      for (var i = 1; i <= 500; i++) {
        expect(f(i / 500), greaterThan(f((i - 1) / 500)));
      }
      expect(f(.2), greaterThan(f(.6) - f(.4)));
      expect(1 - f(.8), greaterThan(f(.6) - f(.4)));
    }
  });

  testWidgets('IF scenes draw their resolved classmate and gate the trial card',
      (tester) async {
    final run = CampusRun.fresh(306);
    const actors = {
      'if_wrath_stage2': 'role:if_wrath:teammate',
      'if_wrath_stage3': 'role:if_wrath:teammate',
      'if_envy_stage1': 'role:if_envy:classmate',
      'if_envy_stage3': 'role:if_envy:classmate',
      'if_esports_stage3': 'roommate',
    };
    final boundary = GlobalKey();
    Future<bool> draw(String id, {String? choiceId}) async {
      final task = _task(id);
      final spec = campusSceneSpec(task);
      final contact = campusIfVisualContact(run, id, spec.speaker)!;
      expect(contact.id, actors[id]);
      await tester.pumpWidget(_shell(
          Center(
              child: RepaintBoundary(
                  key: boundary,
                  child: SizedBox(
                    width: 300,
                    height: 128,
                    child: CampusLiveEventViewport(
                      task: task,
                      appearance: const CampusAppearance(),
                      npc: campusPersonStyle(run, contact.styleKey),
                      requirePairedCast: true,
                      settledChoiceId: choiceId,
                      active: false,
                    ),
                  ))),
          reduced: true));
      final dynamic painter = tester
          .widgetList<CustomPaint>(find.descendant(
              of: find.byKey(boundary), matching: find.byType(CustomPaint)))
          .last
          .painter;
      expect(painter.paintedResolvedPartnerCount, 1, reason: id);
      expect(tester.takeException(), isNull, reason: id);
      if (id != 'if_esports_stage3') return false;
      return (await tester.runAsync(() async {
        final render = boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 2);
        final pixels =
            await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final width = image.width;
        image.dispose();
        // The accepted student card rests on the dorm desk next to the monitor.
        for (var y = 110; y <= 130; y++) {
          for (var x = 456; x <= 482; x++) {
            if (pixels!.getUint32((y * width + x) * 4) == 0xead8b8ff) {
              return true;
            }
          }
        }
        return false;
      }))!;
    }

    for (final id in actors.keys) {
      expect(await draw(id), isFalse, reason: id);
    }
    expect(
        await draw('if_esports_stage3', choiceId: 'if_stage3_decline:esports'),
        isFalse);
    expect(await draw('if_esports_stage3', choiceId: 'if_stage3_enter:esports'),
        isTrue);
  });

  testWidgets('featured event painters draw the intended main cast',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(306);
    const scenes = <String, bool>{
      'kunquSinging': true,
      'kunquWalk': true,
      'food_vlog_ad': false,
      'bio_faint_band': true,
      'cultureFestBooth': true,
      'dorm_voiceover_noise': true,
      'roommate_late_night_takeout': true,
      'model_un_debate': true,
    };
    for (final MapEntry(key: id, value: paired) in scenes.entries) {
      final task = _task(id);
      final spec = campusSceneSpec(task);
      expect(spec.isSolo, !paired, reason: id);
      final npc = paired ? campusPersonStyle(run, 'role:$id:partner') : null;
      await tester.pumpWidget(_shell(
          CampusLiveEventViewport(
            key: ValueKey(id),
            task: task,
            appearance: const CampusAppearance(),
            npc: npc,
            requirePairedCast: paired,
          ),
          reduced: true));
      final dynamic painter = tester
          .widgetList<CustomPaint>(find.descendant(
            of: find.byKey(ValueKey(id)),
            matching: find.byType(CustomPaint),
          ))
          .last
          .painter;
      expect(painter.paintedResolvedPartnerCount, paired ? 1 : 0, reason: id);
      expect(painter.paintedActorCount, greaterThanOrEqualTo(paired ? 2 : 1),
          reason: id);
      expect(tester.takeException(), isNull, reason: id);
    }
  });

  testWidgets('IF highlights and roommate props use their authored blocking',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(306);
    const highlights = [
      (
        'if_galaxy_railway_stage3',
        CampusSetting.overpassSunset,
        CampusSceneActivity.watchSunset,
        false
      ),
      (
        'if_wanderer_stage1',
        CampusSetting.railStation,
        CampusSceneActivity.boardTrain,
        false
      ),
      (
        'if_pride_stage3',
        CampusSetting.redLightCrossing,
        CampusSceneActivity.leaveCrossing,
        true
      ),
      (
        'if_sloth_stage2',
        CampusSetting.rainyDorm,
        CampusSceneActivity.listenToRain,
        false
      ),
      (
        'network_milestone:roommate:1',
        CampusSetting.dorm,
        CampusSceneActivity.roommateParcels,
        true
      ),
      (
        'network_milestone:roommate:4',
        CampusSetting.dorm,
        CampusSceneActivity.roommatePacking,
        true
      ),
    ];
    final roommate = campusContactById(run, 'roommate');
    final style = campusPersonStyle(run, roommate.styleKey);
    for (final (id, setting, action, paired) in highlights) {
      final task = campusVisualTaskForDialogue(_task('meal'), id);
      final spec = campusSceneSpec(task);
      expect(spec.setting, setting, reason: id);
      expect(spec.activity, action, reason: id);
      await tester.pumpWidget(_shell(
          CampusLiveEventViewport(
            key: ValueKey(id),
            task: task,
            appearance: const CampusAppearance(),
            npc: paired ? style : null,
            requirePairedCast: paired,
          ),
          reduced: true));
      final dynamic painter = tester
          .widgetList<CustomPaint>(find.descendant(
            of: find.byKey(ValueKey(id)),
            matching: find.byType(CustomPaint),
          ))
          .last
          .painter;
      expect(painter.paintedActorCount, greaterThanOrEqualTo(paired ? 2 : 1),
          reason: id);
      expect(painter.paintedResolvedPartnerCount, paired ? 1 : 0, reason: id);
      expect(tester.takeException(), isNull, reason: id);
    }
  });

  testWidgets('all crush milestones draw their authored setting and partner',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(306);
    const settings = <String, List<CampusSetting>>{
      'crush_1': [
        CampusSetting.lake,
        CampusSetting.bayBalcony,
        CampusSetting.sportsLawn,
        CampusSetting.bayBalcony
      ],
      'crush_2': [
        CampusSetting.cafe,
        CampusSetting.convenienceStore,
        CampusSetting.treeAvenue,
        CampusSetting.cafe
      ],
      'crush_3': [
        CampusSetting.coveredWalk,
        CampusSetting.atrium,
        CampusSetting.treeAvenue,
        CampusSetting.academicWaterCourt
      ],
    };

    for (final entry in settings.entries) {
      for (final (i, setting) in entry.value.indexed) {
        final id = 'network_milestone:${entry.key}:${i + 1}';
        final visual = campusVisualTaskForDialogue(_task('peerChat'), id);
        final spec = campusSceneSpec(visual);
        expect(visual.id, id);
        expect(spec.setting, setting, reason: id);
        expect(spec.isSolo, isFalse, reason: id);
        final contact = campusContactById(run, entry.key);
        expect(campusMilestoneContactId(id), contact.id);
        await tester.pumpWidget(_shell(
            CampusLiveEventViewport(
              key: ValueKey(id),
              task: visual,
              appearance: const CampusAppearance(),
              npc: campusPersonStyle(run, contact.styleKey),
              spec: spec,
            ),
            reduced: true));
        final paints = tester.widgetList<CustomPaint>(find.descendant(
          of: find.byKey(ValueKey(id)),
          matching: find.byType(CustomPaint),
        ));
        final dynamic painter = paints.last.painter;
        expect(painter.paintedResolvedPartnerCount, greaterThan(0), reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
    }
    expect(campusSceneSpec(_task('network_milestone:crush_1:1')).lighting,
        CampusSceneLighting.evening);
    expect(campusSceneSpec(_task('network_milestone:crush_2:1')).lighting,
        CampusSceneLighting.daylight);
    expect(campusSceneSpec(_task('network_milestone:crush_3:1')).lighting,
        CampusSceneLighting.midnight);
  });

  test('pickup props stay venue specific and AB is not a lake alias', () {
    final pickups = campusSceneRegistry.entries
        .where((entry) => entry.value.activity == CampusSceneActivity.pickup);
    expect(pickups, isNotEmpty);
    for (final entry in pickups) {
      expect(entry.value.setting,
          anyOf(CampusSetting.deliveryLocker, CampusSetting.trayReturn),
          reason: entry.key);
    }
    expect(campusSceneSpec(_task('arcadeSnake', source: 'takeout')).setting,
        CampusSetting.trayReturn);
    expect(campusSceneSpec(_task('noodlePickup', source: 'takeout')).activity,
        CampusSceneActivity.eat);
    expect(campusSceneSpec(_task('dateWalk')).setting,
        CampusSetting.academicWaterCourt);
    expect(campusSceneSpec(_task('earthDay', source: 'dateWalk')).setting,
        CampusSetting.sportsLawn);
  });

  test('cast comes from explicit scene bindings, not event copy', () {
    const task = CampusTask(
      'unregisteredSample',
      ('Exchange notes with a classmate', '跟朋友一起散步'),
      ('', ''),
      'life',
      1,
      0,
    );
    expect(() => campusSceneSpec(task), throwsStateError);
    expect(() => campusSceneSpec(_task('sampleWithSource')), throwsStateError);
    expect(() => campusSceneSpec(_task('dining:unregistered')), throwsStateError);
    expect(() => campusSceneSpec(_task('peerInvite:1:zhou:unregistered')),
        throwsStateError);
    expect(() => campusSceneSpec(_task('classroom:UNKNOWN')), throwsStateError);
    expect(campusSceneSpec(_task('dining:pasta')).activity, CampusSceneActivity.eat);
    for (final id in [
      'galleryTalk',
      'exhibit',
      'swapNotes',
      'dateWalk',
      'peerChat',
      'track_night_run'
    ]) {
      expect(campusSceneSpec(_task(id)).isSolo, isFalse, reason: id);
      expect(campusSceneSpec(_task(id)).speaker, isNotNull, reason: id);
    }
  });

  test('every paired registry and dynamic scene has an authored speaker', () {
    for (final entry in campusSceneRegistry.entries) {
      if (!entry.value.isSolo) {
        expect(entry.value.speaker, isNotNull, reason: entry.key);
      }
    }
    for (final task in [
      const CampusTask('dateMeet', ('', ''), ('', ''), 'social', 1, 0,
          sceneKey: 'dateMeet:fair'),
      campusClassTask('CS101'),
      for (final (_, task) in campusActivityIndex())
        if (task.id.startsWith('outing:1:friendship:') ||
            task.id == 'facultyCustom:1') task,
    ]) {
      final spec = campusSceneSpec(task);
      expect(spec.isSolo, isFalse, reason: task.id);
      expect(spec.speaker, isNotNull, reason: task.id);
    }
    const expected = {
      'model_un_debate': ('Debate teammate', '辩论队友'),
      'fieldwork_dialect': ('Resident', '当地居民'),
      'health_community_survey': ('Resident', '社区居民'),
      'used_monitor_meetup': ('Seller', '卖家'),
      'familymart_professor': ('Professor', '教授'),
      'social': ('Friend', '朋友'),
      'club': ('Club member', '社团同学'),
    };
    for (final entry in expected.entries) {
      expect(campusSceneRegistry[entry.key]?.speaker, entry.value,
          reason: entry.key);
    }
  });

  test('an explicitly authored solo scene is never reversed by copy inference',
      () {
    const task = CampusTask('sem_grid_drop', ('Work alone', '跟同学一起处理样本'),
        ('A friend walks over.', '朋友走过来坐下'), 'academic', 1, 0);
    expect(campusSceneRegistry[task.id]?.isSolo, isTrue);
    expect(campusSceneSpec(task).isSolo, isTrue);
    expect(campusSceneSpec(task).speaker, isNull);
  });

  test('exit performances finish while true walk and laundry loops repeat', () {
    for (final id in [
      'if_galaxy_railway_stage3', 'if_pride_stage3',
      'if_wanderer_stage1', 'if_wanderer_stage2',
    ]) {
      expect(campusSceneSpec(_task(id)).playback.loops, isFalse, reason: id);
    }
    for (final id in ['orientation:walk', 'dateWalk', 'laundry_rain_tumble']) {
      expect(campusSceneSpec(_task(id)).playback.loops, isTrue, reason: id);
    }
    expect(() => campusSceneSpec(_task('outing:1:friendship:99')),
        throwsStateError);
  });

  test('orientation walk wraps offscreen; return walks turn before moving', () {
    final spec = campusSceneSpec(_task('orientation:walk'));
    expect(spec.travelLoop, CampusTravelLoop.pavilion);
    expect(spec.playback, CampusScenePlayback.offscreenWrap);
    expect(campusGroupWalkGapSeconds, .5);
    const period = campusPavilionWalkPeriodSeconds;
    expect(period, 8.8);
    expect(campusPavilionWalkPose(0, 0)!.x, greaterThan(0));
    expect(campusPavilionWalkPose(0, 1), isNull);
    for (final slot in [0, 1, 2]) {
      final frames = [
        for (var i = 0; i <= 520; i++)
          if (campusPavilionWalkPose(period * i / 200, slot) case final pose?)
            pose,
      ];
      expect(frames.every((frame) => frame.right), isTrue);
      var resets = 0;
      for (var i = 1; i < frames.length; i++) {
        if (frames[i].x >= frames[i - 1].x) continue;
        resets++;
        expect(frames[i - 1].x, greaterThan(318));
        expect(frames[i].x, lessThan(-18));
      }
      expect(resets, greaterThanOrEqualTo(1));
    }
    for (var tick = 0; tick <= 1760; tick++) {
      final visible = [
        for (final slot in [0, 1, 2])
          if (campusPavilionWalkPose(tick / 100, slot) case final pose?
              when pose.x >= -18 && pose.x <= 318)
            pose.x,
      ];
      for (var i = 1; i < visible.length; i++) {
        expect(
            (visible[i] - visible[i - 1]).abs(), greaterThanOrEqualTo(49.99));
      }
    }
    ({double x, bool right, double stride}) at(double p) =>
        campusWalkingRoutePose(p,
            period: 1, route: CampusWalkingRoute.turnBack, from: 60, to: 245);
    expect(at(.25).right, isTrue);
    expect(at(.49), (x: 245.0, right: true, stride: 0.0));
    expect(at(.51), (x: 245.0, right: false, stride: 0.0));
    expect(at(.8).x, lessThan(at(.7).x));
    expect(at(.8).right, isFalse);
    expect(at(1), (x: 60.0, right: true, stride: 0.0));
  });

  test('pavilion crosses faster at the edges and pauses past the frame', () {
    const route = CampusTravelLoop.pavilion;
    final period = route.period(0);
    final cycle = route.cycleSeconds(0, paired: true);
    double speedAt(double fraction) {
      final t = period * fraction - 1.25;
      final before = campusPavilionWalkPose(t - .01, 0)!;
      final after = campusPavilionWalkPose(t + .01, 0)!;
      return (after.x - before.x) / .02;
    }

    final middleSpeed = speedAt(.5);
    expect(speedAt(.12), greaterThan(middleSpeed * 2));
    expect(speedAt(.88), closeTo(speedAt(.12), .01));
    final reset = cycle - 1.25;
    final exit = reset - campusOffscreenReentrySeconds;
    expect(campusPavilionWalkPose(exit - .01, 2)!.x, greaterThan(324));
    for (final slot in [0, 1, 2]) {
      for (var i = 1; i < 150; i++) {
        expect(campusPavilionWalkPose(exit + i / 100, slot), isNull);
      }
    }
    expect(campusPavilionWalkPose(reset + .01, 0)!.x, lessThan(-24));
  });

  test('formations keep on-screen spacing through slowdown and wrap', () {
    for (final (distance, period, gap, variation, from) in [
      (384.0, 6.375, 48.0, .15, -42.0),
      (358.0, 4.6, 52.0, .48, -29.0),
      (368.0, 5.1, 54.0, .48, -34.0),
      (396.0, 4.6, 74.0, .48, -48.0),
    ]) {
      for (var tick = 0; tick <= 1800; tick++) {
        double x(int slot) =>
            from +
            distance *
                campusOneWayTravelProgress(
                  campusOneWayFormationPhase(tick / 100, slot,
                      distance: distance,
                      period: period,
                      minPixelSpacing: gap,
                      paceVariation: variation),
                  paceVariation: variation,
                );
        final leader = x(0), follower = x(1);
        if (leader >= -18 &&
            leader <= 318 &&
            follower >= -18 &&
            follower <= 318) {
          expect((leader - follower).abs(), greaterThanOrEqualTo(gap - .01));
        }
      }
    }
  });

  test('sport movement resets outside the lane and never reverses in frame',
      () {
    for (final right in [true, false]) {
      final x =
          List.generate(100, (i) => campusSportLaneX(i / 100, right: right));
      for (var i = 1; i < x.length; i++) {
        expect(right ? x[i] > x[i - 1] : x[i] < x[i - 1], isTrue);
      }
      expect(x.first, right ? lessThan(0) : greaterThan(300));
      expect(x.last, right ? greaterThan(300) : lessThan(0));
      expect(campusSportLaneX(1, right: right), x.first);
    }
    final wakeFrames = List.generate(101, (i) => campusWakePose(i / 100));
    expect(wakeFrames.any((pose) => pose.jumping), isTrue);
    expect(wakeFrames.last.feet.dy, 146);
    expect(campusWakeSpriteScale, .72);
  });

  test('scene cues hold and fade in real seconds and give obstacles priority',
      () {
    const person = Rect.fromLTRB(110, 78, 145, 142);
    const prop = Rect.fromLTRB(150, 73, 174, 104);
    const free = Rect.fromLTRB(176, 70, 191, 82);
    expect(
        campusFreeSceneCue([
          const Rect.fromLTRB(125, 72, 141, 92),
          const Rect.fromLTRB(169, 72, 183, 88),
          free
        ], [
          person,
          prop
        ]),
        free);
    expect(campusFreeSceneCue([free], [free]), isNull);
    expect(
        campusFreeSceneCue([const Rect.fromLTWH(290, 38, 17, 14)], []), isNull);
    const holdStarts = CampusSceneCueTiming.fadeIn;
    const fadeStarts = holdStarts + CampusSceneCueTiming.hold;
    expect(CampusSceneCueTiming.opacity(0), 0);
    expect(CampusSceneCueTiming.opacity(holdStarts + .4), 1);
    expect(
        CampusSceneCueTiming.opacity(fadeStarts + .25), inExclusiveRange(0, 1));
    expect(CampusSceneCueTiming.opacity(CampusSceneCueTiming.duration), 0);
    expect(CampusSceneCueTiming.period - CampusSceneCueTiming.duration,
        greaterThan(2));
  });

  test('class cues vary by beat with spaces between punctuation marks', () {
    final cues = [
      for (var i = 0; i < 1800; i++) campusClassroomCue(i / 30, 311)
    ];
    expect(cues, contains(null));
    expect({
      for (final cue in cues)
        if (cue != null) cue.mark
    }, {
      '…',
      '?',
      '!'
    });
    expect({
      for (final cue in cues)
        if (cue != null) cue.professor
    }, {
      true,
      false
    });
    final classroomFaces = [
      for (var i = 0; i < 64; i++)
        campusLiveSceneFace(CampusSceneActivity.listen, 0,
            timelineMilliseconds: i * 250)
    ];
    expect(classroomFaces.toSet(), {
      CampusSpriteExpression.calm,
      CampusSpriteExpression.talk,
      CampusSpriteExpression.smile,
    });
    expect(
      classroomFaces
          .where((face) => face == CampusSpriteExpression.calm)
          .length,
      greaterThan(48),
    );
    for (final start in [0, 32]) {
      expect(
        classroomFaces
            .skip(start)
            .take(32)
            .where((face) => face != CampusSpriteExpression.calm)
            .toSet(),
        hasLength(1),
      );
    }
  });

  test('blink and live locomotion each use one authoritative source', () {
    expect(
        campusSpriteBlinkState(
            isBlinking: true, actorBlink: false, fallbackBlink: true),
        isFalse);
    expect(
        campusSpriteBlinkState(
            isBlinking: false, actorBlink: true, fallbackBlink: false),
        isTrue);
    expect(
        campusSpriteBlinkState(
            isBlinking: true, actorBlink: null, fallbackBlink: false),
        isTrue);
    const actorPoint = Offset(7, -3);
    expect(
        campusSpriteAmbientOffset(
            phase: .25, companion: false, actorPoint: actorPoint),
        actorPoint,
        reason: 'actor locomotion replaces the breathing offset');
    expect(
        campusSpriteAmbientOffset(
                phase: .25, companion: false, actorPoint: null)
            .dy,
        closeTo(.65, .001));
    expect(
        campusSceneUsesAmbientLocomotion(
            partner: false,
            hasAmbientActor: true,
            moving: false,
            seated: false),
        isTrue);
    expect(
        campusSceneUsesAmbientLocomotion(
            partner: true, hasAmbientActor: true, moving: false, seated: false),
        isFalse);
  });
  test('ordinary eligible scenes roll stable cameos across all four coats', () {
    final samples = [
      for (var i = 0; i < 1000; i++)
        campusAmbientCatCoat(
            'ordinary_reading', CampusSetting.readingWindows, i)
    ];
    expect(samples.where((sample) => sample != null).length,
        inInclusiveRange(250, 350));
    expect(samples.whereType<CampusAmbientCatCoat>().toSet(),
        CampusAmbientCatCoat.values.toSet());
    expect(
        campusAmbientCatCoat(
            'ordinary_reading', CampusSetting.readingWindows, 32),
        samples[32]);
    expect(
        campusAmbientCatCoat(
            'cat_on_keyboard', CampusSetting.readingWindows, 32),
        isNull);
    expect(campusAmbientCatCoat('test_pool', CampusSetting.pool, 32), isNull);
  });

  test('scene locations follow the story instead of a borrowed room', () {
    for (final id in [
      'amcs_solver_divergence',
      'ds_label_leakage',
      'ds_missing_data_audit',
      'teammate_missing'
    ]) {
      expect(campusSceneSpec(_task(id)).setting, CampusSetting.readingWindows,
          reason: id);
    }
    expect(campusSceneSpec(_task('used_monitor_meetup')).setting,
        CampusSetting.campusGate);
    expect(campusSceneSpec(_task('pool_lane_checkin')).isSolo, isFalse);
    expect(campusSceneSpec(_task('roommate_game_queue')).setting,
        CampusSetting.dormGaming);
  });

  test('Dayuwan dining uses a bistro and leaves the campus canteen alone', () {
    final bistro = campusSceneSpec(_task('peerMeal'));
    expect(bistro.setting, CampusSetting.bayBistro);
    expect(bistro.isSolo, isFalse);
    expect(
        campusSceneSpec(_task('dining:noodles')).setting, CampusSetting.dining);
    expect(campusSceneSpec(_task('peerMeal:1:zhou:mammamia', sceneKey: 'peerMeal:mammamia')).setting,
        CampusSetting.pizzeria);
  });

  test('player crosses the dark dorm before the table lamp comes on', () {
    final entrance = campusDormArrival(0);
    final walking = campusDormArrival(1.3);
    final reaching = campusDormArrival(2.4);
    final lampOn = campusDormArrival(3.2);
    expect(entrance.x, greaterThan(walking.x));
    expect(walking.x, greaterThan(reaching.x));
    expect(walking.lamp, 0);
    expect(reaching.lamp, 0);
    expect(reaching.reach, greaterThan(0));
    expect(lampOn.x, reaching.x);
    expect(lampOn.lamp, 1);
    expect(campusDormArrival(20), lampOn);
  });

  test('rest keeps the dorm and solo cast even without time in its title', () {
    final task = _task('rest');
    expect(campusSceneSpec(task).setting, CampusSetting.dorm);
    expect(campusSceneSpec(task).isSolo, isTrue);
    expect(campusSceneLighting(task), CampusSceneLighting.midnight);
  });

  test('canteen lunch uses daylight without changing the dinner backdrop', () {
    final lunch = campusRouteTasks['canteenNight']!;
    expect(campusSceneSpec(lunch).setting, CampusSetting.dining);
    expect(campusSceneLighting(lunch), CampusSceneLighting.daylight);
    expect(campusSceneLighting(_task('canteenNight', source: 'canteenNight')),
        CampusSceneLighting.evening);
  });

  testWidgets('weekly classroom paints using its supplied scene spec',
      (tester) async {
    final run = CampusRun.fresh(27)..enrolledCourseIds = ['MATH105'];
    final session = CampusWeeklyClassEngine.buildSession(run);
    final task = CampusTask(
        session.dialogue.sceneId, session.title, ('', ''), 'academic', 1, 1,
        course: session.courseId);
    expect(campusSceneSpec(task).setting, CampusSetting.tieredHall);
    expect(
      campusSceneSpec(const CampusTask(
              'weekly_class:MATH105:3', ('', ''), ('', ''), 'academic', 1, 1,
              course: 'MATH105'))
          .setting,
      CampusSetting.tieredHall,
    );
    final viewport = CampusLiveEventViewport(
      task: task,
      appearance: const CampusAppearance(),
      spec: campusWeeklyClassSceneSpec(session),
      npc: campusPersonStyle(run, 'professor:${session.professor.$2}'),
    );
    await tester.pumpWidget(_shell(viewport, reduced: true));
    expect(tester.takeException(), isNull);
  });

  test('reviewed dining, waterside and night scenes follow the opening copy',
      () {
    for (final (id, venue, lighting, solo) in [
      (
        'ev_dayuwan_new_spot',
        CampusSetting.bayBistro,
        CampusSceneLighting.evening,
        false
      ),
      (
        'ev_canteen_gpa_anxiety',
        CampusSetting.dining,
        CampusSceneLighting.evening,
        true
      ),
      (
        'canteen_last_dumplings',
        CampusSetting.dining,
        CampusSceneLighting.evening,
        false
      ),
      (
        'canteen_microwave_rewind',
        CampusSetting.dining,
        CampusSceneLighting.midnight,
        true
      ),
      (
        'dayuwan_evening_ride',
        CampusSetting.bayBikePath,
        CampusSceneLighting.evening,
        false
      ),
      (
        'dayuwan_water_sample',
        CampusSetting.bayBalcony,
        CampusSceneLighting.evening,
        false
      ),
      (
        'late_night_campus_radio',
        CampusSetting.dorm,
        CampusSceneLighting.midnight,
        true
      ),
      (
        'cat_on_keyboard',
        CampusSetting.convenienceStore,
        CampusSceneLighting.daylight,
        true
      ),
    ]) {
      final event = campusExtraEventsById[id]!;
      final task = CampusTask(id, (event.titleEn, event.titleZh),
          (event.lineEn, event.lineZh), 'life', 1, 0,
          sceneSource: event.sceneSource);
      final spec = campusSceneSpec(task);
      expect(spec.setting, venue, reason: id);
      expect(spec.isSolo, solo, reason: id);
      expect(campusSceneLighting(task), lighting, reason: id);
    }
    expect(campusSceneSpec(_task('nationalDay')).setting,
        CampusSetting.bayBalcony);
    expect(campusSceneSpec(_task('nationalDay')).isSolo, isFalse);
    expect(campusSceneSpec(_task('outing:1:friendship:1', sceneKey: 'outing:bistroDinner')).setting,
        CampusSetting.bayBistro);
    expect(campusSceneLighting(_task('outing:1:friendship:1', sceneKey: 'outing:bistroDinner')),
        CampusSceneLighting.evening);
    expect(
        campusSceneSpec(_task('peerInvite:1:zhou:lake', sceneKey: 'peerInvite:lake'))
            .setting,
        CampusSetting.bayBalcony);
    expect(
        campusSceneSpec(const CampusTask(
                'dateMeet', ('', ''), ('', ''), 'social', 1, 0))
            .setting,
        CampusSetting.lake);
    expect(campusSceneLighting(_task('paperSubmit')),
        CampusSceneLighting.midnight);
    expect(campusSceneLighting(_task('paperDecision')),
        CampusSceneLighting.morning);
    expect(campusSceneSpec(_task('paperSubmit')).lighting,
        CampusSceneLighting.midnight);
    expect(campusSceneSpec(_task('paperDecision')).lighting,
        CampusSceneLighting.morning);
  });

  test('research posters do not replace art and humanities exhibition boards',
      () {
    expect(campusUsesScientificPosters('srsPoster', null), isTrue);
    expect(campusUsesScientificPosters('conference', null), isTrue);
    expect(
        campusUsesScientificPosters('workshop/photo/posterHall/0', 'srsPoster'),
        isFalse);
    expect(campusUsesScientificPosters('artExhibition', null), isFalse);
    expect(campusUsesScientificPosters('ballroomConference', null), isFalse);
  });

  test('live tasks move hands instead of relying on a blinking face', () {
    for (final action in [
      CampusSceneActivity.phone,
      CampusSceneActivity.compute,
      CampusSceneActivity.write,
      CampusSceneActivity.drink,
      CampusSceneActivity.gameTable,
    ]) {
      final rest = campusSceneTaskGesture(action, 0, hasSurface: true)!;
      final busy = campusSceneTaskGesture(action, .26, hasSurface: true)!;
      expect(busy.motion, isNot(rest.motion), reason: action.name);
      expect(busy.motion, inInclusiveRange(0.0, 1.0), reason: action.name);
      expect(campusSceneTaskGesture(action, 1, hasSurface: true), rest, reason: action.name);
      expect(campusSceneTaskGesture(action, .26, partner: true, hasSurface: true), isNot(busy),
          reason: action.name);
    }
    expect(campusSceneTaskGesture(CampusSceneActivity.serveOden, .4, hasSurface: false), isNull);
  });

  testWidgets('the rendered phone action changes pixels below the face',
      (tester) async {
    const key = ValueKey('phone-body-capture');
    CampusEventScene scene(bool reduced) => CampusEventScene(
      active: !reduced,
      task: _task('ev_album_full'),
      title: 'Photo storage',
      reward: '',
      appearance: const CampusAppearance(),
      live: true,
      index: 0,
      total: 1,
      onEnd: () {},
      onSkip: () {},
    );
    Widget page(bool reduced) => _shell(
          Center(
              child: RepaintBoundary(
            key: key,
            child: SizedBox(width: 300, height: 128, child: scene(reduced)),
          )),
          reduced: reduced,
        );
    Future<List<int>> bodyPixels() async {
      final boundary =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      return (await tester.runAsync(() async {
        final frame = await boundary.toImage();
        try {
          final rgba =
              (await frame.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          return <int>[
            for (var y = 89; y <= 110; y++)
              for (var x = 115; x <= 147; x++)
                rgba.getUint32((y * frame.width + x) * 4),
          ];
        } finally {
          frame.dispose();
        }
      }))!;
    }

    await tester.pumpWidget(page(false));
    await tester.pump(const Duration(milliseconds: 260));
    final first = await bodyPixels();
    await tester.pump(const Duration(milliseconds: 1030));
    final working = await bodyPixels();
    expect(
        [
          for (var i = 0; i < first.length; i++)
            if (first[i] != working[i]) first[i],
        ].length,
        greaterThan(25));
    await tester.pumpWidget(page(true));
    await tester.pumpAndSettle();
    final still = await bodyPixels();
    await tester.pump(const Duration(seconds: 2));
    expect(await bodyPixels(), still);
  });

  test('home actor samples safe paths at constant walking speed', () {
    double side(Offset p, Offset a, Offset b) =>
        (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
    for (final width in [50.0, 76.0, 112.0, 150.0]) {
      final bounds = campusHomeRoamBounds(width);
      final vertices = [bounds.$1, bounds.$2, bounds.$3];
      for (final seed in [1, 17, 73, 199]) {
        final actor = CampusAmbientActorController(walkSpeed: 49);
        CampusActorPose? previous;
        final sampled = <CampusActorPhase>{};
        final stops = <Offset>{};
        for (var frame = 0; frame <= 2400; frame++) {
          final pose = actor.sample(frame / 60, bounds, seed);
          final position = pose.point;
          for (var edge = 0; edge < 3; edge++) {
            expect(side(position, vertices[edge], vertices[(edge + 1) % 3]),
                greaterThanOrEqualTo(-.00001));
          }
          expect(position.dx, inInclusiveRange(16, width - 16));
          expect(position.dy, inInclusiveRange(46, 96));
          if (pose.phase == CampusActorPhase.walk &&
              previous?.phase == CampusActorPhase.walk) {
            expect(
                (position - previous!.point).distance * 60, closeTo(49, .01));
          }
          if (pose.phase == CampusActorPhase.dwell) stops.add(position);
          sampled.add(pose.phase);
          previous = pose;
        }
        expect(stops.length, greaterThan(4));
        expect(sampled, containsAll(CampusActorPhase.values));
        expect(
            stops.map((point) => point.dy).reduce((a, b) => a > b ? a : b) -
                stops.map((point) => point.dy).reduce((a, b) => a < b ? a : b),
            greaterThan(19));
      }
    }
  });

  test('mini motion has 23 distinct gestures and no consecutive repeats', () {
    for (final seed in [0, 17, 42, 306]) {
      final sequence = CampusMiniWalk.motionNames(seed, 160);
      expect(sequence.toSet(), hasLength(23));
      for (var i = 1; i < sequence.length; i++) {
        expect(sequence[i], isNot(sequence[i - 1]),
            reason: 'seed $seed, beat $i');
      }
    }
  });
  test('generic status IDs are not valid scenes', () {
    for (final id in [
      'skipped',
      'accepted',
      'declined',
      'missed',
      'completed'
    ]) {
      final task = CampusTask(id, ('', ''), ('', ''), 'life', 1, 0);
      expect(() => campusSceneSpec(task), throwsStateError, reason: id);
    }
    expect(campusSceneRegistry['rest'], isNotNull);
    expect(campusSceneSpec(_task('rest')), same(campusSceneRegistry['rest']));
  });

  test('every R101 and current extra event has an exact visual contract', () {
    for (final event in campusExtraEvents) {
      final spec = campusSceneRegistry[event.id];
      expect(spec, isNotNull, reason: event.id);
      expect(
          campusSceneSpec(_task(event.id, source: 'diceThesis')), same(spec));
    }
    for (final (id, setting, activity) in [
      ('crisis_rainy_door', CampusSetting.teamStudy, CampusSceneActivity.meet),
      (
        'canteen_microwave_rewind',
        CampusSetting.dining,
        CampusSceneActivity.microwave
      ),
      (
        'familymart_oden_midnight',
        CampusSetting.convenienceStore,
        CampusSceneActivity.serveOden
      ),
      ('ev_825_morning', CampusSetting.dorm, CampusSceneActivity.wakeRush),
      ('ev_album_full', CampusSetting.dorm, CampusSceneActivity.phone),
      (
        'cat_on_keyboard',
        CampusSetting.convenienceStore,
        CampusSceneActivity.catMeet
      ),
      ('wifi_ddl', CampusSetting.dorm, CampusSceneActivity.submit),
      ('lab_gpu_queue', CampusSetting.digitalHub, CampusSceneActivity.compute),
      (
        'local_model_todo',
        CampusSetting.digitalHub,
        CampusSceneActivity.compute
      ),
      ('laundry_rain_tumble', CampusSetting.laundry, CampusSceneActivity.dry),
      (
        'locker_wrong_meal_code',
        CampusSetting.deliveryLocker,
        CampusSceneActivity.pickup
      ),
    ]) {
      final spec = campusSceneSpec(_task(id));
      expect((
        spec.setting,
        spec.activity,
        spec.isSolo
      ), (
        setting,
        activity,
        !{'crisis_rainy_door', 'familymart_oden_midnight'}.contains(id)
      ), reason: id);
    }
  });

  test('rainy doorway lets the partner cross before the door slams', () {
    final start = campusRainDoorBlocking(0);
    final threshold = campusRainDoorBlocking(.49);
    final rain = campusRainDoorBlocking(.66);
    final after = campusRainDoorBlocking(1);
    expect(start.x, lessThan(153));
    expect(threshold.x, inInclusiveRange(153, 197));
    expect(threshold.doorOpen, greaterThan(.9));
    expect(rain.x, greaterThan(197));
    expect(after.x, greaterThan(300));
    expect(after.doorOpen, 0);
    expect(start.chasing, isFalse);
    expect(threshold.chasing, isTrue);
    expect(threshold.playerX, greaterThan(start.playerX));
    expect(after.playerX, inInclusiveRange(125, 151));
    final roomStart = campusRainDoorBlocking(0, discussionRoom: true);
    final roomDoor = campusRainDoorBlocking(.47, discussionRoom: true);
    final roomEnd = campusRainDoorBlocking(1, discussionRoom: true);
    expect(roomDoor.x, inInclusiveRange(157, 208));
    expect(roomDoor.doorOpen, 1);
    expect(roomEnd.x, greaterThan(300));
    expect(roomEnd.doorOpen, 0);
    expect(roomEnd.playerX - roomStart.playerX, inInclusiveRange(25, 50));
    final run = CampusRun.fresh(91);
    final event = campusExtraEventsById['crisis_rainy_door']!;
    final contact = campusEventContact(run, event.dialogue);
    expect(contact?.id, 'study_partner');
  });

  testWidgets('the authored discussion room door opens and holds closed',
      (tester) async {
    const boundaryKey = ValueKey('discussion-room');
    final task = _task('crisis_rainy_door', source: 'rainyHallwayDoor');
    final spec = campusSceneSpec(task);
    expect(spec.playback, CampusScenePlayback.forward);
    for (final id in ['kunshan_parent_tutoring', 'encrypted_usb']) {
      expect(campusSceneSpec(_task(id)).playback, CampusScenePlayback.forward);
    }
    await tester.pumpWidget(_shell(
      Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: SizedBox(
            width: 300,
            child: CampusLiveEventViewport(
              task: task,
              spec: spec,
              appearance: const CampusAppearance(),
              npc: campusPersonStyle(CampusRun.fresh(91), 'contact-study_partner'),
              requirePairedCast: true,
            ),
          ),
        ),
      ),
      reduced: false,
    ));
    final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey));
    Future<int> doorPixel({int x = 168, int y = 56}) async =>
        (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final pixels =
              await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          final color = pixels!.getUint32((y * image.width + x) * 4);
          image.dispose();
          return color;
        }))!;

    final closed = await doorPixel();
    // The jamb near the inside corner is shorter than the one closer to camera.
    expect(await doorPixel(x: 164, y: 27), isNot(closed));
    expect(await doorPixel(x: 200, y: 27), closed);
    final litClassroom = await doorPixel(x: 145, y: 38);
    expect(litClassroom >> 24, greaterThan(220));
    await tester.pump(const Duration(milliseconds: 1850));
    final dynamic painter = tester.widgetList<CustomPaint>(find.descendant(
      of: find.byKey(boundaryKey), matching: find.byType(CustomPaint))).last.painter;
    expect(painter.paintedResolvedPartnerCount, 1);
    final open = await doorPixel();
    expect(open, isNot(closed));
    final red = open >> 24;
    final blue = (open >> 8) & 0xff;
    expect(red, lessThan(65));
    expect(blue - red, greaterThan(25));
    await tester.pump(const Duration(milliseconds: 2200));
    expect(await doorPixel(), closed);
    await tester.pump(const Duration(seconds: 5));
    expect(await doorPixel(), closed);
  });

  test('cross-major friend invitations always resolve a paired classmate', () {
    final run = CampusRun.fresh(91);
    const expected = {
      'reaction_time_calibration': ('Lab partner', '实验搭档', 'peer:che'),
      'dayuwan_water_sample': ('Field partner', '采样搭档', 'peer:he'),
      'curation_labels': ('Exhibition partner', '策展同学', 'peer:yan'),
      'dorm_voiceover_noise': ('Recording partner', '配音搭档', 'peer:maya'),
      'interactive_installation': ('Exhibition partner', '展厅搭档', 'peer:che'),
      'campus_livehouse_encore': ('Bandmate', '乐队同伴', 'peer:maya'),
    };
    for (final entry in expected.entries) {
      final spec = campusSceneRegistry[entry.key]!;
      expect(spec.isSolo, isFalse, reason: entry.key);
      expect(spec.speaker, (entry.value.$1, entry.value.$2), reason: entry.key);
      final event = campusExtraEventsById[entry.key]!;
      final contact = campusEventContact(run, event.dialogue);
      expect(contact, isNotNull, reason: entry.key);
      expect(contact!.styleKey, entry.value.$3, reason: entry.key);
      final peerId = entry.value.$3.substring('peer:'.length);
      final resolved = event.dialogueFor(run);
      expect(resolved.speakerNameEn, run.classmateName(peerId).$1, reason: entry.key);
      expect(resolved.speakerNameZh, run.classmateName(peerId).$2, reason: entry.key);
      expect(resolved.linesZh.single, contains(run.classmateName(peerId).$2), reason: entry.key);
      expect(resolved.linesEn.single, contains(run.classmateName(peerId).$1), reason: entry.key);
    }
  });

  testWidgets(
      'solo excludes extra actors; authored partners keep a stable cast',
      (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final style = campusPersonStyle(null, 'peer:zhou');
    Widget scene(String id, {bool actor = true}) => CampusEventScene(
          task: _task(id),
          title: 'Event',
          reward: '',
          live: true,
          appearance: const CampusAppearance(),
          npc: actor ? style : null,
          index: 0,
          total: 0,
          onEnd: () {},
          onSkip: () {},
        );
    await tester
        .pumpWidget(_shell(scene('canteen_microwave_rewind'), reduced: true));
    expect(
        find.byKey(const ValueKey('campus-scene-cast-solo')), findsOneWidget);
    expect(find.bySemanticsLabel('Event'), findsOneWidget);
    await tester.pumpWidget(
        _shell(scene('showcase_topic_clash', actor: false), reduced: true));
    expect(
        find.byKey(const ValueKey('campus-scene-cast-solo')), findsOneWidget);
    await tester
        .pumpWidget(_shell(scene('showcase_topic_clash'), reduced: true));
    expect(
        find.byKey(const ValueKey('campus-scene-cast-pair')), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('scene still resolves an authored speaker but preserves solo',
      (tester) async {
    final run = CampusRun.fresh(306);
    await tester.pumpWidget(_shell(
        CampusSceneStill(
            task: _task('model_un_debate'),
            run: run,
            appearance: const CampusAppearance()),
        reduced: true));
    expect(
        find.byKey(const ValueKey('campus-scene-still-pair')), findsOneWidget);
    dynamic painter() =>
        tester.widget<CustomPaint>(find.byType(CustomPaint).last).painter;
    expect(painter().npcStyle, isNotNull);

    await tester.pumpWidget(_shell(
        CampusSceneStill(
            task: _task('sem_grid_drop'),
            run: run,
            appearance: const CampusAppearance()),
        reduced: true));
    expect(
        find.byKey(const ValueKey('campus-scene-still-solo')), findsOneWidget);
    expect(painter().npcStyle, isNull);
  });

  testWidgets('custom painters never bypass the scene-partner gate',
      (tester) async {
    final style = campusPersonStyle(null, 'peer:zhou');
    Widget scene(String id, {required bool solo}) => CampusEventScene(
          task: _task(id),
          title: 'Event',
          reward: '',
          live: true,
          active: false,
          solo: solo,
          appearance: const CampusAppearance(),
          npc: style,
          index: 0,
          total: 0,
          onEnd: () {},
          onSkip: () {},
        );
    dynamic painter() {
      final drawing = find.descendant(
          of: find.byType(CampusEventScene),
          matching: find.byType(CustomPaint));
      return tester.widget<CustomPaint>(drawing.last).painter;
    }

    for (final id in [
      'dorm_mahjong_after_midterm',
      'fieldwork_dialect',
      'familymart_professor',
      'interactive_installation',
      'fieldTripWanxiang',
      'ballroomConference',
      'dayuwan_evening_ride',
    ]) {
      await tester.pumpWidget(_shell(scene(id, solo: true), reduced: true));
      await tester.pump();
      expect(painter().paintedNonPlayerCount, 0, reason: '$id solo');
      await tester.pumpWidget(_shell(scene(id, solo: false), reduced: true));
      await tester.pump();
      expect(painter().paintedNonPlayerCount, greaterThan(0),
          reason: '$id paired');
    }
    for (final id in ['ev_dayuwan_new_spot', 'ev_canteen_gpa_anxiety']) {
      await tester.pumpWidget(_shell(scene(id, solo: true), reduced: true));
      await tester.pump();
      expect(painter().paintedNonPlayerCount, greaterThan(1), reason: id);
      expect(painter().paintedResolvedPartnerCount, 0, reason: id);
    }
  });

  testWidgets(
      'custom actors receive result-only settlement faces and replay mouths move',
      (tester) async {
    final style = campusPersonStyle(null, 'peer:zhou');
    Widget scene({required bool live, CampusExpression? result}) =>
        CampusEventScene(
          task: _task('campus_livehouse_encore'),
          title: 'Event',
          reward: '',
          live: live,
          active: !live,
          appearance: const CampusAppearance(),
          npc: style,
          resultExpression: result,
          index: 0,
          total: 0,
          onEnd: () {},
          onSkip: () {},
        );
    dynamic painter() {
      final drawing = find.descendant(
          of: find.byType(CampusEventScene),
          matching: find.byType(CustomPaint));
      return tester.widget<CustomPaint>(drawing.last).painter;
    }

    await tester.pumpWidget(_shell(
        scene(live: true, result: CampusExpression.dismayed),
        reduced: true));
    await tester.pump();
    expect(painter().settledCompanionFace,
        spriteExpressionFor(CampusExpression.dismayed));
    expect(painter().spriteExpression(true),
        spriteExpressionFor(CampusExpression.dismayed));
    expect(painter().paintedNonPlayerCount, greaterThan(0));

    await tester.pumpWidget(_shell(scene(live: false), reduced: false));
    final samples = <double>[];
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 110));
      final current = painter();
      expect(current.sceneAmbientPhase, isNull);
      samples.add(current.mouthArticulation(false, CampusSpriteExpression.talk)
          as double);
    }
    expect(samples.any((value) => value > .05), isTrue);
  });

  testWidgets('the shared ambient actor ticks even if system motion is reduced',
      (tester) async {
    const child = CampusMiniWalk(appearance: CampusAppearance(), cue: 1);
    final canvas = find.descendant(
      of: find.byType(CampusMiniWalk),
      matching: find.byType(CustomPaint),
    );
    CustomPainter? painter() =>
        tester.widget<CustomPaint>(canvas.first).painter;
    await tester.pumpWidget(_shell(child, reduced: false));
    await tester.pump(const Duration(seconds: 2));
    final active = painter();
    await tester.pump(const Duration(milliseconds: 175));
    expect(painter(), isNot(same(active)));
    expect(tester.binding.transientCallbackCount, greaterThanOrEqualTo(1));

    await tester.pumpWidget(_shell(child, reduced: true));
    final before = painter();
    await tester.pump(const Duration(milliseconds: 275));
    expect(painter(), isNot(same(before)));
  });
  test('locked event-scene bindings stay aligned with event copy and cast', () {
    for (final (id, setting, activity, solo, lighting) in [
      (
        'dormMooncake',
        CampusSetting.dorm,
        CampusSceneActivity.mooncake,
        false,
        CampusSceneLighting.evening
      ),
      (
        'thanksKitchen',
        CampusSetting.kitchen,
        CampusSceneActivity.prep,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'winterReturnDorm',
        CampusSetting.dorm,
        CampusSceneActivity.roommatePacking,
        true,
        CampusSceneLighting.daylight
      ),
      (
        'earthDay',
        CampusSetting.sportsLawn,
        CampusSceneActivity.find,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'mayDayTripScene',
        CampusSetting.campusGate,
        CampusSceneActivity.meet,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'nationalDayCampus',
        CampusSetting.readingWindows,
        CampusSceneActivity.write,
        true,
        CampusSceneLighting.daylight
      ),
      (
        'kunquSinging',
        CampusSetting.theatre,
        CampusSceneActivity.perform,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'podcastLive',
        CampusSetting.mediaBooth,
        CampusSceneActivity.interview,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'gardenBenchWalk',
        CampusSetting.catLane,
        CampusSceneActivity.catMeet,
        true,
        CampusSceneLighting.daylight
      ),
      (
        'cultureFestBooth',
        CampusSetting.courtyard,
        CampusSceneActivity.booth,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'trackLaps',
        CampusSetting.track,
        CampusSceneActivity.jog,
        true,
        CampusSceneLighting.evening
      ),
      (
        'nyuQiantan',
        CampusSetting.nyuQiantan,
        CampusSceneActivity.present,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'xjtluCup',
        CampusSetting.xjtluCentral,
        CampusSceneActivity.sportsWatch,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'used_monitor_meetup',
        CampusSetting.campusGate,
        CampusSceneActivity.meet,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'copy_mentor_schedule',
        CampusSetting.lecture,
        CampusSceneActivity.mentor,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'ev_presentation_2am',
        CampusSetting.dorm,
        CampusSceneActivity.write,
        true,
        CampusSceneLighting.midnight
      ),
      (
        'anonymous_treehole',
        CampusSetting.dining,
        CampusSceneActivity.phone,
        true,
        CampusSceneLighting.daylight
      ),
      (
        'encrypted_usb',
        CampusSetting.dorm,
        CampusSceneActivity.compute,
        true,
        CampusSceneLighting.daylight
      ),
      (
        'familymart_oden_midnight',
        CampusSetting.convenienceStore,
        CampusSceneActivity.serveOden,
        false,
        CampusSceneLighting.evening
      ),
      (
        'bio_culture_crash',
        CampusSetting.biologyLab,
        CampusSceneActivity.compute,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'bio_faint_band',
        CampusSetting.biologyLab,
        CampusSceneActivity.compute,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'econometrics_sign_flip',
        CampusSetting.readingWindows,
        CampusSceneActivity.compute,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'fieldwork_consent_rewrite',
        CampusSetting.fieldwork,
        CampusSceneActivity.write,
        false,
        CampusSceneLighting.daylight
      ),
      (
        'finance_margin_call',
        CampusSetting.digitalHub,
        CampusSceneActivity.compute,
        false,
        CampusSceneLighting.daylight
      ),
    ]) {
      final task = _task(id);
      final spec = campusSceneSpec(task);
      expect(spec.setting, setting, reason: '$id setting');
      expect(spec.activity, activity, reason: '$id activity');
      expect(spec.isSolo, solo, reason: '$id isSolo');
      expect(campusSceneLighting(task), lighting, reason: '$id lighting');
    }
    expect(
        campusSceneRegistry['workshop/code/computerClass/0']!.isSolo, isFalse);
    expect(campusSceneRegistry['copy_mentor_schedule']!.speaker,
        ('Guest speaker', '主讲人'));
    expect(
        campusSceneRegistry['roommate_late_night_takeout']!.act, EventAct.chat);
  });

  testWidgets('portrait mini shows a conspicuous accent on its first idle beat',
      (tester) async {
    const key = ValueKey('portrait-mini-capture');
    await tester.pumpWidget(_shell(
      const Center(
        child: RepaintBoundary(
          key: key,
          child: CampusMiniWalk(
              appearance: CampusAppearance(), cue: 17, portraitMode: true),
        ),
      ),
      reduced: false,
    ));
    Future<int> visibleAccent() async {
      final boundary =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      return (await tester.runAsync(() async {
        final frame = await boundary.toImage(pixelRatio: 1);
        try {
          final rgba =
              (await frame.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          var strongPixels = 0;
          for (var y = 10; y < 30; y++) {
            for (var x = 50; x < 56; x++) {
              final pixel = (y * frame.width + x) * 4;
              final red = rgba.getUint8(pixel);
              final green = rgba.getUint8(pixel + 1);
              final blue = rgba.getUint8(pixel + 2);
              if (rgba.getUint8(pixel + 3) > 145 &&
                  red > green &&
                  green > blue + 25) {
                strongPixels++;
              }
            }
          }
          return strongPixels;
        } finally {
          frame.dispose();
        }
      }))!;
    }

    expect(await visibleAccent(), 0);
    await tester.pump(const Duration(milliseconds: 850));
    expect(await visibleAccent(), 0,
        reason: 'only the turning step plays before the new action');
    await tester.pump(const Duration(milliseconds: 1500));
    expect(await visibleAccent(), greaterThan(2));
    expect(tester.takeException(), isNull);
  });

  test('business scene widgets never pass legacy numeric gesture:', () {
    const internalRigFiles = {
      'campus_ambient_actor.dart',
      'campus_ambient_actor_motion.dart',
      'campus_choreography.dart',
      'campus_mini_walk.dart',
      'campus_person_sprite.dart',
    };
    final legacyGesture = RegExp(r'(?<!\.)\bgesture\s*:');
    final violations = <String>[];
    final root = Directory('lib/ui/widgets');
    for (final entity in root.listSync(recursive: true).whereType<File>()) {
      if (!entity.path.endsWith('.dart')) continue;
      final normalized = entity.path.replaceAll('\\', '/');
      final basename = normalized.split('/').last;
      if (internalRigFiles.contains(basename)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (legacyGesture.hasMatch(lines[i])) {
          violations.add('$normalized:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(violations, isEmpty,
        reason:
            'Use CampusHandPose / heldProp / onWorldGrip instead of legacy numeric gesture:.');
  });

  test('empty-hand CampusHandPose.rest stays stationary across motion values',
      () {
    final atZero = campusHandPoseOffset(CampusHandPose.rest, 0);
    final atHalf = campusHandPoseOffset(CampusHandPose.rest, .5);
    final atOne = campusHandPoseOffset(CampusHandPose.rest, 1);
    expect(atZero, const Offset(7.8, -15.5));
    expect(atHalf, atZero);
    expect(atOne, atZero);
    final rearZero = campusHandPoseOffset(CampusHandPose.rest, 0, rear: true);
    final rearOne = campusHandPoseOffset(CampusHandPose.rest, 1, rear: true);
    expect(rearOne, rearZero);
  });

  test('authored copy beats the action that happened to open it', () {
    for (final entryId in ['meal', 'class', 'work']) {
      final entry = CampusTask(entryId, ('', ''), ('', ''), 'life', 0, 0);
      final task = campusVisualTaskForDialogue(entry, 'gym_badminton_deuce');
      expect(task.id, 'gym_badminton_deuce');
      expect(campusSceneSpec(task).setting, CampusSetting.badmintonHall);
    }
    const variant = CampusTask('dateMeet', ('', ''), ('', ''), 'social', 0, 0,
        sceneSource: 'fair', sceneKey: 'dateMeet:fair');
    final selected = campusVisualTaskForDialogue(variant, 'regular:dateMeet');
    expect(selected, same(variant));
    expect(campusSceneSpec(selected).setting, CampusSetting.posterHall);
  });

  {
    final run = CampusRun.fresh(306);
    const settings = {
      'roommate': CampusSetting.dorm,
      'senior': CampusSetting.cafe,
      'rival': CampusSetting.cubicles,
      'mentor_club': CampusSetting.posterHall,
      'study_partner': CampusSetting.library,
      'crush_1': CampusSetting.bayBalcony,
    };

    for (final entry in settings.entries) {
      testWidgets('story gives the scene and dialogue the same ${entry.key}',
          (tester) async {
        final id = 'network_milestone:${entry.key}:2';
        final names = campusRecurringContacts[entry.key] ??
            campusRecurringContacts['crush'] ??
            ('Companion', '同伴');
        final dialogue = DialogueScene(
          sceneId: id,
          speakerNameEn: names.$1,
          speakerNameZh: names.$2,
          expressionTag: 'bond_level_2',
        );
        final task =
            CampusTask(id, ('Story', '关系剧情'), ('', ''), 'social', 1, 1);
        final contact = campusEventContact(run, dialogue)!;
        final spec = campusSceneSpec(task);
        final look = campusPersonStyle(run, contact.styleKey);
        expect(contact.id, entry.key);
        expect(spec.setting, entry.value);
        expect(spec.isSolo, isFalse);
        await tester.pumpWidget(_shell(
          CampusLiveEventViewport(
            task: task,
            spec: spec,
            appearance: const CampusAppearance(),
            npc: look,
            active: true,
            solo: false,
            requirePairedCast: true,
          ),
          reduced: true,
        ));
        final dynamic painter = tester
            .widgetList<CustomPaint>(find.descendant(
              of: find.byType(CampusLiveEventViewport),
              matching: find.byType(CustomPaint),
            ))
            .last
            .painter;
        expect(painter.npcStyle, same(look));
        expect(painter.paintedNonPlayerCount, greaterThan(0));
      });
    }

    test('the first Crush slot uses its authored lake scene and partner', () {
      const previous = CampusTask('meal', ('', ''), ('', ''), 'life', 1, 1);
      const sceneId = 'network_milestone:crush_1:1';
      final task = campusVisualTaskForDialogue(previous, sceneId);
      final spec = campusSceneSpec(task);
      final contact = campusEventContact(
        run,
        DialogueScene(
          sceneId: sceneId,
          speakerNameZh: '',
          expressionTag: 'bond_level_1',
        ),
      );
      expect(task.id, sceneId);
      expect(spec.setting, CampusSetting.lake);
      expect(spec.isSolo, isFalse);
      expect(contact?.styleKey, 'contact-crush_1');
      expect(campusPersonStyle(run, contact!.styleKey).code,
          campusPersonStyle(run, 'contact-crush').code);
      final other = campusContactById(run, 'crush_2');
      expect(other.name, isNot(contact.name));
      expect(campusPersonStyle(run, other.styleKey).code,
          isNot(campusPersonStyle(run, contact.styleKey).code));
    });

    test('a named story participant uses the authored name, not a preset peer',
        () {
      final scene = DialogueScene(
          sceneId: 'curation_labels',
          speakerNameEn: 'Xiao Rong',
          speakerNameZh: '小绒',
          expressionTag: 'talk');
      final contact = campusEventContact(run, scene)!;
      expect(contact.name, ('Xiao Rong', '小绒'));
      expect(contact.styleKey, isNot(startsWith('peer:')));
    });

    test('an interview subject is not the mock interviewer', () {
      const task =
          CampusTask('source', ('Interview', '采访'), ('', ''), 'social', 1, 1);
      final dialogue = DialogueScene(
          sceneId: 'source',
          speakerNameEn: 'Interviewee',
          speakerNameZh: '受访者',
          expressionTag: 'talk');
      final contact = campusEventContact(run, dialogue)!;
      expect(contact.styleKey, 'npc:interview-speaker');
      expect(campusSceneSpec(task).speaker, ('Interviewee', '受访者'));
    });

    for (final id in [
      'health_community_survey',
      'interactive_installation',
      'behavior_replication_check',
      'ppe_argument_map',
    ]) {
      testWidgets('research scene $id renders the externally resolved partner',
          (tester) async {
        final task =
            CampusTask(id, ('Research', '调研'), ('', ''), 'academic', 1, 1);
        final spec = campusSceneSpec(task);
        final look = campusPersonStyle(run, 'npc:interview-speaker');
        await tester.pumpWidget(_shell(
          CampusLiveEventViewport(
            task: task,
            spec: spec,
            appearance: const CampusAppearance(),
            npc: look,
            active: true,
            solo: false,
            requirePairedCast: true,
          ),
          reduced: true,
        ));
        final dynamic painter = tester
            .widgetList<CustomPaint>(find.descendant(
              of: find.byType(CampusLiveEventViewport),
              matching: find.byType(CustomPaint),
            ))
            .last
            .painter;
        expect(painter.npcStyle, same(look));
        expect(painter.paintedResolvedPartnerCount, greaterThan(0));
      });
    }
  }

  test('scene painters never hardcode raw CampusNpcStyle numeric codes', () {
    final dir = Directory('lib/ui/widgets');
    final pattern = RegExp(r'\bCampusNpcStyle\(\s*\d+');
    final offenders = <String>[];
    for (final file in dir.listSync().whereType<File>()) {
      if (!file.path.endsWith('.dart') ||
          file.path.endsWith('campus_npc_style.dart')) {
        continue;
      }
      final content = file.readAsStringSync();
      if (pattern.hasMatch(content)) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty);
  });

  List<CampusTask> eventUniverse() => [
        for (final (_, task) in campusActivityIndex()) task,
        for (final event in campusExtraEvents)
          CampusTask(
              event.id, (event.titleEn, event.titleZh), ('', ''), 'life', 1, 0,
              sceneSource: event.sceneSource),
      ];

  bool courtyardWhitelisted(CampusTask task) {
    if (task.id.startsWith('relationCustom:')) return true;
    if (task.id == 'peerChat' && task.sceneSource == null) return true;
    return false;
  }

  test('no real event silently falls back to the final courtyard default', () {
    final offenders = <String>[];
    for (final task in eventUniverse()) {
      final setting = eventSetting(task);
      if (setting == CampusSetting.courtyard && !courtyardWhitelisted(task)) {
        offenders.add('${task.id} (source: ${task.sceneSource ?? '-'})');
      }
    }
    expect(offenders, isEmpty, reason: '未显式映射却落到最终 courtyard 默认');
  });

  test('every resolved event carries a non-idle scene action', () {
    final offenders = <String>[];
    for (final task in eventUniverse()) {
      if (campusSceneSpec(task).activity.name == 'idle') {
        offenders.add('${task.id} (source: ${task.sceneSource ?? '-'})');
      }
    }
    expect(offenders, isEmpty, reason: '真实事件解析成 idle 动作');
  });

  test('generated family variants resolve to their enumerated destinations',
      () {
    CampusTask outing(int i) => CampusTask(
          'outing:1:friendship:$i',
          ('', ''),
          ('', ''),
          'life',
          1,
          0,
          sceneKey: const [
            'outing:bubbleTea',
            'outing:bistroDinner',
            'outing:dayuBayRide',
            'outing:dayuBayStalls',
            'outing:studentMusical',
            'outing:friendPhotoShow',
          ][i],
        );
    final outingExpect = <(CampusSetting, String)>[
      (CampusSetting.cafe, 'drink'),
      (CampusSetting.bayBistro, 'eat'),
      (CampusSetting.bayBikePath, 'ride'),
      (CampusSetting.foodCart, 'eat'),
      (CampusSetting.theatre, 'audience'),
      (CampusSetting.gallery, 'viewPhoto'),
    ];
    for (final (i, pair) in outingExpect.indexed) {
      final t = outing(i);
      expect(eventSetting(t), pair.$1);
      expect(campusSceneSpec(t).activity.name, pair.$2);
    }

    CampusTask peerMeal(String place) => CampusTask(
        'peerMeal:1:zhou:$place', ('', ''), ('', ''), 'life', 1, 0,
        sceneKey: 'peerMeal:$place');
    for (final (place, setting, action) in const [
      ('mammamia', CampusSetting.pizzeria, 'pizza'),
      ('goobne', CampusSetting.chicken, 'chicken'),
      ('stalls', CampusSetting.foodCart, 'eat'),
    ]) {
      final t = peerMeal(place);
      expect(eventSetting(t), setting);
      expect(campusSceneSpec(t).activity.name, action);
    }

    CampusTask peerInvite(String place) => CampusTask(
        'peerInvite:1:zhou:$place', ('', ''), ('', ''), 'life', 1, 0,
        sceneSource: place, sceneKey: 'peerInvite:$place');
    for (final (place, setting, action) in const [
      ('shanghai', CampusSetting.shanghai, 'travelPhoto'),
      ('hangzhou', CampusSetting.hangzhou, 'travelPhoto'),
      ('lake', CampusSetting.bayBalcony, 'tour'),
      ('theatre', CampusSetting.theatre, 'audience'),
      ('stalls', CampusSetting.foodCart, 'eat'),
    ]) {
      final t = peerInvite(place);
      expect(eventSetting(t), setting);
      expect(campusSceneSpec(t).activity.name, action);
    }

    CampusTask dateMeet(String source) => CampusTask(
        'dateMeet', ('', ''), ('', ''), 'life', 1, 0,
        sceneSource: source, sceneKey: 'dateMeet:$source');
    for (final (source, setting, action) in const [
      ('guestLecture', CampusSetting.tieredHall, 'listen'),
      ('teachBack', CampusSetting.seminarRoom, 'present'),
      ('fair', CampusSetting.posterHall, 'booth'),
      ('hackTeam', CampusSetting.digitalHub, 'prototype'),
      ('social', CampusSetting.clubroom, 'gameTable'),
      ('cultureBooth', CampusSetting.market, 'packBooth'),
      ('studyBuddy', CampusSetting.teamStudy, 'compare'),
      ('majorMixer', CampusSetting.atrium, 'present'),
    ]) {
      final t = dateMeet(source);
      expect(eventSetting(t), setting);
      expect(campusSceneSpec(t).activity.name, action);
    }

    CampusTask peerStudy(String tail, String metric) => CampusTask(
        'peerStudy:1:zhou:$tail', ('', ''), ('', ''), metric, 1, 0,
        sceneKey: 'peerStudy:$tail');
    final academic = peerStudy('academic', 'academic');
    expect(eventSetting(academic), CampusSetting.library);
    expect(campusSceneSpec(academic).activity.name, 'peerReview');
    final research = peerStudy('research', 'research');
    expect(eventSetting(research), CampusSetting.teamStudy);
    expect(campusSceneSpec(research).activity.name, 'compare');
  });

  test('summer placeholders and relocated events resolve to explicit spaces',
      () {
    CampusTask summer(String id, String? source) =>
        CampusTask(id, ('', ''), ('', ''), 'life', 1, 0, sceneSource: source);

    final srs = summer('srs', null);
    expect(eventSetting(srs), CampusSetting.posterHall);
    expect(campusSceneSpec(srs).activity.name, 'listen');

    final intern = summer('intern', null);
    expect(eventSetting(intern), CampusSetting.corporateOffice);
    expect(campusSceneSpec(intern).activity.name, 'write');

    final seats = summer('registration:seats', null);
    expect(eventSetting(seats), CampusSetting.atrium);
    expect(campusSceneSpec(seats).activity.name, 'meet');

    final personal = summer('personal', null);
    expect(eventSetting(personal), CampusSetting.dorm);
    expect(campusSceneSpec(personal).activity.name, 'sleep');

    final srsNpc = campusSceneNpc(null, srs);
    expect(srsNpc.faculty, isTrue, reason: 'srs 科研导师应在教授池');
    expect(srsNpc.ta, isFalse);
    for (final t in [intern, personal, seats]) {
      final npc = campusSceneNpc(null, t);
      expect(npc.faculty, isFalse, reason: '${t.id} 不应在教授池');
      expect(npc.ta, isFalse, reason: '${t.id} 不应在 TA 池');
    }

    final relocated = <(String, String?, CampusSetting, String)>[
      ('two_crushes_table', 'shareTable', CampusSetting.dining, 'eat'),
      ('canteenNight', 'shareTable', CampusSetting.dining, 'eat'),
    ];
    for (final (id, source, setting, action) in relocated) {
      final t = summer(id, source);
      expect(eventSetting(t), setting, reason: '$id 落点');
      expect(campusSceneSpec(t).activity.name, action, reason: '$id 动作');
      expect(eventSetting(t), isNot(CampusSetting.courtyard));
    }
  });

  test('five leftover extra events resolve to explicit peer-pool spaces', () {
    CampusTask extra(String id, String? source) =>
        CampusTask(id, ('', ''), ('', ''), 'life', 1, 0, sceneSource: source);

    final cases = <(String, String?, CampusSetting, String)>[
      ('hrc_reimbursement', 'data', CampusSetting.cubicles, 'write'),
      (
        'esports_boosting',
        'diceThesis',
        CampusSetting.dormGaming,
        'arcadePlay'
      ),
      ('food_vlog_ad', 'speakerQuestion', CampusSetting.bayBistro, 'record'),
      ('anonymous_treehole', 'speakerQuestion', CampusSetting.dining, 'phone'),
      ('local_model_todo', 'data', CampusSetting.digitalHub, 'compute'),
    ];
    for (final (id, source, setting, action) in cases) {
      final t = extra(id, source);
      expect(eventSetting(t), setting, reason: '$id 落点');
      expect(campusSceneSpec(t).activity.name, action, reason: '$id 动作');
      expect(eventSetting(t), isNot(CampusSetting.courtyard));
      final npc = campusSceneNpc(null, t);
      expect(npc.faculty, isFalse, reason: '$id 不应在教授池');
      expect(npc.ta, isFalse, reason: '$id 不应在 TA 池');
    }
  });
}
