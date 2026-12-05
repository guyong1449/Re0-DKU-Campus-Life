import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/models/campus_run.dart';
import 'campus_achievement_page.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_inventory_sheet.dart';
import 'widgets/campus_network_sheet.dart';

class CampusAchievementItemsPage extends StatefulWidget {
  const CampusAchievementItemsPage({
    super.key,
    required this.run,
    required this.achievementState,
    this.onChanged,
    this.showItems = true,
    this.showNetwork = false,
    this.showAchievements = true,
    this.showEndings = false,
    this.embedded = false,
  });

  final CampusRun run;
  final AchievementState achievementState;
  final VoidCallback? onChanged;
  final bool showItems;
  final bool showNetwork;
  final bool showAchievements;
  final bool showEndings;
  final bool embedded;

  @override
  State<CampusAchievementItemsPage> createState() =>
      _CampusAchievementItemsPageState();
}

class _CampusAchievementItemsPageState
    extends State<CampusAchievementItemsPage> {
  @override
  Widget build(BuildContext context) {
    final achievements = buildVisibleAchievements(widget.achievementState);
    final children = <Widget>[
      if (widget.showItems) ...[
        Text(
          context.choose('Wearing now · 3 slots', '正在佩戴 3 槽'),
          style: campusHeading,
        ),
        const SizedBox(height: 9),
        CampusEquippedSlots(
          run: widget.run,
          keyPrefix: 'achievement-item-slot',
          onChanged: _changed,
        ),
        const SizedBox(height: 14),
        Text(context.choose('Owned wearable items', '已拥有道具'),
            style: campusHeading),
        CampusOwnedItemGrid(
          run: widget.run,
          keyPrefix: 'achievement-item',
          shrinkWrap: true,
          onChanged: _changed,
        ),
        const SizedBox(height: 16),
        Text(context.choose('Consumables', '背包消耗品'), style: campusHeading),
        CampusConsumableGrid(
          run: widget.run,
          keyPrefix: 'achievement-consumable',
          shrinkWrap: true,
          onChanged: _changed,
        ),
      ],
      if (widget.showNetwork) ...[
        if (widget.showItems) const SizedBox(height: 16),
        Text(context.choose('Relationships', '人际关系'), style: campusHeading),
        const SizedBox(height: 8),
        CampusNetworkSheet(run: widget.run, embedded: true),
      ],
      if (widget.showAchievements) ...[
        if (widget.showItems || widget.showNetwork) const SizedBox(height: 16),
        Text(context.choose('Campus achievements', '校园成就'),
            style: campusHeading),
        const SizedBox(height: 8),
        CampusAchievementGrid(
          models: achievements,
          state: widget.achievementState,
        ),
      ],
      if (widget.showEndings) ...[
        if (widget.showItems || widget.showNetwork || widget.showAchievements)
          const SizedBox(height: 16),
        Text(context.choose('Ending collection', '结局收集图鉴'),
            style: campusHeading),
        const SizedBox(height: 8),
        CampusEndingGallery(run: widget.run),
      ],
    ];
    if (widget.embedded) {
      return Padding(
        key: const ValueKey('shop-items-page'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }
    return ListView(
      key: ValueKey(widget.showNetwork
          ? 'achievement-network-page'
          : 'achievement-items-page'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: children,
    );
  }

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }
}
