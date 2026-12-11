part of 'campus_network_sheet.dart';

/// Full-screen contact studio bridge (replaces legacy shaded AlertDialog).
Widget _buildCampusContactStudio({
  required String name,
  required bool isClassmate,
  required String initialRole,
  required CampusPortraitLook initialLook,
  CampusNpcStyle? initialNpcStyle,
  CampusContactSpriteOverride? initialSprite,
  CampusCustomPortrait? initialPortrait,
  required bool initialIsCrush,
  required Future<bool> Function(CampusContactPatch patch) onSave,
  Future<bool> Function()? onReset,






}) =>
    CampusContactStudioPage(
      name: name,
      isClassmate: isClassmate,
      initialRole: initialRole,
      initialLook: initialLook,
      initialNpcStyle: initialNpcStyle,
      initialSprite: initialSprite,
      initialPortrait: initialPortrait,
      initialIsCrush: initialIsCrush,
      onSave: onSave,
      onReset: onReset,
    );
