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
    this.itemsOpenRequest = 0,
  });

  final CampusRun run;
  final AchievementState achievementState;
  final VoidCallback? onChanged;
  final bool showItems;
  final bool showNetwork;
  final bool showAchievements;
  final bool showEndings;
  final bool embedded;
  final int itemsOpenRequest;

  @override
  State<CampusAchievementItemsPage> createState() =>
      _CampusAchievementItemsPageState();
}

class _CampusAchievementItemsPageState
    extends State<CampusAchievementItemsPage> {
  _CollectionSection _section = _CollectionSection.items;

  @override
  void didUpdateWidget(covariant CampusAchievementItemsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemsOpenRequest != widget.itemsOpenRequest) {
      _section = _CollectionSection.items;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sections = <_CollectionSection>[
      if (widget.showItems) _CollectionSection.items,
      if (widget.showNetwork) _CollectionSection.people,
      if (widget.showAchievements) _CollectionSection.badges,
      if (widget.showEndings) _CollectionSection.endings,
    ];
    final section = sections.contains(_section) ? _section : sections.first;
    final children = <Widget>[
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<_CollectionSection>(
          key: const ValueKey('collection-section-switcher'),
          segments: [
            for (final item in sections)
              ButtonSegment<_CollectionSection>(
                value: item,
                label: Text(
                  _sectionLabel(context, item),
                  key: ValueKey('collection-section-${item.name}'),
                ),
              ),
          ],
          selected: {section},
          showSelectedIcon: false,
          style: const ButtonStyle(
            visualDensity: VisualDensity(horizontal: -3, vertical: -2),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onSelectionChanged: (selected) =>
              setState(() => _section = selected.single),
        ),
      ),
      const SizedBox(height: 12),
      KeyedSubtree(
        key: ValueKey('collection-${section.name}-page'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _sectionChildren(context, section),
        ),
      ),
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

  String _sectionLabel(BuildContext context, _CollectionSection section) =>
      switch (section) {
        _CollectionSection.items => context.choose('Items', '道具'),
        _CollectionSection.people => context.choose('People', '人际'),
        _CollectionSection.badges => context.choose('Badges', '成就'),
        _CollectionSection.endings => context.choose('Endings', '结局'),
      };

  List<Widget> _sectionChildren(
    BuildContext context,
    _CollectionSection section,
  ) =>
      switch (section) {
        _CollectionSection.items => [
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
        _CollectionSection.people => [
            Text(context.choose('Relationships', '人际关系'), style: campusHeading),
            const SizedBox(height: 8),
            CampusNetworkSheet(run: widget.run, embedded: true),
          ],
        _CollectionSection.badges => [
            Text(context.choose('Campus achievements', '校园成就'),
                style: campusHeading),
            const SizedBox(height: 8),
            CampusAchievementGrid(
              models: buildVisibleAchievements(widget.achievementState),
              state: widget.achievementState,
            ),
          ],
        _CollectionSection.endings => [
            Text(context.choose('Ending collection', '结局收集图鉴'),
                style: campusHeading),
            const SizedBox(height: 8),
            CampusEndingGallery(run: widget.run),
          ],
      };

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }
}

enum _CollectionSection { items, people, badges, endings }
