part of 'campus_network_sheet.dart';

/// Full-screen contact studio bridge.
Widget _buildCampusContactStudio({
  required String name,
  required bool isClassmate,
  required String initialRole,
  required CampusPortraitLook initialLook,
  String? initialGender,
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
      initialGender: initialGender,
      initialNpcStyle: initialNpcStyle,
      initialSprite: initialSprite,
      initialPortrait: initialPortrait,
      initialIsCrush: initialIsCrush,
      onSave: onSave,
      onReset: onReset,
    );
