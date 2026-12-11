import '../models/campus_run.dart';
import 'campus_balance_config.dart';

void assertCampusRunInvariants(CampusRun run) {
  assert(
      run.academic >= 0 &&
          run.tech >= 0 &&
          run.social >= 0 &&
          run.energy >= 0 &&
          run.money >= 0,
      'Campus stats must be nonnegative');
  assert(run.equippedItemIds.length <= CampusModifierCaps.maxEquippedItems,
      'Campus equipment limit exceeded');
  assert(
      run.equippedItemIds.every(run.ownedItemIds.contains),
      'Equipped items must be a subset of owned items');
  assert(
      run.flowCombo >= 0 &&
          run.flowCombo <= CampusSparkAndTaskBalance.maxFlowCombo,
      'Campus flow combo is out of bounds');
  assert(
      !run.roguelikeCounters.keys.any((key) =>
          key == 'pendingSparkRoll' ||
          key.startsWith('lastSpark') ||
          key.startsWith('sparkBase:') ||
          key.startsWith('sparkGain:') ||
          key == 'lastActionEnergyCost' ||
          key == 'lastActionGain'),
      'A transient settlement key leaked into the campus save');
}
