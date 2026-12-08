import 'dart:io';
import 'dart:ui' as ui;

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_career_report.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_ending_export.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
  testWidgets('current run report uses real stats and omits unrecorded weeks',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const output = String.fromEnvironment('CAMPUS_REPORT_SCREENSHOT_PATH');
    if (output.isNotEmpty) {
      await tester.runAsync(() async {
        Future<void> load(String family, String path) async {
          final font = FontLoader(family)
            ..addFont(File(path).readAsBytes().then(ByteData.sublistView));
          await font.load();
        }
        await load('ReviewBody', const String.fromEnvironment('CAMPUS_REPORT_FONT'));
        await load('CampusTitle', 'assets/fonts/CampusTitle-Black.otf');
        await load('MaterialIcons', const String.fromEnvironment('CAMPUS_REPORT_ICONS'));
      });
    }
    final run = CampusRun.fresh(7, campaignWeeks: 7)
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['MATH105', 'CS101']
      ..completedCourseIds = {'MATH105', 'CS101'}
      ..academic = 123
      ..tech = 87
      ..social = 68
      ..money = 448
      ..energy = 26
      ..study = 4;
    run.counters
      ..studyActionCount = 11
      ..researchActionCount = 8
      ..campusLifeActionCount = 9
      ..randomEventHandledCount = 6;
    run.roguelikeCounters['performanceexceptional'] = 5;

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: boundaryKey,
      child: MaterialApp(
        locale: const Locale('zh'),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: output.isEmpty ? appTheme : appTheme.copyWith(
          textTheme: appTheme.textTheme.apply(fontFamily: 'ReviewBody'),
        ),
        builder: (context, inner) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: inner!,
        ),
        home: Scaffold(body: SingleChildScrollView(
          child: CampusCareerReport(run: run, catalog: _loadCatalog()),
        )),
      ),
    ));
    await tester.pumpAndSettle();
    final results = find.byKey(const ValueKey('campus-report-run-results'));
    final actions = find.byKey(const ValueKey('campus-report-run-activity'));
    Finder inside(Finder section, String value) =>
        find.descendant(of: section, matching: find.text(value));
    expect(inside(results, '技能'), findsOneWidget);
    expect(inside(results, '123'), findsOneWidget);
    expect(inside(results, '¥448'), findsOneWidget);
    expect(inside(results, CampusRoguelikeEngine.gpaForAcademic(123).toStringAsFixed(2)), findsOneWidget);
    expect(inside(results, '4'), findsNothing);
    expect(inside(actions, '科研行动'), findsOneWidget);
    expect(inside(actions, '11'), findsOneWidget);
    expect(inside(actions, '6'), findsOneWidget);
    expect(find.text('完整时间线'), findsNothing);
    expect(tester.takeException(), isNull);

    if (output.isNotEmpty) {
      final resultContext = tester.element(results);
      await Scrollable.ensureVisible(resultContext, alignment: .13);
      final position = Scrollable.of(resultContext).position;
      position.jumpTo((position.pixels - 22)
          .clamp(position.minScrollExtent, position.maxScrollExtent));
      await tester.pump();
      await tester.runAsync(() async {
        final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        try {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(output).writeAsBytes(png!.buffer.asUint8List());
        } finally {
          image.dispose();
        }
      });
    }
  });


  testWidgets('ending gallery inherits the page and uses tinted cards',
      (tester) async {
    await tester.pumpWidget(
      _wrapZh(CampusEndingGallery(run: _buildFullRun())),
    );
    final gallery = find.byKey(const ValueKey('ending-gallery'));
    expect(tester.widget(gallery), isA<Padding>());
    final cardFills = tester
        .widgetList<Container>(
          find.descendant(of: gallery, matching: find.byType(Container)),
        )
        .map((card) => card.decoration)
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.color);
    expect(cardFills, contains(const Color(0xffece7d9)));
    expect(cardFills, isNot(contains(const Color(0xfff6fbfc))));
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
    await tester.pumpAndSettle();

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
    final yTermOnlyBanner = tester.getTopLeft(find.text('本学期修读成绩（未记具体周）')).dy;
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
    expect(courseText.style?.fontFamily, 'CampusTitle');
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
      await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('男子大学生的日常'), findsWidgets);
    expect(find.text('科学、技术与健康的全球挑战'), findsWidgets);
    expect(find.text('伦理、公民身份与反思的人生'), findsWidgets);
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
      return true;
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
    await tester.pumpAndSettle();

    // Ensure zero interactive action buttons exist inside CampusCareerReport.
    final reportFinder = find.byType(CampusCareerReport);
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

    for (final icon in [Icons.photo_outlined, Icons.image_outlined]) {
      final count = images.length;
      final button = tester.widget<OutlinedButton>(find.ancestor(
        of: find.byIcon(icon),
        matching: find.byWidgetPredicate((widget) => widget is OutlinedButton),
      ));
      await tester.runAsync(() async {
        button.onPressed!();
        await tester.pump();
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
          expect(image.width, 640);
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
    expect(portraitPixels.first.toSet().length, greaterThan(24));
    expect(portraitPixels.last, portraitPixels.first);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
