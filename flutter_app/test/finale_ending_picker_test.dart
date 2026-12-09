import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

GameCatalog _emptyCatalog() => GameCatalog('{"courses":[]}', '[]');

Widget _wrap(Widget child) => MaterialApp(
      theme: appTheme,
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    );

void main() {
  test('selectableEndings preserves stable order across primary switches', () {
    final run = CampusRun(701)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = 360
      ..tech = 320
      ..social = 110
      ..memories.add('roguelike:lab')
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 3),
        'advent': IfRouteProgress(stage: 3),
      }
      ..enteredIfRouteIds = ['pride', 'advent']
      ..enteredIfRouteId = 'advent';

    final before = evaluateCompositeRoguelikeEnding(run);
    final initialOrder = before.selectableEndings.map((e) => e.id).toList();
    expect(
      initialOrder,
      containsAll(['advent', 'if_pride', 'this_war_of_mine', 'dream_within_dream']),
    );

    run.primaryEndingOverrideId = 'this_war_of_mine';
    final after = evaluateCompositeRoguelikeEnding(run);
    expect(after.primaryEnding.id, 'this_war_of_mine');
    expect(after.selectableEndings.map((e) => e.id).toList(), initialOrder);
  });

  testWidgets(
      'finale screen shows ending picker when multiple endings trigger and switches primary ending',
      (tester) async {
    final catalog = _emptyCatalog();
    final run = CampusRun(702)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = 360
      ..tech = 320
      ..social = 110
      ..memories.add('roguelike:lab')
      ..ifProgress = {
        'pride': IfRouteProgress(stage: 3),
        'advent': IfRouteProgress(stage: 3),
      }
      ..enteredIfRouteIds = ['pride', 'advent']
      ..enteredIfRouteId = 'advent';

    final actions = <(String, String)>[];
    await tester.pumpWidget(
      _wrap(
        CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          catalog: catalog,
          onAction: (_, {choice, settlement}) async => true,
          onHome: () {},
          onShopAction: (action, itemId) async {
            actions.add((action, itemId));
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('campus-finale-ending-picker')),
        findsOneWidget);
    expect(
      find.byKey(const ValueKey('campus-finale-ending-choice:advent')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('campus-finale-ending-choice:this_war_of_mine')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('campus-finale-ending-choice:this_war_of_mine')),
    );
    await tester.pumpAndSettle();

    expect(run.primaryEndingOverrideId, 'this_war_of_mine');
    expect(actions, [('roguelikeSelectPrimaryEnding', 'this_war_of_mine')]);
    expect(find.text('这是我的战争'), findsWidgets);
  });

  testWidgets('finale screen hides ending picker when only one ending triggers',
      (tester) async {
    final catalog = _emptyCatalog();
    final run = CampusRun(703)
      ..totalWeekPlayed = 24
      ..phase = CampusPhase.finale
      ..enrolledCourseIds = ['CS101']
      ..academic = 140
      ..tech = 80
      ..social = 80;

    await tester.pumpWidget(
      _wrap(
        CampusRoguelikeDashboard(
          run: run,
          appearance: const CampusAppearance(),
          catalog: catalog,
          onAction: (_, {choice, settlement}) async => true,
          onHome: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('campus-finale-ending-picker')),
        findsNothing);
  });
}
