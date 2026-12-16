import '../models/game.dart';
import 'campus_engine.dart';
import 'campus_gameplay_models.dart';
import 'campus_invariants.dart';

GameSave applyCampusAction(
  GameCatalog catalog,
  int nowMs,
  GameSave save,
  Json args,
  void Function(CampusActionMetrics)? onActionSettled,
) {
  final next = CampusEngine(catalog, nowMs)
      .apply(save, args, onActionSettled: onActionSettled);
  final run = args['demo'] == true ? next.campusDemo : next.campus;
  if (run != null) assertCampusRunInvariants(run);
  return next;
}
