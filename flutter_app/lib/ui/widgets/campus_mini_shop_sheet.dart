import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';

class CampusMiniShopSheet extends StatefulWidget {
  const CampusMiniShopSheet({super.key, required this.run, this.onChanged});

  final CampusRun run;
  final VoidCallback? onChanged;

  @override
  State<CampusMiniShopSheet> createState() => _CampusMiniShopSheetState();
}

class _CampusMiniShopSheetState extends State<CampusMiniShopSheet> {
  late final List<String> _offers;
  String? _expandedItemId;

  @override
  void initState() {
    super.initState();
    _offers = widget.run.weeklyShopOfferIds.isEmpty
        ? CampusShopEngine.refreshWeeklyOffers(widget.run)
            .map((item) => item.id)
            .toList()
        : List.of(widget.run.weeklyShopOfferIds);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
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
                      color: sand, fontWeight: FontWeight.w800)),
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
                      effect: campusItemEffectLabel(item, context.isChinese),
                      price: ItemModifierPipeline.forRun(widget.run)
                          .purchasePrice(item),
                      owned: !item.isConsumable &&
                          widget.run.ownedItemIds.contains(item.id),
                      canAfford: widget.run.money >=
                          ItemModifierPipeline.forRun(widget.run)
                              .purchasePrice(item),
                      expanded: _expandedItemId == item.id,
                      onExpand: () => setState(() {
                        _expandedItemId =
                            _expandedItemId == item.id ? null : item.id;
                      }),
                      onBuy: () {
                        if (CampusShopEngine.purchase(widget.run, item.id)) {
                          setState(() {});
                          widget.onChanged?.call();
                        }
                      },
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
    required this.effect,
    required this.price,
    required this.owned,
    required this.canAfford,
    required this.expanded,
    required this.onExpand,
    required this.onBuy,
  });

  final String itemId;
  final String name;
  final String effect;
  final int price;
  final bool owned;
  final bool canAfford;
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final item = campusItemsById[itemId]!;
    final accent = campusItemAccentColor(item);
    return Card(
      key: ValueKey('shop-item-$itemId'),
      color: expanded
          ? Color.alphaBlend(accent.withValues(alpha: .08),
              campusItemCardColor(item))
          : campusItemCardColor(item),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: accent, width: expanded ? 1.7 : 1.2),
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
                child: Text(
                  effect,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.18,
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
