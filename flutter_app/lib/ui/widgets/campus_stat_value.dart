import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart';

enum CampusStatMark {
  academic(Icons.school_outlined, seafoam, 'Academic', '学业'),
  tech(Icons.code_rounded, sky, 'Skill', '技能'),
  social(Icons.volunteer_activism_rounded, alert, 'Social', '人际'),
  affinity(Icons.favorite_rounded, Color(0xffd94f70), 'Affinity', '好感'),
  energy(Icons.bolt_rounded, energyAccent, 'Energy', '精力'),
  money(Icons.payments_outlined, moneyAccent, 'Money', '金钱'),
  ap(Icons.bolt_rounded, Color(0xff625077), 'Extra actions per week', '每周额外行动'),
  chance(Icons.casino_outlined, Color(0xff625077), 'Risky odds', '高风险胜率'),
  crossMajor(Icons.hub_outlined, sky, 'Cross-major events', '跨专业事件'),
  eventCap(Icons.event_available_rounded, seafoam, 'Weekly special events', '每周特殊事件上限'),
  spark(Icons.auto_awesome_rounded, sparkAccent, 'Spark chance', '火花概率', 'Spark');

  const CampusStatMark(this.icon, this.color, this.en, this.zh, [this._hudEn]);

  final IconData icon;
  final Color color;
  final String en;
  final String zh;
  final String? _hudEn;

  String get hudEn => _hudEn ?? en;

  static CampusStatMark? forKey(String key) => switch (key) {
        'academic' => academic,
        'tech' => tech,
        'social' => social,
        'affinity' => affinity,
        'energy' => energy,
        'money' => money,
        'chance' => chance,
        'spark' => spark,
        _ => null,
      };
}

class CampusStatValue extends StatelessWidget {
  const CampusStatValue({
    super.key,
    required this.stat,
    required this.value,
    this.suffix = '',
    this.prefix = '',
    this.label,
    this.compact = false,
  });

  final CampusStatMark stat;
  final int value;
  final String suffix;
  final String prefix;
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final number = '${value > 0 ? '+' : ''}$value$suffix';
    return Tooltip(
      message: '${label ?? context.choose(stat.en, stat.zh)} $number',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(stat.icon, size: compact ? 12 : 15, color: stat.color),
        const SizedBox(width: 3),
        Flexible(
          child: Text('$prefix$number',
              style: TextStyle(
                  color: stat.color,
                  fontSize: compact ? 11 : 13,
                  fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}
