import 'dart:ui' as ui;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:dku_amcs_os_simulator/domain/engine/campus_expression.dart';
import 'dart:io';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_relationship_panel.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';

import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/language.dart';
import 'package:dku_amcs_os_simulator/ui/reference_content.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_desk_hero.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_scene_card.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void expectPortraitInRightCorner(WidgetTester tester) {
  final card = find.byType(CampusSceneCard);
  final figure =
      find.descendant(of: card, matching: find.byType(CampusPortrait));
  final frame = tester.getRect(find.descendant(
      of: card, matching: find.byKey(const ValueKey('campus-scene-header'))));
  final portrait = tester.getRect(figure);
  expect(portrait.height, greaterThan(98));
  expect(portrait.left, greaterThan(frame.center.dx));
  expect(portrait.bottom, closeTo(frame.bottom, 0.01));
}

Future<void> revealTimeline(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    scroll.position.jumpTo(scroll.position.minScrollExtent);
    await tester.pumpAndSettle();
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(target, 85);
    }
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
}

class _SceneController extends GameController {
  final calls = <Json>[];
  @override
  Future<bool> dispatch(GameAction action, [Json args = const {}]) async {
    calls.add(args);
    return true;
  }
}

void main() {
  testWidgets('campus status omits the route progress card and keeps the ending', (tester) async {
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
        home: Scaffold(body: SingleChildScrollView(
          child: CampusStatus(controller: controller, run: run, inline: true),
        )),
      ));
      await tester.pumpAndSettle();
      expect(find.text('我的路线进度'), findsNothing);
      expect(find.text('开局目标进度'), findsNothing);
      expect(find.text('六项数值均 ≥ 0'), findsNothing);
      expect(find.text('科研和恋爱可以一直保持为 0'), findsNothing);
      expect(find.text('阶段进度'), phase == CampusPhase.finale ? findsNothing : findsOneWidget);
      expect(find.text('完整时间线'), phase == CampusPhase.finale ? findsOneWidget : findsNothing);
      if (phase == CampusPhase.finale) {
        expect(find.text('该存档未包含按周记录的时间线。'), findsOneWidget);
        expect(find.byType(ExpansionTile), findsNothing);
      }
      expect(find.text('大学生的日常'),
          phase == CampusPhase.finale ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('the ending shows weekly milestones and summers in order without opening a panel', (tester) async {
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(controller.dispose);
    final run = CampusRun.fresh(42)..phase = CampusPhase.finale;
    for (final n in [8, 9, 20]) {
      run.careerWeeks[n] = CampusCareerWeek(round: n, actions: [], rest: 7, switches: 0);
    }
    run.careerWeeks[8] = CampusCareerWeek(round: 8, actions: [], rest: 7, switches: 0,
        eventId: 'skipped', eventEn: 'Declined invitation', eventZh: '已经婉拒的邀请', reply: 'skip');
    run.careerWeeks[20] = CampusCareerWeek(round: 20, actions: [], rest: 7, switches: 0,
        eventId: 'accepted', eventEn: 'Evening gig', eventZh: '今晚的演出', reply: 'take');
    run.careerWeeks[9]!.grades['CS306'] = 90;
    run.summerPaths[1] = (path: 'intern', showcase: true);
    await tester.pumpWidget(MaterialApp(locale:const Locale('zh'),
      supportedLocales: const [Locale('zh')], localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home:Scaffold(body:SingleChildScrollView(child:CampusStatus(controller:controller,run:run,inline:true)))));
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile), findsNothing);
    final recapTitle = find.text('回顾');
    final anecdote = find.textContaining('接下了「今晚的演出」', findRichText:true);
    expect(find.textContaining('周把空闲时间完整留给了休息'), findsOneWidget);
    expect(find.text('单科最高成绩'), findsOneWidget);
    expect(find.textContaining('接下了「已经婉拒的邀请」', findRichText:true), findsNothing);
    expect(tester.getTopLeft(recapTitle).dy, lessThan(tester.getTopLeft(anecdote).dy));
    expect(tester.getTopLeft(anecdote).dy, lessThan(tester.getTopLeft(find.text('完整时间线')).dy));
    final summer = find.text('大一暑假 · 2027');
    final grade = find.textContaining('COMPSCI 306 · 4 学分 · 结课考核');
    expect(tester.getTopLeft(find.text('第 08 周')).dy, lessThan(tester.getTopLeft(summer).dy));
    expect(tester.getTopLeft(summer).dy, lessThan(tester.getTopLeft(grade).dy));
    expect(tester.getTopLeft(grade).dy, lessThan(tester.getTopLeft(find.text('第 20 周')).dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('starting goal sets the recap focus even when the ending differs', (tester) async {
    final c=GameController()..catalog=GameCatalog(File('assets/curriculum.json').readAsStringSync(), File('assets/events.json').readAsStringSync());
    addTearDown(c.dispose);
    final r=CampusRun.fresh(21)..phase=CampusPhase.finale..goal='research'..researchTopic='湖水酸碱度';
    for (final goal in ['research','gpa','life','romance','balanced','open']) {
      r.goal=goal;
      await tester.pumpWidget(MaterialApp(locale:const Locale('zh'), supportedLocales:const [Locale('zh')],
        localizationsDelegates:GlobalMaterialLocalizations.delegates,
        home:Scaffold(body:SingleChildScrollView(child:CampusStatus(controller:c,run:r,inline:true)))));
      await tester.pumpAndSettle();
      final lead=switch(goal){'research'=>'亲手做一项研究','gpa'=>'稳住绩点','life'=>'课表之外','romance'=>'开局时想在校园里谈一场恋爱','balanced'=>'功课和课外生活',_=>'一周周的选择'};
      expect(find.textContaining(lead), findsOneWidget);
      expect(find.textContaining('我选的课题是「湖水酸碱度」'),goal=='research'?findsOneWidget:findsNothing);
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
  test('spring Wuhan visit uses Cherry Blossom Avenue and events play at 1.2x',
      () {
    for (final id in ['wuhanVisit']) {
      expect(eventSetting(campusVisits[id]!), CampusSetting.wuhanCherryLane);
    }
    expect(campusEventDuration(4400).inMicroseconds, 3666667);
    expect(campusEventDuration(550).inMicroseconds, 458333);
    for (final (visit, speed) in [(1, 1.0), (2, 1.0), (3, 1.5), (4, 1.5),
      (5, 2.0), (6, 3.0), (12, 3.0)]) {
      expect(campusEventDuration(4400, occurrence: visit).inMicroseconds,
          closeTo(campusEventDuration(4400).inMicroseconds / speed, 1));
    }
  });

  test('cast stays distinct across peers and instructors and survives reload',(){
    final run=CampusRun.fresh(417);
    final peerLooks=campusPeers.keys.map((id)=>campusPersonStyle(run,'peer:$id')).toSet();
    expect(peerLooks.length,campusPeers.length);
    expect(peerLooks.map((s)=>s.isWoman).toSet(),{true,false});
    final names=[for(var i=0;i<24;i++)run.instructor('COURSE$i').$2];
    final profs=names.map((n)=>campusPersonStyle(run,'professor:$n')).toSet();
    expect(profs.length,names.length);
    expect(profs.every((s)=>s.faculty),isTrue);
    expect(profs.map((s)=>s.isWoman).toSet(),{true,false});
    final copy=CampusRun.fromJson(run.toJson());
    for(final name in names){expect(campusPersonStyle(copy,'professor:$name'),campusPersonStyle(run,'professor:$name'));}
    const peerMeal=CampusTask('peerMeal:2:zhou:goobne',('',''),('',''),'life',1,1);
    expect(campusSceneNpc(run,peerMeal),campusPersonStyle(run,'peer:zhou'));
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
          expect([data.getUint8(p), data.getUint8(p + 1), data.getUint8(p + 2)],
              [221, 233, 215]);
        }
        image.dispose();
      });
      await tester.pumpAndSettle();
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
    expect(find.text('I like you too'), findsOneWidget);
    await tester.tap(find.text('I’d like to stay friends'));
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
        CampusSetting.hackathon);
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
        CampusSetting.lake);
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
      'chat animation adds a student whose card can schedule a specific dinner',
      (tester) async {
    final run = CampusRun(3)
      ..phase = CampusPhase.receipt
      ..courses = ['CS101']
      ..progress = {'CS101': 65}
      ..ledger = [('hackTeam', 'life', 6)];
    final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final controller = _SceneController()
      ..catalog = catalog
      ..save = (GameSave()..campus = run);
    addTearDown(controller.dispose);
    Widget week() => MaterialApp(
        theme: appTheme,
        home: Scaffold(
            body: CampusPage(
                controller: controller,
                run: run,
                onHome: () {})));
    await tester.pumpWidget(week());
    final chat = find.text('Chat and exchange contacts');
    await revealTimeline(tester, chat);
    await tester.tap(chat);
    await tester.pump();
    expect(
        tester.widget<CampusEventScene>(find.byType(CampusEventScene)).task.id,
        'peerChat');
    await tester.pumpAndSettle();
    final args = controller.calls.single;
    expect(args['action'], 'talkToStudent');
    GameEngine(catalog, 42).apply(controller.save!, GameAction.campus, args);
    final who = run.studentHistory.keys.single;
    run.phase = CampusPhase.plan;
    var opened = false;
    await tester.pumpWidget(MaterialApp(
        theme: appTheme,
        home: Scaffold(
            body: ListView(children: [
          CampusRelationshipPanel(
              controller: controller, run: run, onOpenWeek: () => opened = true)
        ]))));
    await tester.tap(find.byKey(ValueKey('peer:$who')));
    await tester.pumpAndSettle();
    final meal =
        campusPeerPlans(run).firstWhere((t) => t.id.endsWith(':goobne'));
    await tester.tap(find.text(meal.title.$1));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    expect(controller.requestedMeal, meal.id);
    await tester.pumpWidget(week());
    await tester.pumpAndSettle();
    final card = find.byKey(ValueKey('timeline:${meal.id}'));
    await revealTimeline(tester, card);
    final selected = tester.widgetList<Semantics>(
        find.descendant(of: card, matching: find.byType(Semantics)));
    expect(selected.any((s) => s.properties.selected == true), isTrue);
    expect(controller.requestedMeal, isNull);
    expect(tester.takeException(), isNull);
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
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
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

  testWidgets('weekly research setup takes free text and the chosen instructor',
      (tester) async {
    final run = CampusRun(4)
      ..phase = CampusPhase.plan
      ..courses = ['CS306', 'MATH202']
      ..progress = {'CS306': 65, 'MATH202': 70}
      ..memories = ['lab:contact'];
    final controller = _SceneController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync())
      ..save = (GameSave()..campus = run);
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
        theme: appTheme,
        home: Scaffold(
            body: CampusPage(
                controller: controller,
                run: run,
                onHome: () {}))));
    await tester.pumpAndSettle();
    final setup = find.text('Enter my research direction');
    await revealTimeline(tester, setup);
    await tester.tap(setup);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('research-topic')),
        'My own systems question');
    await tester.enterText(find.byType(TextFormField).last, 'Instructor X');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(controller.calls.single,
        containsPair('topic', 'My own systems question'));
    expect(controller.calls.single, containsPair('mentor', 'Instructor X'));
    expect(controller.calls.single, containsPair('course', 'CS306'));
  });

  for (final skip in [false, true]) {
    testWidgets(
        'selected events act in schedule order and commit once (skip=$skip)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = _SceneController()
        ..catalog = GameCatalog(
            File('assets/curriculum.json').readAsStringSync(),
            File('assets/events.json').readAsStringSync());
      addTearDown(controller.dispose);
      final run = CampusRun(43)
        ..session = 1
        ..week = 1
        ..phase = CampusPhase.plan
        ..courses = ['CS101', 'EAP101A'];
      expect(CampusEngine.hasInterruption(run), isFalse);
      await tester.pumpWidget(MaterialApp(
          theme: appTheme,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!),
          home: Scaffold(
              body: CampusPage(
                  controller: controller,
                  run: run,
                  onHome: () {}))));
      await tester.pumpAndSettle();
      const ids = ['course:CS101', 'pitch'];
      for (final id in ids) {
        final task =
            CampusEngine.tasks(run).singleWhere((task) => task.id == id);
        final title = find.text(
            task.course == null ? task.title.$1 : 'CS 101 · ${task.title.$1}');
        await revealTimeline(tester, title);
        await tester.tap(title);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Advance time'));
      await tester.pump();
      final order =
          CampusEngine.fitSelections(run, {for (final id in ids) id: 1})!
              .schedule
              .where(ids.contains)
              .toSet()
              .toList();
      expect(
          tester
              .widget<CampusEventScene>(find.byType(CampusEventScene))
              .task
              .id,
          order.first);
      expect(controller.calls, isEmpty);
      if (skip) {
        await tester.tap(find.byTooltip('Skip animations'));
        await tester.pumpAndSettle();
      } else {
        await tester.pump(campusEventDuration(2700));
        expect(find.byKey(const ValueKey('event-completion')), findsNothing);
        await tester.pump(campusEventDuration(800));
        expect(find.textContaining('✓ Handled'), findsOneWidget);
        final shot =
            tester.widget<CampusEventScene>(find.byType(CampusEventScene));
        final portrait = tester.widget<CampusPortrait>(find.descendant(
            of: find.byKey(const ValueKey('event-completion')),
            matching: find.byType(CampusPortrait)));
        expect(portrait.appearance, shot.appearance);
        expect(shot.scoreChange, shot.task.points);
        expect(
            portrait.expression,
            campusDeltaExpression({shot.task.metric: shot.task.points},
                fallback: campusActionExpression(shot.task.id, shot.task.metric,
                    character: shot.appearance.character)));
        await tester.pump(campusEventDuration(950));
        await tester.pump();
        expect(
            tester
                .widget<CampusEventScene>(find.byType(CampusEventScene))
                .task
                .id,
            order.last);
        await tester.pump(campusEventDuration(4450));
        await tester.pump();
        await tester.pump(campusEventDuration(310));
        await tester.pumpAndSettle();
      }
      expect(controller.calls.single['action'], 'run');
      expect(find.byKey(const ValueKey('event-option-0')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'rush secures multiple seats, rejects full seats, and lets an empty round retry',
      (tester) async {
    final selections = <Map<String, int>?>[];
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
                builder: (context) => TextButton(
                    onPressed: () async {
                      selections.add(await showDialog<Map<String, int>>(
                          context: context,
                          builder: (_) => const CampusSeatSprint(courses: [
                                ('CS101', 'CS 101'),
                                ('MATH105', 'MATH 105')
                              ], crowded: 'CS101')));
                    },
                    child: const Text('Register'))))));
    final start = find.byKey(const ValueKey('seat-start'));
    final math = find.byKey(const ValueKey('seat-grab-MATH105'));
    final cs = find.byKey(const ValueKey('seat-grab-CS101'));
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Try again'), findsOneWidget);
    expect(selections, isEmpty);
    await tester.tap(start);
    await tester.pump();
    expect(tester.widget<FilledButton>(cs).onPressed, isNull);
    await tester.tap(math);
    await tester.pump();
    expect(find.text('MATH 105 · Secured'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(cs);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('seat-choose')));
    await tester.pumpAndSettle();
    expect(selections.single, {'MATH105': 0, 'CS101': 3});
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('seat-priority-CS101')));
    await tester.tap(start);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const ValueKey('seat-choose')));
    await tester.pumpAndSettle();
    expect(selections.last, {'CS101': 3});
  });

  testWidgets('an event waits for its own two actions before settlement', (tester) async {
    for (final reduced in [false, true]) {
      for (final entry in campusInteractionSteps.entries) {
        var completed = 0;
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: CampusEventScene(
          key: ValueKey((entry.key, reduced)),
          task: CampusTask(entry.key, ('Task','行动'), ('',''), 'life', 1, 5),
          title: 'Event', reward: 'Handled', appearance: const CampusAppearance(),
          occurrence: 6,
          index: 0, total: 1, reduced: reduced, interactive: true,
          onEnd: () => completed++, onSkip: () => fail('Skipped an interaction'),
        ))));
        await tester.pumpAndSettle();
        expect(completed, 0);
        expect(find.byKey(const ValueKey('event-completion')), findsNothing);
        final stage = find.byKey(ValueKey((entry.key, 0))).last;
        expect(tester.getTopLeft(find.byKey(const ValueKey('event-option-0'))).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(stage).dy));
        for (final step in entry.value) {
          expect(find.text(step.$1.$1), findsOneWidget);
          await tester.tap(find.byKey(ValueKey('event-option-${1-step.$4}')));
          await tester.pumpAndSettle();
          expect(completed, 0);
          expect(find.text(step.$1.$1), findsOneWidget);
          await tester.tap(find.byKey(ValueKey('event-option-${step.$4}')));
          await tester.pumpAndSettle();
        }
        expect(completed, 1);
        expect(find.byKey(const ValueKey('event-completion')), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
      'the course tree follows prerequisites, co-requisites and unlocks',
      (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GameController();
    addTearDown(controller.dispose);
    controller.catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final run = CampusRun(43)
      ..session = 6
      ..track = 'cs'
      ..transcript = {
        'CCORE101': 90,
        'CCORE201': 90,
        'EAP101A': 90,
        'EAP101B': 90,
        'EAP102A': 90,
        'EAP102B': 90
      };
    Future<void> showPage(int revision) async {
      await tester.pumpWidget(MaterialApp(
          theme: appTheme,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!),
          home: Scaffold(
              body: CampusPage(
                  key: ValueKey(revision),
                  controller: controller,
                  run: run,
                  onHome: () {}))));
      await tester.pumpAndSettle();
    }

    await showPage(0);
    final browse = find.byKey(const ValueKey('browse-seats'));
    await tester.ensureVisible(browse);
    await tester.tap(browse);
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('course-search'));
    await tester.ensureVisible(search);
    await tester.enterText(search, 'cs413');
    await tester.pumpAndSettle();
    final cross = find.byKey(const ValueKey('seat-wish-MATH413'));
    await tester.ensureVisible(cross);
    expect(tester.widget<CheckboxListTile>(cross).onChanged, isNull);
    expect(find.text('Scientific Computing'), findsOneWidget);
    expect(find.textContaining('First: MATH 302'), findsOneWidget);
    expect(find.descendant(of: cross, matching: find.textContaining('Typical B+')),
        findsOneWidget);
    await tester.enterText(search, '');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Course tree'));
    await tester.tap(find.byTooltip('Course tree'));
    await tester.pumpAndSettle();
    final title = find.text('Course skill tree');
    final prerequisite = find.byKey(const ValueKey('course-node:CS201'));
    final companion = find.byKey(const ValueKey('course-node:CS205'));
    expect(title, findsOneWidget);
    expect(find.text('Pass CS 201 first'), findsOneWidget);
    expect(prerequisite, findsOneWidget);
    expect(companion, findsOneWidget);
    expect(find.byKey(const ValueKey('course-node:CS405')), findsOneWidget);
    await tester.ensureVisible(companion);
    await tester.tap(companion);
    await tester.pumpAndSettle();
    final back = find.text('Back to CS 306');
    expect(back, findsOneWidget);
    expect(find.byKey(const ValueKey('course-node:CS306')), findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(companion, findsOneWidget);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(title)).pop();
    await tester.pumpAndSettle();
    run.transcript['CS201'] = 85;
    await showPage(1);
    await tester.tap(browse);
    await tester.pumpAndSettle();
    final available = find.text('CS 306 · with CS 205');
    await tester.scrollUntilVisible(available, 100,
        scrollable: find.byType(Scrollable).first);
    expect(available, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('session grades show letters and marks at 360 dp', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(controller.dispose);
    final run = CampusRun.fresh(43)
      ..phase = CampusPhase.sessionEnd
      ..courses = ['MATH202', 'EAP101A']
      ..transcript = {'MATH202': 89, 'EAP101A': 92};

    for (final locale in const [Locale('en'), Locale('zh')]) {
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!),
        home: Scaffold(
            body: CampusPage(controller: controller, run: run, onHome: () {})),
      ));
      await tester.pumpAndSettle();
      expect(find.text('B+ · 89/100'), findsOneWidget);
      expect(find.text('A− · 92/100'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'timeline taps preview tradeoffs and refuse to drop selected work',
      (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(controller.dispose);
    final run = CampusRun(43)
      ..phase = CampusPhase.plan
      ..courses = ['CS101', 'EAP101A']
      ..requiredProgress = 0;
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!),
      home: Scaffold(
          body: CampusPage(
              controller: controller,
              run: run,
              onHome: () {})),
    ));
    await tester.pumpAndSettle();
    final list = find.byType(ListView);
    expect(tester.widget<ListView>(list).reverse, isTrue);
    final course = find.text('CS 101 · Optional practice');
    final activity = find.text('Board game night');
    final study = find.byKey(const ValueKey('vital:academic'));
    final tasks = CampusEngine.tasks(run);
    int preview(Map<String, int> picks) => CampusEngine.metricChanges(
        run,
        CampusEngine.outcome(run, tasks,
            CampusEngine.fitSelections(run, picks)!.schedule))['academic']!;
    Finder shown(int delta) => find.descendant(
        of: study, matching: find.text(delta > 0 ? '+$delta' : '$delta'));
    expect(shown(preview({})), findsOneWidget);
    expect(find.textContaining('8 / 8'), findsOneWidget);
    await revealTimeline(tester, course);
    await tester.tap(course);
    await tester.pumpAndSettle();
    expect(find.textContaining('7 / 8'), findsOneWidget);
    expect(shown(preview({'course:CS101': 1})), findsOneWidget);
    await revealTimeline(tester, activity);
    await tester.tap(activity);
    await tester.pumpAndSettle();
    expect(find.textContaining('Not enough time'), findsNothing);
    await revealTimeline(tester, course);
    await tester.tap(course);
    await tester.pumpAndSettle();
    expect(shown(preview({'social': 2})), findsOneWidget);
    expect(find.textContaining('6 / 8'), findsOneWidget);
    expect(find.text('Activity icons'), findsNothing);
    final dining = find.text('Eat at the dining hall');
    await revealTimeline(tester, dining);
    await tester.tap(dining);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.text('Salad bowl'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.textContaining('4 / 8'), findsOneWidget);
    expect(run.study, 65);
    expect(run.phase, CampusPhase.plan);
    expect(tester.takeException(), isNull);
  });

  testWidgets('passing a prerequisite animates the new routes', (tester) async {
    final controller = GameController()
      ..catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
    addTearDown(controller.dispose);
    final run = CampusRun(43)
      ..phase = CampusPhase.receipt
      ..session = 5
      ..week = 1
      ..track = 'cs'
      ..courses = ['CS201']
      ..progress = {'CS201': 84};
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      home: Scaffold(
          body: CampusPage(
              controller: controller,
              run: run,
              onHome: () {})),
    ));
    final next = tester.getRect(find.byKey(const ValueKey('recap-next')));
    final recap = tester.getRect(find.byType(CampusSceneCard));
    expect(next.width, lessThan(recap.width * .45));
    expect(next.height, greaterThanOrEqualTo(48));
    expect(next.center.dx, greaterThan(recap.center.dx));
    expect(find.text('New routes unlocked!'), findsOneWidget);
    expectPortraitInRightCorner(tester);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    await tester.tap(find.text('See new routes'));
    await tester.pumpAndSettle();
    expect(find.text('Course skill tree'), findsOneWidget);
    expect(find.byKey(const ValueKey('course-node:CS205')), findsOneWidget);
    expect(run.transcript, isEmpty);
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
        eventNotes[card.id]!
      ],
      for (final work in campusCoursework.values) ...[work.first.$1, work.second.$1, work.classroom.$1],
      for (final line in classroomLines.values) line.$1,
      ...faq.keys,
      ...faq.values,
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

  testWidgets('campus menu fits both languages at 360 dp and 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (locale, title) in const [
      (Locale('en'), 'DKU AMCS Life from Zero'),
      (Locale('zh'), '从零开始的 DKU AMCS 生活'),
    ]) {
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: appTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: const Scaffold(
            body:
                Padding(padding: EdgeInsets.all(16), child: CampusDeskHero())),
      ));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'new cover and interruption fit both languages at 360 dp and 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final engine = GameEngine(catalog, 43);
    final save = engine.apply(
        GameSave(), GameAction.campus, {'action': 'start', 'demo': true});
    final demo = save.campusDemo!;
    engine.apply(save, GameAction.campus, {
      'action': 'run',
      'demo': true,
      'strategy': demo.strategy.name,
      'draft': List.filled(3, 'course:${demo.courses.first}')
    });
    final controller = GameController()
      ..catalog = catalog
      ..save = save;
    addTearDown(controller.dispose);

    Widget app(Locale locale, Widget page) => MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('zh')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!),
          home: Scaffold(body: page),
        );
    for (final (locale, cover, choice) in const [
      (Locale('en'), 'DKU AMCS Life from Zero', 'Stay and run the full lab'),
      (Locale('zh'), '从零开始的 DKU AMCS 生活', '留下来跑完实验'),
    ]) {
      await tester.pumpWidget(app(
          locale,
          CampusHome(
              controller: controller,
              sessionAction: const SizedBox.shrink(),
              onPlay: (_) {},
              onLegacy: () {})));
      await tester.pumpAndSettle();
      expect(find.text(cover), findsOneWidget);
      expect(find.text(locale.languageCode == 'zh' ? '开始大一生活' : 'Start freshman year'), findsOneWidget);
      expect(find.byIcon(Icons.confirmation_number_outlined), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(
          locale,
          CampusPage(
              controller: controller,
              run: demo,
              onHome: () {})));
      await tester.pumpAndSettle();
      await revealTimeline(tester, find.text(choice));
      expect(find.byKey(const ValueKey('timeline-event-sample')), findsNothing);
      final advance = locale.languageCode == 'zh' ? '推进到结算' : 'Finish the week';
      expect(find.text(advance).hitTestable(), findsOneWidget);
      await revealTimeline(tester, find.byType(CampusSceneCard));
      expectPortraitInRightCorner(tester);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'the newest surprise is at the bottom with the existing selected course',
      (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final run = CampusRun(43)
      ..phase = CampusPhase.message
      ..courses = ['CS101']
      ..schedule = [
        'course:CS101',
        'course:CS101',
        'course:CS101',
        'rest',
        'rest',
        'rest',
        'rest',
        'rest'
      ]
      ..messageId = 'washerUnion'
      ..messageAp = 2;
    final controller = GameController()..catalog = catalog;
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      home: Scaffold(
          body: CampusPage(
        controller: controller,
        run: run,
        onHome: () {},
      )),
    ));
    await tester.pumpAndSettle();
    final incoming = find.byKey(const ValueKey('timeline:washerUnion'));
    expect(incoming, findsOneWidget);
    expect(find.byKey(const ValueKey('timeline:course:CS101')), findsNothing);
    expect(find.textContaining('6 / 8'), findsOneWidget);
    await revealTimeline(tester, find.byType(CampusSceneCard));
    expect(find.byType(CampusPortrait), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('optional metrics fit both languages at 360 dp and 1.3x',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final catalog = GameCatalog(
        File('assets/curriculum.json').readAsStringSync(),
        File('assets/events.json').readAsStringSync());
    final run = CampusRun(43)
      ..session = 2
      ..week = 0
      ..phase = CampusPhase.message
      ..courses = ['CS201', 'MATH202']
      ..schedule = [
        'course:CS201',
        'course:CS201',
        'course:CS201',
        'switch:course:MATH202',
        'course:MATH202',
        'course:MATH202',
        'rest',
        'rest'
      ]
      ..memories = ['sample']
      ..messageId = 'data'
      ..messageAp = 1;
    final controller = GameController()
      ..catalog = catalog
      ..save = (GameSave()..campus = run);
    addTearDown(controller.dispose);

    for (final locale in const [Locale('en'), Locale('zh')]) {
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(locale),
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: appTheme,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!),
        home: Scaffold(
            body: CampusPage(
                controller: controller,
                run: run,
                onHome: () {})),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('vital:romance')), findsOneWidget);
      expect(find.byKey(const ValueKey('sample-boost-banner')), findsNothing);
      expect(find.byKey(const ValueKey('vital:sanity')), findsOneWidget);
      await revealTimeline(tester, find.byType(CampusSceneCard));
      expect(find.byKey(const ValueKey('wata-face:m16:f')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'freshman setup previews a character and clothes before a new run',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = GameController()..save = GameSave();
    addTearDown(controller.dispose);
    final started = <CampusStart?>[];
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!),
      home: Scaffold(
          body: CampusHome(
        controller: controller,
        sessionAction: const SizedBox.shrink(),
        onPlay: started.add,
        onLegacy: () {},
      )),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start freshman year'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('campus-student-name')), '林小满');
    for (final label in ['Woman', 'they/them']) {
      final chip = find.widgetWithText(ChoiceChip, label);
      await Scrollable.ensureVisible(tester.element(chip), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(chip.hitTestable());
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Expressions (8)'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wardrobe-frame:a')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('wardrobe-frame:g')));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('wardrobe-page'))),
        const Size(360, 640));
    final preview = find.descendant(
      of: find.byKey(const ValueKey('wardrobe-preview')),
      matching: find.byKey(const ValueKey('wata-face:f03:g')),
    );
    expect((tester.widget<Image>(preview).image as AssetImage).assetName,
        'assets/ui/wataokiba/f03-g.png');
    expect(started, isEmpty);
    await tester.ensureVisible(find.text('Start campus life'));
    await tester.tap(find.text('Start campus life'));
    await tester.pumpAndSettle();
    expect(started.single!.goal, 'open');
    expect(started.single!.studentName, '林小满');
    expect(started.single!.gender,'woman');
    expect(started.single!.pronouns,'they');
    expect(started.single!.appearance.portraitLook, CampusPortraitLook.f03);
    expect(started.single!.appearance.portraitFrame, CampusPortraitFrame.g);
    expect(tester.takeException(), isNull);
  });
}
