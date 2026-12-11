import '../domain/models/campus_appearance.dart';
import 'widgets/campus_footprints.dart';
import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_ending_page.dart';
import 'campus_achievement_page.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_career_report_colors.dart';
import 'widgets/campus_career_report_style.dart';
import 'widgets/campus_ending_batch_export.dart';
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
    this.onSocialAction,
    this.onCustomizeContact,
    this.onInviteContact,
    this.showItems = true,
    this.showNetwork = false,
    this.showAchievements = true,
    this.showEndings = false,
    this.footprintsAppearance,
    this.catalog,
    this.embedded = false,
    this.itemsOpenRequest = 0,
    this.peopleOpenRequest = 0,
    this.selectableContactIds,
    this.onSelectContact,
    this.unreadAchievements = 0,
    this.onAchievementsSeen,
  });

  final CampusRun run;
  final AchievementState achievementState;
  final VoidCallback? onChanged;
  final Future<bool> Function(String action, String itemId)? onShopAction;
  final Future<bool> Function(String id, String name)? onRenameContact;
  final Future<bool> Function(String, Map<String, dynamic>)? onSocialAction;
  final Future<bool> Function(
    String id,
    CampusContactPatch patch,





  )? onCustomizeContact;
  final void Function(String targetId, String displayName, bool isProfessor)?
      onInviteContact;
  final bool showItems;
  final bool showNetwork;
  final bool showAchievements;
  final bool showEndings;
  final CampusAppearance? footprintsAppearance;
  final GameCatalog? catalog;
  final bool embedded;
  final int itemsOpenRequest;
  final int peopleOpenRequest;
  final Set<String>? selectableContactIds;
  final ValueChanged<String>? onSelectContact;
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
  void initState() {
    super.initState();
    if (widget.selectableContactIds != null) _section = _CollectionSection.people;
  }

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
        duration: const Duration(milliseconds: 240),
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

  List<Widget> _sectionChildren(
    BuildContext context,
    _CollectionSection section,
  ) =>
      switch (section) {
        _CollectionSection.items => [
            Text(context.choose('Equipment', '已装备'), style: campusHeading),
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
            Text(context.choose('Owned Equipment', '已有装备'), style: campusHeading),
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
              onSocialAction: widget.onSocialAction,
              onCustomize: widget.onCustomizeContact,
              onInvite: widget.onInviteContact,
              selectableContactIds: widget.selectableContactIds,
              onSelectContact: widget.onSelectContact,
            ),
          ],
        _CollectionSection.badges => [
            Text(context.choose('Achievements', '成就'), style: campusHeading),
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.choose('Ending Collection', '结局图鉴'),
                    style: campusHeading,
                  ),
                ),
                if (widget.catalog != null)
                  OutlinedButton.icon(
                    key: const ValueKey('ending-gallery-batch-export'),
                    onPressed: () {
                      showCampusEndingBatchExportDialog(
                        context,
                        run: widget.run,
                        appearance: widget.footprintsAppearance ??
                            const CampusAppearance(),
                        catalog: widget.catalog!,
                        unlockedEndingIds:
                            widget.achievementState.unlockedEndingIds,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: careerReportPaper,
                      foregroundColor: gameInk,
                      side: const BorderSide(
                        color: borderDefault,
                        width: 0.75,
                      ),
                      minimumSize: const Size(0, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: careerReportLabelStyle.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    icon: const Icon(
                      Icons.collections_bookmark_outlined,
                      size: 14,
                    ),
                    label: Text(context.choose('Batch Export', '批量导出')),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            CampusEndingGallery(
              run: widget.run,
              appearance:
                  widget.footprintsAppearance ?? const CampusAppearance(),
              unlockedEndingIds: widget.achievementState.unlockedEndingIds,
              onSelectEnding: widget.catalog == null
                  ? null
                  : (endingId) {
                      Navigator.of(context).push<void>(MaterialPageRoute(
                        builder: (_) => CampusEndingPreviewPage(
                          run: widget.run,
                          appearance: widget.footprintsAppearance ??
                              const CampusAppearance(),
                          catalog: widget.catalog!,
                          initialEndingId: endingId,
                          unlockedEndingIds:
                              widget.achievementState.unlockedEndingIds,
                        ),
                      ));
                    },
            ),
          ],
      };

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }
}

enum _CollectionSection {
  items,
  people,
  badges,
  endings,
  footprints;

  String label(BuildContext context) => switch (this) {
        items => context.choose('Items', '物品'),
        people => context.choose('People', '人物'),
        badges => context.choose('Badges', '成就'),
        endings => context.choose('Endings', '结局'),
        footprints => context.choose('Visits', '足迹'),
      };
}

class _CollectionNavigation extends StatelessWidget {
  const _CollectionNavigation({
    required this.sections,
    required this.active,
    required this.onSelected,
    required this.unreadAchievements,
  });

  final List<_CollectionSection> sections;
  final _CollectionSection active;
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
                          item.label(context),
                          key: ValueKey('collection-section-${item.name}'),
                          textAlign: TextAlign.center,
                          style: campusHeading.copyWith(
                            fontSize: 15,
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
                duration: const Duration(milliseconds: 240),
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
