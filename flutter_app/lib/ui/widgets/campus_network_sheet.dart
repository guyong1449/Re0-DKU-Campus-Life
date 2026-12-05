import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';

class CampusNetworkSheet extends StatelessWidget {
  const CampusNetworkSheet({
    super.key,
    required this.run,
    this.embedded = false,
  });

  final CampusRun run;
  final bool embedded;

  static const _labels = <String, (String, String)>{
    'roommate': ('Roommate / gaming buddy', '室友 / 游戏搭子'),
    'study_partner': ('Major study partner', '同专业学习伙伴'),
    'crush': ('Crush', '心动对象'),
    'senior': ('Senior student', '耀眼的学长 / 学姐'),
    'rival': ('Class rival', '同届天花板 / 竞争者'),
    'mentor_club': (
      'Professors, mentors, TAs, and club friends',
      '教授 / 导师 / 助教与社团熟人'
    ),
  };

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      if (!embedded) ...[
        Text(context.choose('Campus network', '校园人脉网'), style: campusHeading),
        const SizedBox(height: 12),
      ],
      for (final entry in _labels.entries)
        _NetworkCard(
          id: entry.key,
          label: context.choose(entry.value.$1, entry.value.$2),
          node: run.socialNetwork[entry.key] ?? CampusNetworkNode(),
          crushTargets: entry.key == 'crush' ? run.crushTargets : const {},
        ),
    ];
    if (embedded) {
      return Column(
        key: const ValueKey('embedded-campus-network'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .78,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: children,
        ),
      ),
    );
  }
}

class _NetworkCard extends StatelessWidget {
  const _NetworkCard({
    required this.id,
    required this.label,
    required this.node,
    required this.crushTargets,
  });

  final String id;
  final String label;
  final CampusNetworkNode node;
  final Map<String, CampusNetworkNode> crushTargets;

  @override
  Widget build(BuildContext context) => Card(
        key: ValueKey('network-$id'),
        color: panelInk,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(label, style: campusHeading)),
              Text('Lv${node.level}/6',
                  style: const TextStyle(
                      color: seafoam, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 7),
            LinearProgressIndicator(
              value: node.level == 6 ? 1 : (node.familiarityPoints % 20) / 20,
              minHeight: 7,
              color: seafoam,
              backgroundColor: panelLift,
              borderRadius: BorderRadius.circular(20),
            ),
            if (node.recentInteractions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                  '${context.choose('Recent', '最近')}：'
                  '${node.recentInteractions.reversed.take(3).map((id) => _interactionName(context, id)).join(' · ')}',
                  style: const TextStyle(color: softInk)),
            ],
            if (crushTargets.isNotEmpty) ...[
              const Divider(height: 20),
              for (final target in crushTargets.entries)
                Text(
                    '${_crushName(context, target.key)} · Lv${target.value.level} · '
                    '${target.value.familiarityPoints} ${context.choose('points', '点')}'),
            ],
          ]),
        ),
      );

  String _crushName(BuildContext context, String id) {
    final match = RegExp(r'^crush_(\d+)$').firstMatch(id);
    final label = context.choose('Crush', '心动对象');
    return match == null ? label : '$label ${match.group(1)}';
  }

  String _interactionName(BuildContext context, String id) => context.isChinese
      ? '共同经历'
      : id
          .split(RegExp(r'[_-]'))
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
}
