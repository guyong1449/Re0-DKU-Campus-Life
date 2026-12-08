import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_copy_config.dart';
import '../domain/models/campus_achievement.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_stat_value.dart';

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
            const Text('Achievements', style: campusHeading),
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
    this.recentTracks = const {},
  });

  final List<AchievementViewModel> models;
  final AchievementState state;
  final Set<String> recentTracks;

  @override
  State<CampusAchievementGrid> createState() => _CampusAchievementGridState();
}

class _CampusAchievementGridState extends State<CampusAchievementGrid> {
  static const _domains = <String, String>{
    'all': 'All',
    'academic': 'Academic',
    'tech': 'Skill',
    'social': 'Social',
    'wealth': 'Wealth',
    'life': 'Life',
    'collection': 'Collection',
    'endings': 'Endings',
  };
  String _domain = 'all';
  String? _selectedId;
  bool _bonusesExpanded = false;

  @override
  Widget build(BuildContext context) {
    final models = widget.models;
    final bonuses = AchievementBonusSnapshot.fromState(widget.state);
    final unlocked = models.fold(0, (sum, model) => sum + model.unlockedLevel);
    final total = models.fold(
        0,
        (sum, model) =>
            sum + campusAchievementTracksById[model.id]!.tiers.length);
    final activeBonuses = [
      for (final kind in AchievementBonusKind.values)
        if (bonuses.points(kind) > 0) kind,
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Unlocked $unlocked / $total',
              key: const ValueKey('achievement-tier-total'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          GestureDetector(onTap: () => setState(() => _bonusesExpanded = !_bonusesExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: panelInk,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cardLine),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.workspace_premium_outlined,
                      size: 13, color: seafoam),
                  const SizedBox(width: 4),
                  Text(
                    'Bonuses (${activeBonuses.length})',
                    style: const TextStyle(
                      color: seafoam,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    _bonusesExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 16,
                    color: seafoam,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      if (_bonusesExpanded) ...[
        const SizedBox(height: 8),
        Semantics(
          container: true,
          child: Container(
            key: const ValueKey('achievement-active-bonuses'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: panelInk,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cardLine),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final kind in activeBonuses)
                  _ActiveBonusChip(
                    icon: _bonusKindIcon(kind),
                    accent: _bonusKindAccent(kind),
                    label: kind.label(bonuses.points(kind)).$1,
                  ),
                if (activeBonuses.isEmpty)
                  const Text(
                    'No bonuses yet',
                    style: TextStyle(fontSize: 12, color: softInk),
                  ),
              ],
            ),
          ),
        ),
      ],
      const SizedBox(height: 10),
      Material(
        type: MaterialType.transparency,
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final entry in _domains.entries)
            ChoiceChip(
              key: ValueKey('achievement-domain-${entry.key}'),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              backgroundColor: panelInk,
              selectedColor: _achievementDomainFill(entry.key),
              side: BorderSide(
                color: _domain == entry.key
                    ? _achievementDomainAccent(entry.key)
                    : cardLine,
                width: _domain == entry.key ? 1.3 : 1,
              ),
              labelStyle: TextStyle(
                fontSize: 11.5,
                color: _domain == entry.key
                    ? _achievementDomainAccent(entry.key)
                    : gameInk,
                fontWeight:
                    _domain == entry.key ? FontWeight.w800 : FontWeight.w600,
              ),
              label: Text(entry.value),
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
                isNew: widget.recentTracks.contains(model.id),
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
    required this.isNew,
  });

  final AchievementViewModel model;
  final int progress;
  final bool expanded;
  final bool isNew;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = model.unlockedLevel;
    final tiers = campusAchievementTracksById[model.id]!.tiers;
    final kind = AchievementBonusKind.forTrack(model.id)!;
    final earnedPoints = unlocked * kind.perTier;
    final earned = kind.label(earnedPoints).$1;
    final cap = kind.label(kind.cap).$1;
    final target = model.nextTier?.targetValue ?? tiers.last.targetValue;
    final domainAccent = _achievementDomainAccent(model.domain);
    final accent = unlocked == 0
        ? domainAccent.withValues(alpha: .72)
        : domainAccent;
    return Material(
      color: panelInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: expanded ? accent : cardLine,
          width: expanded ? 1.3 : .9,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: accent, width: 3.5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Badge(
                key: ValueKey('achievement-new-marker-${model.id}'),
                isLabelVisible: isNew,
                backgroundColor: newDotAccent,
                child: Icon(
                    model.isHidden
                        ? Icons.lock_outline
                        : _achievementIcon(model.id),
                    color: accent,
                    size: 20),
              ),
              const SizedBox(width: 8),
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
                    style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)),
                const SizedBox(width: 2),
                Icon(expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18, color: softInk),
              ],
            ]),
            if (!model.isHidden && earnedPoints > 0) ...[
              const SizedBox(height: 5),
              _AchievementBonusPill(
                label: earned,
                accent: accent,
              ),
            ],
            const SizedBox(height: 5),
            Text(
              _achievementCondition(context, model),
              style: const TextStyle(color: softInk, fontSize: 12),
            ),
            if (!model.isHidden) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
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
                  ),
                  const SizedBox(width: 8),
                  Text('${progress.clamp(0, target)} / $target',
                      style: TextStyle(
                          color: accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ],
            if (expanded)
              Column(
                key: ValueKey('achievement-detail-${model.id}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      _achievementStoryCopy(context, model.id),
                      key: ValueKey('achievement-story-${model.id}'),
                      style: TextStyle(
                        color: gameInk.withValues(alpha: .86),
                        fontSize: 12.5,
                        height: 1.45,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  Text(
                    'Shared cap: $cap',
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
                              '${tier.rewardDescEn}',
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

class _AchievementBonusPill extends StatelessWidget {
  const _AchievementBonusPill({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: .35), width: .8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: accent,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

Color _achievementDomainAccent(String domain) => switch (domain) {
      'academic' || 'tech' || 'social' => campusStatInk(domain),
      'wealth' => moneyAccent,
      'life' => actionClubAccent,
      'collection' => const Color(0xffb57418),
      'endings' => const Color(0xffa85b28),
      _ => achievementGoldInk,
    };

Color _achievementDomainFill(String domain) => switch (domain) {
      'academic' || 'tech' || 'social' => campusStatFill(domain),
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
    _ when id.contains('time') || id.contains('deadline') => Icons.schedule_rounded,
    _ when id.contains('course') || id.contains('study') => Icons.menu_book_rounded,
    _ when id.contains('lab') || id.contains('research') => Icons.science_rounded,
    _ when id.contains('compute') || id.contains('gpu') => Icons.memory_rounded,
    _ when id.contains('social') || id.contains('friend') => Icons.volunteer_activism_rounded,
    _ when id.contains('money') || id.contains('wealth') => Icons.payments_rounded,
    _ => switch (campusAchievementTracksById[id]?.domain) {
        'academic' => Icons.school_rounded,
        'tech' => Icons.code_rounded,
        'social' => Icons.volunteer_activism_rounded,
        'wealth' => Icons.savings_rounded,
        'life' => Icons.explore_rounded,
        'collection' => Icons.inventory_2_rounded,
        'endings' => Icons.flag_rounded,
        _ => Icons.emoji_events_rounded,
      },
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
        ? context.choose('Hold cash in your wallet', '钱包里有钱')
        : context.choose('Earn ¥$target across runs', '累计赚取 ¥$target'),
    'shop_regular' =>
      context.choose('Buy $target shop items', '累计购买 $target 件小卖部商品'),
    'dorm_mushroom' =>
      context.choose('Run out of energy $target times', '精疲力尽休整 $target 次'),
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

String _achievementStoryCopy(BuildContext context, String id) {
  final copy = CampusAchievementCopyCatalog.of(id);
  return context.choose(copy.storyEn, copy.storyZh);
}
IconData _bonusKindIcon(AchievementBonusKind kind) => switch (kind) {
      AchievementBonusKind.academicSpark => Icons.school_outlined,
      AchievementBonusKind.researchSpark => Icons.auto_awesome_rounded,
      AchievementBonusKind.socialRisk => Icons.casino_outlined,
      AchievementBonusKind.shopDiscount => Icons.local_offer_outlined,
      AchievementBonusKind.energyMax => Icons.bolt_rounded,
      AchievementBonusKind.rareDrop => Icons.card_giftcard_outlined,
      AchievementBonusKind.startingMoney => CampusStatMark.money.icon,
      AchievementBonusKind.restRecovery => Icons.bedtime_outlined,
      AchievementBonusKind.workAndTaskBonus => CampusStatMark.money.icon,
    };

Color _bonusKindAccent(AchievementBonusKind kind) => switch (kind) {
      AchievementBonusKind.academicSpark => sparkAccent,
      AchievementBonusKind.researchSpark => sparkAccent,
      AchievementBonusKind.socialRisk => alert,
      AchievementBonusKind.shopDiscount => moneyAccent,
      AchievementBonusKind.energyMax => energyAccent,
      AchievementBonusKind.rareDrop => sky,
      AchievementBonusKind.startingMoney => CampusStatMark.money.color,
      AchievementBonusKind.restRecovery => seafoam,
      AchievementBonusKind.workAndTaskBonus => CampusStatMark.money.color,
    };

class _ActiveBonusChip extends StatelessWidget {
  const _ActiveBonusChip({
    required this.icon,
    required this.accent,
    required this.label,
  });

  final IconData icon;
  final Color accent;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Color.lerp(surfaceCard, accent, .10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: .36), width: .9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.5, color: accent),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: accent,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
}
