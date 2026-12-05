import 'package:flutter/material.dart';

import '../domain/engine/campus_achievement_engine.dart';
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
  static const _domains = {
    'all': '全部',
    'academic': '学业',
    'tech': '技术',
    'social': '人际',
    'wealth': '财富',
    'life': '生活',
    'collection': '收藏',
    'endings': '结局',
  };
  var _domain = 'all';

  @override
  Widget build(BuildContext context) {
    final models = buildVisibleAchievements(widget.state)
        .where((model) => _domain == 'all' || model.domain == _domain)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('成就墙', style: campusHeading)),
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
                '新成就：${widget.unlockToasts.last.titleZh} '
                'Lv${widget.unlockToasts.last.level}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(spacing: 7, runSpacing: 7, children: [
            for (final entry in _domains.entries)
              ChoiceChip(
                key: ValueKey('achievement-domain-${entry.key}'),
                label: Text(entry.value),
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
                title: Text(model.titleZh, style: campusHeading),
                subtitle: model.nextTier == null
                    ? Text(model.isHidden ? '遇见苗头后才会显现' : '已解锁全部档位')
                    : Text(
                        '下一档 Lv${model.nextTier!.level} · '
                        '目标 ${model.nextTier!.targetValue}\n'
                        '${model.nextTier!.rewardDescZh}',
                      ),
                trailing: Text('Lv${model.unlockedLevel}'),
              ),
            ),
        ],
      ),
    );
  }
}
