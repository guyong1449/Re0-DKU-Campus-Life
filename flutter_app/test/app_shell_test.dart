import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/main.dart';
import 'package:dku_amcs_os_simulator/ui/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app exposes only the campus home and three-tab play shell',
      (tester) async {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final run = CampusRun.fresh(73, campaignWeeks: 7)
      ..majorId = 'amcs'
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
      findsNWidgets(3),
    );
    for (final label in ['校园', '小卖部', '收藏']) {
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

    await tester.tap(find.byKey(const ValueKey('campus-home-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('campus-mode-selector')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
