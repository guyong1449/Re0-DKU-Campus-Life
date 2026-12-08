import '../domain/models/campus_appearance.dart';
import 'widgets/campus_footprints.dart';
import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_weekly_rewards.dart';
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
    this.onShopAction,
    this.onRenameContact,
    this.onInviteContact,
    this.showItems = true,
    this.showNetwork = false,
    this.showAchievements = true,
    this.showEndings = false,
    this.footprintsAppearance,
    this.embedded = false,
    this.itemsOpenRequest = 0,
    this.peopleOpenRequest = 0,
    this.unreadAchievements = 0,
    this.onAchievementsSeen,
  });

  final CampusRun run;
  final AchievementState achievementState;
  final VoidCallback? onChanged;
  final Future<bool> Function(String action, String itemId)? onShopAction;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final void Function(String targetId, String displayName, bool isProfessor)?
      onInviteContact;
  final bool showItems;
  final bool showNetwork;
  final bool showAchievements;
  final bool showEndings;
  final CampusAppearance? footprintsAppearance;
  final bool embedded;
  final int itemsOpenRequest;
  final int peopleOpenRequest;
  final int unreadAchievements;
  final VoidCallback? onAchievementsSeen;

  @override
  State<CampusAchievementItemsPage> createState() =>
      _CampusAchievementItemsPageState();
}

class _CampusAchievementItemsPageState
    extends State<CampusAchievementItemsPage> {
  _CollectionSection _section = _CollectionSection.items;
  Set<String> _recentTracks = const {};

  @override
  void didUpdateWidget(covariant CampusAchievementItemsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemsOpenRequest != widget.itemsOpenRequest) {
      _section = _CollectionSection.items;
    } else if (oldWidget.peopleOpenRequest != widget.peopleOpenRequest) {
      _section = _CollectionSection.people;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sections = <_CollectionSection>[
      if (widget.showItems) _CollectionSection.items,
      if (widget.showNetwork) _CollectionSection.people,
      if (widget.showAchievements) _CollectionSection.badges,
      if (widget.showEndings) _CollectionSection.endings,
      if (widget.footprintsAppearance != null) _CollectionSection.footprints,
    ];
    final section = sections.contains(_section) ? _section : sections.first;
    final children = <Widget>[
      _CollectionNavigation(
        sections: sections,
        active: section,
        unreadAchievements: widget.unreadAchievements,
        label: (item) => _sectionLabel(context, item),
        onSelected: (item) {
          if (_section != item) {
            setState(() {
              _section = item;
              _recentTracks = item == _CollectionSection.badges
                  ? unreadCampusAchievementTracks(widget.run)
                  : const {};
            });
          }
          if (item == _CollectionSection.badges) widget.onAchievementsSeen?.call();
        },
      ),
      const SizedBox(height: 14),
      AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
        transitionBuilder: (child, animation) {
          final motion =
              animation.drive(CurveTween(curve: Curves.easeOutCubic));
          return FadeTransition(
            opacity: motion,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, .025), end: Offset.zero)
                  .animate(motion),
              child: child,
            ),
          );
        },
        child: Column(
          key: ValueKey('collection-${section.name}-page'),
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
        _CollectionSection.footprints => context.choose('Footprints', '校园足迹'),
      };

  List<Widget> _sectionChildren(
    BuildContext context,
    _CollectionSection section,
  ) =>
      switch (section) {
        _CollectionSection.items => [
            Text(context.choose('Equipment', '装备'), style: campusHeading),
            const SizedBox(height: 9),
            CampusEquippedSlots(
              run: widget.run,
              keyPrefix: 'achievement-item-slot',
              onChanged: _changed,
              onUnequip: widget.onShopAction == null
                  ? null
                  : (id) => widget.onShopAction!('roguelikeUnequip', id),
            ),
            const SizedBox(height: 14),
            Text(context.choose('Owned equipment', '已拥有装备'),
                style: campusHeading),
            CampusOwnedItemGrid(
              run: widget.run,
              keyPrefix: 'achievement-item',
              shrinkWrap: true,
              onChanged: _changed,
              onEquip: widget.onShopAction == null
                  ? null
                  : (id) => widget.onShopAction!('roguelikeEquip', id),
            ),
            const SizedBox(height: 16),
            Text(context.choose('Consumables', '消耗品'), style: campusHeading),
            CampusConsumableGrid(
              run: widget.run,
              keyPrefix: 'achievement-consumable',
              shrinkWrap: true,
              onChanged: _changed,
              onUse: widget.onShopAction == null
                  ? null
                  : (id) => widget.onShopAction!('roguelikeUseItem', id),
            ),
          ],
        _CollectionSection.people => [
            Text(context.choose('Relationships', '人际关系'), style: campusHeading),
            const SizedBox(height: 8),
            CampusNetworkSheet(
              run: widget.run,
              embedded: true,
              onRename: widget.onRenameContact,
              onInvite: widget.onInviteContact,
            ),
          ],
        _CollectionSection.badges => [
            Text(context.choose('Campus achievements', '校园成就'),
                style: campusHeading),
            const SizedBox(height: 8),
            CampusAchievementGrid(
              models: buildVisibleAchievements(widget.achievementState),
              state: widget.achievementState,
              recentTracks: _recentTracks,
            ),
          ],
        _CollectionSection.footprints => [CampusFootprints(run: widget.run,
            appearance: widget.footprintsAppearance!)],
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

enum _CollectionSection { items, people, badges, endings, footprints }

class _CollectionNavigation extends StatelessWidget {
  const _CollectionNavigation({
    required this.sections,
    required this.active,
    required this.label,
    required this.onSelected,
    required this.unreadAchievements,
  });

  final List<_CollectionSection> sections;
  final _CollectionSection active;
  final String Function(_CollectionSection) label;
  final ValueChanged<_CollectionSection> onSelected;
  final int unreadAchievements;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / sections.length;
          return DecoratedBox(
            key: const ValueKey('collection-section-switcher'),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: cardLine)),
            ),
            child: Stack(children: [
              Row(children: [
                for (final item in sections)
                  Expanded(
                    child: Semantics(
                      selected: item == active,
                      child: TextButton(
                        onPressed: () => onSelected(item),
                        style: TextButton.styleFrom(
                          foregroundColor: item == active ? seafoam : softInk,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          minimumSize: const Size(0, 44),
                          shape: const RoundedRectangleBorder(),
                        ),
                        child: Badge.count(
                          count: unreadAchievements,
                          isLabelVisible: item == _CollectionSection.badges &&
                              unreadAchievements > 0,
                          backgroundColor: newDotAccent,
                          textColor: Colors.white,
                          child: Text(
                          label(item),
                          key: ValueKey('collection-section-${item.name}'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: item == active
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
              AnimatedPositioned(
                key: const ValueKey('collection-active-underline'),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                left: sections.indexOf(active) * width + width * .14,
                bottom: 0,
                width: width * .72,
                height: 3,
                child: const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: seafoam,
                      borderRadius: BorderRadius.all(Radius.circular(3)),
                    ),
                  ),
                ),
              ),
            ]),
          );
        },
      );
}
