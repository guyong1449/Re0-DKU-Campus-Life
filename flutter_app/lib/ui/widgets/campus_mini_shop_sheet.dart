import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_shop_engine.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';
import 'campus_item_bonuses.dart';
import 'campus_stat_value.dart';

part 'campus_shop_item_guide.dart';
part 'campus_shop_offer_card.dart';

class CampusMiniShopSheet extends StatefulWidget {
  const CampusMiniShopSheet({
    super.key,
    required this.run,
    this.onChanged,
    this.embedded = false,
    this.onBuy,
    this.onToggleLock,
    this.onRefresh,
  });

  final CampusRun run;
  final VoidCallback? onChanged;
  final bool embedded;
  final Future<bool> Function(String)? onBuy;
  final Future<bool> Function(String)? onToggleLock;
  final Future<bool> Function()? onRefresh;

  @override
  State<CampusMiniShopSheet> createState() => _CampusMiniShopSheetState();
}

class _CampusMiniShopSheetState extends State<CampusMiniShopSheet> {
  List<CampusItem> get _offers => CampusShopEngine.offersForWeek(widget.run);
  final Set<String> _buyingIds = <String>{};
  final Set<String> _lockingIds = <String>{};
  bool _refreshing = false;
  String? _confirmItemId;
  String? _expandedItemId;
  Timer? _confirmTimer;

  @override
  void didUpdateWidget(covariant CampusMiniShopSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.run, widget.run)) {
      _confirmTimer?.cancel();
      _confirmItemId = null;
    }
  }

  @override
  void dispose() {
    _confirmTimer?.cancel();
    super.dispose();
  }

  void _confirmPurchase(String id) {
    if (_refreshing || _buyingIds.contains(id)) return;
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
    if (_refreshing || _buyingIds.contains(id)) return;
    setState(() => _buyingIds.add(id));
    try {
      final changed = widget.onBuy == null
          ? CampusShopEngine.purchase(widget.run, id)
          : await widget.onBuy!(id);
      if (changed && mounted) {
        CampusAudio.feedbackForShopPurchase();
        widget.onChanged?.call();
      }
    } finally {
      if (mounted) setState(() => _buyingIds.remove(id));
    }
  }

  Future<void> _toggleLock(String id) async {
    if (_refreshing || _lockingIds.contains(id)) return;
    setState(() => _lockingIds.add(id));
    try {
      final changed = widget.onToggleLock == null
          ? CampusShopEngine.toggleOfferLock(widget.run, id)
          : await widget.onToggleLock!(id);
      if (changed && mounted) {
        setState(() {});
        widget.onChanged?.call();
      }
    } finally {
      if (mounted) setState(() => _lockingIds.remove(id));
    }
  }

  Future<void> _refreshShop() async {
    if (_refreshing || _buyingIds.isNotEmpty || _lockingIds.isNotEmpty) return;
    setState(() => _refreshing = true);
    try {
      final changed = widget.onRefresh == null
          ? CampusShopEngine.restockOffers(widget.run)
          : await widget.onRefresh!();
      if (changed && mounted) {
        _confirmTimer?.cancel();
        _confirmItemId = null;
        setState(() {});
        widget.onChanged?.call();
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pipeline = ItemModifierPipeline.forRun(widget.run);
    final contents = Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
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
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    CampusTerms.weeklyShop,
                    style: campusSectionTitle,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  key: const ValueKey('mini-shop-guide-button'),
                  tooltip: context.choose(
                      'Item stats & synergies', '道具属性与词条联动说明'),
                  onPressed: () => _showItemGuideDialog(context),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 28, minHeight: 28),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: softInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '¥${widget.run.money}',
            style: TextStyle(
              color: CampusStatMark.money.color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ]),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                key: const ValueKey('mini-shop-rarity-legend'),
                spacing: 10,
                runSpacing: 4,
                children: [
                  for (final rarity in CampusItemRarity.values)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              key: const ValueKey('mini-shop-refresh-button'),
              onPressed: _refreshing ||
                      !CampusShopEngine.canRestockThisWeek(widget.run) ||
                      widget.run.money < CampusShopEngine.shopRestockPrice
                  ? null
                  : () => unawaited(_refreshShop()),
              style: FilledButton.styleFrom(
                backgroundColor: moneySandMist,
                foregroundColor: sand,
                disabledBackgroundColor: surfaceCardMuted,
                disabledForegroundColor: softInk,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 9),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                Icons.refresh_rounded,
                size: 14,
                semanticLabel: context.choose('Refresh stock', '刷新商品'),
              ),
              label: const Text(
                '¥${CampusShopEngine.shopRestockPrice}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                color: softInk,
                fontSize: 11,
                height: 1.3,
              ),
              children: context.isChinese
                  ? const [
                      TextSpan(text: '可花 '),
                      TextSpan(
                        text: '¥${CampusShopEngine.shopLockPrice}',
                        style: TextStyle(
                          color: moneyAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(text: ' 锁定商品到下周'),
                    ]
                  : const [
                      TextSpan(
                        text: 'Lock icon reserves an item for next week (',
                      ),
                      TextSpan(
                        text: '¥${CampusShopEngine.shopLockPrice}',
                        style: TextStyle(
                          color: moneyAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(text: ')'),
                    ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Column(
          key: const ValueKey('mini-shop-grid'),
          children: [
            for (final item in _offers)
              Builder(builder: (context) {
                final owned = !item.isConsumable &&
                    widget.run.ownedItemIds.contains(item.id);
                final lockingThis = _refreshing || _lockingIds.contains(item.id);
                final buyingThis = _refreshing || _buyingIds.contains(item.id);
                final unlockedSynergies = owned
                    ? const <CampusItemSynergy>[]
                    : pipeline.synergiesUnlockedBy(item);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: _ShopOfferCard(
                    run: widget.run,
                    onToggleLock:
                        lockingThis ? null : () => unawaited(_toggleLock(item.id)),
                    itemId: item.id,
                    name: context.isChinese ? item.nameZh : item.nameEn,
                    price: pipeline.purchasePrice(item),
                    owned: owned,
                    canAfford: !buyingThis &&
                        widget.run.money >= pipeline.purchasePrice(item),
                    expanded: _expandedItemId == item.id,
                    unlockedSynergies: unlockedSynergies,
                    onExpand: () => setState(() {
                      _expandedItemId =
                          _expandedItemId == item.id ? null : item.id;
                    }),
                    awaitingConfirm: _confirmItemId == item.id,
                    onBuy: () => _confirmPurchase(item.id),
                  ),
                );
              }),
          ],
        ),
      ]),
    );
    return widget.embedded
        ? SingleChildScrollView(child: contents)
        : SafeArea(child: SingleChildScrollView(child: contents));
  }

}
