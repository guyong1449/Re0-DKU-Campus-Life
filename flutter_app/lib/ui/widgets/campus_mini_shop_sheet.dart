import 'dart:async';

import 'package:flutter/material.dart';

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
  late List<String> _offers;
  bool _buying = false;
  String? _confirmItemId;
  String? _expandedItemId;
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
      if (changed && mounted) {
        CampusAudio.feedbackForShopPurchase();
        widget.onChanged?.call();
      }
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  Future<void> _toggleLock(String id) async {
    if (_buying) return;
    setState(() => _buying = true);
    try {
      final changed = widget.onToggleLock == null
          ? CampusShopEngine.toggleOfferLock(widget.run, id)
          : await widget.onToggleLock!(id);
      if (changed && mounted) {
        setState(() {});
        widget.onChanged?.call();
      }
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  Future<void> _refreshShop() async {
    if (_buying) return;
    setState(() => _buying = true);
    try {
      final changed = widget.onRefresh == null
          ? CampusShopEngine.restockOffers(widget.run)
          : await widget.onRefresh!();
      if (changed && mounted) {
        _confirmTimer?.cancel();
        _confirmItemId = null;
        _readOffers();
        setState(() {});
        widget.onChanged?.call();
      }
    } finally {
      if (mounted) setState(() => _buying = false);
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
                    context.choose('This week in the shop', '小卖部本周上新'),
                    style: campusSectionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
          Text('¥${widget.run.money}',
              style: const TextStyle(color: sand, fontWeight: FontWeight.w800)),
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
              onPressed: _buying ||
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
              icon: const Icon(Icons.refresh_rounded, size: 14),
              label: Text(
                context.choose(
                  'Restock ¥${CampusShopEngine.shopRestockPrice}',
                  '补货 ¥${CampusShopEngine.shopRestockPrice}',
                ),
                style: const TextStyle(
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
            for (final id in _offers)
              if (campusItemsById[id] case final item?)
                Builder(builder: (context) {
                  final owned = !item.isConsumable &&
                      widget.run.ownedItemIds.contains(item.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: _ShopOfferCard(
                      run: widget.run,
                      onToggleLock:
                          _buying ? null : () => unawaited(_toggleLock(item.id)),
                      itemId: item.id,
                      name: context.isChinese ? item.nameZh : item.nameEn,
                      price: pipeline.purchasePrice(item),
                      owned: owned,
                      canAfford: !_buying &&
                          widget.run.money >= pipeline.purchasePrice(item),
                      expanded: _expandedItemId == item.id,
                      onExpand: () => setState(() {
                        _expandedItemId =
                            _expandedItemId == item.id ? null : item.id;
                      }),
                      awaitingConfirm: _confirmItemId == item.id,
                      onBuy: () => _confirmPurchase(item.id),
                      categoryLabel: CampusItemSynergy.categoryLabel(
                        item.category,
                        isChinese: context.isChinese,
                        isConsumable: item.isConsumable,
                      ),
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

  void _showItemGuideDialog(BuildContext context) {
    final activeIds = ItemModifierPipeline.forRun(widget.run)
        .activeSynergies
        .map((s) => s.id)
        .toSet();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('mini-shop-guide-dialog'),
        backgroundColor: surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded,
                size: 19, color: moneyAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dialogContext.choose(
                    'Items & Synergies', '道具属性与词条联动'),
                style: campusHeading.copyWith(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                dialogContext.choose(
                  'Wear up to 3 equipment pieces at once; consumables stay in your bag for single-use boosts.',
                  '装备最多同时佩戴 3 件；消耗品买完放在背包里，点击即可使用一次。',
                ),
                style: const TextStyle(
                  color: gameInk,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                children: [
                  for (final mark in const [
                    CampusStatMark.academic,
                    CampusStatMark.tech,
                    CampusStatMark.social,
                    CampusStatMark.energy,
                    CampusStatMark.money,
                    CampusStatMark.spark,
                    CampusStatMark.chance,
                    CampusStatMark.eventCap,
                    CampusStatMark.crossMajor,
                  ])
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(mark.icon, size: 14, color: mark.color),
                        const SizedBox(width: 3),
                        Text(
                          dialogContext.choose(mark.en, mark.zh),
                          style: TextStyle(
                            color: mark.color,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: borderDefault, height: 1),
              const SizedBox(height: 10),
              Text(
                dialogContext.choose(
                    'Loadout Resonance', '装备搭配共鸣'),
                style: const TextStyle(
                  color: gameInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              for (final s in CampusItemSynergy.catalog) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: activeIds.contains(s.id)
                        ? Color.lerp(panelInk, moneyAccent, .12)
                        : surfaceCardMuted,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: activeIds.contains(s.id)
                          ? moneyAccent.withValues(alpha: .55)
                          : borderSubtle,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${dialogContext.choose(s.nameEn, s.nameZh)} · ${dialogContext.choose(s.requirementEn, s.requirementZh)}',
                              style: TextStyle(
                                color: activeIds.contains(s.id)
                                    ? moneyAccent
                                    : gameInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (activeIds.contains(s.id))
                            Text(
                              dialogContext.choose('Active', '已生效'),
                              style: const TextStyle(
                                color: moneyAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dialogContext.choose(s.effectEn, s.effectZh),
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.choose('Got it', '知道了')),
          ),
        ],
      ),
    );
  }
}

class _ShopOfferCard extends StatelessWidget {
  const _ShopOfferCard({
    required this.run,
    this.onToggleLock,
    required this.itemId,
    required this.name,
    required this.price,
    required this.owned,
    required this.canAfford,
    required this.expanded,
    required this.awaitingConfirm,
    required this.onExpand,
    required this.onBuy,
    this.categoryLabel,
  });

  final CampusRun run;
  final VoidCallback? onToggleLock;
  final String itemId;
  final String name;
  final int price;
  final bool owned;
  final bool canAfford;
  final bool expanded;
  final bool awaitingConfirm;
  final VoidCallback onExpand;
  final VoidCallback onBuy;
  final String? categoryLabel;

  @override
  Widget build(BuildContext context) {
    final item = campusItemsById[itemId]!;
    final isEpic = item.rarity == CampusItemRarity.epic;
    final rarityColor = campusItemRarityAccent(item.rarity);
    final rarityAccent = Color.lerp(panelInk, rarityColor, .22)!;
    final flavor = context.choose(item.flavorTextEn, item.flavorTextZh);
    final locked = CampusShopEngine.isOfferLocked(run, itemId);
    final bgColor = expanded
        ? Color.lerp(panelInk, rarityColor, .12)!
        : isEpic
            ? Color.lerp(panelInk, moneyAccent, .07)!
            : panelInk;
    final borderColor = expanded
        ? rarityColor
        : isEpic
            ? moneyAccent.withValues(alpha: .55)
            : cardLine;
    return Card(
      key: ValueKey('shop-item-$itemId'),
      color: bgColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: borderColor,
          width: expanded ? 1.6 : (isEpic ? 1.3 : 1.0),
        ),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onExpand,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CampusProductIcon(item: item, size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 5,
                              runSpacing: 2,
                              children: [
                                if (isEpic)
                                  const Icon(Icons.auto_awesome_rounded,
                                      size: 13, color: moneyAccent),
                                Text(
                                  key: ValueKey('shop-item-name-$itemId'),
                                  name,
                                  style: TextStyle(
                                    color: isEpic ? moneyAccent : eventInk,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                                if (categoryLabel != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: surfaceCardMuted,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      categoryLabel!,
                                      style: const TextStyle(
                                        color: softInk,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CampusItemBonuses(
                              key: ValueKey('shop-item-bonuses-$itemId'),
                              item: item,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!owned) ...[
                        Tooltip(
                          message: locked
                              ? context.choose(
                                  'Locked for next week (tap to unlock)',
                                  '已锁定到下周（点击解锁）',
                                )
                              : context.choose(
                                  'Lock for next week (¥${CampusShopEngine.shopLockPrice})',
                                  '锁定到下周（¥${CampusShopEngine.shopLockPrice}）',
                                ),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: IconButton(
                              key: ValueKey('lock-$itemId'),
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                backgroundColor: locked
                                    ? moneyAccent.withValues(alpha: .10)
                                    : surfaceCard,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: locked
                                        ? moneyAccent.withValues(alpha: .48)
                                        : borderSubtle,
                                  ),
                                ),
                              ),
                              onPressed: locked ||
                                      run.money >=
                                          CampusShopEngine.shopLockPrice
                                  ? onToggleLock
                                  : null,
                              icon: Icon(
                                locked
                                    ? Icons.lock_rounded
                                    : Icons.lock_open_rounded,
                                size: 15.5,
                                color: locked ? moneyAccent : softInk,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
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
                            disabledBackgroundColor: surfaceCardMuted,
                            disabledForegroundColor: softInk,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: const Size(56, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: owned
                              ? const Icon(Icons.check_rounded, size: 17)
                              : Row(mainAxisSize: MainAxisSize.min, children: [
                                  if (awaitingConfirm) ...[
                                    const Icon(Icons.check_rounded, size: 14),
                                    const SizedBox(width: 3),
                                  ],
                                  Text(
                                    '¥$price',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ]),
                        ),
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const SizedBox(height: 8),
                    const Divider(color: borderDefault, thickness: .9, height: 1, indent: 8, endIndent: 8),
                    Padding(
                      key: ValueKey('shop-item-detail-$itemId'),
                      padding: const EdgeInsets.only(top: 7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (flavor.isNotEmpty)
                            Text(
                              flavor,
                              key: ValueKey('shop-item-flavor-$itemId'),
                              style: const TextStyle(
                                color: eventInk,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          if (item.unlockedChoiceTag != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.lock_open_rounded,
                                    size: 14, color: seafoam),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    context.choose(
                                      'Unlocks a special event choice',
                                      '可解锁专属事件选项',
                                    ),
                                    style: const TextStyle(
                                      color: seafoam,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ]),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            height: 6,
            child: IgnorePointer(
              child: DecoratedBox(
                key: ValueKey('shop-rarity-stripe-$itemId'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      rarityAccent.withValues(alpha: .24),
                      rarityAccent.withValues(alpha: .06),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: rarityAccent.withValues(alpha: .12),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
