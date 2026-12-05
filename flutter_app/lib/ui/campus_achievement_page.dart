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
          for (final model in models)
            Card(
              key: ValueKey('achievement-${model.id}'),
              color: panelInk,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: model.isHidden ? cardLine : panelLift,
                  foregroundColor: model.isHidden ? softInk : seafoam,
                  child: Icon(model.isHidden
                      ? Icons.help_outline_rounded
                      : Icons.emoji_events_outlined),
                ),
                title: Text(
                  context.isChinese ? model.titleZh : _englishId(model.id),
                  style: campusHeading,
                ),
                subtitle: model.nextTier == null
                    ? Text(model.isHidden
                        ? context.choose(
                            'Keep exploring to reveal it', '遇见苗头后才会显现')
                        : context.choose('All tiers unlocked', '已解锁全部档位'))
                    : Text(
                        '${context.choose('Next', '下一档')} Lv${model.nextTier!.level} · '
                        '${context.choose('Target', '目标')} ${model.nextTier!.targetValue}'
                        '${context.isChinese ? '\n${model.nextTier!.rewardDescZh}' : ''}',
                      ),
                trailing: Text('Lv${model.unlockedLevel}'),
              ),
            ),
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
