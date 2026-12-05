import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../theme.dart';

class CampusNetworkSheet extends StatelessWidget {
  const CampusNetworkSheet({super.key, required this.run});

  final CampusRun run;

  static const _labels = {
    'roommate': '室友 / 游戏搭子',
    'study_partner': '同专业学习伙伴',
    'crush': '心动对象',
    'senior': '耀眼的学长 / 学姐',
    'rival': '同届天花板 / 竞争者',
    'mentor_club': '导师 / 助教与社团熟人',
  };

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .78,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('校园人脉网', style: campusHeading),
              const SizedBox(height: 12),
              for (final entry in _labels.entries)
                _NetworkCard(
                  id: entry.key,
                  label: entry.value,
                  node: run.socialNetwork[entry.key] ?? CampusNetworkNode(),
                  crushTargets:
                      entry.key == 'crush' ? run.crushTargets : const {},
                ),
            ],
          ),
        ),
      );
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
              Text('最近：${node.recentInteractions.reversed.take(3).join(' · ')}',
                  style: const TextStyle(color: softInk)),
            ],
            if (crushTargets.isNotEmpty) ...[
              const Divider(height: 20),
              for (final target in crushTargets.entries)
                Text('${_crushName(target.key)} · Lv${target.value.level} · '
                    '${target.value.familiarityPoints} 点'),
            ],
          ]),
        ),
      );

  String _crushName(String id) {
    final match = RegExp(r'^crush_(\d+)$').firstMatch(id);
    return match == null ? '心动对象' : '心动对象 ${match.group(1)}';
  }
}
