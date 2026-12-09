import '../domain/engine/campus_balance_config.dart';
import 'package:flutter/material.dart';

import '../domain/models/campus_activity.dart';

import 'language.dart';
import 'theme.dart';
import 'widgets/campus_option_card.dart';




typedef CampusDashboardActionOption = ({
  String actionId,
  String title,
  String detail,
  IconData icon,
  String sceneSource,
  Color color,
  String? eventId,
  bool forceDialogue,
});

class CampusEnterActionHint extends StatelessWidget {
  const CampusEnterActionHint({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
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
            Icon(Icons.arrow_forward_rounded,
                size: 13, color: Colors.white),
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
    this.eventPreviewTitle,
    this.eventPreviewDetail,
    this.deadlineLabel,
    this.mealRecoveryHint = false,
    this.canForceFinish = false,
    this.flat = false,
    this.armed = false,
    required this.enabled,
    required this.onTap,
  });

  final CampusDashboardActionOption option;
  final CampusActivityTag tag;
  final List<({String label, Color color})> stats;
  final String? eventPreviewTitle;
  final String? eventPreviewDetail;
  final String? deadlineLabel;
  final bool mealRecoveryHint;
  final bool canForceFinish;
  final bool flat;
  final bool armed;
  final bool enabled;
  final VoidCallback onTap;

  Color get _cardColor => switch (option.actionId) {
        'class' => seafoam,
        'research' => sky,
        _ => option.color,
      };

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
          onTap: enabled ? onTap : null,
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
                            Color.lerp(
                                stripeColor, Colors.white, .22)!,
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
        onTap: enabled ? onTap : null,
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
    if (option.eventId case final eventId?) return 'weekly-event-card-$eventId';
    if (option.forceDialogue) {
      return option.sceneSource == 'gcc'
          ? 'weekly-system-push-card'
          : option.icon == Icons.auto_stories_outlined
              ? 'weekly-system-push-card-if-${option.sceneSource}'
              : 'weekly-system-push-card-${option.sceneSource}';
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        _description.title(context.isChinese),
                        style: campusAction,
                      ),
                    ),
                    if (deadlineLabel case final label?) ...[
                      const SizedBox(width: 8),
                      Container(
                        key: ValueKey('weekly-deadline-${option.eventId}'),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: _cardColor.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: _cardColor.withValues(alpha: .55)),
                        ),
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
                  ],
                ),
                if (canForceFinish)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.choose(
                        'Low energy · Ends week if forced',
                        'Low energy · 强行完成后结束本周',
                      ),
                      style: const TextStyle(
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
                if (flat || armed) ...[
                  const SizedBox(height: 3),
                  Text(
                    eventPreviewDetail ?? _description.detail(context.isChinese),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: softInk, fontSize: 12.5, height: 1.32),
                  ),
                ],
                if (stats.isNotEmpty || mealRecoveryHint) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 7,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (stats.isNotEmpty) _costText(),
                      if (mealRecoveryHint)
                        Row(
                          key: ValueKey('meal-recovery-${option.sceneSource}'),
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.bolt_rounded,
                                size: 14, color: eventGold),
                            SizedBox(width: 2),
                            Text('+${CampusBalanceConfig.mealRecoveryEnergy}',
                                style: TextStyle(
                                    color: eventGold,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (enabled && armed) ...[
            const SizedBox(width: 6),
            CampusEnterActionHint(color: _cardColor),
          ] else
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
    final color = stripeColor ?? _brightStripeColor(action, highlight: highlight);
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
