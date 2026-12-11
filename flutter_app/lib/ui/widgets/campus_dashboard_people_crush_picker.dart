import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_contact.dart';
import 'campus_event_scene.dart';
import 'campus_role_badge.dart';

Future<String?> showCampusCrushInvitePicker(
  BuildContext context, {
  required List<String> candidateIds,
  required ValueGetter<CampusRun> readRun,
  required bool Function(String) isCrushContact,
}) {
  return showModalBottomSheet<String>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sheetContext.choose('Who to invite?', '想约谁？'),
              style: campusHeading.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 10),
            for (final id in candidateIds)
              Builder(builder: (context) {
                final run = readRun();
                final person = run.person(id);
                final contact = campusContactById(run, id);
                final displayName =
                    person.displayName(chinese: sheetContext.isChinese);
                final isCrush = person.isCrush || isCrushContact(id);
                final pts = person.familiarityPoints;
                final style = campusPersonStyle(
                  run,
                  person.styleKey,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Material(
                    color: surfaceCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isCrush
                            ? const Color(0xff943d42).withValues(alpha: .45)
                            : cardLine,
                      ),
                    ),
                    child: InkWell(
                      key: ValueKey('crush-picker-$id'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.of(sheetContext).pop(id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        child: Row(
                          children: [
                            CampusContactAvatar(
                              contact.bond,
                              size: 36,
                              npc: style,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      color: gameInk,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      CampusRoleBadge.classmate(
                                        id: id,
                                        isCrush: isCrush,
                                        customRole: person.customRole,
                                      ),
                                      CampusAffinityBadge(points: pts),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isCrush
                                  ? Icons.favorite_rounded
                                  : Icons.chevron_right_rounded,
                              size: 18,
                              color:
                                  isCrush ? const Color(0xff943d42) : softInk,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    ),
  );
}
