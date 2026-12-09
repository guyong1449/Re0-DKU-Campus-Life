import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../language.dart';
import '../theme.dart';

enum CampusActionMark {
  classAction('class', Icons.menu_book_outlined, seafoam, 'gcc', '', '',
      'Practice problems for this week', '刷习题 / 巩固本周内容'),
  research('research', Icons.science_outlined, sky, 'lab',
      'Research / Projects', '科研 / 项目',
      'Check cluster queue / runs', '连服务器看队列 / 实验进度'),
  social('social', Icons.volunteer_activism_rounded, actionSocialAccent, 'peerMeal',
      'Social / Romance', '邀约 / 心动',
      'Meals / chats / bonds', '约饭 / 聊天 / 关系进展'),
  club('club', Icons.groups_2_outlined, actionClubAccent, 'expo',
      'Clubs & Societies', '社团活动',
      "View this week's club activity", '查看本周社团活动详情'),
  life('life', Icons.park_outlined, actionLifeInk, 'baySunset',
      'Take a walk around campus', '出去走走',
      'Step out for fresh air', '放下课表 / 出门透气'),
  work('work', Icons.payments_outlined, moneyAccent, 'fair',
      'Student Worker', 'Student Worker',
      'DNAS / Library / Career Services / Research RA',
      'DNAS / 图书馆 / Career Services / 科研 RA');

  const CampusActionMark(this.id, this.icon, this.color, this.defaultScene,
      this.titleEn, this.titleZh, this.detailEn, this.detailZh);

  final String id;
  final IconData icon;
  final Color color;
  final String defaultScene;
  final String titleEn;
  final String titleZh;
  final String detailEn;
  final String detailZh;
}

enum CampusStatMark {
  academic(Icons.school_outlined, seafoam, 'Academic', '学业'),
  tech(Icons.code_rounded, sky, 'Skill', '技能'),
  social(Icons.volunteer_activism_rounded, alert, CampusTerms.social, '人际'),
  affinity(Icons.favorite_rounded, affinityAccent, 'Affinity', '好感'),
  energy(Icons.bolt_rounded, energyAccent, CampusTerms.energy, '精力'),
  money(Icons.payments_outlined, moneyAccent, CampusTerms.money, '金钱'),
  ap(Icons.bolt_rounded, riskAccent, 'Extra actions per week', '每周额外行动'),
  item(Icons.inventory_2_outlined, sparkAccent, CampusTerms.item, '道具'),
  chance(Icons.casino_outlined, riskAccent, 'Risky odds', '高风险胜率'),
  crossMajor(Icons.hub_outlined, sky, 'Cross-major events', '跨专业事件'),
  eventCap(Icons.event_available_rounded, seafoam, 'Weekly special events', '每周特殊事件上限'),
  spark(Icons.auto_awesome_rounded, sparkAccent, '${CampusTerms.spark} chance', CampusTerms.spark, CampusTerms.spark);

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
    this.formattedValue,
  });

  final CampusStatMark stat;
  final int value;
  final String suffix;
  final String prefix;
  final String? label;
  final bool compact;
  final String? formattedValue;

  @override
  Widget build(BuildContext context) {
    final sign = value < 0 ? '−' : (value > 0 ? '+' : '');
    final number = formattedValue ?? '$sign$prefix${value.abs()}$suffix';
    return Tooltip(
      message: '${label ?? context.choose(stat.en, stat.zh)} $number',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(stat.icon, size: compact ? 12 : 15, color: stat.color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(number,
              style: TextStyle(
                  color: stat.color,
                  fontSize: compact ? 11 : 13,
                  fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}
