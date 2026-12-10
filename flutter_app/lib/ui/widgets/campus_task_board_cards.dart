part of 'campus_task_board.dart';

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.card,
    required this.onTap,
    required this.costLabel,
    this.armed = false,
  });

  final String costLabel;
  final bool armed;

  final CampusTaskCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final template = CampusTaskBoardEngine.templateFor(card);

    final actionColor = campusActionAccent(card.actionId);
    final textInk = campusActionInk(card.actionId);
    final armedFill = Color.lerp(surfaceCard, actionColor, .14)!;
    return CampusAccentCard(
      key: ValueKey('campus-task-card-${card.id}'),
      accent: actionColor,
      fill: armed ? armedFill : surfaceCard,
      borderColor: armed ? actionColor : borderSubtle,
      borderWidth: armed ? 1.5 : .9,
      radius: 11,
      stripeWidth: armed ? 5.0 : 3.5,
      padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
      onTap: armed ? null : onTap,
      child: Row(
        children: [
          Icon(_actionIcon(card.actionId), color: textInk, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.choose(template.titleEn, template.titleZh),
                  style: campusAction,
                ),
                const SizedBox(height: 2),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 2,
                  children: [
                    if (costLabel.isNotEmpty) ...[
                      _CostLabelView(
                        key: ValueKey('campus-task-cost-${card.id}'),
                        label: costLabel,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (armed)
            CampusEnterActionButton(color: actionColor, onPressed: onTap)
          else
            Icon(Icons.chevron_right_rounded, color: textInk),
        ],
      ),
    );
  }
}

IconData _actionIcon(String actionId) => switch (actionId) {
      'class' => CampusActionMark.classAction.icon,
      'research' => CampusActionMark.research.icon,
      'social' => CampusActionMark.social.icon,
      'club' => CampusActionMark.club.icon,
      'meal' => Icons.ramen_dining_outlined,
      'work' => CampusActionMark.work.icon,
      'life' => CampusActionMark.life.icon,
      _ => Icons.check_circle_outline_rounded,
    };

class _CostLabelView extends StatelessWidget {
  const _CostLabelView({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final parts = label.split(' · ');
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final part in parts)
          if (part.startsWith('BOLT:'))
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CampusStatMark.energy.icon, size: 13.5, color: energyAccent),
                Text(
                  part.substring(5),
                  style: const TextStyle(
                    color: energyAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ],
            )
          else if (part.startsWith('MONEY:'))
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CampusStatMark.money.icon, size: 13.5, color: moneyAccent),
                const SizedBox(width: 2),
                Text(
                  part.substring(6),
                  style: const TextStyle(
                    color: moneyAccent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ],
            )
          else
            Text(
              part,
              style: const TextStyle(
                color: energyAccent,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
      ],
    );
  }
}
