import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';
import 'campus_item_bonuses.dart';

class CampusMiniShopSheet extends StatefulWidget {
  const CampusMiniShopSheet({
    super.key,
    required this.run,
    this.onChanged,
    this.embedded = false,
    this.onBuy,
  });

  final CampusRun run;
  final VoidCallback? onChanged;
  final bool embedded;
  final Future<bool> Function(String)? onBuy;

  @override
  State<CampusMiniShopSheet> createState() => _CampusMiniShopSheetState();
}

class _CampusMiniShopSheetState extends State<CampusMiniShopSheet> {
  late List<String> _offers;
  bool _buying = false;
  String? _expandedItemId;
  String? _confirmItemId;
  Timer? _confirmTimer;

  @override
  void initState() {
    super.initState();
    _readOffers();
  }

  @override
  void didUpdateWidget(covariant CampusMiniShopSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run) ||
        !_sameOffers(_purchasableIds(widget.run.weeklyShopOfferIds))) {
      _readOffers();
      if (!_offers.contains(_expandedItemId)) _expandedItemId = null;
      _confirmTimer?.cancel();
      _confirmItemId = null;
    }
  }

  bool _sameOffers(List<String> ids) =>
      ids.length == _offers.length &&
      ids.indexed.every((entry) => _offers[entry.$1] == entry.$2);

  List<String> _purchasableIds(Iterable<String> ids) => [
        for (final id in ids)
          if ((campusItemsById[id]?.price ?? 0) > 0) id,
      ];

  void _readOffers() {
    final saved = _purchasableIds(widget.run.weeklyShopOfferIds);
    _offers = saved.isEmpty
        ? _purchasableIds(CampusShopEngine.refreshWeeklyOffers(widget.run)
            .map((item) => item.id))
        : saved;
  }

  @override
  void dispose() {
    _confirmTimer?.cancel();
    super.dispose();
  }

  void _confirmPurchase(String id) {
    if (_buying) return;
    _confirmTimer?.cancel();
    if (_confirmItemId == id) {
      setState(() => _confirmItemId = null);
      unawaited(_buy(id));
      return;
    }
    setState(() => _confirmItemId = id);
    _confirmTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _confirmItemId = null);
    });
  }

  Future<void> _buy(String id) async {
    if (_buying) return;
    setState(() => _buying = true);
    try {
      final changed = widget.onBuy == null
          ? CampusShopEngine.purchase(widget.run, id)
          : await widget.onBuy!(id);
      if (changed && mounted) widget.onChanged?.call();
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pipeline = ItemModifierPipeline.forRun(widget.run);
    final contents = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (!widget.embedded)
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: cardLine,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Text(context.choose('This week in the shop', '小卖部本周上新'),
                style: campusHeading),
          ),
          Text('¥${widget.run.money}',
              style: const TextStyle(color: sand, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 6),
        Row(
          key: const ValueKey('mini-shop-rarity-legend'),
          children: [
            for (final rarity in CampusItemRarity.values) ...[
              if (rarity != CampusItemRarity.values.first)
                const SizedBox(width: 12),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: campusItemRarityAccent(rarity),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                campusItemRarityLabel(rarity, context.isChinese),
                style: TextStyle(
                  color: campusItemRarityAccent(rarity),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Column(
          key: const ValueKey('mini-shop-grid'),
          children: [
            for (final id in _offers)
              if (campusItemsById[id] case final item?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: _ShopOfferCard(
                    itemId: item.id,
                    name: context.isChinese ? item.nameZh : item.nameEn,
                    price: pipeline.purchasePrice(item),
                    owned: !item.isConsumable &&
                        widget.run.ownedItemIds.contains(item.id),
                    canAfford: !_buying &&
                        widget.run.money >= pipeline.purchasePrice(item),
                    expanded: _expandedItemId == item.id,
                    onExpand: () => setState(() {
                      _expandedItemId =
                          _expandedItemId == item.id ? null : item.id;
                    }),
                    awaitingConfirm: _confirmItemId == item.id,
                    onBuy: () => _confirmPurchase(item.id),
                  ),
                ),
          ],
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 160),
          child: switch (campusItemsById[_expandedItemId]) {
            final item? => Container(
                key: ValueKey('shop-detail-${item.id}'),
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: panelInk,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardLine),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (context.isChinese && item.flavorTextZh.isNotEmpty) ...[
                      Text(
                        item.flavorTextZh,
                        style: const TextStyle(
                          color: eventInk,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Divider(color: cardLine, height: 1),
                      const SizedBox(height: 4),
                    ],
                    CampusItemBonuses(item: item, detailed: true),
                  ],
                ),
              ),
            _ => const SizedBox.shrink(),
          },
        ),
      ]),
    );
    return widget.embedded
        ? contents
        : SafeArea(child: SingleChildScrollView(child: contents));
  }
}

class _ShopOfferCard extends StatelessWidget {
  const _ShopOfferCard({
    required this.itemId,
    required this.name,
    required this.price,
    required this.owned,
    required this.canAfford,
    required this.expanded,
    required this.awaitingConfirm,
    required this.onExpand,
    required this.onBuy,
  });

  final String itemId;
  final String name;
  final int price;
  final bool owned;
  final bool canAfford;
  final bool expanded;
  final bool awaitingConfirm;
  final VoidCallback onExpand;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final item = campusItemsById[itemId]!;
    final rarityAccent =
        Color.lerp(eventPaper, campusItemRarityAccent(item.rarity), .37)!;
    return Card(
      key: ValueKey('shop-item-$itemId'),
      color: panelInk,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: expanded ? eventSage : cardLine,
        ),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onExpand,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: Row(children: [
              CampusProductIcon(item: item),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                          color: eventInk,
                          fontWeight: FontWeight.w800,
                          height: 1.17,
                        )),
                    const SizedBox(height: 4),
                    CampusItemBonuses(
                      key: ValueKey('shop-item-bonuses-$itemId'),
                      item: item,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: owned
                    ? context.choose('Owned: $name', '已拥有：$name')
                    : awaitingConfirm
                        ? context.choose(
                            'Confirm purchase: $name', '确认购买：$name')
                        : context.choose('Buy $name', '购买$name'),
                child: FilledButton.tonal(
                  key: ValueKey('buy-$itemId'),
                  onPressed: owned || !canAfford ? null : onBuy,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        awaitingConfirm ? eventGold : moneySandMist,
                    foregroundColor: awaitingConfirm ? eventInk : sand,
                    disabledBackgroundColor: panelInk,
                    disabledForegroundColor: softInk,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(58, 36),
                  ),
                  child: owned
                      ? const Icon(Icons.check_rounded, size: 18)
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          if (awaitingConfirm) ...[
                            const Icon(Icons.check_rounded, size: 15),
                            const SizedBox(width: 3),
                          ],
                          Text('¥$price',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ]),
                ),
              ),
            ]),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 0,
            height: 3,
            child: IgnorePointer(
              child: ColoredBox(
                key: ValueKey('shop-rarity-stripe-$itemId'),
                color: rarityAccent,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
