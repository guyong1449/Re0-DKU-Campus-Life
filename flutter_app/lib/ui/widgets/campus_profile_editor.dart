import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import 'campus_character_studio.dart';

typedef CampusProfileEdit = ({
  String name,
  CampusAppearance appearance,
  String gender,
  String pronouns,
});

/// Opens the full-screen Character Studio (no shaded backdrop AlertDialog).
Future<CampusProfileEdit?> showCampusProfileEditor(
  BuildContext context, {
  required String name,
  required CampusAppearance appearance,
  String? pronouns,
  String? initialGender,
}) =>
    Navigator.of(context).push<CampusProfileEdit>(
      MaterialPageRoute<CampusProfileEdit>(
        fullscreenDialog: true,
        builder: (_) => CampusProfileStudioPage(
          name: name,
          appearance: appearance,
          pronouns: pronouns,
          initialGender: initialGender,
        ),
      ),
    );
