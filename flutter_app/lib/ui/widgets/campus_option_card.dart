import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/engine/campus_task_board.dart';
import '../../domain/models/campus_run.dart';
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
CampusStatDeltaItem campusStatDeltaItem(
  String stat,
  int value, {
  bool drainsEnergy = false,
}) =>
    (
      label: 'ICON:$stat:${CampusStatRange.exact(value).format(stat)}',
      color: stat == 'energy' && value < 0 && drainsEnergy
          ? drainEnergyInk
          : campusStatInk(stat),
      isBolt: false,
    );

/// Converts per-contact affinity deltas into icon-only [CampusStatDeltaItem]s
/// for choice/option previews (without prepending character names).
List<CampusStatDeltaItem> campusAffinityPreviewItems(
  BuildContext context,
  Map<String, int> affinityByContact, {
  CampusRun? run,
  String? actorContactId,
}) {
  if (affinityByContact.isEmpty) return const [];
  var total = 0;
  for (final value in affinityByContact.values) {
    total += value;
  }
  if (total == 0) return const [];
  return [campusStatDeltaItem('affinity', total)];
}

final RegExp _redundantPreviewStatDelta = RegExp(
  r'(?:学业|技能|人际|金钱|余额|存款|精力|好感度|好感|Academic|Skill|Tech|Social|Funds|Money|Energy|Affinity|Bond)\s*[+\-−]\s*[¥$]?\d+(?:\s*~\s*[+\-−]?[¥$]?\d+)?',
  caseSensitive: false,
);
final RegExp _emptyPreviewParens = RegExp(r'\(\s*\)|（\s*）');
final RegExp _edgePreviewPunctuation =
    RegExp(r'^[\s:：,，、·|/\-]+|[\s:：,，、·|/\-]+$');
final RegExp _duplicatePreviewSeparators =
    RegExp(r'\s*[·,，、]\s*(?=[·,，、])');

/// Removes redundant "<stat name> <±delta>" text from preview notes when stat
/// icons + numeric deltas are already shown in [CampusStatDeltaRow].
String _sanitizePreviewExtraNote(String raw) => raw
    .replaceAll(_redundantPreviewStatDelta, '')
    .replaceAll(_emptyPreviewParens, '')
    .replaceAll(_duplicatePreviewSeparators, '')
    .replaceAll(_edgePreviewPunctuation, '')
    .trim();

/// Converts a [CampusChoicePreview] into guaranteed and probabilistic rows for
/// [CampusStatDeltaRow].
({
  List<CampusStatDeltaItem> guaranteed,
  List<CampusStatDeltaItem> probabilistic,
}) campusChoicePreviewItems(
  BuildContext context,
  CampusChoicePreview preview, {
  CampusRun? run,
  String? actorContactId,
}) {
  final guaranteedAffinity = campusAffinityPreviewItems(
    context,
    preview.guaranteedAffinity,
    run: run,
    actorContactId: actorContactId,
  );
  final onSuccessAffinity = campusAffinityPreviewItems(
    context,
    preview.onSuccessAffinity,
    run: run,
    actorContactId: actorContactId,
  );
  return (
    guaranteed: [
      for (final entry in preview.guaranteed.entries)
        if (entry.key != 'affinity' || guaranteedAffinity.isEmpty)
          campusStatDeltaItem(
            entry.key,
            entry.value,
            drainsEnergy: preview.drainsEnergy,
          ),
      ...guaranteedAffinity,
      for (final note in preview.extraNotes)
        if (_sanitizePreviewExtraNote(context.choose(note.$1, note.$2))
            case final cleaned when cleaned.isNotEmpty)
          (
            label: cleaned,
            color: softInk,
            isBolt: false,
          ),
    ],
    probabilistic: [
      for (final entry in preview.onSuccess.entries)
        if (entry.key != 'affinity' || onSuccessAffinity.isEmpty)
          campusStatDeltaItem(entry.key, entry.value),
      ...onSuccessAffinity,
    ],
  );
}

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
    final color = muted ? lockedMetaInk : item.color;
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
        _ when mark != null => (mark.icon, mark.en, mark.zh),
        _ => CampusFallbackPolicy.failMissingConfig(
            'option_card',
            'Unknown ICON stat key "$kind" in "${item.label}".',
          ),
      };
      final tip = context.choose(tipEn, tipZh);
      return Tooltip(
        message: tip,
        child: Semantics(
          label: suffix.isEmpty ? tip : '$tip $suffix',
          excludeSemantics: true,
          child: Row(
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

  Widget _tag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        decoration: BoxDecoration(
          color: muted ? lockedPillFill : color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: muted ? lockedMetaInk : color,
            fontSize: fontSize - 1.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  Widget _segment({
    required BuildContext context,
    required List<CampusStatDeltaItem> items,
    String? tag,
    Color? tagColor,
  }) =>
      Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (tag != null && tagColor != null) _tag(tag, tagColor),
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
    bool isCostItem(CampusStatDeltaItem item) {
      if (item.isBolt) {
        return item.label.startsWith('−') || item.label.startsWith('-');
      }
      if (item.label.startsWith('ICON:')) {
        final parts = item.label.split(':');
        final suffix = parts.length > 2 ? parts.sublist(2).join(':') : '';
        return suffix.startsWith('−') || suffix.startsWith('-');
      }
      return false;
    }

    final guaranteedCosts = [
      for (final item in guaranteed)
        if (isCostItem(item)) item,
    ];
    final guaranteedGains = [
      for (final item in guaranteed)
        if (!isCostItem(item)) item,
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (guaranteedCosts.isNotEmpty)
          _segment(
            context: context,
            items: guaranteedCosts,
            tag: CampusTerms.cost,
            tagColor: softInk,
          ),
        if (guaranteedGains.isNotEmpty)
          _segment(
            context: context,
            items: guaranteedGains,
            tag: context.choose('Base', '保底'),
            tagColor: seafoam,
          ),
        _segment(
          context: context,
          items: probabilistic,
          tag: CampusTerms.success,
          tagColor: softInk,
        ),
      ],
    );
  }
}

/// Compact, muted warm-paper tag announcing a Flow Combo milestone bonus
/// separately from an action's own base stat chips.
class CampusComboMilestonePreviewTag extends StatelessWidget {
  const CampusComboMilestonePreviewTag({
    super.key,
    required this.milestone,
    this.onSuccessOnly = false,
    this.muted = false,
    this.fontSize = 11,
  });

  final CampusFlowComboMilestonePreview milestone;
  final bool onSuccessOnly;
  final bool muted;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    const maxStacks = CampusSparkAndTaskBalance.flowComboMilestoneSecond;
    final ink = muted ? lockedMetaInk : sand;
    final fill = muted
        ? lockedPillFill
        : Color.lerp(surfaceCard, eventGold, .26)!;
    final outline = muted ? lockedPillBorder : sand.withValues(alpha: .32);
    final header = onSuccessOnly
        ? context.choose(
            '${CampusTerms.hit} ${milestone.milestoneStacks}/$maxStacks (on success):',
            '${CampusTerms.hit} ${milestone.milestoneStacks}/$maxStacks（成功）:',
          )
        : '${CampusTerms.hit} ${milestone.milestoneStacks}/$maxStacks:';
    final textStyle = TextStyle(
      color: ink,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
    return Container(
      key: ValueKey('combo-milestone-preview-${milestone.milestoneStacks}'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: outline, width: .8),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: fontSize + 1.5,
                color: ink,
              ),
              const SizedBox(width: 2.5),
              Text(header, style: textStyle),
            ],
          ),
          if (milestone.moneyGained > 0)
            Text(
              '+¥${milestone.moneyGained}',
              style: textStyle.copyWith(
                color: muted ? lockedMetaInk : moneyAccent,
              ),
            ),
          if (milestone.energyGained > 0)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: fontSize + 1.5,
                  color: muted ? lockedMetaInk : energyAccent,
                ),
                Text(
                  '+${milestone.energyGained}',
                  style: textStyle.copyWith(
                    color: muted ? lockedMetaInk : energyAccent,
                  ),
                ),
              ],
            ),
          if (milestone.dropsRareItem)
            Text(
              context.choose('+Rare item', '+稀有道具'),
              style: textStyle,
            ),
        ],
      ),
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
    final effectiveAccent = locked ? lockedStripe : accentColor;
    final fill = locked
        ? lockedCardFill
        : armed
            ? Color.lerp(surfaceCard, accentColor, .14)!
            : surfaceCard;
    final stripeWidth = armed && !locked ? 5.0 : 3.5;

    final content = Stack(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
            border: armed && !locked
                ? Border.all(color: accentColor, width: 1.5)
                : locked ? Border.all(color: lockedCardBorder, width: 1.0) : null,
          ),
          child: Padding(
            padding: padding,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final scaledWidth =
                    constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
                final placeTrailingBelow = trailing != null && scaledWidth < 300;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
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
                              if (meta != null && !placeTrailingBelow) ...[
                                const SizedBox(height: 5),
                                meta!,
                              ],
                            ],
                          ),
                        ),
                        if (trailing != null && !placeTrailingBelow) ...[
                          const SizedBox(width: 10),
                          trailing!,
                        ],
                      ],
                    ),
                    if (placeTrailingBelow) ...[
                      const SizedBox(height: 5),
                      if (meta != null) meta!,
                      if (meta != null) const SizedBox(height: 5),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: trailing!,
                      ),
                    ],
                  ],
                );
              },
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
          opacity: 1,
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
