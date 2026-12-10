import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_people_invite_rows.dart';

Future<void> showCampusPeopleInviteSheet(
  BuildContext context, {
  required List<CampusInviteClassmate> Function(BuildContext) readClassmates,
  required List<CampusInviteProfessor> Function(BuildContext) readProfessors,
  required ValueGetter<CampusRun> readRun,
  required ValueGetter<CampusAppearance> readAppearance,
  required void Function({
    required String targetId,
    required String displayName,
    required bool isProfessor,
    required bool isCrush,
  }) onInvite,
  required CampusInviteCustomization onCustomize,
  String? title,
  bool showClassmates = true,
  bool showProfessors = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final currentClassmates = showClassmates
            ? readClassmates(sheetContext)
            : const <CampusInviteClassmate>[];
        final currentProfessors = showProfessors
            ? readProfessors(sheetContext)
            : const <CampusInviteProfessor>[];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title ?? sheetContext.choose('People you know', '认识的人'),
                      style: campusHeading.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    for (final person in currentClassmates)
                      Builder(
                        builder: (_) => buildCampusClassmateInviteRow(
                          sheetContext,
                          person: person,
                          readRun: readRun,
                          readAppearance: readAppearance,
                          onInvite: () {
                            Navigator.of(sheetContext).pop();
                            onInvite(
                              targetId: person.id,
                              displayName: person.name,
                              isProfessor: false,
                              isCrush: person.isCrush,
                            );
                          },
                          onCustomize: onCustomize,
                          onContactChanged: () => setSheetState(() {}),
                        ),
                      ),
                    for (final professor in currentProfessors)
                      Builder(
                        builder: (_) => buildCampusProfessorInviteRow(
                          sheetContext,
                          professor: professor,
                          readRun: readRun,
                          onInvite: () {
                            Navigator.of(sheetContext).pop();
                            onInvite(
                              targetId: professor.id,
                              displayName: professor.name,
                              isProfessor: true,
                              isCrush: false,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
