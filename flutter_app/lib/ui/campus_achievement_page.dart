import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import 'language.dart';
import 'theme.dart';

class CampusAchievementPage extends StatefulWidget {
  const CampusAchievementPage({
    super.key,
    required this.state,
    this.unlockToasts = const [],
  });

  final AchievementState state;
  final List<AchievementUnlockToast> unlockToasts;

  @override
  State<CampusAchievementPage> createState() => _CampusAchievementPageState();
}

class _CampusAchievementPageState extends State<CampusAchievementPage> {
  static const _domains = <String, (String, String)>{
    'all': ('All', '全部'),
    'academic': ('Academic', '学业'),
    'tech': ('Tech', '技术'),
    'social': ('Social', '人际'),
    'wealth': ('Wealth', '财富'),
    'life': ('Life', '生活'),
    'collection': ('Collection', '收藏'),
    'endings': ('Endings', '结局'),
  };
  var _domain = 'all';

  @override
  Widget build(BuildContext context) {
    final models = buildVisibleAchievements(widget.state)
        .where((model) => _domain == 'all' || model.domain == _domain)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title:
            Text(context.choose('Achievements', '成就墙'), style: campusHeading),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.unlockToasts.isNotEmpty)
            Container(
              key: const ValueKey('achievement-unlock-toast'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: panelLift,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${context.choose('New achievement', '新成就')}：'
                '${context.isChinese ? widget.unlockToasts.last.titleZh : _englishId(widget.unlockToasts.last.trackId)} '
                'Lv${widget.unlockToasts.last.level}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(spacing: 7, runSpacing: 7, children: [
            for (final entry in _domains.entries)
              ChoiceChip(
                key: ValueKey('achievement-domain-${entry.key}'),
                showCheckmark: false,
                label: CampusChipLabel(
                  context.choose(entry.value.$1, entry.value.$2),
                  selected: _domain == entry.key,
                ),
                selected: _domain == entry.key,
                onSelected: (_) => setState(() => _domain = entry.key),
              ),
          ]),
          const SizedBox(height: 12),
          CampusAchievementGrid(models: models, state: widget.state),
        ],
      ),
    );
  }

  String _englishId(String id) => id
      .split('_')
      .map((word) =>
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

class CampusAchievementGrid extends StatefulWidget {
  const CampusAchievementGrid({
    super.key,
    required this.models,
    required this.state,
  });

  final List<AchievementViewModel> models;
  final AchievementState state;

  @override
  State<CampusAchievementGrid> createState() => _CampusAchievementGridState();
}

class _CampusAchievementGridState extends State<CampusAchievementGrid> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    AchievementViewModel? selected;
    for (final model in widget.models) {
      if (model.id == _selectedId) selected = model;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GridView.builder(
        key: const ValueKey('achievement-badge-grid'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: .9,
        ),
        itemCount: widget.models.length,
        itemBuilder: (context, index) {
          final model = widget.models[index];
          return _AchievementBadge(
            key: ValueKey('achievement-${model.id}'),
            model: model,
            progress: widget.state.progressValues[model.id] ?? 0,
            selected: model.id == _selectedId,
            onTap: () => setState(() {
              _selectedId = _selectedId == model.id ? null : model.id;
            }),
          );
        },
      ),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        child: selected == null
            ? const SizedBox.shrink()
            : Container(
                key: ValueKey('achievement-detail-${selected.id}'),
                margin: const EdgeInsets.only(top: 9),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: panelLift,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _achievementCondition(context, selected),
                  style: const TextStyle(color: gameInk, height: 1.3),
                ),
              ),
      ),
    ]);
  }
}

class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({
    super.key,
    required this.model,
    required this.progress,
    required this.selected,
    required this.onTap,
  });

  final AchievementViewModel model;
  final int progress;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = model.unlockedLevel > 0;
    final badgeColor =
        unlocked ? const Color(0xfffff1d7) : const Color(0xfffcf9f2);
    final iconColor = unlocked ? sand : const Color(0xff67766c);
    final tier = model.nextTier;
    final progressLabel = model.isHidden
        ? '?'
        : tier != null
            ? '${progress.clamp(0, tier.targetValue)}/${tier.targetValue}'
            : 'Lv${model.unlockedLevel}';
    return Material(
      color: badgeColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? iconColor : cardLine, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 12, 7, 8),
            child: Column(children: [
              Icon(_achievementIcon(model.id), color: iconColor, size: 30),
              const SizedBox(height: 7),
              Expanded(
                child: Center(
                  child: Text(
                    context.isChinese ? model.titleZh : _englishId(model.id),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: unlocked ? gameInk : softInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                    ),
                  ),
                ),
              ),
            ]),
          ),
          Positioned(
            right: 5,
            top: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: unlocked ? sand : const Color(0xffd7d5cd),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                progressLabel,
                style: TextStyle(
                  color: unlocked ? panelInk : softInk,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

IconData _achievementIcon(String id) {
  return switch (id) {
    'academic_evergreen' => Icons.school_rounded,
    'deadline_master' => Icons.timer_rounded,
    'code_sleepless' => Icons.terminal_rounded,
    'full_stack_generalist' => Icons.hub_rounded,
    'campus_popularity' => Icons.groups_rounded,
    'dayuwan_regular' => Icons.ramen_dining_rounded,
    'money_maker' => Icons.savings_rounded,
    'shop_regular' => Icons.shopping_bag_rounded,
    'dorm_mushroom' => Icons.night_shelter_rounded,
    'treasure_bag' => Icons.backpack_rounded,
    'parallel_self' => Icons.alt_route_rounded,
    'if_badge_pride' => Icons.workspace_premium_rounded,
    'if_badge_greed' => Icons.diamond_rounded,
    'if_badge_sloth' => Icons.bedtime_rounded,
    'if_badge_vainglory' => Icons.visibility_rounded,
    'if_badge_gluttony' => Icons.restaurant_rounded,
    'if_badge_lust' => Icons.favorite_rounded,
    'if_badge_advent' => Icons.celebration_rounded,
    'if_badge_galaxy_railway' => Icons.train_rounded,
    'if_badge_wrath' => Icons.flash_on_rounded,
    'if_badge_envy' => Icons.compare_arrows_rounded,
    'if_badge_streamer' => Icons.live_tv_rounded,
    'if_badge_wanderer' => Icons.travel_explore_rounded,
    _ => Icons.emoji_events_rounded,
  };
}

String _achievementCondition(
  BuildContext context,
  AchievementViewModel model,
) {
  if (model.isHidden) {
    return context.choose(
        'Find a clue to this hidden route first.', '先遇见对应隐藏路线的苗头。');
  }
  final tier = model.nextTier;
  if (tier == null) {
    return context.choose('All tiers unlocked.', '全部档位已解锁。');
  }
  final target = tier.targetValue;
  final condition = switch (model.id) {
    'academic_evergreen' =>
      context.choose('Reach $target Academic', '单局学业达到 $target'),
    'deadline_master' =>
      context.choose('Survive $target extreme deadlines', '累计完成 $target 次极限卡点'),
    'code_sleepless' => context.choose('Reach $target Tech', '单局专业达到 $target'),
    'full_stack_generalist' =>
      context.choose('Take $target cross-major courses', '累计修读 $target 门跨专业课程'),
    'campus_popularity' =>
      context.choose('Reach $target Social', '单局人际达到 $target'),
    'dayuwan_regular' =>
      context.choose('Visit Dayuwan $target times', '累计去大渔湾 $target 次'),
    'money_maker' =>
      context.choose('Earn ¥$target across runs', '累计赚取 ¥$target'),
    'shop_regular' =>
      context.choose('Buy $target shop items', '累计购买 $target 件小卖部商品'),
    'dorm_mushroom' =>
      context.choose('Trigger $target dorm days', '累计触发 $target 次宅宿日'),
    'treasure_bag' =>
      context.choose('Collect $target different items', '累计收集 $target 种不同道具'),
    'parallel_self' =>
      context.choose('Unlock $target endings', '累计解锁 $target 个结局'),
    _ when model.id.startsWith('if_badge_') =>
      context.choose('Trigger this hidden route', '触发对应隐藏路线'),
    _ => context.choose('Reach $target progress', '进度达到 $target'),
  };
  return context.isChinese
      ? '$condition · ${tier.rewardDescZh}'
      : '$condition · Unlock Lv${tier.level}';
}

String _englishId(String id) => id
    .split('_')
    .map((word) =>
        word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');
