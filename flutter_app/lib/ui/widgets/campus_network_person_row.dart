part of 'campus_network_sheet.dart';

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    super.key,
    required this.avatar,
    required this.id,
    this.roleBadge,
    this.roleKind,
    this.roleAccent,
    this.roleMist,
    this.roleIcon,
    this.relationshipChoice,
    this.isWoman,
    this.crushSelected,
    this.onAddCrush,
    this.onEdit,
    this.onInvite,
    this.onSelect,
    this.inviteLocked = false,
    this.inviteLockTooltip,
    this.invited = false,
    this.expandable = false,
    required this.name,
    this.detail = '',
    this.history = const [],
    this.networkNode,
    this.classmate = false,
  });

  final Widget avatar;
  final String id;
  final String? roleBadge;
  final CampusRoleKind? roleKind;
  final Color? roleAccent;
  final Color? roleMist;
  final IconData? roleIcon;
  final Widget? relationshipChoice;
  final bool? isWoman;
  final bool? crushSelected;
  final VoidCallback? onAddCrush;
  final VoidCallback? onEdit;
  final VoidCallback? onInvite;
  final VoidCallback? onSelect;
  final bool inviteLocked;
  final String? inviteLockTooltip;
  final bool invited;
  final bool expandable;
  final String name;
  final String detail;
  final List<CampusRelationshipEpisode> history;
  final CampusNetworkNode? networkNode;
  final bool classmate;

  static const _cardPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

  @override
  Widget build(BuildContext context) {
    final titleRow = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 5,
      children: [
        if (isWoman != null)
          Tooltip(
            message: isWoman!
                ? context.choose('Female', '女')
                : context.choose('Male', '男'),
            child: Container(
              key: ValueKey('campus-gender-$id'),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isWoman!
                    ? affinityAccent
                    : actionResearchAccent,
              ),
            ),
          ),
        Text(name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: campusHeading.copyWith(fontSize: 16, height: 1.42)),
        if (roleBadge != null)
          CampusRoleBadge(
            kind: roleKind ?? CampusRoleKind.custom,
            label: roleBadge,
            accentOverride: roleAccent,
            mistOverride: roleMist,
            iconOverride: roleIcon,
          ),
      ],
    );
    final displayedAvatar =
        inviteLocked ? Opacity(opacity: 0.68, child: avatar) : avatar;
    final displayedTitleRow =
        inviteLocked ? Opacity(opacity: 0.68, child: titleRow) : titleRow;
    final actionAccent = classmate ? seafoam : sky;
    final showInviteAction = onInvite != null || inviteLocked;
    final trailingActions = <Widget>[
      if (crushSelected case final selected?)
        _buildCrushButton(context, selected),
      if (onEdit != null) _buildEditButton(context),
      if (showInviteAction) _buildInviteButton(context, actionAccent),
    ];
    final title = trailingActions.isEmpty
        ? displayedTitleRow
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: displayedTitleRow),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < trailingActions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    trailingActions[i],
                  ],
                ],
              ),
            ],
          );
    final affinity =
        history.fold<int>(0, (total, event) => total + event.affinity);
    final dates = history
        .where((event) =>
            event.romanticOutcome == 'date' ||
            (event.bond == CampusBond.romance &&
                (event.id.startsWith('peerMeal:') ||
                    event.id.startsWith('peerInvite:'))))
        .length;
    final detailText = detail.isNotEmpty
        ? detail
        : classmate || history.isNotEmpty
            ? _interactionCount(context, history.length)
            : null;
    final subtitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (detailText != null) ...[
          const SizedBox(height: 3),
          Text(detailText,
              style:
                  const TextStyle(color: softInk, fontSize: 14, height: 1.55)),
          const SizedBox(height: 6),
        ],
        Builder(builder: (context) {
          const thresholds = CampusNetworkBalance.levelThresholds;
          final rawPoints = networkNode?.familiarityPoints ?? 0;
          final effectiveScore = rawPoints > affinity ? rawPoints : affinity;
          final computedLevel =
              CampusNetworkBalance.levelForPoints(effectiveScore);
          final level = (networkNode?.level ?? 0) > computedLevel
              ? networkNode!.level
              : computedLevel;
          final isMax = level >= thresholds.length - 1;
          final floor = thresholds[level];
          final ceil = isMax ? thresholds.last : thresholds[level + 1];
          final progress = isMax
              ? 1.0
              : ((effectiveScore - floor) / (ceil - floor)).clamp(0.0, 1.0);
          final lvColor = level >= 4
              ? moneyAccent
              : level >= 1
                  ? alert
                  : softInk;
          final passive = classmate ? campusFriendPassiveBuffFor(id) : null;
          final passiveActive =
              level >= CampusNetworkBalance.passiveBuffMinLevel;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CampusAffinityBadge(
                    key: ValueKey('contact-affinity-$id'),
                    points: effectiveScore,
                    suffix: isMax ? ' MAX' : '/$ceil',
                    iconSize: 13,
                    fontSize: 12,
                    tooltipMessage: isMax
                        ? context.choose(
                            'Affinity $effectiveScore (Max Lv.$level)',
                            '好感度 $effectiveScore · Lv.$level 已满')
                        : context.choose(
                            'Affinity $effectiveScore / $ceil (Lv.$level → Lv.${level + 1})',
                            '好感度 $effectiveScore/$ceil · Lv.$level → Lv.${level + 1}'),
                  ),
                  const SizedBox(width: 6),
                  CampusTag(
                    key: ValueKey('contact-level-$id'),
                    style: CampusTagStyle.fromColors(
                      ink: lvColor,
                      mist: lvColor,
                      fillAlpha: .14,
                      outlineAlpha: .42,
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    radius: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          level >= 4
                              ? Icons.auto_awesome_rounded
                              : Icons.star_rounded,
                          size: 11,
                          color: lvColor,
                        ),
                        const SizedBox(width: 2.5),
                        Text(
                          'Lv.$level',
                          style: TextStyle(
                            color: lvColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: cardLine.withValues(alpha: .55),
                        valueColor: AlwaysStoppedAnimation<Color>(lvColor),
                      ),
                    ),
                  ),
                ],
              ),
              if (passive != null) ...[
                const SizedBox(height: 5),
                CampusTag(
                  key: ValueKey('contact-passive-$id'),
                  style: CampusTagStyle.fromColors(
                    ink: passiveActive ? seafoam : softInk,
                    mist: passiveActive ? academicMist : surfaceCard,
                    fillAlpha: passiveActive ? .78 : .85,
                    outlineAlpha: passiveActive ? .42 : .35,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  radius: 8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        passiveActive
                            ? Icons.bolt_rounded
                            : Icons.lock_outline_rounded,
                        size: 11,
                        color: passiveActive ? seafoam : softInk,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          passiveActive
                              ? passive.label(isZh: context.isChinese)
                              : 'Lv.${CampusNetworkBalance.passiveBuffMinLevel}: ${passive.label(isZh: context.isChinese)}',
                          style: TextStyle(
                            color: passiveActive ? seafoam : softInk,
                            fontSize: 10.5,
                            fontWeight:
                                passiveActive ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        }),
      ],
    );
    final coreHistory = history.where((e) =>
        e.affinity != 0 ||
        e.romanticOutcome != null ||
        e.id.startsWith('peerInvite:') ||
        e.id.startsWith('peerMeal:') ||
        e.id.startsWith('prof') ||
        campusEventRegistry.byId[e.id]?.pool != null);
    final recent = (coreHistory.isNotEmpty ? coreHistory : history)
        .toList(growable: false)
        .reversed
        .take(3)
        .toList(growable: false);
    final content = onSelect == null &&
            (classmate || expandable || history.isNotEmpty)
        ? Theme(
            data:
                Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ListTileTheme.merge(
              horizontalTitleGap: 10,
              minLeadingWidth: 0,
              child: ExpansionTile(
                key: ValueKey('contact-history-$id'),
                leading: displayedAvatar,
                title: title,
                subtitle: subtitle,
                showTrailingIcon: false,
                tilePadding: _cardPadding,
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                children: [
                if (relationshipChoice != null) relationshipChoice!,
                if (relationshipChoice != null ||
                    (classmate && dates > 0) ||
                    recent.isNotEmpty) ...[
                  const Divider(height: 1, color: borderSubtle),
                  const SizedBox(height: 10),
                ],
                if (classmate && dates > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CampusTag(
                      style: CampusTagStyle.fromColors(
                        ink: alert,
                        mist: Color.lerp(surfaceCard, alert, .08)!,
                        fillAlpha: 1,
                        outlineAlpha: .28,
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 4),
                      radius: 14,
                      child: const Icon(Icons.favorite_rounded,
                          size: 13.5, color: alert),
                    ),
                  ),
                if (recent.isNotEmpty) ...[
                  if (classmate && dates > 0) const SizedBox(height: 10),
                  for (final record in recent)
                    Container(
                      key: ValueKey('contact-episode-${record.id}'),
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: surfaceCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderSubtle, width: .9),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: actionAccent.withValues(alpha: .72),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _episodeTitle(context, record),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: gameInk,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (record.affinity != 0) ...[
                            const SizedBox(width: 6),
                            Text(
                              record.affinity > 0
                                  ? '+${record.affinity}'
                                  : '${record.affinity}',
                              style: const TextStyle(
                                color: alert,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ] else if (relationshipChoice == null &&
                    !(classmate && dates > 0)) ...[
                  const Divider(height: 1, color: borderSubtle),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      context.choose('No interactions yet', '暂无互动记录'),
                      style: const TextStyle(color: softInk, fontSize: 12),
                    ),
                  ),
                ],
                if (history.length > recent.length)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        context.choose(
                          '${_interactionCount(context, history.length)} · ${recent.length} highlights',
                          '${_interactionCount(context, history.length)} · 精选 ${recent.length} 条',
                        ),
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        )
        : ListTile(
            onTap: onSelect,
            contentPadding: _cardPadding,
            horizontalTitleGap: 10,
            minLeadingWidth: 0,
            leading: displayedAvatar,
            title: title,
            subtitle: subtitle,
            trailing: onSelect == null
                ? null
                : const Icon(Icons.chevron_right_rounded, color: seafoam),
          );
    return Card(
      color: inviteLocked ? surfaceCardMuted : panelInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: inviteLocked ? cardLine.withValues(alpha: .7) : cardLine,
          width: .9,
        ),
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _buildCrushButton(BuildContext context, bool selected) => IconButton(
        key: ValueKey('campus-crush-$id'),
        tooltip: selected
            ? context.choose('Marked as a crush', '已设为心动对象')
            : context.choose('Add a crush', '添加心动对象'),
        onPressed: onAddCrush,
        color: alert,
        disabledColor: selected ? alert : softInk,
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(
          selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 18,
        ),
      );

  Widget _buildEditButton(BuildContext context) => IconButton(
        key: ValueKey('campus-rename-$id'),
        tooltip: context.choose('Edit name', '编辑名字'),
        onPressed: onEdit,
        color: softInk,
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const Icon(Icons.edit_outlined, size: 18),
      );

  Widget _buildInviteButton(BuildContext context, Color actionAccent) {
    if (inviteLocked) {
      return IconButton(
        key: ValueKey('campus-invite-$id'),
        tooltip: inviteLockTooltip ??
            context.choose('Research mentor only', '仅限科研导师'),
        onPressed: null,
        disabledColor: softInk.withValues(alpha: .55),
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const Icon(Icons.lock_outline_rounded, size: 18),
      );
    }
    final icon = classmate
        ? (invited
            ? Icons.mark_chat_read_outlined
            : Icons.chat_bubble_outline_rounded)
        : (invited
            ? Icons.mark_email_read_outlined
            : Icons.mail_outline_rounded);
    final label = invited
        ? (classmate
            ? context.choose('Messaged', '已发消息')
            : context.choose('Emailed', '已发邮件'))
        : (classmate
            ? context.choose('Message', '发消息')
            : context.choose('Email', '发邮件'));
    return IconButton(
      key: ValueKey('campus-invite-$id'),
      tooltip: label,
      onPressed: invited ? null : onInvite,
      color: actionAccent,
      disabledColor: softInk.withValues(alpha: .55),
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 19),
    );
  }

  String _episodeTitle(
    BuildContext context,
    CampusRelationshipEpisode record,
  ) {
    if (context.isChinese) {
      return record.title.$2.trim().isNotEmpty
          ? record.title.$2
          : record.action.$2;
    }
    final fallback = campusNetworkInteractionLabel(
      record.id,
      isChinese: false,
    );
    return _englishOnly(record.title.$1, fallback);
  }

  String _englishOnly(String value, String fallback) =>
      RegExp(r'[\u3400-\u9fff]').hasMatch(value) ? fallback : value;
}

