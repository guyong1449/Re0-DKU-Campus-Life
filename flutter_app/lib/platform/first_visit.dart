import '../domain/models/campus_appearance.dart';
import '../domain/models/game.dart';

export 'first_visit_stub.dart'
    if (dart.library.js_interop) 'first_visit_browser.dart' show firstVisit;

/// Choices made before the renderer has loaded. Game rules, validation and
/// editing stay in the normal onboarding flow.
class FirstVisit {
  FirstVisit({
    required this.profile,
    required this.play,
    required this.weeks,
    required this.name,
    required this.appearance,
    required this.create,
  });

  final bool play;

  final GameSave profile;
  final Future<bool> Function(GameSave) create;
  String get language => profile.language;
  final int weeks;
  final String name;
  final CampusAppearance appearance;
}
