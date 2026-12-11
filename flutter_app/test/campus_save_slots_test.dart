import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_save_slots_card.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

GameCatalog _emptyCatalog() => GameCatalog('{"courses":[]}', '[]');

void main() {
  testWidgets(
      'slot row actions keep their own slot and empty slots are lighter',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final save = GameSave()..campus = CampusRun.fresh(1, campaignWeeks: 7);
    save.syncActiveCampusSlot();
    save.campusSlots['slot_3'] = CampusRun.fresh(2, campaignWeeks: 24)
      ..phase = CampusPhase.finale;
    String? restarted;
    String? deleted;
    String? selected;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: Scaffold(
          body: CampusSaveSlotsCard(
        save: save,
        busy: false,
        onSelectSlot: (id) => selected = id,
        onRestartSlot: (id) => restarted = id,
        onDeleteSlot: (id) => deleted = id,
        onSaveAsNewSlot: (_) {},
      )),
    ));
    final full = find.byKey(const ValueKey('campus-save-slot-slot_3'));
    final empty = find.byKey(const ValueKey('campus-save-slot-slot_2'));
    Material tile(Finder row) => tester
        .widget(find.ancestor(of: row, matching: find.byType(Material)).first);
    expect(tile(empty).color!.computeLuminance(),
        greaterThan(tile(full).color!.computeLuminance()));
    final restart = find.byKey(const ValueKey('campus-restart-slot-slot_3'));
    final delete = find.byKey(const ValueKey('campus-delete-slot-slot_3'));
    expect(find.descendant(of: full, matching: restart), findsOneWidget);
    expect(tester.getCenter(restart).dx, lessThan(tester.getCenter(delete).dx));
    expect(
        find.byKey(const ValueKey('campus-restart-slot-slot_2')), findsNothing);
    expect(
        find.byKey(const ValueKey('campus-delete-slot-slot_2')), findsNothing);
    await tester.tap(restart);
    await tester.tap(delete);
    expect(restarted, 'slot_3');
    expect(deleted, 'slot_3');
    expect(selected, isNull);
    expect(find.text('Save slots (3)'), findsOneWidget);
    expect(find.text('New slot'), findsOneWidget);
    expect(find.text('Empty'), findsOneWidget);
    expect(find.textContaining('Week 1/7'), findsOneWidget);
    expect(find.textContaining('Finished'), findsOneWidget);
    final expandableBody =
        find.byKey(const ValueKey('campus-slot-number-slot_3'));
    await tester.tap(expandableBody);
    await tester.pump();
    expect(find.text('Duplicate save'), findsOneWidget);
    final summary = find.byKey(const ValueKey('campus-slot-summary-slot_3'));
    expect(
        find.descendant(
            of: summary, matching: find.byIcon(CampusStatMark.energy.icon)),
        findsOneWidget);
    expect(
      find.descendant(
        of: summary,
        matching: find.text('${save.campusSlots['slot_3']!.energy}'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('adding slots at the integer limit keeps temporary IDs unique',
      (tester) async {
    const lastSlot = 'slot_9223372036854775807';
    final save = GameSave()
      ..activeCampusSlot = lastSlot
      ..campus = CampusRun.fresh(306)
      ..campusSlotOrder = [lastSlot, 'slot_4'];
    save.syncActiveCampusSlot();
    final selected = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CampusSaveSlotsCard(
            save: save,
            busy: false,
            onSelectSlot: selected.add,
            onRestartSlot: (_) {},
            onDeleteSlot: (_) {},
          ),
        ),
      ),
    ));

    final addSlot = find.byKey(const ValueKey('campus-add-save-slot'));
    await tester.tap(addSlot);
    await tester.pump();
    expect(selected, ['slot_5']);
    await tester.tap(addSlot);
    await tester.pump();
    expect(selected, ['slot_5', 'slot_6']);
    for (final slot in selected) {
      expect(GameSave.isValidCampusSlotId(slot), isTrue);
      expect(find.byKey(ValueKey('campus-save-slot-$slot')), findsOneWidget);
    }
    expect(save.activeCampusSlot, lastSlot);
    expect(save.campusSlots.keys, [lastSlot]);
    expect(save.campusSlotOrder, [lastSlot, 'slot_4']);
  });

  test('multi-save slots isolate runs, switch cleanly, and support deletion',
      () {
    final engine = CampusEngine(_emptyCatalog(), 1000);
    final save = GameSave();

    engine.apply(save, {
      'action': 'start',
      'slotId': 'slot_1',
      'seed': 11,
      'campaignWeeks': 7,
      'studentName': 'Trial',
    });
    expect(save.activeCampusSlot, 'slot_1');
    expect(save.campus?.campaignWeeks, 7);
    expect(save.campusSlots.keys, {'slot_1'});

    engine.apply(save, {
      'action': 'start',
      'slotId': 'slot_2',
      'seed': 22,
      'campaignWeeks': 24,
      'studentName': 'FullRun',
    });
    expect(save.activeCampusSlot, 'slot_2');
    expect(save.campus?.campaignWeeks, 24);
    expect(save.campusSlots.keys, {'slot_1', 'slot_2'});

    engine.apply(save, {'action': 'selectSlot', 'slotId': 'slot_1'});
    expect(save.activeCampusSlot, 'slot_1');
    expect(save.campus?.seed, 11);

    final reloaded = GameSave.fromJson(save.toJson());
    expect(reloaded.activeCampusSlot, 'slot_1');
    expect(reloaded.campusSlots.keys, {'slot_1', 'slot_2'});
    expect(reloaded.campusSlots['slot_2']?.campaignWeeks, 24);

    engine.apply(reloaded, {'action': 'deleteSlot', 'slotId': 'slot_1'});
    expect(reloaded.campus, isNull);
    expect(reloaded.campusSlots.keys, {'slot_2'});

    engine.apply(reloaded, {'action': 'selectSlot', 'slotId': 'slot_2'});
    expect(reloaded.campus?.seed, 22);
  });
}
