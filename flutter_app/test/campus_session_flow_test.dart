import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_session.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_home_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _SprintController extends GameController {
  _SprintController(this.engine) {
    catalog = engine.catalog;
    save = GameSave();
  }

  final GameEngine engine;

  @override
  Future<bool> dispatch(GameAction action, [Json args = const {}]) async {
    if (busy) return false;
    busy = true;
    notifyListeners();
    try {
      save = GameSave.fromJson(
        engine.apply(GameSave.fromJson(save!.toJson()), action, args).toJson(),
      );
      return true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

class _SprintHarness extends StatefulWidget {
  const _SprintHarness(this.controller);

  final _SprintController controller;

  @override
  State<_SprintHarness> createState() => _SprintHarnessState();
}

class _SprintHarnessState extends State<_SprintHarness> {
  var _playing = false;

  @override
  Widget build(BuildContext context) {
    if (_playing) {
      return CampusPage(
        controller: widget.controller,
        run: widget.controller.save!.campus!,
        onHome: () => setState(() => _playing = false),
      );
    }
    return CampusHome(
      controller: widget.controller,
      onPlay: (_) => setState(() => _playing = true),
    );
  }
}

void main() {
  final catalog = GameCatalog(
    File('assets/curriculum.json').readAsStringSync(),
    File('assets/events.json').readAsStringSync(),
  );
  final engine = GameEngine(catalog, 1729);

  Widget app(String language, Widget home) => MaterialApp(
        theme: appTheme,
        locale: Locale(language),
        supportedLocales: const [Locale('en'), Locale('zh')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: child!,
        ),
        home: Scaffold(body: home),
      );

  void narrow(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    if (target.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
    }
    await tester.tap(target.hitTestable());
    await tester.pumpAndSettle();
  }

  Future<void> startSprint(WidgetTester tester, String language) async {
    await tap(tester, find.byKey(const ValueKey('campus-home-primary')));
    await tap(tester, find.byKey(const ValueKey('campus-ai-notice-confirm')));
    await tap(tester, find.byKey(const ValueKey('onboarding-next-0')));
    await tap(tester, find.byKey(const ValueKey('onboarding-next-1')));
    await tap(tester, find.byKey(const ValueKey('onboarding-next-2')));
    await tap(tester, find.byKey(const ValueKey('onboarding-next-3')));
    final hints = find.byKey(const ValueKey('campus-ending-hints-on'));
    if (hints.evaluate().isNotEmpty) await tap(tester, hints);
  }

  for (final language in ['en', 'zh']) {
    testWidgets(
        '7-week home entry opens daily dashboard with four tabs ($language)',
        (tester) async {
      narrow(tester);
      final controller = _SprintController(engine);
      addTearDown(controller.dispose);
      await tester.pumpWidget(app(language, _SprintHarness(controller)));

      expect(
        find.text(language == 'zh' ? '7 周快局' : '7-Week Sprint'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('campus-home-character-profile')),
          findsNothing);
      expect(tester.takeException(), isNull);
      await startSprint(tester, language);

      final run = controller.save!.campus!;
      expect(run.campaignWeeks, 7);
      expect(controller.save!.campusSession, isNull);
      expect(
          find.byKey(const ValueKey('roguelike-double-hud')), findsOneWidget);
      expect(
          find.byKey(const ValueKey('campus-play-navigation')), findsOneWidget);
      expect(find.text(language == 'zh' ? '校园' : 'Campus'), findsOneWidget);
      expect(find.text(language == 'zh' ? '小卖部' : 'Shop'), findsOneWidget);
      expect(find.text(language == 'zh' ? '收藏' : 'Collection'), findsOneWidget);
      expect(find.text(language == 'zh' ? '课表' : 'Courses'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('campus-play-navigation')),
          matching: find.byType(NavigationDestination),
        ),
        findsNWidgets(4),
      );
      expect(find.byKey(const ValueKey('campus-avatar-status-summary')),
          findsOneWidget);
      expect(find.byType(CampusHalfPortrait), findsOneWidget);
      expect(find.byKey(const ValueKey('campus-equipped-items')), findsNothing);
      expect(find.text(language == 'zh' ? '第 1 周' : 'Week 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('weekly-action-slot-0')), findsNothing);
      expect(find.textContaining('W1/7'), findsNothing);
      expect(find.byKey(const ValueKey('session-primary')), findsNothing);
      expect(find.byKey(const ValueKey('session-add-study')), findsNothing);
      expect(find.text('Preview next-session focus'), findsNothing);
      expect(find.text('预览换季重心'), findsNothing);
      expect(tester.takeException(), isNull);

      final hud = find.byKey(const ValueKey('roguelike-double-hud'));
      for (final fill in [
        academicMist,
        professionalMist,
        socialClayMist,
        if (find.byKey(const ValueKey('campus-energy-bar')).evaluate().isEmpty)
          energyMist
      ]) {
        final chip = find.descendant(
          of: hud,
          matching: find.byWidgetPredicate((widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == fill),
        );
        expect(chip, findsOneWidget);
        final contrast = (fill.computeLuminance() + .05) /
            (gameInk.computeLuminance() + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
      expect(energyMist, isNot(academicMist));
      final energyBar = find.byKey(const ValueKey('campus-energy-bar'));
      if (energyBar.evaluate().isNotEmpty) {
        expect(tester.widget<LinearProgressIndicator>(energyBar).color, energyMint);
      }

      final labels = language == 'zh'
          ? ['校园', '课表', '小卖部', '收藏']
          : ['Campus', 'Courses', 'Shop', 'Collection'];
      for (final label in labels) {
        final bounds = tester.getRect(find.text(label));
        expect(bounds.left, greaterThanOrEqualTo(0));
        expect(bounds.right, lessThanOrEqualTo(360));
        final paragraph =
            tester.renderObject(find.text(label)) as RenderParagraph;
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      await tap(tester, find.text(labels[1]));
      final courses = find.byKey(const ValueKey('session-course-selection'));
      expect(courses, findsOneWidget);
      if (language == 'en') {
        final han = RegExp(r'[㐀-鿿]');
        final texts = find.descendant(of: courses, matching: find.byType(Text));
        for (final element in texts.evaluate()) {
          final text = element.widget as Text;
          expect(text.data ?? text.textSpan?.toPlainText() ?? '',
              isNot(matches(han)));
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('24-week campaign keeps the same four persistent tabs',
      (tester) async {
    narrow(tester);
    final controller = _SprintController(engine);
    addTearDown(controller.dispose);
    controller.save!.campus = CampusRun.fresh(41, campaignWeeks: 24)
      ..majorId = 'amcs'
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    await tester.pumpWidget(app(
      'zh',
      CampusPage(
        controller: controller,
        run: controller.save!.campus!,
        onHome: () {},
      ),
    ));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const ValueKey('campus-play-navigation')), findsOneWidget);
    for (final label in ['校园', '小卖部', '收藏']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('课表'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('campus-play-navigation')),
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );
    expect(find.byKey(const ValueKey('campus-avatar-status-summary')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('campus-equipped-items')), findsNothing);
    expect(find.text('第 1 周'), findsOneWidget);
  });

  testWidgets('AI notice is persisted after the first play attempt',
      (tester) async {
    final controller = _SprintController(engine);
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(
      'zh',
      CampusHome(controller: controller, onPlay: (_) {}),
    ));

    await tap(tester, find.byKey(const ValueKey('campus-home-primary')));
    expect(find.byKey(const ValueKey('campus-ai-collaboration-notice')),
        findsOneWidget);
    expect(find.text('本作完全由AI协作制作，内含大量AI素材，请勿抱有过高期待。'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('campus-ai-notice-confirm')));
    expect(controller.save!.seenAiNotice, isTrue);
    await tap(tester, find.byType(BackButton));

    await tester.pumpWidget(app(
      'zh',
      CampusHome(controller: controller, onPlay: (_) {}),
    ));
    await tap(tester, find.byKey(const ValueKey('campus-home-primary')));
    expect(find.byKey(const ValueKey('campus-ai-collaboration-notice')),
        findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  });

  for (final language in ['en', 'zh']) {
    testWidgets('week 7 slot 6 renders the regular ending ($language)',
        (tester) async {
      final controller = _SprintController(engine);
      addTearDown(controller.dispose);
      final run = CampusRun.fresh(42, campaignWeeks: 7)
        ..majorId = 'amcs'
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..weekInSession = 7
        ..totalWeekPlayed = 7;
      run.roguelikeCounters['actionSlot'] =
          CampusRoguelikeEngine.actionSlotsPerWeek;
      controller.save!.campus = run;

      expect(
        await controller.dispatch(
          GameAction.campus,
          const {'action': 'roguelikeAction', 'taskId': 'rest'},
        ),
        isTrue,
      );
      expect(controller.save!.campus!.phase, CampusPhase.finale);
      expect(controller.save!.campus!.totalWeekPlayed, 7);
      expect(controller.save!.campus!.roguelikeCounters['campaignComplete'], 1);

      await tester.pumpWidget(app(
        language,
        CampusPage(
          controller: controller,
          run: controller.save!.campus!,
          onHome: () {},
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mini-shop-grid')), findsOneWidget);
      Navigator.of(tester.element(find.byKey(const ValueKey('mini-shop-grid'))))
          .pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('roguelike-double-hud')), findsNothing);
      expect(
        find.text(language == 'zh' ? '回到校园书桌' : 'Back to campus desk'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('ending-gallery')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test(
      'legacy campusSession JSON still loads while old CampusRun defaults to 24',
      () {
    final legacySave = GameSave().toJson()
      ..['campusSession'] = CampusSession(id: 11, seed: 29).toJson();
    final restoredSave = GameSave.fromJson(legacySave);
    expect(restoredSave.campusSession, isNotNull);
    expect(restoredSave.campus, isNull);

    final legacyRun = CampusRun.fresh(7).toJson()..remove('campaignWeeks');
    expect(CampusRun.fromJson(legacyRun).campaignWeeks, 24);
    final sprint = CampusRun.fresh(8, campaignWeeks: 7);
    expect(CampusRun.fromJson(sprint.toJson()).campaignWeeks, 7);
  });
}
