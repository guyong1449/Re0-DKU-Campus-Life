import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/models/campus_achievement.dart';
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
  @override
  Widget build(BuildContext context) {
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
                '${context.choose('New achievement: ', '新成就：')}'
                '${context.isChinese ? widget.unlockToasts.last.titleZh : campusAchievementTitleEn(widget.unlockToasts.last.trackId)} '
                'Lv${widget.unlockToasts.last.level}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          CampusAchievementGrid(
            models: buildVisibleAchievements(widget.state),
            state: widget.state,
          ),
        ],
      ),
    );
  }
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
  static const _domains = <String, (String, String)>{
    'all': ('All', '全部'),
    'academic': ('Academic', '学业'),
    'tech': ('Skill', '技能'),
    'social': ('Social', '人际'),
    'wealth': ('Wealth', '财富'),
    'life': ('Life', '生活'),
    'collection': ('Collection', '收藏'),
    'endings': ('Endings', '结局'),
  };
  String _domain = 'all';
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final models = widget.models;
    final bonuses = AchievementBonusSnapshot.fromState(widget.state);
    final unlocked = models.fold(0, (sum, model) => sum + model.unlockedLevel);
    final total = models.fold(
        0,
        (sum, model) =>
            sum + campusAchievementTracksById[model.id]!.tiers.length);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
        context.choose(
            '$unlocked of $total tiers unlocked', '已解锁 $unlocked / $total 阶'),
        key: const ValueKey('achievement-tier-total'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 10),
      Semantics(
        container: true,
        child: Column(
          key: const ValueKey('achievement-active-bonuses'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.choose('Permanent bonuses', '永久加成'),
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              children: [
                for (final kind in AchievementBonusKind.values)
                  if (bonuses.points(kind) > 0)
                    Text(context.isChinese
                        ? kind.label(bonuses.points(kind)).$2
                        : kind.label(bonuses.points(kind)).$1),
                if (AchievementBonusKind.values
                    .every((kind) => bonuses.points(kind) == 0))
                  Text(context.choose('No bonuses unlocked yet', '尚未解锁加成')),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Material(
        type: MaterialType.transparency,
        child: Wrap(spacing: 7, runSpacing: 7, children: [
          for (final entry in _domains.entries)
            ChoiceChip(
              key: ValueKey('achievement-domain-${entry.key}'),
              showCheckmark: false,
              backgroundColor: panelInk,
              selectedColor: _achievementDomainFill(entry.key),
              side: BorderSide(
                color: _domain == entry.key
                    ? _achievementDomainAccent(entry.key)
                    : cardLine,
                width: _domain == entry.key ? 1.4 : 1,
              ),
              labelStyle: TextStyle(
                color: _domain == entry.key
                    ? _achievementDomainAccent(entry.key)
                    : gameInk,
                fontWeight:
                    _domain == entry.key ? FontWeight.w800 : FontWeight.w600,
              ),
              label: CampusChipLabel(
                context.choose(entry.value.$1, entry.value.$2),
                selected: _domain == entry.key,
              ),
              selected: _domain == entry.key,
              onSelected: (_) => setState(() => _domain = entry.key),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      Column(
        key: const ValueKey('achievement-badge-grid'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final model in models)
            if (_domain == 'all' || model.domain == _domain)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _AchievementCard(
                  key: ValueKey('achievement-${model.id}'),
                  model: model,
                  progress: widget.state.progressValues[model.id] ?? 0,
                  expanded: model.id == _selectedId,
                  onTap: model.isHidden
                      ? null
                      : () => setState(() {
                            _selectedId =
                                _selectedId == model.id ? null : model.id;
                          }),
                ),
              ),
        ],
      ),
    ]);
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    super.key,
    required this.model,
    required this.progress,
    required this.expanded,
    required this.onTap,
  });

  final AchievementViewModel model;
  final int progress;
  final bool expanded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = model.unlockedLevel;
    final tiers = campusAchievementTracksById[model.id]!.tiers;
    final kind = AchievementBonusKind.forTrack(model.id)!;
    final (capEn, capZh) = kind.label(kind.cap);
    final target = model.nextTier?.targetValue ?? tiers.last.targetValue;
    final domainAccent = _achievementDomainAccent(model.domain);
    final accent = unlocked == 0
        ? domainAccent.withValues(alpha: .72)
        : domainAccent;
    final fill = unlocked > 0
        ? _achievementDomainFill(model.domain)
        : panelInk;
    return Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(
          color: expanded
              ? accent
              : unlocked > 0
                  ? accent.withValues(alpha: .42)
                  : cardLine,
          width: expanded || unlocked > 0 ? 1.3 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(
                  model.isHidden
                      ? Icons.lock_outline
                      : _achievementIcon(model.id),
                  color: accent,
                  size: 23),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                    model.isHidden
                        ? '???'
                        : context.isChinese
                            ? model.titleZh
                            : campusAchievementTitleEn(model.id),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (!model.isHidden) ...[
                const SizedBox(width: 8),
                Text('Lv.$unlocked/${tiers.length}',
                    key: ValueKey('achievement-level-${model.id}'),
                    style:
                        TextStyle(color: accent, fontWeight: FontWeight.w800)),
                Icon(expanded ? Icons.expand_less : Icons.expand_more,
                    size: 19),
              ],
            ]),
            const SizedBox(height: 6),
            Text(_achievementCondition(context, model)),
            if (!model.isHidden) ...[
              const SizedBox(height: 7),
              Wrap(spacing: 4, runSpacing: 4, children: [
                for (final tier in tiers)
                  Icon(
                      tier.level <= unlocked
                          ? Icons.circle
                          : Icons.circle_outlined,
                      size: 9,
                      color: accent),
              ]),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: model.nextTier == null
                    ? 1
                    : (progress / target).clamp(0.0, 1.0),
                minHeight: 4,
                borderRadius: BorderRadius.circular(4),
                color: accent,
                backgroundColor: cardLine,
                semanticsLabel:
                    context.choose('Progress to next tier', '下一阶进度'),
              ),
              const SizedBox(height: 4),
              Text('${progress.clamp(0, target)} / $target',
                  style: TextStyle(color: accent)),
            ],
            if (expanded)
              Column(
                key: ValueKey('achievement-detail-${model.id}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  Text(
                    context.choose('Shared cap: $capEn', '同类奖励上限：$capZh'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  for (final tier in tiers)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                                tier.level <= unlocked
                                    ? Icons.check_circle
                                    : Icons.lock_outline,
                                color: accent,
                                size: 17),
                            const SizedBox(width: 7),
                            Expanded(
                                child: Text(
                              'Lv.${tier.level} · ${_achievementCondition(context, model, tier)}\n'
                              '${context.choose(tier.rewardDescEn, tier.rewardDescZh)}',
                            )),
                          ]),
                    ),
                ],
              ),
          ]),
        ),
      ),
    );
  }
}

Color _achievementDomainAccent(String domain) => switch (domain) {
      'academic' => const Color(0xff2f7d57),
      'tech' => const Color(0xff2f6fa3),
      'social' => const Color(0xffc0535a),
      'wealth' => const Color(0xff784fa3),
      'life' => const Color(0xff2c7f7a),
      'collection' => const Color(0xffb57418),
      'endings' => const Color(0xffa85b28),
      _ => achievementGoldInk,
    };

Color _achievementDomainFill(String domain) => switch (domain) {
      'academic' => academicMist,
      'tech' => professionalMist,
      'social' => socialClayMist,
      'wealth' => moneyMist,
      'life' => const Color(0xffe1f2ef),
      'collection' => achievementGoldFill,
      'endings' => const Color(0xffffecd8),
      _ => achievementGoldFill,
    };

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
    'study_checkin' => Icons.menu_book_rounded,
    'research_progress' => Icons.science_rounded,
    'campus_life_regular' => Icons.park_rounded,
    'event_handler' => Icons.bolt_rounded,
    'first_equipment' => Icons.checkroom_rounded,
    'inspiration_combo' => Icons.auto_awesome_rounded,
    'hidden_spark' => Icons.visibility_rounded,
    'route_walker' => Icons.alt_route_rounded,
    _ => Icons.emoji_events_rounded,
  };
}

String _achievementCondition(
  BuildContext context,
  AchievementViewModel model, [
  AchievementTier? selectedTier,
]) {
  if (model.isHidden) {
    return context.choose(
        'Unlock by finding this route’s clue', '触发对应隐藏线索后解锁');
  }
  final tier = selectedTier ?? model.nextTier;
  if (tier == null) {
    return context.choose('All tiers unlocked', '全部档位已解锁');
  }
  final target = tier.targetValue;
  final condition = switch (model.id) {
    'academic_evergreen' =>
      context.choose('Reach $target Academic', '单局学业达到 $target'),
    'deadline_master' => context.choose(
        'Finish $target pressure or crisis events at the deadline or low energy',
        '压线或低精力完成 $target 次压力/危机事件'),
    'code_sleepless' => context.choose('Reach $target Skill', '单局技能达到 $target'),
    'full_stack_generalist' =>
      context.choose('Take $target cross-major courses', '累计修读 $target 门跨专业课程'),
    'campus_popularity' =>
      context.choose('Reach $target Social', '单局人际达到 $target'),
    'dayuwan_regular' => context.choose(
        'Go out for meals or visit Dayu Bay $target times',
        '累计外出用餐或逛大渔湾 $target 次'),
    'money_maker' => target == 1
        ? context.choose('Have money in your wallet', '钱包里有钱')
        : context.choose('Earn ¥$target across runs', '累计赚取 ¥$target'),
    'shop_regular' =>
      context.choose('Buy $target shop items', '累计购买 $target 件小卖部商品'),
    'dorm_mushroom' =>
      context.choose('Rest after running out of energy $target times', '精疲力尽休整 $target 次'),
    'treasure_bag' =>
      context.choose('Collect $target different items', '累计收集 $target 种不同道具'),
    'parallel_self' =>
      context.choose('Unlock $target endings', '累计解锁 $target 个结局'),
    'study_checkin' =>
      context.choose('Complete $target study actions', '累计完成 $target 次学习行动'),
    'research_progress' =>
      context.choose('Complete $target research actions', '累计完成 $target 次科研行动'),
    'campus_life_regular' => context.choose(
        'Join $target campus life / club activities', '累计参加 $target 次校园生活 / 社团行动'),
    'event_handler' =>
      context.choose('Handle $target random events', '累计处理 $target 次随机事件'),
    'first_equipment' => context.choose('Equip an item once', '首次装备一件道具'),
    'inspiration_combo' => context.choose(
        'Trigger a spark $target times', '累计触发 $target 次火花'),
    'hidden_spark' ||
    'route_walker' =>
      context.choose('Trigger $target hidden routes', '累计触发 $target 条隐藏路线'),
    'attendance_streak' => context.choose(
        'Attend class and miss no event deadlines for $target straight weeks',
        '连续 $target 周上课且没有错过事件截止'),
    'credit_collector' => context.choose(
        'Complete $target different courses in one run', '单局修完 $target 门不同课程'),
    'lab_marathon' => context.choose(
        'Do 3 research actions in each of $target weeks',
        '累计 $target 周每周完成至少 3 次科研'),
    'gpu_hunter' => context.choose(
        'Complete $target GPU experiments', '成功完成 $target 次空闲显卡实验'),
    'social_circle' => context.choose(
        'Meet $target different people in one run', '单局结识 $target 位联系人'),
    'heartbeats' =>
      context.choose('Reach $target romance points', '恋爱好感达到 $target'),
    'savvy_shopper' =>
      context.choose('Make $target discounted purchases', '累计享受 $target 次购物折扣'),
    'energy_manager' => context.choose(
        'End $target weeks with a well-rested bonus',
        '累计 $target 周提前休息并获得精力加成'),
    'rare_collector' => context.choose(
        'Collect $target different rare items', '收集 $target 种不同的稀有道具'),
    'gear_catalog' => context.choose(
        'Collect $target different pieces of gear', '收集 $target 种不同的装备'),
    'seven_week_explorer' => context.choose(
        'Discover $target different seven-week endings', '解锁 $target 个不同的七周结局'),
    _ => context.choose('Reach $target progress', '进度达到 $target'),
  };
  return condition;
}
