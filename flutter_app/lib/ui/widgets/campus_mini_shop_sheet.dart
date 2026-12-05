import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';

class CampusMiniShopSheet extends StatefulWidget {
  const CampusMiniShopSheet({super.key, required this.run, this.onChanged});

  final CampusRun run;
  final VoidCallback? onChanged;

  @override
  State<CampusMiniShopSheet> createState() => _CampusMiniShopSheetState();
}

class _CampusMiniShopSheetState extends State<CampusMiniShopSheet> {
  late final List<String> _offers;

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
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.choose(
                    '1 consumable · 2 wearable items', '本周 1 件消耗品 + 2 件佩戴品'),
                style: const TextStyle(color: softInk),
              ),
            ),
            const SizedBox(height: 10),
            for (final id in _offers)
              if (campusItemsById[id] case final item?)
                Card(
                  color: panelInk,
                  child: ListTile(
                    key: ValueKey('shop-item-${item.id}'),
                    leading: Icon(
                      item.isConsumable
                          ? Icons.local_cafe_outlined
                          : Icons.auto_awesome_outlined,
                      color: item.isConsumable ? sand : sky,
                    ),
                    title: Text(context.isChinese ? item.nameZh : item.nameEn,
                        style: campusHeading),
                    subtitle: Text(
                        context.choose(
                            'Available this week.', item.flavorTextZh),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    trailing: FilledButton.tonal(
                      key: ValueKey('buy-${item.id}'),
                      onPressed: widget.run.money <
                              ItemModifierPipeline.forRun(widget.run)
                                  .purchasePrice(item)
                          ? null
                          : () {
                              if (CampusShopEngine.purchase(
                                  widget.run, item.id)) {
                                setState(() {});
                                widget.onChanged?.call();
                              }
                            },
                      child: Text(
                          '¥${ItemModifierPipeline.forRun(widget.run).purchasePrice(item)}'),
                    ),
                  ),
                ),
          ]),
        ),
      );
}
