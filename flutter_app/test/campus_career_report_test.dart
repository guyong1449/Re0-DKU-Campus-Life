import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_batch_export.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_export.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

GameCatalog _loadCatalog() => GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );

Widget _wrapZh(Widget child, {double textScale = 1.0}) => MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

CampusRun _buildFullRun() {
  final run = CampusRun.fresh(42)
    ..studentName = '林知远'
    ..gender = 'man'
    ..goal = 'gpa'
    ..track = 'cs'
    ..targetCourse = 'CS306'
    ..phase = CampusPhase.finale
    ..session = 9
    ..week = 1
    ..study = 95
    ..research = 10
    ..life = 12
    ..pe = 6
    ..memories = [
      'summerFestival:1',
      'keepsake:posterBlank',
      'keepsake:micEncore',
    ]
    ..transcript = {
      'CS101': 92,
      'WRIT': 88,
      'CCORE101': 90,
      'ELECTIVE': 93,
      'CCORE201': 91,
      'CS306': 96,
      'CCORE202': 89,
    };

  run.summerPaths[1] = (path: 'intern', showcase: true);
  run.summerPaths[2] = (path: 'srs', showcase: true);

  run.professorEncounters['3/profCoffee'] = ('陈明远', '陈明远');
  run.studentHistory['che'] = [
    const CampusRelationshipEpisode(
      id: 'meet:3:hackTeam',
      bond: CampusBond.club,
      contact: ('Che', '阿澈'),
      title: ('Join a HackDKU team', '和同学组队参加 HackDKU'),
      message: ('Hi', '你好'),
      action: ('Say hello', '聊两句'),
      success: ('Added', '加了微信'),
      affinity: 1,
    ),
  ];

  run.careerWeeks[2] = CampusCareerWeek(
    round: 2,
    rest: 2,
    switches: 1,
    actions: [
      (
        id: 'course:CS101',
        en: 'Optional practice',
        zh: '课后加练',
        metric: 'academic',
        slots: 2,
      ),
      (
        id: 'halloween',
        en: 'Try the Halloween haunted house',
        zh: '万圣夜一起逛鬼屋',
        metric: 'life',
        slots: 1,
      ),
      (
        id: 'nationalDay',
        en: 'National Day outing',
        zh: '国庆出游',
        metric: 'life',
        slots: 1,
      ),
    ],
  )..grades = {'CS101': 92, 'WRIT': 88};

  run.careerWeeks[3] = CampusCareerWeek(
    round: 3,
    rest: 1,
    switches: 0,
    eventId: 'profCoffee',
    eventEn: 'Office hours over coffee',
    eventZh: '和教授喝杯咖啡',
    reply: 'take',
    actions: [
      (
        id: 'profCoffee',
        en: 'Office hours over coffee',
        zh: '和教授喝杯咖啡',
        metric: 'life',
        slots: 2,
      ),
      (
        id: 'hackTeam',
        en: 'Join a HackDKU team',
        zh: '和同学组队参加 HackDKU',
        metric: 'life',
        slots: 2,
      ),
    ],
  );

  run.careerWeeks[4] = CampusCareerWeek(
    round: 4,
    rest: 1,
    switches: 0,
    eventId: 'posterBlank',
    eventEn: 'Only the QR code printed',
    eventZh: '海报只印出了二维码',
    reply: 'take',
    actions: [
      (
        id: 'posterBlank',
        en: 'Only the QR code printed',
        zh: '海报只印出了二维码',
        metric: 'research',
        slots: 2,
      ),
    ],
  )..grades = {'CCORE101': 90};

  run.careerWeeks[8] = CampusCareerWeek(
    round: 8,
    rest: 2,
    switches: 0,
    actions: const [],
  )..grades = {'ELECTIVE': 81};

  // CCORE201 is studied in round 9 (Year 2 Fall) with no weekly grade entry:
  // should appear in Year 2 Fall as term-only without fabricating a week.
  run.careerWeeks[9] = CampusCareerWeek(
    round: 9,
    rest: 1,
    switches: 0,
    actions: [
      (
        id: 'course:CCORE201',
        en: 'Optional practice',
        zh: '课后加练',
        metric: 'academic',
        slots: 2,
      ),
    ],
  );

  run.careerWeeks[11] = CampusCareerWeek(
    round: 11,
    rest: 2,
    switches: 0,
    actions: [
      (
        id: 'micEncore',
        en: 'Music Night',
        zh: 'Open Mic 音乐夜',
        metric: 'life',
        slots: 1,
      ),
    ],
  )
    ..interactionId = 'micEncore'
    ..interactionScore = 3;

  run.careerWeeks[14] = CampusCareerWeek(
    round: 14,
    rest: 1,
    switches: 1,
    actions: [
      (
        id: 'course:CS306',
        en: 'Midterm preparation',
        zh: '期中备考',
        metric: 'academic',
        slots: 3,
      ),
    ],
  )..grades = {'CS306': 96};

  run.careerWeeks[16] = CampusCareerWeek(
    round: 16,
    rest: 2,
    switches: 0,
    actions: const [],
  )..grades = {'ELECTIVE': 93};

  run.careerWeeks[20] = CampusCareerWeek(
    round: 20,
    rest: 2,
    switches: 0,
    actions: [
      (
        id: 'course:CCORE202',
        en: 'Optional practice',
        zh: '课后加练',
        metric: 'academic',
        slots: 2,
      ),
    ],
  )..grades = {'CCORE202': 89};

  return run;
}

void main() {
  testWidgets('final settlement fills the existing academic record',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(7, campaignWeeks: 7)
      ..totalWeekPlayed = 7
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..academic = 123;
    run.roguelikeCounters['classThisWeek'] = 1;

    final settlement = CampusWeekSettlement.settle(run, exhausted: false);
    expect(settlement.campaignComplete, isTrue);
    expect(run.phase, CampusPhase.finale);
    expect(run.completedCourseIds, containsAll(run.enrolledCourseIds));
    expect(run.transcript, isEmpty);
    final ending = evaluateRoguelikeEnding(run);

    await tester.pumpWidget(_wrapZh(
      CampusCareerReport(run: run, catalog: _loadCatalog()),
      textScale: 1.3,
    ));
    await tester.pump(const Duration(milliseconds: 600));

    final academic =
        find.byKey(const ValueKey('campus-report-academic-record'));
    Finder inRecord(String value) =>
        find.descendant(of: academic, matching: find.text(value));
    expect(find.text(ending.titleZh), findsWidgets);
    expect(inRecord('${run.academic}'), findsOneWidget);
    expect(inRecord('${run.tech}'), findsOneWidget);
    expect(inRecord('${run.social}'), findsOneWidget);
    expect(
      find.descendant(
        of: academic,
        matching: find.textContaining(
          '已修 ${run.completedCourseIds.length} 门',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('完整时间线'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'interleaves courses and events chronologically with no collapsed sections',
      (tester) async {
    final catalog = _loadCatalog();
    final run = _buildFullRun();
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapZh(CampusCareerReport(
      run: run,
      catalog: catalog,
      keepsakes: const [('One honest chart', '重印的海报')],
    )));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.text('这是我的战争'), findsWidgets);
    expect(tester.getTopLeft(find.text('10月1日')).dy,
        lessThan(tester.getTopLeft(find.text('10月31日')).dy));

    // Verify chronological vertical ordering across terms, courses and summers.
    final yTerm1 = tester.getTopLeft(find.text('大一上学期')).dy;
    final yCs101Grade = tester.getTopLeft(find.text('A− · 92 分')).dy;
    final yEventWeek3 = tester.getTopLeft(find.text('和教授喝杯咖啡')).dy;
    final yTerm1Summary = tester.getTopLeft(find.text('大一上学期小结')).dy;
    final yTerm2 = tester.getTopLeft(find.text('大一下学期')).dy;
    final yElectiveFirst = tester.getTopLeft(find.text('B− · 81 分')).dy;
    final ySummer1 = tester.getTopLeft(find.text('大一暑假 · 2027')).dy;
    final yTerm3 = tester.getTopLeft(find.text('大二上学期')).dy;
    final yTermOnlyBanner = tester.getTopLeft(find.text('本学期成绩')).dy;
    final yTerm4 = tester.getTopLeft(find.text('大二下学期')).dy;
    final yElectiveSecond = tester.getTopLeft(find.text('A · 93 分')).dy;
    final ySummer2 = tester.getTopLeft(find.text('大二暑假 · 2028')).dy;
    final yTerm5 = tester.getTopLeft(find.text('大三上学期')).dy;

    expect(yTerm1, lessThan(yCs101Grade));
    expect(yCs101Grade, lessThan(yEventWeek3));
    expect(yEventWeek3, lessThan(yTerm1Summary));
    expect(yTerm1Summary, lessThan(yTerm2));
    expect(yTerm2, lessThan(yElectiveFirst));
    expect(yElectiveFirst, lessThan(ySummer1));
    expect(ySummer1, lessThan(yTerm3));
    expect(yTerm3, lessThan(yTermOnlyBanner));
    expect(yTermOnlyBanner, lessThan(yTerm4));
    expect(yTerm4, lessThan(yElectiveSecond));
    expect(yElectiveSecond, lessThan(ySummer2));
    expect(ySummer2, lessThan(yTerm5));

    // Confirm repeated event in week 3 (profCoffee) is not duplicated.
    expect(find.text('和教授喝杯咖啡'), findsOneWidget);

    // Confirm CampusTitle font is applied to ending title and course titles.
    final endingText = tester.widget<Text>(find.text('这是我的战争').first);
    expect(endingText.style?.fontFamily, 'CampusTitle');
    expect(endingText.style?.fontWeight, FontWeight.w900);
    final courseText = tester.widget<Text>(find.text('世界中的中国').first);
    expect(courseText.style?.fontFamily, 'Noto Serif SC');
  });

  testWidgets('preserves all five endings and balanced gender titles',
      (tester) async {
    final catalog = _loadCatalog();
    final cases = <(CampusRun Function(), String)>[
      (
        () => CampusRun.fresh(1)
          ..phase = CampusPhase.finale
          ..study = 95,
        '这是我的战争',
      ),
      (
        () => CampusRun.fresh(2)
          ..phase = CampusPhase.finale
          ..research = 30,
        '我很好奇',
      ),
      (
        () => CampusRun.fresh(3)
          ..phase = CampusPhase.finale
          ..life = 30,
        '青春',
      ),
      (
        () {
          final r = CampusRun.fresh(4)..phase = CampusPhase.finale;
          r.relationships.affinity[CampusBond.romance] = 8;
          return r;
        },
        '月色真美',
      ),
      (
        () => CampusRun.fresh(5)
          ..phase = CampusPhase.finale
          ..gender = 'man',
        '男子大学生的日常',
      ),
      (
        () => CampusRun.fresh(6)
          ..phase = CampusPhase.finale
          ..gender = 'woman',
        '女子大学生的日常',
      ),
      (
        () => CampusRun.fresh(7)
          ..phase = CampusPhase.finale
          ..gender = 'unspecified',
        '大学生的日常',
      ),
    ];

    for (final (makeRun, expectedTitle) in cases) {
      await tester.pumpWidget(_wrapZh(CampusCareerReport(
        run: makeRun(),
        catalog: catalog,
      )));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(expectedTitle), findsWidgets);
    }
  });

  testWidgets(
      'supports legacy saves without careerWeeks and does not fabricate dates',
      (tester) async {
    final catalog = _loadCatalog();
    final legacy = CampusRun(99)
      ..phase = CampusPhase.finale
      ..goal = 'open'
      ..gender = 'woman'
      ..transcript = {
        'CS101': 88,
        'CCORE201': 91,
      };
    legacy.professorEncounters['legacy/profCoffee'] = ('陈明远', '陈明远');

    final cardEnd = GlobalKey();
    await tester.pumpWidget(_wrapZh(CampusCareerReport(
      run: legacy,
      catalog: catalog,
      cardEndKey: cardEnd,
    )));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('女子大学生的日常'), findsWidgets);
    expect(find.text('科学、技术与健康的全球挑战'), findsWidgets);
    expect(find.text('B+ · 88 分'), findsOneWidget);
    expect(find.text('大一上学期'), findsNothing);
    expect(cardEnd.currentContext, isNotNull);
  });

  testWidgets('renders cleanly on narrow phone width with 1.5x text scaling',
      (tester) async {
    final catalog = _loadCatalog();
    final run = _buildFullRun()
      ..study = 70
      ..research = 10
      ..life = 10
      ..gender = 'man';

    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapZh(
      CampusCareerReport(
        run: run,
        catalog: catalog,
        keepsakes: const [
          ('One honest chart', '重印的海报'),
          ('Final game-night scorecard', '最后一局的计分纸'),
        ],
      ),
      textScale: 1.5,
    ));
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(find.text('男子大学生的日常'), findsWidgets);
    expect(find.text('科学、技术与健康的全球挑战'), findsWidgets);
    expect(find.text('伦理、公民身份与反思的人生'), findsWidgets);
  });

  testWidgets('leaving the report cancels capture before opening the picker',
      (tester) async {
    final controller = CampusEndingExportController();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var pickerCalls = 0;
    messenger.setMockMethodCallHandler(campusEndingExportChannel, (_) async {
      pickerCalls++;
      return true;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(campusEndingExportChannel, null));
    await tester.pumpWidget(_wrapZh(CampusEndingExportView(
      title: 'Ending',
      controller: controller,
      builder: (cardEnd) => SizedBox(key: cardEnd, height: 100),
    )));

    final pending = controller.exportCard();
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    await pending;

    expect(pickerCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('batch export saves PNGs from the offscreen ending reports',
      (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final images = <Uint8List>[];
    messenger.setMockMethodCallHandler(campusEndingExportChannel, (call) async {
      expect(call.method, 'savePngBatch');
      final args = call.arguments as Map;
      for (final file in args['files'] as List) {
        images.add(File((file as Map)['path'] as String).readAsBytesSync());
      }
      return images.length;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(campusEndingExportChannel, null));
    final run = CampusRun.fresh(42);
    final catalog = _loadCatalog();
    await tester.pumpWidget(_wrapZh(Builder(
      builder: (context) => TextButton(
        onPressed: () => showCampusEndingBatchExportDialog(
          context,
          run: run,
          catalog: catalog,
          appearance: const CampusAppearance(),
          unlockedEndingIds: const {'this_war_of_mine', 'dream_within_dream'},
        ),
        child: const Text('Open export'),
      ),
    )));
    await tester.tap(find.text('Open export'));
    await tester.pumpAndSettle();
    final confirm = find.byKey(const ValueKey('batch-export-confirm'));
    await tester.runAsync(() async {
      await tester.tap(confirm);
      final until = DateTime.now().add(const Duration(seconds: 15));
      while (images.length < 2 && DateTime.now().isBefore(until)) {
        await tester.pump(const Duration(milliseconds: 16));
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(images, hasLength(2));
      for (final png in images) {
        final codec = await ui.instantiateImageCodec(png);
        final image = (await codec.getNextFrame()).image;
        try {
          expect(image.width, 780);
          expect(image.height, greaterThan(200));
        } finally {
          image.dispose();
          codec.dispose();
        }
      }
    });
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'exports both summary card and full report without action buttons inside',
      (tester) async {
    const channel = MethodChannel('edu.dku.cs306/ending-export');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final images = <Uint8List>[];
    final names = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments as Map;
      names.add(args['name'] as String);
      images.add(File(args['path'] as String).readAsBytesSync());
      // Cancel the card picker. The subsequent full export must still work.
      return names.length == 2;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final catalog = _loadCatalog();
    final run = _buildFullRun();
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapZh(CampusEndingExportView(
      title: '这是我的战争',
      builder: (cardEnd) => CampusCareerReport(
        run: run,
        catalog: catalog,
        cardEndKey: cardEnd,
      ),
    )));
    await tester.pump(const Duration(milliseconds: 600));

    // Ensure zero interactive action buttons exist inside CampusCareerReport.
    final reportFinder = find.byType(CampusCareerReport);
    final reportState = tester.state(reportFinder);
    final captureLayer = find.byType(CampusEndingExportBoundary);
    expect(captureLayer, findsNothing);
    final portrait = tester.getRect(find.byType(CampusPortrait).first).shift(
          -tester.getTopLeft(reportFinder),
        );

    expect(
      find.descendant(of: reportFinder, matching: find.byType(OutlinedButton)),
      findsNothing,
    );
    expect(
      find.descendant(of: reportFinder, matching: find.byType(FilledButton)),
      findsNothing,
    );
    expect(
      find.descendant(of: reportFinder, matching: find.byType(TextButton)),
      findsNothing,
    );

    for (final (icon, type) in [
      (Icons.style_outlined, FilledButton),
      (Icons.image_outlined, OutlinedButton),
    ]) {
      final count = images.length;
      final button = tester.widget<ButtonStyleButton>(find.ancestor(
        of: find.byIcon(icon),
        matching: find.byWidgetPredicate(
          (widget) => type == FilledButton
              ? widget is FilledButton
              : widget is OutlinedButton,
        ),
      ));
      await tester.runAsync(() async {
        button.onPressed!();
        await tester.pump();
        expect(captureLayer, findsOneWidget);
        expect(tester.state(reportFinder), same(reportState));
        final until = DateTime.now().add(const Duration(seconds: 15));
        while (images.length == count && DateTime.now().isBefore(until)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
        expect(images.length, count + 1);
        await tester.binding.endOfFrame
            .timeout(const Duration(milliseconds: 10), onTimeout: () {});
      });
      await tester.pump();
      expect(captureLayer, findsNothing);
      expect(tester.state(reportFinder), same(reportState));
    }

    expect(names, ['这是我的战争-卡片.png', '这是我的战争-长图.png']);
    final heights = <int>[];
    final portraitPixels = <List<int>>[];
    await tester.runAsync(() async {
      for (final png in images) {
        final codec = await ui.instantiateImageCodec(png);
        final frame = await codec.getNextFrame();
        final image = frame.image;
        try {
          expect(image.width, 637);
          heights.add(image.height);
          final pixels = (await image.toByteData())!;
          portraitPixels.add([
            for (var y = (2 * portrait.top).ceil();
                y < (2 * portrait.bottom).floor();
                y += 7)
              for (var x = (2 * portrait.left).ceil();
                  x < (2 * portrait.right).floor();
                  x += 7)
                pixels.getUint32(4 * (y * image.width + x)),
          ]);
        } finally {
          image.dispose();
          codec.dispose();
        }
      }
    });
    expect(heights[0], greaterThan(200));
    expect(heights[1], greaterThan(heights[0]));
    for (final pixels in portraitPixels) {
      expect(pixels.toSet().length, greaterThan(24));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'export hides ending gallery, preserves live ending scene viewport, and uses top-right radial glow',
      (tester) async {
    final catalog = _loadCatalog();
    final run = _buildFullRun()
      ..enrolledCourseIds = ['CS101', 'CS306']
      ..completedCourseIds = {'CS101', 'CS306'};
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Widget buildHarness(bool exporting) => _wrapZh(
          CampusExportScope(
            exporting: exporting,
            child: CampusCareerReport(
              run: run,
              catalog: catalog,
              previewEndingId: 'if_pride',
            ),
          ),
        );

    await tester.pumpWidget(buildHarness(false));
    await tester.pump(const Duration(milliseconds: 400));

    expect(
        find.byKey(const ValueKey('report-section-gallery')), findsOneWidget);
    expect(find.byType(CampusLiveEventViewport), findsOneWidget);

    final timeBar = tester.widget<SizedBox>(
      find.byKey(const ValueKey('career-report-time-color-bar')),
    );
    expect(timeBar.height, 4.5);

    final coverBox =
        tester.widgetList<DecoratedBox>(find.byType(DecoratedBox)).where(
              (box) =>
                  box.decoration is BoxDecoration &&
                  (box.decoration as BoxDecoration).gradient is RadialGradient,
            );
    expect(coverBox.length, greaterThanOrEqualTo(1));
    final radial = (coverBox.first.decoration as BoxDecoration).gradient!
        as RadialGradient;
    expect(radial.center, Alignment.topRight);

    await tester.pumpWidget(buildHarness(true));
    await tester.pump();

    expect(find.byKey(const ValueKey('report-section-gallery')), findsNothing);
    final viewport = tester
        .widget<CampusLiveEventViewport>(find.byType(CampusLiveEventViewport));
    expect(viewport.active, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
