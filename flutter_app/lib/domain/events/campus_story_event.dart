import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';

enum CampusEventPool { opportunity, pressure, turnaround }

/// One authored story contract. Different trigger policies keep their typed
/// data, while copy, IDs and the dialogue builder remain the same object.
abstract class CampusStoryEvent {
  const CampusStoryEvent(this.id, this.title, this.opening);

  final String id;
  final (String, String) title, opening;

  CampusStoryCast get cast;
  String get sceneId;
  (String, String) get speaker;
  String? get contactId => null;
  (String, String)? get location => null;
  CampusEventPool? get pool => null;
  bool get usesFixedStorySettlement => false;

  DialogueScene dialogueFor(CampusRun run);
}

sealed class CampusStoryCast {
  const CampusStoryCast();
}

final class CampusSoloStoryCast extends CampusStoryCast {
  const CampusSoloStoryCast();
}

final class CampusDialogueStoryCast extends CampusStoryCast {
  const CampusDialogueStoryCast();
}

/// Performance identity only: assigning a background actor or a local role
/// cannot create a relationship reward or a point-bearing network contact.
final class CampusRoleStoryCast extends CampusStoryCast {
  const CampusRoleStoryCast(this.styleKey, {this.name});
  final String styleKey;
  final (String, String)? name;
}
