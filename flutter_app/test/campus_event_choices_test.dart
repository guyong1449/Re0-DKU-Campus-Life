import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_pages.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_network_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      locale: const Locale('en'),
      home: child,
    );

void main() {
  testWidgets('one tap opens homework with exact cost and usable healing item',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final run = CampusRun.fresh(14)
      ..enrolledCourseIds = ['MATH105']
      ..majorId = 'amcs'
      ..energy = 46
      ..currentSeasonPlan = 'take_rest'
      ..consumables['energy_drink'] = 1;
    final charge = CampusRoguelikeEngine.actionEnergyCost(run, 'class');
    var commits = 0;
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (id) async {
        CampusRoguelikeEngine.performAction(run, id);
        commits++;
        return true;
      },
    )));
    expect(find.text('Extra homework and practice problems.'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('weekly-action-card-class')));
    await tester.pumpAndSettle();

    expect(
        find.byKey(const ValueKey('campus-action-event-picker')), findsNothing);
    expect(find.text('Extra homework and practice problems.'), findsOneWidget);
    expect(find.text('Do the extra practice problems'), findsOneWidget);
    expect(find.text('−$charge Energy'), findsWidgets);
    expect(run.sceneSeenCount('gcc'), 0);
    await tester
        .tap(find.byKey(const ValueKey('campus-event-use-energy_drink')));
    await tester.pumpAndSettle();
    expect(run.consumables.containsKey('energy_drink'), isFalse);
    expect(run.energy, 71);
    expect(commits, 0);
    final dialogue = tester
        .widget<CampusDialogueOverlay>(find.byType(CampusDialogueOverlay));
    final before = run.energy;
    await dialogue.onChoice(dialogue.scene.choices.first, null);
    await tester.pump();
    expect(commits, 1);
    expect(run.energy, before - charge);
    expect(run.sceneSeenCount('gcc'), 1);
    expect(find.byKey(const ValueKey('campus-met-classmate')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('dinner choices show the actual adjusted bill, not raw IDs',
      (tester) async {
    final run = CampusRun.fresh(85)
      ..energy = 80
      ..enrolledCourseIds = ['MATH105']
      ..majorId = 'amcs'
      ..scheduledRandomEventWeek = 1
      ..scheduledRandomEventIds = ['ev_dayuwan_new_spot'];
    await tester.pumpWidget(_app(CampusRoguelikeDashboard(
      run: run,
      appearance: const CampusAppearance(),
      onHome: () {},
      onAction: (_) async => true,
    )));
    final bill = ItemModifierPipeline.forRun(run).socialCost(
      baseCost: 80,
      traitId: run.traitId,
      currentSeasonPlan: run.currentSeasonPlan,
    );
    await tester.tap(find.text('A new restaurant in Dayuwan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('−¥$bill'), findsOneWidget);
    expect(find.textContaining('ev_dayuwan_new_spot'), findsNothing);
  });

  testWidgets('saved counts and affinity are available by tapping a classmate',
      (tester) async {
    CampusRelationshipEpisode entry(String kind, int points) =>
        CampusRelationshipEpisode(
          id: 'encounter:$kind',
          bond: CampusBond.friendship,
          contact: const ('Che', '阿澈'),
          title: const ('By the lake', '在湖边'),
          message: const ('Dinner is over', '吃完饭了'),
          action: const ('Ask them out', '约下周见面'),
          success: const ('We talked', '聊了会儿'),
          affinity: points,
          romanticOutcome: kind,
        );
    final run = CampusRun.fresh(15)
      ..studentHistory['che'] = [entry('date', 2), entry('rejection', -1)];
    final restored = CampusRun.fromJson(run.toJson());
    await tester.pumpWidget(_app(Scaffold(
      body: CampusNetworkSheet(run: restored),
    )));
    await tester.tap(find.text('Che'));
    await tester.pumpAndSettle();
    expect(find.text('Affinity 1'), findsOneWidget);
    expect(find.text('Dates 1'), findsOneWidget);
    expect(find.text('Rejected 1'), findsOneWidget);
    expect(find.textContaining('Lv'), findsNothing);
  });
}
