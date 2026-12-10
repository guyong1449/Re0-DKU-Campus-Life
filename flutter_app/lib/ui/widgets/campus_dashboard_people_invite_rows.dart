import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_contact.dart';
import 'campus_event_scene.dart';
import 'campus_network_sheet.dart' show showCampusContactEditor;
import 'campus_role_badge.dart';

typedef CampusInviteClassmate = ({
  String id,
  String name,
  String role,
  bool isCrush,
  bool hasInvite,
});

typedef CampusInviteProfessor = ({
  String id,
  String name,
  String role,
  bool canEmail,
});

typedef CampusInviteCustomization = Future<bool> Function(
  String id, {
  String? name,
  String? role,
  String? lookName,
  bool? isCrush,
  CampusContactSpriteOverride? sprite,
});

Widget buildCampusClassmateInviteRow(
  BuildContext sheetContext, {
  required CampusInviteClassmate person,
  required ValueGetter<CampusRun> readRun,
  required ValueGetter<CampusAppearance> readAppearance,
  required VoidCallback onInvite,
  required CampusInviteCustomization onCustomize,
  required VoidCallback onContactChanged,
}) {
  final contact = campusContactById(readRun(), person.id);
  final pts = readRun().socialNetwork[person.id]?.familiarityPoints ?? 0;
  final style = campusPersonStyle(readRun(), contact.styleKey,
      roommateIsWoman: readAppearance().look.isWoman);
  Future<void> edit() => showCampusContactEditor(
        sheetContext,
        name: person.name,
        isClassmate: true,
        initialRole: readRun().contactRoles[person.id] ?? '',
        initialLook: style.namedPortrait,
        initialNpcStyle: style,
        initialSprite: readRun().customSpriteFor(person.id),
        initialIsCrush: person.isCrush,
        onSave: ({
          required String name,
          String? role,
          String? lookName,
          bool? isCrush,
          CampusContactSpriteOverride? sprite,
        }) async {
          final changed = await onCustomize(
            person.id,
            name: name,
            role: role,
            lookName: lookName,
            isCrush: isCrush,
            sprite: sprite,
          );
          if (changed && sheetContext.mounted) {
            onContactChanged();
          }
          return changed;
        },
      );

  return Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Material(
      color: surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(
          color: person.hasInvite
              ? alert
              : person.isCrush
                  ? const Color(0xff943d42).withValues(alpha: .42)
                  : cardLine,
          width: person.hasInvite ? 1.4 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onInvite,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              CampusContactAvatar(
                person.isCrush ? CampusBond.romance : CampusBond.friendship,
                size: 38,
                npc: style,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: gameInk,
                            ),
                          ),
                        ),
                        if (person.hasInvite) ...[
                          const SizedBox(width: 6),
                          const CampusInviteBadge(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CampusRoleBadge.classmate(
                          id: person.id,
                          isCrush: person.isCrush,
                          customRole: readRun().contactRoles[person.id],
                        ),
                        CampusAffinityBadge(points: pts),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: sheetContext.choose('Customize identity', '自定义身份'),
                visualDensity: VisualDensity.compact,
                iconSize: 17,
                color: softInk,
                onPressed: edit,
                icon: const Icon(Icons.edit_outlined),
              ),
              Icon(
                person.isCrush
                    ? Icons.favorite_rounded
                    : Icons.chevron_right_rounded,
                size: 18,
                color: person.isCrush ? const Color(0xff943d42) : softInk,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget buildCampusProfessorInviteRow(
  BuildContext sheetContext, {
  required CampusInviteProfessor professor,
  required ValueGetter<CampusRun> readRun,
  required VoidCallback onInvite,
}) {
  final run = readRun();
  final style = campusPersonStyle(run, 'professor:${professor.id}');
  final canEmail = professor.canEmail && run.canEmailProfessor(professor.id);
  final row = Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Material(
      key: ValueKey('campus-invite-professor-${professor.id}'),
      color: canEmail ? surfaceCard : surfaceCardMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(
          color: canEmail ? cardLine : cardLine.withValues(alpha: .7),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: canEmail ? onInvite : null,
        child: Opacity(
          opacity: canEmail ? 1.0 : 0.65,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                CampusContactAvatar(
                  CampusBond.mentor,
                  size: 38,
                  npc: style,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        professor.name,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: gameInk,
                        ),
                      ),
                      const SizedBox(height: 3),
                      CampusRoleBadge(
                        kind: professor.role == 'Mentor'
                            ? CampusRoleKind.mentor
                            : professor.role == 'Professor'
                                ? CampusRoleKind.professor
                                : CampusRoleKind.course,
                        label: professor.role,
                      ),
                    ],
                  ),
                ),
                if (canEmail)
                  Tooltip(
                    message: sheetContext.choose('Email', '发邮件'),
                    child: const Icon(Icons.mail_outline_rounded,
                        size: 18, color: sky),
                  )
                else
                  Tooltip(
                    message: run.hasVisitedProfessorThisWeek
                        ? sheetContext.choose(
                            'Visited a professor this week',
                            '本周已找过教授',
                          )
                        : sheetContext.choose(
                            'Research mentor only',
                            '仅限科研导师',
                          ),
                    child: const Icon(Icons.lock_outline_rounded,
                        size: 16, color: softInk),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return row;
}
