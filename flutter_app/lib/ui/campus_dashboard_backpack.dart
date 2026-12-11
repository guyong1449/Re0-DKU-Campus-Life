import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_dialogue_engine.dart';
import '../domain/engine/campus_item_catalog.dart';
import '../domain/engine/campus_requirements.dart' show isCampusResearchUnlocked;
import '../domain/engine/campus_shop_engine.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_dialogue.dart';
import '../domain/models/campus_item.dart';
import '../domain/models/campus_run.dart';
import 'campus_audio.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_session.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_character_fx_palette.dart' show campusAppearanceFxTriad;
import 'widgets/campus_dashboard_activity_areas.dart'
    show normalizeCampusActivityAreaId;
import 'widgets/campus_item_bonuses.dart';
import 'widgets/campus_item_icon.dart';


class CampusDashboardBackpack {
  const CampusDashboardBackpack({
    required ValueGetter<CampusAppearance> appearance,
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required this.context,
    required ValueGetter<CampusRun> run,
    required CampusDashboardSceneSession sceneSession,
    required Future<bool> Function(String action, String itemId,
            {bool itemFeedback})
        shopAction,
    required void Function(VoidCallback) updateDashboard,
  })  : _getAppearance = appearance,
        _getBusy = busy,
        _chromeSession = chromeSession,
        _getRun = run,
        _sceneSession = sceneSession,
        _shopAction = shopAction,
        _updateDashboard = updateDashboard;

  final ValueGetter<CampusAppearance> _getAppearance;
  final ValueGetter<bool> _getBusy;
  final CampusDashboardChromeSession _chromeSession;
  final BuildContext context;
  final ValueGetter<CampusRun> _getRun;
  final CampusDashboardSceneSession _sceneSession;
  final Future<bool> Function(String action, String itemId, {bool itemFeedback})
      _shopAction;
  final void Function(VoidCallback) _updateDashboard;

  CampusAppearance get _appearance => _getAppearance();
  bool get _busy => _getBusy();
  CampusRun get run => _getRun();

  bool _itemUnlocksDialogueChoice(CampusItem item, DialogueScene scene) {
    if (!CampusShopEngine.canUseConsumable(run, item.id)) return false;
    final pending = scene.choices.where((choice) =>
        choice.hasStatRequirements &&
        !choiceMeetsStatRequirements(run, choice));
    if (pending.isEmpty) return false;
    final trial = CampusRun.fromJson(run.toJson());
    return CampusShopEngine.useConsumable(trial, item.id) &&
        pending.any((choice) => choiceMeetsStatRequirements(trial, choice));
  }

  bool _isTriggerableUnlockItem(CampusItem item) {
    final active = _sceneSession.active;
    if (active != null) {
      if (active.isSettled) return false;
      return _itemUnlocksDialogueChoice(item, active.dialogue);
    }
    if (!CampusShopEngine.canUseConsumable(run, item.id)) return false;
    final normalizedSelectedArea =
        normalizeCampusActivityAreaId(_chromeSession.selectedActivityArea);
    return _backpackItemAreas(item).contains(normalizedSelectedArea);
  }

  Widget dockedBackpackHandle(BuildContext context) {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    if (_chromeSession.backpackOpen ||
        _chromeSession.selectedTab != CampusTab.campus) {
      return const SizedBox.shrink();
    }
    final totalCount =
        run.consumables.values.fold<int>(0, (sum, v) => sum + (v > 0 ? v : 0));
    final active = _sceneSession.active;
    final triggerableItems = [
      for (final item in supplies)
        if (_isTriggerableUnlockItem(item)) item,
    ];
    final sparkling = triggerableItems.isNotEmpty;
    final topTriggerable = triggerableItems.isEmpty
        ? null
        : triggerableItems.reduce(
            (a, b) => b.rarity.index > a.rarity.index ? b : a,
          );
    final handleAccent = topTriggerable != null
        ? _characterDeepAccent
        : _characterDeepAccent;
    final topPos =
        (_chromeSession.backpackHandleTop ?? 86.0).clamp(16.0, 420.0);
    return PositionedDirectional(
      end: 0,
      top: topPos,
      child: GestureDetector(
        onVerticalDragUpdate: (details) {
          _updateDashboard(() {
            _chromeSession.backpackHandleTop =
                ((_chromeSession.backpackHandleTop ?? 86.0) + details.delta.dy)
                    .clamp(16.0, 420.0);
          });
        },
        child: CampusSyncGlowPulse(
          key: const ValueKey('campus-docked-backpack-pulse'),
          active: sparkling,
          color: handleAccent,
          borderRadius: 14,
          child: CampusSparklingBackpackHandle(
            totalCount: totalCount,
            sparkling: sparkling,
            accentColor: handleAccent,
            starColors: campusAppearanceFxTriad(_appearance),
            onTap: (active?.isSettling ?? false)
                ? null
                : () {
                    CampusAudio.feedbackForTabSwitch();
                    _updateDashboard(() => _chromeSession.backpackOpen = true);
                  },
          ),
        ),
      ),
    );
  }

  Set<String> _backpackItemAreas(CampusItem item) {
    final areas = <String>{};
    if ((item.statModifiers['academic'] ?? 0) > 0) {
      areas.add('study');
    }
    if ((item.statModifiers['tech'] ?? 0) > 0) {
      areas.add('research');
    }
    if ((item.statModifiers['sparkIgnitionPercent'] ?? 0) > 0 ||
        (item.statModifiers['sparkIgnitionMultiplierPoints'] ?? 0) > 0) {
      areas.add('study');
      if (isCampusResearchUnlocked(run)) areas.add('research');
    }
    if ((item.statModifiers['social'] ?? 0) > 0) {
      areas.add('social');
      areas.add('clubs');
    }
    if ((item.statModifiers['money'] ?? 0) > 0) {
      areas.add('work');
    }
    if ((item.statModifiers['energy'] ?? 0) > 0) {
      areas.add('food');
      areas.add('rest');
    }
    return areas;
  }

  bool areaHasUsefulBackpackItem(String areaId) {
    if (_chromeSession.armedBackpackItemId case final armedId?) {
      final armedItem = campusItemsById[armedId];
      if (armedItem != null && (run.consumables[armedId] ?? 0) > 0) {
        return _backpackItemAreas(armedItem).contains(areaId);
      }
    }
    for (final entry in run.consumables.entries) {
      if (entry.value <= 0) continue;
      final item = campusItemsById[entry.key];
      if (item != null && _backpackItemAreas(item).contains(areaId)) {
        return true;
      }
    }
    return false;
  }

  Color get _characterDeepAccent => Color.lerp(
        campusAppearanceFxTriad(_appearance).first,
        gameInk,
        0.32,
      )!;

  Widget inlineBackpackSideRail(BuildContext context) {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    final open = _chromeSession.backpackOpen &&
        _chromeSession.selectedTab == CampusTab.campus;
    final railWidth =
        (MediaQuery.sizeOf(context).width * 0.42).clamp(150.0, 196.0);
    final maxRailHeight =
        (MediaQuery.sizeOf(context).height * 0.48).clamp(180.0, 360.0);
    if (!open) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: railWidth,
        maxHeight: maxRailHeight,
      ),
      child: Container(
        key: const ValueKey('campus-inline-backpack-rail'),
        width: railWidth,
        decoration: BoxDecoration(
          color: panelInk.withValues(alpha: .97),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(14),
          ),
          border: Border.all(
            color: _characterDeepAccent.withValues(alpha: .46),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .12),
              blurRadius: 12,
              offset: const Offset(-3, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
              decoration: BoxDecoration(
                color: Color.lerp(panelInk, _characterDeepAccent, .10),
                border: const Border(bottom: BorderSide(color: cardLine)),
              ),
              child: Row(
                children: [
                  Icon(Icons.backpack_rounded,
                      size: 16, color: _characterDeepAccent),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      context.choose('Backpack', '随身背包'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: campusHeading.copyWith(
                          fontSize: 13.5, color: _characterDeepAccent),
                    ),
                  ),
                  IconButton(
                    tooltip: context.choose('Collapse', '收起'),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    iconSize: 16,
                    onPressed: () => _updateDashboard(() {
                      _chromeSession.backpackOpen = false;
                      _chromeSession.armedBackpackItemId = null;
                    }),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
            if (supplies.isNotEmpty)
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(8),
                  children: [
                    for (final item in [
                    for (final entry in supplies)
                      if (_isTriggerableUnlockItem(entry)) entry,
                    for (final entry in supplies)
                      if (!_isTriggerableUnlockItem(entry)) entry,
                  ])
                    Builder(builder: (context) {
                      final armed =
                          _chromeSession.armedBackpackItemId == item.id;
                      final triggerable = _isTriggerableUnlockItem(item);
                      final highlightActive = armed || triggerable;
                      final itemAccent = campusItemRarityAccent(item.rarity);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: highlightActive
                                ? Border.all(
                                    color: itemAccent.withValues(
                                        alpha: armed ? 0.85 : 0.65),
                                    width: armed ? 1.5 : 1.25,
                                  )
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: gameInk.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: CampusSyncGlowPulse(
                            key: ValueKey(
                                'dashboard-backpack-pulse-${item.id}'),
                            active: highlightActive,
                            color: itemAccent,
                            borderRadius: 10,
                            wiggle: true,
                            fillColor: armed
                                ? Color.lerp(panelInk, itemAccent, .12)!
                                : panelInk,
                            child: Material(
                              color: highlightActive
                                  ? Colors.transparent
                                  : panelInk,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                key: ValueKey(
                                    'dashboard-backpack-use-${item.id}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: (_sceneSession.active != null
                                        ? !_sceneSession.active!.canSettle
                                        : _busy)
                                    ? null
                                    : () {
                                        if (_chromeSession
                                                .armedBackpackItemId !=
                                            item.id) {
                                          CampusAudio.playSoftTap();
                                          _updateDashboard(() {
                                            _chromeSession.armedBackpackItemId =
                                                item.id;
                                          });
                                          return;
                                        }
                                        _updateDashboard(() => _chromeSession
                                            .armedBackpackItemId = null);
                                        unawaited(_shopAction(
                                            'roguelikeUseItem', item.id));
                                      },
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CampusProductIcon(
                                              item: item, size: 22),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              context.choose(
                                                  item.nameEn, item.nameZh),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: gameInk,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            armed
                                                ? context.choose(
                                                    'Use ×${run.consumables[item.id] ?? 0}',
                                                    'Use ×${run.consumables[item.id] ?? 0}',
                                                  )
                                                : '×${run.consumables[item.id] ?? 0}',
                                            style: TextStyle(
                                              color: highlightActive
                                                  ? itemAccent
                                                  : softInk,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      CampusItemBonuses(
                                          item: item, compact: true),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
