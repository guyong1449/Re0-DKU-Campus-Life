import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_tree.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: appTheme,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: child,
      ),
    );

void main() {
  testWidgets('switches among all 15 majors from the player major',
      (tester) async {
    final majors =
        majorPacks.values.where((pack) => pack.id != 'undecided').toList();
    final run = CampusRun.fresh(52)..majorId = 'global_china';
    await tester.pumpWidget(_app(CampusTree(run: run)));
    await tester.pumpAndSettle();

    final selector = tester.widget<DropdownButton<String>>(
        find.byKey(const ValueKey('course-tree-major-selector')));
    expect(selector.value, run.majorId);
    expect(selector.items, hasLength(15));
    expect(find.text('跨专业探索'), findsOneWidget);

    for (final major in majors) {
      selector.onChanged!(major.id);
      await tester.pump();
      expect(
        find.byKey(ValueKey('course-node:${major.coreCourseIds.first}')),
        findsOneWidget,
        reason: major.id,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('has no history back and clearly distinguishes selected focus',
      (tester) async {
    final run = CampusRun.fresh(61)..majorId = 'global_china';
    await tester.pumpWidget(_app(CampusTree(
      run: run,
      startAt: 'GCHINA108',
      selectedCourseIds: const ['GCHINA108'],
      creditLimit: 10,
      onSelectionChanged: (_) {},
    )));
    await tester.pumpAndSettle();

    final selected = tester
        .widget<Material>(find.byKey(const ValueKey('course-node:GCHINA108')));
    final unselected = tester
        .widget<Material>(find.byKey(const ValueKey('course-node:ARHU101')));
    expect(selected.color, isNot(unselected.color));
    expect(selected.color!.computeLuminance(),
        lessThan(unselected.color!.computeLuminance() - .3));
    expect(
      (selected.shape! as RoundedRectangleBorder).side.width,
      3,
    );

    final nextNode = find.byKey(const ValueKey('course-node:GCHINA205'));
    tester
        .widget<InkWell>(
            find.descendant(of: nextNode, matching: find.byType(InkWell)))
        .onTap!();
    await tester.pump();
    expect(find.textContaining('Back to '), findsNothing);
    expect(find.textContaining('回到 '), findsNothing);
    expect(find.byIcon(Icons.undo_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adds an eligible course while exploring another major',
      (tester) async {
    final run = CampusRun.fresh(87)..majorId = 'global_china';
    var selected = <String>[];
    await tester.pumpWidget(_app(CampusTree(
      run: run,
      creditLimit: 10,
      onSelectionChanged: (courseIds) => selected = courseIds,
    )));
    await tester.pumpAndSettle();

    final selector = tester.widget<DropdownButton<String>>(
        find.byKey(const ValueKey('course-tree-major-selector')));
    selector.onChanged!('amcs');
    await tester.pump();
    final course = find.byKey(const ValueKey('course-node:CS101'));
    tester
        .widget<InkWell>(
            find.descendant(of: course, matching: find.byType(InkWell)))
        .onTap!();
    await tester.pump();

    final toggle = find.byKey(const ValueKey('course-tree-toggle-course'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();
    expect(selected, ['CS101']);
    expect(find.text('移出本期课表'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
