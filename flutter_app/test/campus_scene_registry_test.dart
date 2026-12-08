import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_weekly_class.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

CampusTask _task(String id, {String source = 'friendPhoto'}) =>
    CampusTask(id, ('Event', '事件'), ('Details', '详情'), 'academic', 1, 0,
        sceneSource: source);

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
  testWidgets('all crush milestones draw their authored setting and partner',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final run = CampusRun.fresh(306);
    const settings = <String, List<CampusSetting>>{
      'crush_1': [CampusSetting.lake, CampusSetting.bayBalcony,
        CampusSetting.coveredWalk, CampusSetting.bayBalcony],
      'crush_2': [CampusSetting.cafe, CampusSetting.bayBikePath,
        CampusSetting.convenienceStore, CampusSetting.bayBalcony],
      'crush_3': [CampusSetting.coveredWalk, CampusSetting.seminarRoom,
        CampusSetting.treeAvenue, CampusSetting.readingSteps],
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
        await tester.pumpWidget(_shell(CampusLiveEventViewport(
          key: ValueKey(id),
          task: visual,
          appearance: const CampusAppearance(),
          npc: campusPersonStyle(run, contact.styleKey),
          spec: spec,
          reduced: true,
        ), reduced: true));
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
      expect(entry.value.setting, anyOf(
          CampusSetting.deliveryLocker, CampusSetting.trayReturn),
          reason: entry.key);
    }
    expect(campusSceneSpec(_task('arcadeSnake', source: 'takeout')).setting,
        CampusSetting.trayReturn);
    expect(campusSceneSpec(_task('noodlePickup', source: 'takeout')).activity,
        CampusSceneActivity.eat);
    expect(campusSceneSpec(_task('dateWalk')).setting,
        CampusSetting.academicWaterCourt);
    expect(campusSceneSpec(_task('earthDay', source: 'dateWalk')).setting,
        CampusSetting.garden);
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
    expect(campusSceneSpec(_task('sampleWithSource')),
        campusSceneRegistry['friendPhoto']);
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
          sceneSource: 'fair'),
      const CampusTask('classroom:CS101', ('', ''), ('', ''), 'academic', 1, 0,
          course: 'CS101'),
      for (var i = 0; i <= 5; i++)
        CampusTask(
            'outing:test:$i', const ('', ''), const ('', ''), 'social', 1, 0),
      const CampusTask(
          'facultyCustom:test', ('', ''), ('', ''), 'academic', 1, 0),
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
      classroomFaces.where((face) => face == CampusSpriteExpression.calm).length,
      greaterThan(48),
    );
    for (final start in [0, 32]) {
      expect(
        classroomFaces.skip(start).take(32)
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
    expect(campusSceneSpec(_task('peerMeal:1:zhou:mammamia')).setting,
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
    final task = CampusTask(session.dialogue.sceneId, session.title,
        ('', ''), 'academic', 1, 1, course: session.courseId);
    expect(campusSceneSpec(task).setting, CampusSetting.tieredHall);
    expect(
      campusSceneSpec(const CampusTask('weekly_class:MATH105:3', ('', ''),
              ('', ''), 'academic', 1, 1, course: 'MATH105'))
          .setting,
      CampusSetting.tieredHall,
    );
    final viewport = CampusLiveEventViewport(
      task: task,
      appearance: const CampusAppearance(),
      spec: campusWeeklyClassSceneSpec(session),
      npc: campusPersonStyle(run, 'professor:${session.professor.$2}'),
      reduced: true,
    );
    await tester.pumpWidget(_shell(viewport, reduced: true));
    expect(tester.takeException(), isNull);
  });

  test('reviewed dining, waterside and night scenes follow the opening copy', () {
    for (final (id, venue, lighting, solo) in [
      ('ev_dayuwan_new_spot', CampusSetting.bayBistro, CampusSceneLighting.evening, false),
      ('ev_canteen_gpa_anxiety', CampusSetting.dining, CampusSceneLighting.evening, false),
      ('canteen_last_dumplings', CampusSetting.dining, CampusSceneLighting.evening, false),
      ('canteen_microwave_rewind', CampusSetting.dining, CampusSceneLighting.midnight, true),
      ('dayuwan_evening_ride', CampusSetting.bayBikePath, CampusSceneLighting.evening, false),
      ('dayuwan_water_sample', CampusSetting.bayBalcony, CampusSceneLighting.evening, false),
      ('dayuwan_radio', CampusSetting.dorm, CampusSceneLighting.midnight, true),
      ('cat_on_keyboard', CampusSetting.convenienceStore, CampusSceneLighting.daylight, true),
    ]) {
      final event = campusExtraEventsById[id]!;
      final task = CampusTask(id, (event.titleEn, event.titleZh),
          (event.lineEn, event.lineZh), 'life', 1, 0, sceneSource: event.sceneSource);
      final spec = campusSceneSpec(task);
      expect(spec.setting, venue, reason: id);
      expect(spec.isSolo, solo, reason: id);
      expect(campusSceneLighting(task), lighting, reason: id);
    }
    expect(campusSceneSpec(_task('nationalDay')).setting, CampusSetting.bayBalcony);
    expect(campusSceneSpec(_task('nationalDay')).isSolo, isFalse);
    expect(campusSceneSpec(_task('outing:1:friendship:1')).setting,
        CampusSetting.bayBistro);
    expect(campusSceneLighting(_task('outing:1:friendship:1')),
        CampusSceneLighting.evening);
    expect(campusSceneSpec(_task('peerInvite:1:zhou:lake', source: 'lake')).setting,
        CampusSetting.bayBalcony);
    expect(campusSceneSpec(const CampusTask('dateMeet', ('', ''), ('', ''),
        'social', 1, 0)).setting, CampusSetting.lake);
    expect(campusSceneLighting(_task('paperSubmit')), CampusSceneLighting.midnight);
    expect(campusSceneLighting(_task('paperDecision')), CampusSceneLighting.morning);
    expect(campusSceneSpec(_task('paperSubmit')).lighting,
        CampusSceneLighting.midnight);
    expect(campusSceneSpec(_task('paperDecision')).lighting,
        CampusSceneLighting.morning);
  });

  test('research posters do not replace art and humanities exhibition boards', () {
    expect(campusUsesScientificPosters('srsPoster', null), isTrue);
    expect(campusUsesScientificPosters('conference', null), isTrue);
    expect(campusUsesScientificPosters('workshop/photo/posterHall/0', 'srsPoster'), isFalse);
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
      final rest = campusSceneTaskGesture(action, 0)!;
      final busy = campusSceneTaskGesture(action, .26)!;
      expect((busy.front - rest.front).distance, greaterThan(5),
          reason: action.name);
      expect(campusSceneTaskGesture(action, 1), rest, reason: action.name);
      expect(campusSceneTaskGesture(action, .26, partner: true), isNot(busy),
          reason: action.name);
    }
    expect(campusSceneTaskGesture(CampusSceneActivity.serveOden, .4), isNull);
  });

  testWidgets('the rendered phone action changes pixels below the face',
      (tester) async {
    const key = ValueKey('phone-body-capture');
    final scene = CampusEventScene(
      task: _task('ev_album_full'),
      title: 'Photo storage',
      reward: '',
      appearance: const CampusAppearance(),
      live: true,
      index: 0,
      total: 1,
      reduced: false,
      onEnd: () {},
      onSkip: () {},
    );
    Widget page(bool reduced) => _shell(
          Center(
              child: RepaintBoundary(
            key: key,
            child: SizedBox(width: 300, height: 128, child: scene),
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
  test('every R101 and current extra event has an exact visual contract', () {
    for (final event in [...campusR101Events, ...campusExtraEvents]) {
      final spec = campusSceneRegistry[event.id];
      expect(spec, isNotNull, reason: event.id);
      expect(
          campusSceneSpec(_task(event.id, source: 'diceThesis')), same(spec));
      expect(spec!.activity, isNot(CampusSceneActivity.idle), reason: event.id);
    }
    for (final (id, setting, activity) in [
      (
        'crisis_rainy_door',
        CampusSetting.coveredWalk,
        CampusSceneActivity.doorRain
      ),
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
      (
        'api_quota_midnight',
        CampusSetting.digitalHub,
        CampusSceneActivity.compute
      ),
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
    final run = CampusRun.fresh(91);
    final event = campusExtraEventsById['crisis_rainy_door']!;
    final contact = campusEventContact(run, event.dialogue);
    expect(contact?.id, 'study_partner');
  });

  test('cross-major friend invitations always resolve a paired classmate', () {
    final run = CampusRun.fresh(91);
    const expected = {
      'behavior_subject': ('Xiao Lin', '小林', 'peer:che'),
      'dayuwan_water_sample': ('Xiao Li', '小李', 'peer:he'),
      'curation_labels': ('Xiao Chen', '小陈', 'peer:yan'),
      'film_construction_audio': ('Xiao Wang', '小王', 'peer:maya'),
      'interactive_installation': ('Xiao Lin', '小林', 'peer:che'),
    };
    for (final entry in expected.entries) {
      final spec = campusSceneRegistry[entry.key]!;
      expect(spec.isSolo, isFalse, reason: entry.key);
      expect(spec.speaker, (entry.value.$1, entry.value.$2), reason: entry.key);
      final event = campusExtraEventsById[entry.key]!;
      final contact = campusEventContact(run, event.dialogue);
      expect(contact, isNotNull, reason: entry.key);
      expect(contact!.styleKey, entry.value.$3, reason: entry.key);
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
          reduced: false,
          onEnd: () {},
          onSkip: () {},
        );
    await tester
        .pumpWidget(_shell(scene('canteen_microwave_rewind'), reduced: true));
    expect(
        find.byKey(const ValueKey('campus-scene-cast-solo')), findsOneWidget);
    expect(find.bySemanticsLabel('Event'), findsOneWidget);
    await tester.pumpWidget(_shell(
        scene('showcase_topic_clash', actor: false),
        reduced: true));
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
          solo: solo,
          appearance: const CampusAppearance(),
          npc: style,
          index: 0,
          total: 0,
          reduced: true,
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
      'ev_dayuwan_new_spot',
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
          appearance: const CampusAppearance(),
          npc: style,
          resultExpression: result,
          index: 0,
          total: 0,
          reduced: live,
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

  testWidgets('the shared ambient actor ticks and respects reduced motion',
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
    await tester.pumpAndSettle();
    final still = painter();
    await tester.pump(const Duration(seconds: 15));
    expect(painter(), same(still));
    expect(tester.binding.transientCallbackCount, 0);
  });
  test('locked event-scene bindings stay aligned with event copy and cast', () {
    for (final (id, setting, activity, solo, lighting) in [
      ('dormMooncake', CampusSetting.dorm, CampusSceneActivity.mooncake, false, CampusSceneLighting.evening),
      ('thanksKitchen', CampusSetting.kitchen, CampusSceneActivity.prep, false, CampusSceneLighting.daylight),
      ('winterReturnDorm', CampusSetting.dorm, CampusSceneActivity.write, true, CampusSceneLighting.daylight),
      ('earthDay', CampusSetting.garden, CampusSceneActivity.find, false, CampusSceneLighting.daylight),
      ('mayDayTripScene', CampusSetting.campusGate, CampusSceneActivity.tour, false, CampusSceneLighting.daylight),
      ('nationalDayCampus', CampusSetting.readingWindows, CampusSceneActivity.write, true, CampusSceneLighting.daylight),
      ('kunquSinging', CampusSetting.theatre, CampusSceneActivity.perform, false, CampusSceneLighting.daylight),
      ('podcastLive', CampusSetting.mediaBooth, CampusSceneActivity.interview, false, CampusSceneLighting.daylight),
      ('gardenBenchWalk', CampusSetting.catLane, CampusSceneActivity.catMeet, true, CampusSceneLighting.daylight),
      ('cultureFestBooth', CampusSetting.market, CampusSceneActivity.booth, false, CampusSceneLighting.daylight),
      ('trackLaps', CampusSetting.track, CampusSceneActivity.jog, true, CampusSceneLighting.evening),
      ('nyuQiantan', CampusSetting.nyuQiantan, CampusSceneActivity.present, false, CampusSceneLighting.daylight),
      ('xjtluCup', CampusSetting.xjtluCentral, CampusSceneActivity.sportsWatch, false, CampusSceneLighting.daylight),
      ('wuhanVisit', CampusSetting.wuhanCherryLane, CampusSceneActivity.travelPhoto, false, CampusSceneLighting.daylight),
      ('used_monitor_meetup', CampusSetting.campusGate, CampusSceneActivity.meet, false, CampusSceneLighting.daylight),
      ('copy_mentor_schedule', CampusSetting.lecture, CampusSceneActivity.mentor, false, CampusSceneLighting.daylight),
      ('ev_presentation_2am', CampusSetting.dorm, CampusSceneActivity.write, true, CampusSceneLighting.midnight),
      ('anonymous_treehole', CampusSetting.dining, CampusSceneActivity.phone, true, CampusSceneLighting.daylight),
      ('encrypted_usb', CampusSetting.dorm, CampusSceneActivity.compute, true, CampusSceneLighting.daylight),
      ('familymart_oden_midnight', CampusSetting.convenienceStore, CampusSceneActivity.serveOden, false, CampusSceneLighting.evening),
      ('bio_culture_crash', CampusSetting.biologyLab, CampusSceneActivity.compute, false, CampusSceneLighting.daylight),
      ('bio_faint_band', CampusSetting.biologyLab, CampusSceneActivity.compute, false, CampusSceneLighting.daylight),
      ('econometrics_sign_flip', CampusSetting.readingWindows, CampusSceneActivity.compute, false, CampusSceneLighting.daylight),
      ('fieldwork_consent_rewrite', CampusSetting.readingWindows, CampusSceneActivity.write, false, CampusSceneLighting.daylight),
      ('finance_margin_call', CampusSetting.digitalHub, CampusSceneActivity.compute, false, CampusSceneLighting.daylight),
    ]) {
      final task = _task(id);
      final spec = campusSceneSpec(task);
      expect(spec.setting, setting, reason: '$id setting');
      expect(spec.activity, activity, reason: '$id activity');
      expect(spec.isSolo, solo, reason: '$id isSolo');
      expect(campusSceneLighting(task), lighting, reason: '$id lighting');
    }
    expect(campusSceneRegistry['workshop/code/computerClass/0']!.isSolo, isFalse);
    expect(campusSceneRegistry['copy_mentor_schedule']!.speaker, ('Guest speaker', '主讲人'));
    expect(campusSceneRegistry['mahjong_fourth_seat']!.act, EventAct.chat);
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
                  red > green * 1.25 &&
                  green > blue * 1.7) {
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
}
