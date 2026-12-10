part of 'campus_network_sheet.dart';

/// Full-screen contact studio bridge (replaces legacy shaded AlertDialog).
Widget _buildCampusContactStudio({
  required String name,
  required bool isClassmate,
  required String initialRole,
  required CampusPortraitLook initialLook,
  CampusNpcStyle? initialNpcStyle,
  CampusContactSpriteOverride? initialSprite,
  required bool initialIsCrush,
  required Future<bool> Function({
    required String name,
    String? role,
    String? lookName,
    bool? isCrush,
    CampusContactSpriteOverride? sprite,
  }) onSave,
}) =>
    CampusContactStudioPage(
      name: name,
      isClassmate: isClassmate,
      initialRole: initialRole,
      initialLook: initialLook,
      initialNpcStyle: initialNpcStyle,
      initialSprite: initialSprite,
      initialIsCrush: initialIsCrush,
      onSave: onSave,
    );
