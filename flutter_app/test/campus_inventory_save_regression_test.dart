import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_action_coordinator.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/workers/scheduler_isolate.dart';
import 'package:dku_amcs_os_simulator/workers/storage_isolate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const drink = 'energy_drink';
  const equipment = 'ai_membership';
  const legacyEquipment = 'ai_coding_assistant';
  const startingMoney = 500;
  late GameCatalog catalog;

  setUpAll(() {
    catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
  });

  Future<GameSave> apply(GameSave save, String action, String itemId) async {
    final result = await SchedulerWorker.execute(
      catalog,
      save,
      GameAction.campus,
      {'action': action, 'itemId': itemId},
      1001,
    );
    return result.save;
  }

  Future<GameSave> importSchema3(
    CampusRun run,
    void Function(Json) updateCampus,
  ) {
    final payload = (GameSave()..campus = run).toJson()
      ..remove('campusSlots')
      ..['memory'] = 0
      ..['run'] = null;
    updateCampus(payload['campus'] as Json);
    return StorageWorker.readBackup(utf8.encode(jsonEncode({
      'schemaVersion': 3,
      'payload': payload,
    })));
  }

  test('import drops nonpositive consumables and allows buying them', () async {
    final run = CampusRun.fresh(42)
      ..money = startingMoney
      ..weeklyShopOfferIds = [drink]
      ..consumables = {drink: -2, 'hand_warmer_pack': 0, 'blind_box_figure': 1}
      ..roguelikeCounters = {'testCounter': -3};
    final backup = await StorageWorker.exportBackup(GameSave()..campus = run);
    final imported = await StorageWorker.readBackup(backup);
    expect(imported.campus!.consumables, {'blind_box_figure': 1});
    expect(imported.campus!.roguelikeCounters['testCounter'], -3);

    final purchased = await apply(imported, 'roguelikePurchase', drink);
    expect(purchased.campus!.consumables[drink], 1);
    final used = await apply(purchased, 'roguelikeUseItem', drink);
    expect(used.campus!.consumables, {'blind_box_figure': 1});
  });

  test('stock at the integer limit rejects purchase and grants', () async {
    const maxCount = 0x7fffffffffffffff;
    final run = CampusRun.fresh(42)
      ..money = startingMoney
      ..weeklyShopOfferIds = [drink]
      ..consumables = {drink: maxCount}
      ..roguelikeCounters = {'lockedShopOffer:$drink': 1};
    final backup = await StorageWorker.exportBackup(GameSave()..campus = run);
    final imported = (await StorageWorker.readBackup(backup)).campus!;
    expect(CampusShopEngine.purchase(imported, drink), isFalse);
    expect(CampusShopEngine.grantItem(imported, drink), isFalse);
    expect(imported.money, startingMoney);
    expect(imported.consumables, {drink: maxCount});
    expect(imported.roguelikeCounters, {'lockedShopOffer:$drink': 1});

    imported.consumables[drink] = -2;
    expect(CampusShopEngine.grantItem(imported, drink), isTrue);
    expect(imported.consumables[drink], 1);
  });

  test('legacy equipped items are owned and equip is idempotent', () async {
    final run = CampusRun.fresh(42)
      ..money = startingMoney
      ..weeklyShopOfferIds = [equipment]
      ..roguelikeCounters = {'equipmentEquipCount': 4};
    final imported = await importSchema3(run, (campus) {
      campus
        ..remove('ownedItemIds')
        ..['equippedItemIds'] = [
          'retired_item',
          drink,
          equipment,
          equipment,
          'literature_manager',
          'noise_cancelling_headphones',
          'retro_ccd_camera',
        ];
    });
    expect(imported.campus!.ownedItemIds, [
      equipment,
      'literature_manager',
      'noise_cancelling_headphones',
    ]);
    expect(CampusShopEngine.purchase(imported.campus!, equipment), isFalse);
    expect(imported.campus!.money, startingMoney);

    final equipped = await apply(imported, 'roguelikeEquip', equipment);
    expect(equipped.campus!.roguelikeCounters['equipmentEquipCount'], 4);
    final removed = await apply(equipped, 'roguelikeUnequip', equipment);
    final reequipped = await apply(removed, 'roguelikeEquip', equipment);
    expect(reequipped.campus!.roguelikeCounters['equipmentEquipCount'], 5);
  });

  for (final alsoOwnsMembership in [false, true]) {
    test(
        'older AI equipment retains its effect with current ID present: '
        '$alsoOwnsMembership', () async {
      const otherEquipment = 'literature_manager';
      final save = await importSchema3(CampusRun.fresh(42), (campus) {
        campus['ownedItemIds'] = [
          legacyEquipment,
          otherEquipment,
          if (alsoOwnsMembership) equipment,
        ];
        campus['equippedItemIds'] = [
          legacyEquipment,
          if (alsoOwnsMembership) equipment,
          otherEquipment,
        ];
      });
      final run = save.campus!;
      expect(run.ownedItemIds, [equipment, otherEquipment]);
      expect(run.equippedItemIds, [equipment, otherEquipment]);
      final modifiers = ItemModifierPipeline.forRun(run);
      expect(
          modifiers.items.map((item) => item.id), [equipment, otherEquipment]);
      expect(modifiers.statMultiplier('tech'), closeTo(1.28, 0.001));
    });
  }

  test('older purchased AI equipment stays owned without equipping it',
      () async {
    final save = await importSchema3(CampusRun.fresh(42), (campus) {
      campus['ownedItemIds'] = [legacyEquipment];
    });
    expect(save.campus!.ownedItemIds, [equipment]);
    expect(save.campus!.equippedItemIds, isEmpty);
  });

  test('older paid shop lock follows the offer without granting it', () async {
    final save = await importSchema3(CampusRun.fresh(42), (campus) {
      campus['weeklyShopOfferIds'] = [drink, legacyEquipment, equipment];
      campus['roguelikeCounters'] = {'lockedShopOffer:$legacyEquipment': 1};
      campus['lastDailyDropItemId'] = legacyEquipment;
      campus['lastSurpriseDropItemId'] = legacyEquipment;
    });
    final run = save.campus!;
    expect(run.weeklyShopOfferIds, [drink, equipment]);
    expect(
      CampusShopEngine.offersForWeek(run).map((item) => item.id),
      [drink, equipment],
    );
    expect(CampusShopEngine.lockedOfferIds(run), [equipment]);
    expect(run.ownedItemIds, isEmpty);
    expect(run.equippedItemIds, isEmpty);
    expect(run.lastDailyDropItemId, legacyEquipment);
    expect(run.lastSurpriseDropItemId, legacyEquipment);
  });

  for (final stock in [0, 0x7fffffffffffffff]) {
    test('FamilyMart drink choice with stock $stock', () async {
      final story = campusExtraEventsById['familymart_oden_midnight']!;
      final initial = CampusRun.fresh(42)
        ..enrolledCourseIds = ['MATH105', 'CS101']
        ..energy = 90
        ..money = startingMoney
        ..consumables = {drink: stock};
      final backup = await StorageWorker.exportBackup(
        GameSave()..campus = initial,
      );
      final save = await StorageWorker.readBackup(backup);
      final run = save.campus!;
      final scene = story.dialogueFor(run);
      final choice =
          scene.choices.singleWhere((pick) => pick.grantItemId == drink);
      expect(dialogueChoiceMoneyCost(run, choice), 22);

      final snapshot = jsonEncode(run.toJson());
      final prepared =
          CampusActionCoordinator.prepareChoice(CampusActionRequest(
        previousRun: run,
        actionId: story.actionId,
        scene: scene,
        choice: choice,
        sceneSource: story.sceneSource,
        pendingEventId: story.id,
      ));
      if (stock > 0) {
        expect(dialogueChoiceCanReceivePaidItem(run, choice), isFalse);
        expect(prepared, isNull);
        expect(
          () => applyDialogueChoice(run, scene, choice),
          throwsStateError,
        );
        expect(jsonEncode(run.toJson()), snapshot);
        expect(
          scene.choices
              .where((other) => other != choice)
              .every((other) => dialogueChoiceCanReceivePaidItem(run, other)),
          isTrue,
        );
        return;
      }
      expect(dialogueChoiceCanReceivePaidItem(run, choice), isTrue);
      expect(prepared, isNotNull);
      expect(prepared!.exhaustedBeforeAction, isFalse);
      expect(prepared.draft.money, startingMoney - 22);
      final result = await SchedulerWorker.execute(
        catalog,
        save,
        GameAction.campus,
        {
          'action': 'roguelikeAction',
          'taskId': story.actionId,
          'settlement': prepared.settlement,
        },
        1001,
        campusDraft: prepared.draft,
      );
      final settled = result.save.campus!;
      expect(settled.money, startingMoney - 22);
      expect(settled.consumables[drink], 1);
      expect(settled.sceneSeenCount(story.id), 1);
    });
  }
}
