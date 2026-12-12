import 'package:flutter/material.dart';

import '../../domain/models/campus_item.dart' as model;
import '../theme.dart';

Color campusItemRarityAccent(model.CampusItemRarity rarity) => switch (rarity) {
      model.CampusItemRarity.common => sky,
      model.CampusItemRarity.rare => seafoam,
      model.CampusItemRarity.epic => moneyAccent,
    };

Color campusItemRarityMist(model.CampusItemRarity rarity) => switch (rarity) {
      model.CampusItemRarity.common => professionalMist,
      model.CampusItemRarity.rare => academicMist,
      model.CampusItemRarity.epic => moneyMist,
    };

IconData campusItemRarityIcon(model.CampusItemRarity rarity) =>
    switch (rarity) {
      model.CampusItemRarity.common => Icons.sell_outlined,
      model.CampusItemRarity.rare => Icons.auto_awesome_outlined,
      model.CampusItemRarity.epic => Icons.auto_awesome_rounded,
    };

String campusItemRarityLabel(
  model.CampusItemRarity rarity,
  bool isChinese,
) =>
    switch (rarity) {
      model.CampusItemRarity.common => isChinese ? '常备' : 'Basic',
      model.CampusItemRarity.rare => isChinese ? '好用' : 'Handy',
      model.CampusItemRarity.epic => isChinese ? '神器' : 'Clutch',
    };

class CampusItemRarityBadge extends StatelessWidget {
  const CampusItemRarityBadge({
    super.key,
    required this.rarity,
    required this.isChinese,
    this.compact = false,
  });

  final model.CampusItemRarity rarity;
  final bool isChinese;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = campusItemRarityAccent(rarity);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 7,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: campusItemRarityMist(rarity),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: .42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            campusItemRarityIcon(rarity),
            size: compact ? 11 : 13,
            color: accent,
          ),
          SizedBox(width: compact ? 3 : 4),
          Flexible(
            child: Text(
              campusItemRarityLabel(rarity, isChinese),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: accent,
                fontSize: compact ? 9 : 11,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color campusItemFlatSurface(model.CampusItemRarity rarity) =>
    Color.lerp(panelInk, campusItemRarityMist(rarity), .55)!;
