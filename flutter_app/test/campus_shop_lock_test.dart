import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_shop_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_item_bonuses.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_mini_shop_sheet.dart';

void main() {
  testWidgets('shop uses one icon row and reveals flavor below it on tap',
      (tester) async {
    const id = 'dayuwan_takoyaki';
    const radar = 'campus_radar_pass';
    final run = CampusRun.fresh(42)
      ..money = 500
      ..weeklyShopOfferIds = [id, radar];
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.3),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: CampusMiniShopSheet(run: run, embedded: true),
            ),
          ),
        ),
      ),
    ));

    final effects = find.byKey(const ValueKey('shop-item-bonuses-$id'));
    final detailedEffects =
        find.byKey(const ValueKey('shop-item-detailed-bonuses-$id'));
    final flavor = find.byKey(const ValueKey('shop-item-flavor-$id'));
    final radarEffects = find.byKey(const ValueKey('shop-item-bonuses-$radar'));
    final capIcon = find.descendant(
      of: radarEffects,
      matching: find.byIcon(Icons.event_available_rounded),
    );
    final capValue =
        find.descendant(of: radarEffects, matching: find.text('+1'));
    final energyValue =
        find.descendant(of: effects, matching: find.text('+12'));
    expect(capIcon, findsOneWidget);
    expect(tester.widget<Icon>(capIcon).color, seafoam);
    final capStyle = tester.widget<Text>(capValue).style!;
    final energyStyle = tester.widget<Text>(energyValue).style!;
    expect(capStyle.color, seafoam);
    expect(capStyle.fontSize, energyStyle.fontSize);
    expect(capStyle.fontWeight, energyStyle.fontWeight);
    expect(tester.widget<CampusItemBonuses>(effects).detailed, isFalse);
    expect(detailedEffects, findsNothing);
    expect(flavor, findsNothing);

    await tester.tap(find.text('Takoyaki'));
    await tester.pumpAndSettle();
    expect(tester.widget<CampusItemBonuses>(effects).detailed, isFalse);
    expect(tester.widget<CampusItemBonuses>(detailedEffects).detailed, isTrue);
    final socialValue = find.descendant(of: effects, matching: find.text('+2'));
    expect(tester.getCenter(energyValue).dy, tester.getCenter(socialValue).dy);
    expect(find.descendant(of: detailedEffects, matching: find.text('Energy')),
        findsOneWidget);
    expect(tester.getBottomLeft(effects).dy,
        lessThan(tester.getTopLeft(flavor).dy));
    expect(tester.getBottomLeft(flavor).dy,
        lessThan(tester.getTopLeft(detailedEffects).dy));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Takoyaki'));
    await tester.pumpAndSettle();
    expect(detailedEffects, findsNothing);
    expect(flavor, findsNothing);
  });

  test(
      'shop lock costs ¥25, does not refund on unlock, and preserves offers across weeks',
      () {
    expect(CampusBalanceConfig.shopLockPrice, 25);
    expect(CampusShopEngine.shopLockPrice, 25);

    final run = CampusRun.fresh(42)..money = 20;
    final offers = CampusShopEngine.refreshWeeklyOffers(run, seed: 7);
    final targetId = offers.first.id;

    // Cannot lock when balance < ¥25.
    expect(CampusShopEngine.toggleOfferLock(run, targetId), isFalse);
    expect(CampusShopEngine.isOfferLocked(run, targetId), isFalse);
    expect(run.money, 20);

    // Locking deducts ¥25; unlocking in the same week does NOT refund.
    run.money = 100;
    expect(CampusShopEngine.toggleOfferLock(run, targetId), isTrue);
    expect(CampusShopEngine.isOfferLocked(run, targetId), isTrue);
    expect(run.money, 75);

    // Rejects locking an item that is not in the current weekly offers.
    final offShelfId =
        'ai_membership' == targetId ? 'iced_americano' : 'ai_membership';
    if (!run.weeklyShopOfferIds.contains(offShelfId)) {
      expect(CampusShopEngine.toggleOfferLock(run, offShelfId), isFalse);
      expect(CampusShopEngine.isOfferLocked(run, offShelfId), isFalse);
      expect(run.money, 75);
    }

    // Legacy paid lock key is cleaned up on unlock without refunding.
    run.roguelikeCounters[
        'lockedShopOfferPaid:${run.totalWeekPlayed}:$targetId'] = 1;
    expect(CampusShopEngine.toggleOfferLock(run, targetId), isTrue);
    expect(CampusShopEngine.isOfferLocked(run, targetId), isFalse);
    expect(run.money, 75);
    expect(
      run.roguelikeCounters.keys
          .any((k) => k.startsWith('lockedShopOfferPaid:')),
      isFalse,
    );

    // Re-lock (costs ¥25 again) and roll into next week: locked item stays and keys clear.
    expect(CampusShopEngine.toggleOfferLock(run, targetId), isTrue);
    expect(run.money, 50);
    run.roguelikeCounters['lockedShopOfferPaid:1:stale'] = 1;
    run.totalWeekPlayed += 1;
    final nextOffers = CampusShopEngine.refreshWeeklyOffers(run, seed: 99);
    expect(nextOffers.map((e) => e.id), contains(targetId));
    expect(CampusShopEngine.lockedOfferIds(run), isEmpty);
    expect(
      run.roguelikeCounters.keys
          .any((k) => k.startsWith('lockedShopOfferPaid:')),
      isFalse,
    );

    // Purchasing a locked item clears its lock without refunding the lock fee.
    run.money = 999;
    expect(CampusShopEngine.toggleOfferLock(run, targetId), isTrue);
    expect(run.money, 974);
    final itemPrice =
        ItemModifierPipeline.forRun(run).purchasePrice(offers.first);
    expect(CampusShopEngine.purchase(run, targetId), isTrue);
    expect(CampusShopEngine.isOfferLocked(run, targetId), isFalse);
    expect(run.money, 974 - itemPrice);
  });

  test(
      'CampusEngine roguelikeToggleLock deducts ¥25 and rejects when unaffordable',
      () {
    final catalog = GameCatalog(
      File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync(),
    );
    final run = CampusRun.fresh(101)..money = 10;
    final offers = CampusShopEngine.refreshWeeklyOffers(run, seed: 11);
    final save = GameSave()..campus = run;
    final targetId = offers.first.id;
    final engine = CampusEngine(catalog, 0);

    expect(
      () => engine.apply(
        save,
        {'action': 'roguelikeToggleLock', 'itemId': targetId},
      ),
      throwsA(
        isA<FormatException>()
            .having((e) => e.message, 'message', '余额不足或商品不可锁定'),
      ),
    );

    run.money = 60;
    final lockedSave = engine.apply(
      save,
      {'action': 'roguelikeToggleLock', 'itemId': targetId},
    );
    expect(
        CampusShopEngine.isOfferLocked(lockedSave.campus!, targetId), isTrue);
    expect(lockedSave.campus!.money, 35);
  });

  testWidgets(
      'CampusMiniShopSheet highlights ¥25 in moneyAccent purple with no refund copy',
      (tester) async {
    final run = CampusRun.fresh(77)..money = 60;
    final offers = CampusShopEngine.refreshWeeklyOffers(run, seed: 5);
    final targetId = offers.first.id;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CampusMiniShopSheet(
            run: run,
            embedded: true,
          ),
        ),
      ),
    );

    expect(
      find.text('Lock icon reserves an item for next week (¥25)'),
      findsOneWidget,
    );
    expect(find.textContaining('refund'), findsNothing);

    final hintRich = tester.widget<Text>(
      find.text('Lock icon reserves an item for next week (¥25)'),
    );
    final rootSpan = hintRich.textSpan! as TextSpan;
    final priceSpan = rootSpan.children!
        .whereType<TextSpan>()
        .firstWhere((span) => span.text == '¥25');
    expect(priceSpan.style?.color, moneyAccent);

    final lockButton = find.byKey(ValueKey('lock-$targetId'));
    await tester.tap(lockButton);
    await tester.pump();
    expect(CampusShopEngine.isOfferLocked(run, targetId), isTrue);
    expect(run.money, 35);

    // Unlocking does not refund ¥25.
    await tester.tap(lockButton);
    await tester.pump();
    expect(CampusShopEngine.isOfferLocked(run, targetId), isFalse);
    expect(run.money, 35);
  });
}
