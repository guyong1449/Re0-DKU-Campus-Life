import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_bonuses.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../language.dart';
import '../../domain/engine/campus_weekly_class.dart';
import '../theme.dart';

/// Canonical UI presentation (stat key + icon) for each [WeeklyClassBuff].
({String stat, IconData icon}) campusWeeklyClassBuffVisual(
  WeeklyClassBuff buff,
) =>
    switch (buff) {
      WeeklyClassBuff.notes => (
          stat: 'academic',
          icon: CampusActionMark.classAction.icon,
        ),
      WeeklyClassBuff.practice => (
          stat: 'academic',
          icon: CampusActionMark.research.icon,
        ),
      WeeklyClassBuff.ask => (
          stat: 'academic',
          icon: CampusStatMark.academic.icon,
        ),
      WeeklyClassBuff.skipWork => (
          stat: 'money',
          icon: CampusStatMark.money.icon,
        ),
      WeeklyClassBuff.skipSocial => (
          stat: 'social',
          icon: CampusStatMark.social.icon,
        ),
      WeeklyClassBuff.skip => (
          stat: 'energy',
          icon: CampusStatMark.energy.icon,
        ),
    };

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
  academic(Icons.school_outlined, seafoam, CampusTerms.academic, '学业'),
  tech(Icons.code_rounded, sky, CampusTerms.skill, '技能'),
  social(Icons.volunteer_activism_rounded, alert, CampusTerms.social, '人际'),
  affinity(Icons.favorite_rounded, affinityAccent, CampusTerms.affinity, '好感'),
  energy(Icons.bolt_rounded, energyAccent, CampusTerms.energy, '精力'),
  money(Icons.payments_outlined, moneyAccent, CampusTerms.money, '金钱'),
  ap(Icons.fast_forward_rounded, riskAccent, 'Extra weekly actions', '每周额外行动'),
  item(Icons.inventory_2_outlined, sparkAccent, CampusTerms.item, '道具'),
  chance(Icons.casino_outlined, riskAccent, 'Risky odds', '高风险胜率'),
  crossMajor(Icons.hub_outlined, sky, 'Cross-major events', '跨专业事件'),
  eventCap(Icons.event_available_rounded, seafoam, 'Weekly event cap', '每周事件上限'),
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
    this.muted = false,
    this.formattedValue,
  });

  final CampusStatMark stat;
  final int value;
  final String suffix;
  final String prefix;
  final String? label;
  final bool compact;
  final bool muted;
  final String? formattedValue;

  @override
  Widget build(BuildContext context) {
    final sign = value < 0 ? '−' : (value > 0 ? '+' : '');
    final number = formattedValue ?? '$sign$prefix${value.abs()}$suffix';
    final color = muted ? lockedMetaInk : stat.color;
    return Tooltip(
      message: '${label ?? context.choose(stat.en, stat.zh)} $number',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(stat.icon, size: compact ? 12 : 15, color: color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(number,
              style: TextStyle(
                  color: color,
                  fontSize: compact ? 11 : 13,
                  fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}

enum CampusScopeMark {
  study,
  research,
  studyResearch;

  List<IconData> get icons => switch (this) {
        CampusScopeMark.study => [CampusStatMark.academic.icon],
        CampusScopeMark.research => [CampusActionMark.research.icon],
        CampusScopeMark.studyResearch => [
            CampusStatMark.academic.icon,
            CampusActionMark.research.icon,
          ],
      };

  String label(BuildContext context) => switch (this) {
        CampusScopeMark.study => context.choose('Study', '学业'),
        CampusScopeMark.research => context.choose('Research', '科研'),
        CampusScopeMark.studyResearch =>
          context.choose('Study/Research', '学业/科研'),
      };
}

/// Centralized icon-prefixed badge for Study, Research, and Study/Research.
class CampusScopeBadge extends StatelessWidget {
  const CampusScopeBadge({
    super.key,
    required this.scope,
    required this.style,
    this.iconSize = 13.5,
    this.iconColor,
    this.iconGap = 1.5,
    this.labelGap = 3,
    this.labelOverride,
    this.suffix,
    this.flexibleLabel = false,
  });

  final CampusScopeMark scope;
  final TextStyle style;
  final double iconSize;
  final Color? iconColor;
  final double iconGap;
  final double labelGap;
  final String? labelOverride;
  final String? suffix;
  final bool flexibleLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedIconColor = iconColor ?? style.color;
    final icons = scope.icons;
    final baseLabel = labelOverride ?? scope.label(context);
    final text = Text(
      suffix == null ? baseLabel : '$baseLabel$suffix',
      style: style,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < icons.length; i++) ...[
          if (i > 0) SizedBox(width: iconGap),
          Icon(icons[i], size: iconSize, color: resolvedIconColor),
        ],
        SizedBox(width: labelGap),
        if (flexibleLabel) Flexible(child: text) else text,
      ],
    );
  }
}

/// Icon-first representation of a [WeeklyClassBuff] without redundant stat text.
class CampusWeeklyClassBuffView extends StatelessWidget {
  const CampusWeeklyClassBuffView({
    super.key,
    required this.buff,
    this.remaining,
    required this.color,
    this.iconSize = 13.5,
    this.fontSize = 11.5,
    this.tooltip,
  });

  final WeeklyClassBuff buff;
  final int? remaining;
  final Color color;
  final double iconSize;
  final double fontSize;
  final String? tooltip;

  TextStyle get _textStyle => TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        height: 1.15,
      );

  Widget _dot() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Text('·', style: _textStyle),
      );

  @override
  Widget build(BuildContext context) {
    if (buff == WeeklyClassBuff.skip) return const SizedBox.shrink();

    final notesPct = ((WeeklyClassBuff.notesMultiplier - 1) * 100).round();
    final labOddsPct = (WeeklyClassBuff.labRiskBonus * 100).round();
    final askOddsPct = (WeeklyClassBuff.facultyRiskBonus * 100).round();
    final count = remaining;
    final notesSuffix =
        count != null && count > 0 ? ' +$notesPct% ×$count' : ' +$notesPct%';
    // Scope icons and labels are centralized in CampusScopeBadge.

    final children = switch (buff) {
      WeeklyClassBuff.notes => <Widget>[
          CampusScopeBadge(
            scope: CampusScopeMark.studyResearch,
            iconSize: iconSize,
            suffix: notesSuffix,
            flexibleLabel: true,
            style: _textStyle,
          ),
        ],
      WeeklyClassBuff.practice => <Widget>[
          CampusScopeBadge(
            scope: CampusScopeMark.research,
            style: _textStyle,
            iconSize: iconSize,
          ),
          _dot(),
          Icon(CampusStatMark.energy.icon,
              size: iconSize, color: CampusStatMark.energy.color),
          const SizedBox(width: 1.5),
          Text('−${WeeklyClassBuff.labEnergyDiscount}',
              style: _textStyle.copyWith(color: CampusStatMark.energy.color)),
          _dot(),
          Icon(CampusStatMark.chance.icon,
              size: iconSize, color: CampusStatMark.chance.color),
          const SizedBox(width: 1.5),
          Text('+$labOddsPct%',
              style: _textStyle.copyWith(color: CampusStatMark.chance.color)),
        ],
      WeeklyClassBuff.ask => <Widget>[
          CampusScopeBadge(
            scope: CampusScopeMark.studyResearch,
            style: _textStyle,
            iconSize: iconSize,
          ),
          _dot(),
          Icon(CampusStatMark.chance.icon,
              size: iconSize, color: CampusStatMark.chance.color),
          const SizedBox(width: 1.5),
          Text('+$askOddsPct%',
              style: _textStyle.copyWith(color: CampusStatMark.chance.color)),
        ],
      WeeklyClassBuff.skipWork => <Widget>[
          Icon(CampusStatMark.money.icon, size: iconSize, color: color),
          const SizedBox(width: 2.5),
          Text('↑', style: _textStyle),
        ],
      WeeklyClassBuff.skipSocial => <Widget>[
          Icon(CampusStatMark.social.icon, size: iconSize, color: color),
          const SizedBox(width: 2.5),
          Text('↑', style: _textStyle),
        ],
      WeeklyClassBuff.skip => const <Widget>[],
    };

    final row = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 2,
      children: children,
    );
    if (tooltip == null) return row;
    return Tooltip(message: tooltip!, child: row);
  }
}

/// Icon-first representation of the Well-Rested Spark bonus.
class CampusWellRestedBuffView extends StatelessWidget {
  const CampusWellRestedBuffView({
    super.key,
    required this.percent,
    required this.count,
    this.color = sparkAccent,
    this.iconSize = 13.5,
    this.fontSize = 11.5,
    this.tooltip,
  });

  final int percent;
  final int count;
  final Color color;
  final double iconSize;
  final double fontSize;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bedtime_outlined, size: iconSize, color: color),
        const SizedBox(width: 2.5),
        Icon(CampusStatMark.spark.icon, size: iconSize, color: color),
        const SizedBox(width: 2.5),
        Text(
          '+$percent% ×$count',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
      ],
    );
    if (tooltip == null) return row;
    return Tooltip(message: tooltip!, child: row);
  }
}

/// Icon-first representation of an [AchievementBonusKind] without stat words.
class CampusAchievementBonusView extends StatelessWidget {
  const CampusAchievementBonusView({
    super.key,
    required this.kind,
    required this.points,
    required this.color,
    this.iconSize = 13.5,
    this.fontSize = 11.5,
    this.fontWeight = FontWeight.w800,
  });

  final AchievementBonusKind kind;
  final int points;
  final Color color;
  final double iconSize;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.15,
    );
    final labelPair = kind.label(points);
    final tooltipText = context.choose(labelPair.$1, labelPair.$2);

    final children = switch (kind) {
      AchievementBonusKind.academicSpark => <Widget>[
          CampusScopeBadge(
            scope: CampusScopeMark.study,
            style: style,
            iconSize: iconSize,
          ),
          const SizedBox(width: 3),
          Icon(CampusStatMark.spark.icon, size: iconSize, color: color),
          const SizedBox(width: 2),
          Text('+$points%', style: style),
        ],
      AchievementBonusKind.researchSpark => <Widget>[
          Icon(CampusStatMark.spark.icon, size: iconSize, color: color),
          const SizedBox(width: 2.5),
          Text('+$points%', style: style),
        ],
      AchievementBonusKind.socialRisk => <Widget>[
          Text(context.choose('Social', '人际'), style: style),
          const SizedBox(width: 3),
          Icon(CampusStatMark.chance.icon, size: iconSize, color: color),
          const SizedBox(width: 2),
          Text('+$points%', style: style),
        ],
      AchievementBonusKind.shopDiscount => <Widget>[
          Icon(Icons.local_offer_outlined, size: iconSize, color: color),
          const SizedBox(width: 2.5),
          Text('−$points%', style: style),
        ],
      AchievementBonusKind.energyMax => <Widget>[
          Icon(Icons.battery_charging_full_rounded,
              size: iconSize, color: color),
          const SizedBox(width: 2.5),
          Text('+$points', style: style),
        ],
      AchievementBonusKind.rareDrop => <Widget>[
          Icon(Icons.card_giftcard_outlined, size: iconSize, color: color),
          const SizedBox(width: 2.5),
          Text('+$points%', style: style),
        ],
      AchievementBonusKind.startingMoney => <Widget>[
          Text(context.choose('Start', '开局'), style: style),
          const SizedBox(width: 3),
          Icon(Icons.savings_outlined, size: iconSize, color: color),
          const SizedBox(width: 2),
          Text('+¥$points', style: style),
        ],
      AchievementBonusKind.restRecovery => <Widget>[
          Text(context.choose('Rest', '休整'), style: style),
          const SizedBox(width: 3),
          Icon(CampusStatMark.energy.icon, size: iconSize, color: color),
          const SizedBox(width: 2),
          Text('+$points', style: style),
        ],
      AchievementBonusKind.workAndTaskBonus => <Widget>[
          Text(context.choose('Work', '打工'), style: style),
          const SizedBox(width: 3),
          Icon(CampusStatMark.money.icon, size: iconSize, color: color),
          const SizedBox(width: 2),
          Text('+$points%', style: style),
        ],
    };

    return Tooltip(
      message: tooltipText,
      child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Row(mainAxisSize: MainAxisSize.min, children: children)),
    );
  }
}
