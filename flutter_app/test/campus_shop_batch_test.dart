import 'package:dku_amcs_os_simulator/domain/engine/campus_item_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog_content.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/queued_story_rules.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/campus_dashboard_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('legacy shelves exclude upgrades with unmet prerequisites', () {
    final run = CampusRun.fresh(306)
      ..totalWeekPlayed = 24
      ..weeklyShopOfferIds = ['dual_core_schedule', 'energy_drink']
      ..money = 1000;
    final offers = CampusShopEngine.offersForWeek(run).map((item) => item.id);
    expect(offers, ['energy_drink']);
    expect(CampusShopEngine.purchase(run, 'dual_core_schedule'), isFalse);
    expect(run.money, 1000);
  });

  test('FamilyMart can be left when none of the priced choices is affordable', () {
    final run = CampusRun.fresh(306)..money = 11;
    final story = campusExtraEventsById['familymart_oden_midnight']!;
    final scene = story.dialogueFor(run);
    final purchase = CampusDashboardActiveScene.action(
      task: CampusTask(story.id, ('FamilyMart', 'FamilyMart'), ('', ''), 'life', 1, 1),
      dialogue: scene,
      actionId: 'life',
      occurrence: 1,
    );
    expect(scene.choices.every((choice) =>
        dialogueChoiceRequiredCash(run, choice) > run.money), isTrue);
    expect(purchase.canLeavePurchase, isTrue);
    purchase.beginSettlement();
    expect(purchase.canLeavePurchase, isFalse);
  });

  for (final (weeks, unlock) in [(7, 3), (24, 6)]) {
    test('$weeks-week shop stocks three and unlocks the second restock on week $unlock', () {
      final run = CampusRun.fresh(306, campaignWeeks: weeks)
        ..totalWeekPlayed = unlock - 1
        ..money = 1000;

      List<String> shelf() {
        final ids = CampusShopEngine.offersForWeek(run).map((item) => item.id).toList();
        expect(ids, hasLength(3));
        expect(ids.toSet(), hasLength(3));
        return ids;
      }

      final initial = shelf();
      final offShelf = campusItemsById.values.firstWhere(
        (item) => item.isConsumable && item.price > 0 && !initial.contains(item.id),
      );
      expect(CampusShopEngine.purchase(run, offShelf.id), isFalse);
      expect(run.money, 1000);
      expect(CampusShopEngine.restockLimitForWeek(run), 1);
      expect(CampusShopEngine.restockOffers(run), isTrue);
      shelf();
      final paid = run.money;
      expect(CampusShopEngine.restockOffers(run), isFalse);
      expect(run.money, paid);

      run.totalWeekPlayed = unlock;
      CampusShopEngine.refreshWeeklyOffers(run);
      expect(CampusShopEngine.restocksRemainingThisWeek(run), 2);
      final before = shelf();
      expect(CampusShopEngine.toggleOfferLock(run, before.first), isTrue);
      expect(CampusShopEngine.restockOffers(run), isTrue);
      expect(shelf(), contains(before.first));
      expect(CampusShopEngine.restockOffers(run), isTrue);
      expect(shelf(), contains(before.first));
      expect(CampusShopEngine.restockOffers(run), isFalse);
    });
  }
}
