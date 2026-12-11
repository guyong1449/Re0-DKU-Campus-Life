part of 'campus_mini_shop_sheet.dart';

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
    this.unlockedSynergies = const [],
    required this.onExpand,
    required this.onBuy,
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
  final List<CampusItemSynergy> unlockedSynergies;
  final VoidCallback onExpand;
  final VoidCallback onBuy;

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
            ? campusEpicCardFill()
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
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onExpand,
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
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
                                if (item.isConsumable ||
                                    CampusStatMark.forKey(item.category) !=
                                        null)
                                  Builder(builder: (context) {
                                    final statMark = item.isConsumable
                                        ? null
                                        : CampusStatMark.forKey(item.category);
                                    final badgeColor =
                                        statMark?.color ?? softInk;
                                    final label = statMark != null
                                        ? context.choose(
                                            statMark.en, statMark.zh)
                                        : context.choose('Consumable', '消耗品');
                                    return Tooltip(
                                      message: label,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal:
                                                statMark != null ? 4 : 5,
                                            vertical:
                                                statMark != null ? 2 : 1),
                                        decoration: BoxDecoration(
                                          color: surfaceCardMuted,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: statMark != null
                                            ? Icon(statMark.icon,
                                                size: 12, color: badgeColor)
                                            : Text(
                                                label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: badgeColor,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CampusItemBonuses(
                              key: ValueKey('shop-item-bonuses-$itemId'),
                              item: item,
                              compact: true,
                            ),
                            if (unlockedSynergies.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (final s in unlockedSynergies)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: moneyAccent.withValues(alpha: .12),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: moneyAccent.withValues(alpha: .42),
                                        ),
                                      ),
                                      child: Text(
                                        context.choose(
                                          'Activates ${s.nameEn} (+${s.headlineBonusPercent}%)',
                                          '搭配激活 · ${s.nameZh} (+${s.headlineBonusPercent}%)',
                                        ),
                                        style: const TextStyle(
                                          color: moneyAccent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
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
                        ),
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
                              : run.money >= CampusShopEngine.shopLockPrice
                                  ? context.choose(
                                      'Lock for next week (¥${CampusShopEngine.shopLockPrice})',
                                      '锁定到下周（¥${CampusShopEngine.shopLockPrice}）',
                                    )
                                  : context.choose(
                                      'Lock for next week (¥${CampusShopEngine.shopLockPrice}, insufficient funds)',
                                      '锁定到下周（¥${CampusShopEngine.shopLockPrice}，余额不足）',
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
                            : run.money < price
                                ? context.choose(
                                    'Need ¥${price - run.money} more',
                                    '还差 ¥${price - run.money}')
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
    );
  }
}
