import 'package:flutter/material.dart';

import '../../domain/engine/campus_character_rosters.dart'
    show CampusClassmateRoster;
import '../language.dart';
import '../theme.dart';
import 'campus_stat_value.dart';

class CampusAffinityBadge extends StatelessWidget {
  const CampusAffinityBadge({
    super.key,
    required this.points,
    this.suffix,
    this.tooltipMessage,
    this.iconSize = 12.5,
    this.fontSize = 11.5,
  });

  final int points;
  final String? suffix;
  final String? tooltipMessage;
  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final label =
        tooltipMessage ?? context.choose('Affinity $points', '好感 $points');
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CampusStatMark.affinity.icon,
              size: iconSize,
              color: CampusStatMark.affinity.color,
            ),
            const SizedBox(width: 3),
            Text(
              '$points',
              style: TextStyle(
                color: CampusStatMark.affinity.color,
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (suffix != null)
              Text(
                suffix!,
                style: TextStyle(
                  color: softInk,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum CampusRoleKind {
  classmate('Classmate', Icons.people_outline_rounded, seafoam, academicMist),
  roommate('Roommate', Icons.bed_outlined, sky, professionalMist),
  crush('Crush', Icons.favorite_rounded, affinityAccent, socialClayMist),
  dating('Dating', Icons.favorite_rounded, affinityAccent, socialClayMist),
  friend('Friend', Icons.people_outline_rounded, seafoam, academicMist),
  club('Club', Icons.groups_2_outlined, actionClubAccent, Color(0xffe1f2ef)),
  mentor('Mentor', Icons.school_outlined, sky, professionalMist),
  professor('Professor', Icons.school_outlined, sky, professionalMist),
  course('', Icons.menu_book_outlined, sky, professionalMist),
  custom('', Icons.badge_outlined, seafoam, academicMist);

  const CampusRoleKind(this.defaultLabel, this.icon, this.ink, this.mist);

  final String defaultLabel;
  final IconData icon;
  final Color ink;
  final Color mist;
}

class CampusRoleBadge extends StatelessWidget {
  const CampusRoleBadge({
    super.key,
    required this.kind,
    this.label,
    this.accentOverride,
    this.mistOverride,
    this.iconOverride,
    this.fontSize = 10.5,
    this.iconSize = 11.5,
  });

  factory CampusRoleBadge.classmate({
    Key? key,
    required String id,
    required bool isCrush,
    String? customRole,
    CampusRoleKind? defaultKind,
    double fontSize = 10.5,
    double iconSize = 11.5,
  }) {
    final trimmed = customRole?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      final base = isCrush
          ? CampusRoleKind.crush
          : defaultKind ??
              (CampusClassmateRoster.isRoommateSlot(id)
                  ? CampusRoleKind.roommate
                  : CampusRoleKind.classmate);
      return CampusRoleBadge(
        key: key,
        kind: CampusRoleKind.custom,
        label: trimmed,
        accentOverride: base.ink,
        mistOverride: base.mist,
        iconOverride: isCrush ? Icons.favorite_border_rounded : base.icon,
        fontSize: fontSize,
        iconSize: iconSize,
      );
    }
    final kind = defaultKind ??
        (isCrush
            ? CampusRoleKind.crush
            : CampusClassmateRoster.isRoommateSlot(id)
                ? CampusRoleKind.roommate
                : CampusRoleKind.classmate);
    return CampusRoleBadge(
      key: key,
      kind: kind,
      fontSize: fontSize,
      iconSize: iconSize,
    );
  }

  final CampusRoleKind kind;
  final String? label;
  final Color? accentOverride;
  final Color? mistOverride;
  final IconData? iconOverride;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final text = (label != null && label!.trim().isNotEmpty)
        ? label!.trim()
        : kind.defaultLabel;
    final ink = accentOverride ?? kind.ink;
    final mist = mistOverride ?? kind.mist;
    final icon = iconOverride ?? kind.icon;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: mist.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ink.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: ink),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ink,
                fontSize: fontSize,
                height: 1.25,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CampusInviteBadge extends StatelessWidget {
  const CampusInviteBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
        decoration: BoxDecoration(
          color: socialClayMist,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: alert.withValues(alpha: .3)),
        ),
        child: Text(
          context.choose('Incoming invite', '对方邀约'),
          style: const TextStyle(
            color: alert,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
}
