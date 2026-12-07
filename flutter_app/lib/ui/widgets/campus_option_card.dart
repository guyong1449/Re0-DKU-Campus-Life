import 'package:flutter/material.dart';

import '../../domain/engine/campus_stat_preview.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

typedef CampusStatDeltaItem = ({
  String label,
  Color color,
  bool isBolt,
});

/// Converts a single stat key + signed integer delta into a canonical
/// [CampusStatDeltaItem] rendered by [CampusStatDeltaRow].
CampusStatDeltaItem campusStatDeltaItem(String stat, int value) => (
      label: 'ICON:$stat:${CampusStatRange.exact(value).format(stat)}',
      color: campusStatInk(stat),
      isBolt: false,
    );

/// Converts a [CampusStatRange] into a canonical [CampusStatDeltaItem].
CampusStatDeltaItem campusStatRangeItem(String stat, CampusStatRange range) => (
      label: 'ICON:$stat:${range.format(stat)}',
      color: campusStatInk(stat),
      isBolt: false,
    );

/// Converts a [CampusActionCardPreview] into the flat preview items shown on
/// dashboard action/event cards.
List<({String label, Color color})> campusActionPreviewItems(
  CampusActionCardPreview preview, {
  bool hideMealRecovery = false,
}) =>
    [
      for (final stat in campusStatDisplayOrder)
        if (preview.deltas[stat] case final range?)
          if (!(hideMealRecovery && stat == 'energy' && range.min > 0))
            (
              label: stat == 'energy'
                  ? 'BOLT:${range.format(stat)}'
                  : 'ICON:$stat:${range.format(stat)}',
              color: campusStatInk(stat),
            ),
      if (preview.hasRisk)
        (
          label: 'ICON:chance:',
          color: softInk,
        ),
    ];

/// Converts a [CampusChoicePreview] into guaranteed and probabilistic rows for
/// [CampusStatDeltaRow].
({
  List<CampusStatDeltaItem> guaranteed,
  List<CampusStatDeltaItem> probabilistic,
}) campusChoicePreviewItems(
  BuildContext context,
  CampusChoicePreview preview,
) =>
    (
      guaranteed: [
        for (final entry in preview.guaranteed.entries)
          campusStatDeltaItem(entry.key, entry.value),
        if (preview.drainsEnergy)
          (
            label: context.choose(
              'Drains energy · ends week',
              '精力耗尽自动结束本周',
            ),
            color: energyAccent,
            isBolt: false,
          ),
        for (final note in preview.extraNotes)
          (
            label: context.choose(note.$1, note.$2),
            color: softInk,
            isBolt: false,
          ),
      ],
      probabilistic: [
        for (final entry in preview.onSuccess.entries)
          campusStatDeltaItem(entry.key, entry.value),
      ],
    );

/// Shared horizontal stat delta strip for dialogue choices, action previews,
/// and task cards. Supports both guaranteed effects and split guaranteed-cost /
/// probabilistic-reward display.
class CampusStatDeltaRow extends StatelessWidget {
  const CampusStatDeltaRow({
    super.key,
    this.guaranteed = const [],
    this.probabilistic = const [],
    this.muted = false,
    this.fontSize = 12,
  });

  final List<CampusStatDeltaItem> guaranteed;
  final List<CampusStatDeltaItem> probabilistic;
  final bool muted;
  final double fontSize;

  Widget _chip(BuildContext context, CampusStatDeltaItem item) {
    final color = muted ? softInk : item.color;
    if (item.isBolt) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: fontSize + 2, color: color),
          const SizedBox(width: 3),
          Text(
            item.label,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    }
    if (item.label.startsWith('ICON:')) {
      final parts = item.label.split(':');
      final kind = parts.length > 1 ? parts[1] : '';
      final suffix = parts.length > 2 ? parts.sublist(2).join(':') : '';
      final mark = CampusStatMark.forKey(kind);
      final (IconData icon, String tipEn, String tipZh) = switch (kind) {
        'chance' => (CampusStatMark.chance.icon, 'Includes chance check', '含概率选项'),
        'affinity' => (Icons.volunteer_activism_rounded, 'Affinity', '好感'),
        _ when mark != null => (mark.icon, mark.en, mark.zh),
        _ => (Icons.auto_awesome_rounded, suffix, suffix),
      };
      final tip = context.choose(tipEn, tipZh);
      return Tooltip(
        message: tip,
        child: Semantics(
          label: suffix.isEmpty ? tip : '$tip $suffix',
          excludeSemantics: true,
          child: Row(
            key: kind == 'spark' && suffix.contains('15%')
                ? const ValueKey('campus-early-rest-spark-bonus')
                : null,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: fontSize + 2.5, color: color),
              if (suffix.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  suffix,
                  style: TextStyle(
                    color: color,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Text(
      item.label,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _tag(BuildContext context, String en, String zh, Color color) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        decoration: BoxDecoration(
          color: (muted ? softInk : color).withValues(alpha: .12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          context.choose(en, zh),
          style: TextStyle(
            color: muted ? softInk : color,
            fontSize: fontSize - 1.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  Widget _segment({
    required BuildContext context,
    required List<CampusStatDeltaItem> items,
    String? tagEn,
    String? tagZh,
    Color? tagColor,
  }) =>
      Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (tagEn != null && tagZh != null && tagColor != null)
            _tag(context, tagEn, tagZh, tagColor),
          for (final item in items) _chip(context, item),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (guaranteed.isEmpty && probabilistic.isEmpty) {
      return const SizedBox.shrink();
    }
    if (probabilistic.isEmpty) {
      return Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final item in guaranteed) _chip(context, item),
        ],
      );
    }
    final hasBoth = guaranteed.isNotEmpty && probabilistic.isNotEmpty;
    return Wrap(
      spacing: 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (guaranteed.isNotEmpty)
          _segment(
            context: context,
            items: guaranteed,
            tagEn: hasBoth ? 'Cost' : null,
            tagZh: hasBoth ? '必耗' : null,
            tagColor: hasBoth ? softInk : null,
          ),
        _segment(
          context: context,
          items: probabilistic,
          tagEn: 'On success',
          tagZh: '成功',
          tagColor: softInk,
        ),
      ],
    );
  }
}

/// Shared option card shell with left accent stripe, horizontal content/meta
/// layout, right-aligned status slot (lock badge / risk pill / action hint),
/// and intuitive locked/disabled visual styling.
class CampusOptionCard extends StatelessWidget {
  const CampusOptionCard({
    super.key,
    required this.accentColor,
    required this.title,
    this.leading,
    this.subtitle,
    this.meta,
    this.trailing,
    this.locked = false,
    this.armed = false,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(14, 9, 11, 9),
  });

  final Color accentColor;
  final Widget title;
  final Widget? leading;
  final Widget? subtitle;
  final Widget? meta;
  final Widget? trailing;
  final bool locked;
  final bool armed;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = locked ? softInk.withValues(alpha: .48) : accentColor;
    final fill = locked
        ? Color.lerp(panelLift, softInk, .07)!
        : armed
            ? Color.lerp(panelInk, accentColor, .14)!
            : panelInk;
    final borderColor = locked
        ? cardLine.withValues(alpha: .85)
        : armed
            ? accentColor
            : cardLine;
    final stripeWidth = armed && !locked ? 5.0 : 3.5;

    final content = Stack(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
              width: armed && !locked ? 1.5 : .85,
            ),
          ),
          child: Padding(
            padding: padding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        subtitle!,
                      ],
                      if (meta != null) ...[
                        const SizedBox(height: 5),
                        meta!,
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 10),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: stripeWidth,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: effectiveAccent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: locked ? .78 : 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: locked ? null : onTap,
            child: content,
          ),
        ),
      ),
    );
  }
}
