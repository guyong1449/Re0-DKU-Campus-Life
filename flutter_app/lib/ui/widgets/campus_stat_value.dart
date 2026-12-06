import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart';

enum CampusStatMark {
  academic(Icons.school_outlined, seafoam, 'Academic', '学业'),
  tech(Icons.auto_awesome_outlined, sky, 'Tech', '专业'),
  social(Icons.favorite_border_rounded, alert, 'Social', '人际'),
  energy(Icons.battery_charging_full_rounded, energyAccent, 'Energy', '精力'),
  money(Icons.payments_outlined, moneyAccent, 'Money', '金钱'),
  ap(Icons.bolt_rounded, Color(0xff625077), 'Extra actions per week', '每周额外行动'),
  chance(Icons.casino_outlined, Color(0xff625077), 'Risky odds', '高风险胜率'),
  crossMajor(Icons.hub_outlined, sky, 'Cross-major events', '跨专业事件');

  const CampusStatMark(this.icon, this.color, this.en, this.zh);

  final IconData icon;
  final Color color;
  final String en;
  final String zh;
}

class CampusStatValue extends StatelessWidget {
  const CampusStatValue({
    super.key,
    required this.stat,
    required this.value,
    this.suffix = '',
    this.label,
  });

  final CampusStatMark stat;
  final int value;
  final String suffix;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final number = '${value > 0 ? '+' : ''}$value$suffix';
    return Tooltip(
      message: '${label ?? context.choose(stat.en, stat.zh)} $number',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(stat.icon, size: 15, color: stat.color),
        const SizedBox(width: 3),
        Text(number,
            style: TextStyle(
                color: stat.color, fontSize: 13, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
