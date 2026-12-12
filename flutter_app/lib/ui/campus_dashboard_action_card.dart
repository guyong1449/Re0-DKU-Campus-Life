import '../domain/engine/campus_balance_config.dart';
import '../domain/engine/campus_task_board.dart';
import 'package:flutter/material.dart';

import '../domain/models/campus_activity.dart';

import 'campus_dashboard_action_option.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_option_card.dart';

class CampusEnterActionButton extends StatelessWidget {
  const CampusEnterActionButton({super.key, required this.color, this.onPressed});

  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 26),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              campusEnterLabel,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 3),
            Icon(Icons.arrow_forward_rounded, size: 13, color: Colors.white),
          ],
        ),
      );
}

class CampusWeeklyActionCard extends StatelessWidget {
  const CampusWeeklyActionCard({
    super.key,
    required this.option,
    required this.tag,
    required this.stats,
    this.comboMilestones = const [],
    this.eventPreviewTitle,
    this.eventPreviewDetail,
    this.deadlineLabel,
    this.lockedLabel,
    this.mealRecoveryHint = false,
    this.lowEnergy = false,
    this.flat = false,
    this.armed = false,
    required this.enabled,
    required this.onTap,
    this.onInviteFriend,
  });

  final CampusDashboardActionOption option;
  final CampusActivityTag tag;
  final List<({String label, Color color})> stats;
  final List<CampusFlowComboMilestonePreview> comboMilestones;
  final String? eventPreviewTitle;
  final String? eventPreviewDetail;
  final String? deadlineLabel;
  final String? lockedLabel;
  final bool mealRecoveryHint;
  final bool lowEnergy;
  final bool flat;
  final bool armed;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback? onInviteFriend;

  Color get _cardColor {
    if (option.entryKind == CampusDashboardEntryKind.ifOpportunity ||
        option.entryKind == CampusDashboardEntryKind.queued) {
      return option.color;
    }
    return switch (option.actionId) {
      'class' => seafoam,
      'research' => sky,
      _ => option.color,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isArmed = enabled && armed;
    final armedFill = Color.lerp(panelInk, _cardColor, .14)!;
    final stripeColor = _cardColor;
    if (flat) {
      return Material(
        key: ValueKey(_cardKey),
        color: isArmed ? armedFill : Colors.transparent,
        child: InkWell(
          onTap: enabled && !armed ? onTap : null,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: cardLine.withValues(alpha: .55),
                  width: .7,
                ),
              ),
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 7,
                  bottom: 7,
                  width: isArmed ? 4.5 : 3.5,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(stripeColor, Colors.white, .22)!,
                            stripeColor,
                            Color.lerp(stripeColor, Colors.black, .10)!,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Semantics(
                    selected: isArmed,
                    child: _wideContent(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Material(
      key: ValueKey(_cardKey),
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: enabled && !armed ? onTap : null,
        child: _ActionStripe(
          action: option.actionId,
          highlight: mealRecoveryHint,
          stripeColor: mealRecoveryHint ? null : _cardColor,
          backgroundColor: isArmed ? armedFill : panelInk,
          width: isArmed ? 5.0 : 3.5,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(
                color: isArmed ? _cardColor : cardLine,
                width: isArmed ? 1.6 : .8,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Semantics(
              selected: isArmed,
              child: _wideContent(context),
            ),
          ),
        ),
      ),
    );
  }

  String get _cardKey {
    switch (option.entryKind) {
      case CampusDashboardEntryKind.queued:
        return 'weekly-event-card-${option.eventId}';
      case CampusDashboardEntryKind.ifOpportunity:
        return 'weekly-system-push-card-if-${option.sceneSource}';
      case CampusDashboardEntryKind.milestone:
        return option.sceneSource == 'gcc'
            ? 'weekly-system-push-card'
            : 'weekly-system-push-card-${option.sceneSource}';
      case CampusDashboardEntryKind.ordinary:
        break;
    }
    if (option.actionId == 'meal') {
      return 'weekly-action-card-meal-${option.sceneSource}';
    }
    if (option.actionId == 'life' && option.sceneSource != 'baySunset') {
      return 'weekly-action-card-life-${option.sceneSource}';
    }
    if (option.sceneSource == 'offlineDemo') {
      return 'weekly-action-card-offlineDemo';
    }
    if (option.actionId == 'class' && option.sceneSource != 'gcc') {
      return 'weekly-action-card-class-${option.sceneSource}';
    }
    if (option.actionId == 'social') {
      return 'weekly-action-card-social-${option.sceneSource}';
    }
    return 'weekly-action-card-${option.actionId}';
  }

  Widget _wideContent(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        child: Row(children: [
          Icon(option.icon, color: _cardColor, size: 23),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _description.title(context.isChinese),
                      style: campusAction,
                    ),
                    if (lockedLabel case final label?)
                      CampusTag(
                        style: CampusTagStyle.fromColors(
                          ink: softInk,
                          mist: surfaceCard,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_outline_rounded,
                                size: 11, color: softInk),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                label,
                                style: const TextStyle(
                                  color: softInk,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (deadlineLabel case final label?)
                      CampusTag(
                        key: ValueKey('weekly-deadline-${option.eventId}'),
                        style: CampusTagStyle.fromColors(
                          ink: _cardColor,
                          mist: Color.lerp(surfaceCard, _cardColor, .16)!,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: _cardColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                if (lowEnergy)
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Text(
                      'Low Energy',
                      style: TextStyle(
                        color: energyAccent,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (eventPreviewTitle case final previewTitle?) ...[
                  const SizedBox(height: 2),
                  Text(
                    context.choose(
                      'Event · $previewTitle',
                      '触发事件 · $previewTitle',
                    ),
                    key: ValueKey('weekly-event-preview-$_cardKey'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: option.color,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
                if ((flat || armed) &&
                    (eventPreviewDetail ??
                            _description.detail(context.isChinese))
                        .trim()
                        .isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    _compactPreviewDetail(
                      eventPreviewDetail ??
                          _description.detail(context.isChinese),
                      isChinese: context.isChinese,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: softInk, fontSize: 12.5, height: 1.32),
                  ),
                ],
                if (stats.isNotEmpty ||
                    mealRecoveryHint ||
                    comboMilestones.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 7,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (stats.isNotEmpty) _costText(),
                      if (mealRecoveryHint)
                        Row(
                          key: ValueKey('meal-recovery-${option.sceneSource}'),
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.bolt_rounded,
                                size: 13.5, color: energyAccent),
                            SizedBox(width: 2),
                            Text('+${CampusBalanceConfig.mealRecoveryEnergy}',
                                style: TextStyle(
                                    color: energyAccent,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      for (final milestone in comboMilestones)
                        CampusComboMilestonePreviewTag(
                          milestone: milestone,
                          fontSize: 10.5,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (enabled && armed) ...[
            const SizedBox(width: 6),
            if (onInviteFriend != null) ...[
              Tooltip(
                message: context.choose('Bring a friend', '带上朋友一起'),
                child: SizedBox(
                  width: 30,
                  height: 28,
                  child: OutlinedButton(
                    key: ValueKey('weekly-invite-friend-$_cardKey'),
                    onPressed: onInviteFriend,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: _cardColor,
                      side: BorderSide(color: _cardColor.withValues(alpha: .55)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Icon(Icons.group_add_outlined, size: 15),
                  ),
                ),
              ),
              const SizedBox(width: 5),
            ],
            CampusEnterActionButton(color: _cardColor, onPressed: onTap),
          ] else if (enabled)
            Icon(Icons.chevron_right_rounded, color: _cardColor),
        ]),
      );

  CampusActivityCardDescription get _description =>
      CampusActivityCardDescription(
        titleZh: option.title,
        titleEn: option.title,
        detailZh: option.detail,
        detailEn: option.detail,
        tag: tag,
        baseStat: switch (tag.domain) {
          CampusActivityDomain.study => 'academic',
          CampusActivityDomain.research => 'tech',
          CampusActivityDomain.social || CampusActivityDomain.life => 'social',
          CampusActivityDomain.work => 'money',
          CampusActivityDomain.rest => null,
        },
        randomSpark: true,
      );
  Widget _costText() => CampusStatDeltaRow(
        key: ValueKey('weekly-action-cost-${option.actionId}'),
        fontSize: 11.5,
        guaranteed: [
          for (final stat in stats)
            if (stat.label.startsWith('BOLT:'))
              (label: stat.label.substring(5), color: stat.color, isBolt: true)
            else
              (label: stat.label, color: stat.color, isBolt: false),
        ],
      );
}

Color _brightStripeColor(String action, {bool highlight = false}) =>
    campusActionAccent(action, highlight: highlight);

int _lastMatchStart(RegExp pattern, String input) {
  var last = -1;
  for (final match in pattern.allMatches(input)) {
    last = match.start;
  }
  return last;
}

String _compactPreviewDetail(String raw, {required bool isChinese}) {
  final text = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.isEmpty) return text;
  final maxChars = isChinese ? 36 : 84;
  final minBreak = isChinese ? 14 : 32;
  if (text.length <= maxChars) return text;

  final slice = text.substring(0, maxChars + 1);
  if (isChinese) {
    final sentenceIdx = slice.lastIndexOf(RegExp(r'[。！？.!?]'));
    if (sentenceIdx >= minBreak) {
      return slice.substring(0, sentenceIdx + 1);
    }
    final clauseIdx = slice.lastIndexOf(RegExp(r'[，；、：,;:]'));
    if (clauseIdx >= minBreak) {
      return '${slice.substring(0, clauseIdx)}…';
    }
    return '${text.substring(0, maxChars).replaceFirst(RegExp(r'[，；、：,;:\s]+$'), '')}…';
  }

  final sentenceIdx = _lastMatchStart(RegExp(r'[.!?](?=\s|$)'), slice);
  if (sentenceIdx >= minBreak) {
    return slice.substring(0, sentenceIdx + 1);
  }
  final clauseIdx = _lastMatchStart(RegExp(r'[,;:](?=\s)'), slice);
  if (clauseIdx >= minBreak) {
    return '${slice.substring(0, clauseIdx)}…';
  }
  final spaceIdx = slice.lastIndexOf(' ');
  if (spaceIdx >= minBreak) {
    return '${slice.substring(0, spaceIdx)}…';
  }
  return '${text.substring(0, maxChars).trimRight()}…';
}

class _ActionStripe extends StatelessWidget {
  const _ActionStripe({
    required this.action,
    required this.child,
    this.highlight = false,
    this.stripeColor,
    this.backgroundColor = panelInk,
    this.width = 3.5,
  });

  final String action;
  final bool highlight;
  final Color? stripeColor;
  final Color backgroundColor;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color =
        stripeColor ?? _brightStripeColor(action, highlight: highlight);
    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(children: [
        body,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: width,
          child: IgnorePointer(
            child: DecoratedBox(
              key: ValueKey('campus-action-stripe-$action'),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
