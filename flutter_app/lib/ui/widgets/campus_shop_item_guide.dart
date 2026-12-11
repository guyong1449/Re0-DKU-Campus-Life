part of 'campus_mini_shop_sheet.dart';

extension _CampusShopItemGuide on _CampusMiniShopSheetState {
  static final List<(IconData, Color, String, String)> _guideLegendEntries = [
    (
      CampusStatMark.academic.icon,
      CampusStatMark.academic.color,
      CampusStatMark.academic.en,
      CampusStatMark.academic.zh,
    ),
    (
      CampusStatMark.tech.icon,
      CampusStatMark.tech.color,
      CampusStatMark.tech.en,
      CampusStatMark.tech.zh,
    ),
    (
      CampusStatMark.social.icon,
      CampusStatMark.social.color,
      CampusStatMark.social.en,
      CampusStatMark.social.zh,
    ),
    (
      CampusStatMark.energy.icon,
      CampusStatMark.energy.color,
      CampusStatMark.energy.en,
      CampusStatMark.energy.zh,
    ),
    (
      Icons.battery_charging_full_rounded,
      CampusStatMark.energy.color,
      'Energy cap',
      '精力上限',
    ),
    (
      Icons.bedtime_outlined,
      CampusStatMark.energy.color,
      'Rest recovery',
      '休息恢复',
    ),
    (
      CampusStatMark.money.icon,
      CampusStatMark.money.color,
      CampusStatMark.money.en,
      CampusStatMark.money.zh,
    ),
    (
      Icons.local_offer_outlined,
      CampusStatMark.money.color,
      'Shop discount',
      '商店折扣',
    ),
    (
      CampusStatMark.spark.icon,
      CampusStatMark.spark.color,
      CampusStatMark.spark.en,
      CampusStatMark.spark.zh,
    ),
    (
      CampusStatMark.chance.icon,
      CampusStatMark.chance.color,
      CampusStatMark.chance.en,
      CampusStatMark.chance.zh,
    ),
    (
      CampusStatMark.eventCap.icon,
      CampusStatMark.eventCap.color,
      CampusStatMark.eventCap.en,
      CampusStatMark.eventCap.zh,
    ),
    (
      CampusStatMark.crossMajor.icon,
      CampusStatMark.crossMajor.color,
      CampusStatMark.crossMajor.en,
      CampusStatMark.crossMajor.zh,
    ),
  ];

  void _showItemGuideDialog(BuildContext context) {
    final activeIds = ItemModifierPipeline.forRun(widget.run)
        .activeSynergies
        .map((s) => s.id)
        .toSet();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('mini-shop-guide-dialog'),
        backgroundColor: panelInk,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: cardLine),
        ),
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: moneyMist,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: moneyAccent.withValues(alpha: .22),
                ),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 17,
                color: moneyAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                dialogContext.choose('Items & Synergies', '道具属性与词条联动'),
                style: campusHeading.copyWith(fontSize: 17.5),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _guideSectionLabel(
                dialogContext.choose('Stat Legend', '属性图例'),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderSubtle),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _guideLegendEntries.length; i += 2) ...[
                      if (i > 0) const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _guideLegendTile(
                              dialogContext,
                              _guideLegendEntries[i],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: i + 1 < _guideLegendEntries.length
                                ? _guideLegendTile(
                                    dialogContext,
                                    _guideLegendEntries[i + 1],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _guideSectionLabel(
                dialogContext.choose('Loadout Resonance', '装备搭配共鸣'),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < CampusItemSynergy.catalog.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _guideSynergyCard(
                  dialogContext,
                  CampusItemSynergy.catalog[i],
                  isActive: activeIds.contains(CampusItemSynergy.catalog[i].id),
                ),
              ],
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: seafoam,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 42),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                CampusTerms.gotIt,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _guideSectionLabel(String text) => Text(
        text,
        style: const TextStyle(
          color: softInk,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      );

  Widget _guideLegendTile(
    BuildContext context,
    (IconData, Color, String, String) item,
  ) {
    final (icon, color, en, zh) = item;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 13.5, color: color),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.choose(en, zh),
            style: const TextStyle(
              color: gameInk,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _guideSynergyCard(
    BuildContext context,
    CampusItemSynergy synergy, {
    required bool isActive,
  }) {
    final accent = isActive ? moneyAccent : borderDefault;
    final fill =
        isActive ? Color.lerp(surfaceCard, moneyAccent, .09)! : surfaceCard;
    final effectFill =
        isActive ? Color.lerp(panelInk, moneyAccent, .07)! : surfaceCardMuted;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? moneyAccent.withValues(alpha: .48) : borderSubtle,
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3.5, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.choose(synergy.nameEn, synergy.nameZh),
                              style: TextStyle(
                                color: isActive ? moneyAccent : gameInk,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: moneyMist,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: moneyAccent.withValues(alpha: .35),
                                ),
                              ),
                              child: Text(
                                context.choose('Active', '已生效'),
                                style: const TextStyle(
                                  color: moneyAccent,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2.5),
                      Text(
                        context.choose(
                          synergy.requirementEn,
                          synergy.requirementZh,
                        ),
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5.5,
                        ),
                        decoration: BoxDecoration(
                          color: effectFill,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CampusSynergyEffects(
                          synergy: synergy,
                          iconSize: 14,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
