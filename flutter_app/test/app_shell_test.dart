import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/main.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_home_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app exposes only the campus home and four-tab play shell',
      (tester) async {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final run = CampusRun.fresh(73, campaignWeeks: 7)
      ..studentName = 'Ruo'
      ..majorId = 'amcs'
      ..sessionIndex = 3
      ..totalWeekPlayed = 4
      ..energy = 18
      ..enrolledCourseIds = ['MATH105', 'CS101'];
    final save = GameSave()
      ..language = 'zh'
      ..seenAiNotice = true
      ..campus = run;
    final controller = GameController()
      ..catalog = catalog
      ..save = save;
    addTearDown(controller.dispose);

    await tester.pumpWidget(DkuAmcsApp(controller: controller));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const ValueKey('campus-language-toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('campus-mode-selector')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final profile = find.byKey(const ValueKey('campus-home-character-profile'));
    expect(profile, findsOneWidget);
    final portrait =
        find.descendant(of: profile, matching: find.byType(CampusHalfPortrait));
    final name = find.descendant(of: profile, matching: find.text('Ruo'));
    expect(portrait, findsOneWidget);
    expect(
        tester.getCenter(portrait).dx, greaterThan(tester.getCenter(name).dx));
    expect(find.descendant(of: profile, matching: find.text('应用数学与计算科学')),
        findsNothing);
    for (final text in [
      'Ruo',
      '大一 · 春季 · S3',
      '第 4 周 · GPA —',
      '在读课程 · 8 学分'
    ]) {
      expect(find.descendant(of: profile, matching: find.text(text)),
          findsOneWidget);
    }

    for (final oldLabel in ['学期模拟', '状态面板', '本机档案', '校园记录']) {
      expect(find.text(oldLabel), findsNothing);
    }

    await tester.tap(find.byKey(const ValueKey('campus-home-primary')));
    await tester.pumpAndSettle();

    final navigation = find.byKey(const ValueKey('campus-play-navigation'));
    expect(navigation, findsOneWidget);
    expect(
      find.descendant(
        of: navigation,
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );
    for (final label in ['校园', '课表', '小卖部', '收藏']) {
      expect(find.text(label), findsOneWidget);
    }
    for (final oldLabel in [
      'Life 60',
      'Study 60',
      'Sanity 60',
      'No starting goal',
      'How scores affect the route',
      'Milestones',
      'Campus friends',
    ]) {
      expect(find.text(oldLabel), findsNothing);
    }

    await tester.tap(find.text('课表'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('session-course-selection')), findsOneWidget);
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 1);
    await tester.tap(find.text('校园'));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 0);

    expect(find.byKey(const ValueKey('campus-home-action')), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('campus-mode-selector')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
