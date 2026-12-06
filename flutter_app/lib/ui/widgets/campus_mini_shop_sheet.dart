import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_item.dart' as model;
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';
import 'campus_stat_value.dart';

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

  @override
  void initState() {
    super.initState();
    _readOffers();
  }

  @override
  void didUpdateWidget(covariant CampusMiniShopSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run) ||
        !_sameOffers(widget.run.weeklyShopOfferIds)) {
      _readOffers();
      if (!_offers.contains(_expandedItemId)) _expandedItemId = null;
    }
  }

  bool _sameOffers(List<String> ids) =>
      ids.length == _offers.length &&
      ids.indexed.every((entry) => _offers[entry.$1] == entry.$2);

  void _readOffers() {
    _offers = widget.run.weeklyShopOfferIds.isEmpty
        ? CampusShopEngine.refreshWeeklyOffers(widget.run)
            .map((item) => item.id)
            .toList()
        : List.of(widget.run.weeklyShopOfferIds);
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
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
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
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: Text(context.choose('This week in the shop', '小卖部本周上新'),
                    style: campusHeading),
              ),
              Text('¥${widget.run.money}',
                  style: const TextStyle(
                      color: moneyAccent, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            GridView.count(
              key: const ValueKey('mini-shop-grid'),
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              childAspectRatio: .58,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final id in _offers)
                  if (campusItemsById[id] case final item?)
                    _ShopOfferCard(
                      itemId: item.id,
                      name: context.isChinese ? item.nameZh : item.nameEn,
                      price: ItemModifierPipeline.forRun(widget.run)
                          .purchasePrice(item),
                      owned: !item.isConsumable &&
                          widget.run.ownedItemIds.contains(item.id),
                      canAfford: !_buying &&
                          widget.run.money >=
                              ItemModifierPipeline.forRun(widget.run)
                                  .purchasePrice(item),
                      expanded: _expandedItemId == item.id,
                      onExpand: () => setState(() {
                        _expandedItemId =
                            _expandedItemId == item.id ? null : item.id;
                      }),
                      onBuy: () => _buy(item.id),
                    ),
              ],
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: switch (campusItemsById[_expandedItemId]) {
                final item? => Container(
                    key: ValueKey('shop-detail-${item.id}'),
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: panelLift,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      context.isChinese
                          ? item.flavorTextZh
                          : 'A small edge for the busiest campus days.',
                      style: const TextStyle(color: softInk, height: 1.3),
                    ),
                  ),
                _ => const SizedBox.shrink(),
              },
            ),
          ]),
        ),
      );
}

class _ShopOfferCard extends StatelessWidget {
  const _ShopOfferCard({
    required this.itemId,
    required this.name,
    required this.price,
    required this.owned,
    required this.canAfford,
    required this.expanded,
    required this.onExpand,
    required this.onBuy,
  });

  final String itemId;
  final String name;
  final int price;
  final bool owned;
  final bool canAfford;
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final item = campusItemsById[itemId]!;
    return Card(
      key: ValueKey('shop-item-$itemId'),
      color: panelInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: expanded ? softInk : cardLine, width: 1.2),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onExpand,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Column(children: [
            CampusItemIcon.product(itemId, size: 30),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: gameInk,
                fontWeight: FontWeight.w800,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: Wrap(
                    key: ValueKey('shop-item-bonuses-$itemId'),
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: _shopBonuses(context, item),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 34,
              child: FilledButton.tonal(
                key: ValueKey('buy-$itemId'),
                onPressed: owned || !canAfford ? null : onBuy,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  textStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800),
                ),
                child: Text(owned
                    ? context.choose('Owned', '已拥有')
                    : context.choose('¥$price Buy', '¥$price 买下')),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

List<Widget> _shopBonuses(BuildContext context, model.CampusItem item) => [
      for (final modifier in item.statModifiers.entries)
        if (_shopStat(modifier.key) case final stat?)
          CampusStatValue(
            stat: stat,
            value: modifier.key.contains('Reduction') ||
                    modifier.key == 'shopDiscountPercent'
                ? -modifier.value.abs()
                : modifier.value,
            suffix: modifier.key.endsWith('Percent') ? '%' : '',
            label: switch (modifier.key) {
              'energyCostReductionPercent' =>
                context.choose('Energy cost', '精力消耗'),
              'socialCostReductionPercent' =>
                context.choose('Social cost', '社交消耗'),
              'shopDiscountPercent' => context.choose('Shop price', '购买价格'),
              'restBonus' => context.choose('Rest recovery', '休息恢复'),
              _ => null,
            },
          ),
      if (item.isConsumable)
        const CampusStatValue(
            stat: CampusStatMark.chance, value: 8, suffix: '%'),
    ];

CampusStatMark? _shopStat(String key) => switch (key) {
      'academic' || 'academicPercent' => CampusStatMark.academic,
      'tech' || 'techPercent' => CampusStatMark.tech,
      'social' ||
      'socialPercent' ||
      'socialCostReductionPercent' =>
        CampusStatMark.social,
      'energy' ||
      'restBonus' ||
      'energyCostReductionPercent' =>
        CampusStatMark.energy,
      'money' ||
      'moneyGainPercent' ||
      'shopDiscountPercent' =>
        CampusStatMark.money,
      'weeklyActionPoints' => CampusStatMark.ap,
      'crossMajorEventWeightPercent' => CampusStatMark.crossMajor,
      'riskChancePercent' => CampusStatMark.chance,
      _ => null,
    };
