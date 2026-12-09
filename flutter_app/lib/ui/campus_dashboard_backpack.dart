part of 'campus_roguelike_dashboard.dart';

extension _CampusDashboardBackpack on _CampusRoguelikeDashboardState {
  Widget _dockedBackpackHandle(BuildContext context) {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    if (_chromeSession.backpackOpen || _chromeSession.selectedTab != CampusTab.campus) {
      return const SizedBox.shrink();
    }
    final totalCount =
        run.consumables.values.fold<int>(0, (sum, v) => sum + (v > 0 ? v : 0));
    final locked = run.lockedTaskCard;
    final hasUnlock = locked != null &&
        !locked.unlocked &&
        CampusTaskBoardEngine.unlockItemId(run, locked) != null;
    final hasDialogueBoost = _sceneSession.dialogue != null &&
        !_eventSettled &&
        _sceneSession.dialogue!.choices
            .any((c) => c.isRisky || !choiceMeetsStatRequirements(run, c));
    final energyMax = CampusRoguelikeEngine.energyMaxForRun(run);
    final hasEnergySupply = run.energy < (energyMax * 0.80).round() &&
        supplies.any((item) => (item.statModifiers['energy'] ?? 0) > 0);
    final sparkling = hasUnlock || hasDialogueBoost || hasEnergySupply;
    final topPos = (_chromeSession.backpackHandleTop ?? 86.0).clamp(16.0, 420.0);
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
          active: sparkling,
          color: _characterDeepAccent,
          borderRadius: 14,
          child: CampusSparklingBackpackHandle(
            totalCount: totalCount,
            sparkling: sparkling,
            accentColor: _characterDeepAccent,
            onTap: _sceneSession.settlingChoice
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
    if ((item.statModifiers['academic'] ?? 0) > 0 ||
        (item.statModifiers['sparkIgnitionPercent'] ?? 0) > 0 ||
        (item.statModifiers['sparkIgnitionMultiplierPoints'] ?? 0) > 0) {
      areas.add('study');
    }
    if ((item.statModifiers['tech'] ?? 0) > 0) {
      areas.add('study');
    }
    if ((item.statModifiers['social'] ?? 0) > 0) {
      areas.add('social-friends');
      areas.add('clubs');
    }
    if ((item.statModifiers['money'] ?? 0) > 0) {
      areas.add('work');
    }
    return areas;
  }

  bool _backpackItemMatchesCurrent(CampusItem item) {
    final unlocksTask = run.lockedTaskCard != null &&
        !run.lockedTaskCard!.unlocked &&
        item.rarity.index >= run.lockedTaskCard!.rarity.index;
    if (unlocksTask) return true;
    final areas = _backpackItemAreas(item);
    return areas.contains(_chromeSession.selectedActivityArea);
  }

  bool _areaHasUsefulBackpackItem(String areaId) {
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
        campusCharacterFxTriad(widget.appearance.look).first,
        gameInk,
        0.32,
      )!;

  Widget _inlineBackpackSideRail(BuildContext context) {
    final supplies = [
      for (final entry in run.consumables.entries)
        if (entry.value > 0 && campusItemsById[entry.key] != null)
          campusItemsById[entry.key]!,
    ];
    final open = _chromeSession.backpackOpen && _chromeSession.selectedTab == CampusTab.campus;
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
                    onPressed: () => _updateDashboard(() => _chromeSession.backpackOpen = false),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(8),
                children: [
                  if (supplies.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 14),
                      child: Text(
                        context.choose(
                          'No supplies yet. Pick some up in the Shop.',
                          '暂无消耗品，可去小卖部补给。',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  for (final item in supplies)
                    Builder(builder: (context) {
                      final armed = _chromeSession.armedBackpackItemId == item.id;
                      final energyMax =
                          CampusRoguelikeEngine.energyMaxForRun(run);
                      final recommendEnergy =
                          run.energy < (energyMax * 0.80).round() &&
                              (item.statModifiers['energy'] ?? 0) > 0;
                      final unlocksWeeklyTask = run.lockedTaskCard != null &&
                          !run.lockedTaskCard!.unlocked &&
                          item.rarity.index >= run.lockedTaskCard!.rarity.index;
                      final usefulNow = _backpackItemMatchesCurrent(item) ||
                          unlocksWeeklyTask;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: gameInk.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: CampusSyncGlowPulse(
                            active: armed || usefulNow,
                            color: seafoam,
                            borderRadius: 10,
                            wiggle: true,
                            fillColor: armed
                                ? Color.lerp(panelInk, seafoam, .12)!
                                : panelInk,
                            child: Material(
                              color: (armed || usefulNow)
                                  ? Colors.transparent
                                  : panelInk,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                key: ValueKey(
                                    'dashboard-backpack-use-${item.id}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: _busy
                                    ? null
                                    : () {
                                        if (_chromeSession.armedBackpackItemId != item.id) {
                                          CampusAudio.playSoftTap();
                                          final matchedAreas =
                                              _backpackItemAreas(item);
                                          _updateDashboard(() {
                                            _chromeSession.armedBackpackItemId = item.id;
                                            if (matchedAreas.isNotEmpty &&
                                                !matchedAreas.contains(
                                                    _chromeSession.selectedActivityArea)) {
                                              _chromeSession.selectedActivityArea =
                                                  matchedAreas.first;
                                              _chromeSession.armedOptionKey = null;
                                            }
                                          });
                                          return;
                                        }
                                        _updateDashboard(
                                            () => _chromeSession.armedBackpackItemId = null);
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
                                            '×${run.consumables[item.id] ?? 0}',
                                            style: TextStyle(
                                              color: armed || usefulNow
                                                  ? seafoam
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
                                      if (recommendEnergy)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Text(
                                            context.choose(
                                                'Usable now · Energy',
                                                '当前可用 · 补精力'),
                                            style: const TextStyle(
                                              color: seafoam,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      if (armed) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          decoration: BoxDecoration(
                                            color: seafoam,
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            context.choose('Tap again to use →',
                                                '再点一次使用 →'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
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
