import '../models/campus_spark_context.dart';
import '../events/event_registry.dart';
import 'campus_balance_config.dart';
import 'campus_copy_config.dart';
import 'campus_fallback_policy.dart';
import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_catalog.dart';
import 'campus_dialogue_catalog.dart';
import 'campus_engine.dart';
import 'campus_if_catalog.dart';
import 'campus_item_sources.dart';
import 'campus_shop_engine.dart';
import 'campus_weekly_class.dart';
import 'campus_achievement_engine.dart';
import 'campus_gameplay_action_rules.dart';

part 'campus_dialogue_settlement.dart';

part 'campus_dialogue_choice_rules.dart';
part 'campus_dialogue_if_selection.dart';
part 'campus_dialogue_scene_content.dart';

typedef CampusStoryEffect = void Function(
    CampusRun run, double spark, CampusSparkContext? sparkContext);

DialogueScene resolvePostAnimationDialogue(
  CampusRun run,
  String actionId, {
  String? sceneSource,
  bool suppressStoryMilestone = false,
  bool includeMilestones = true,
  bool allowApproved = false,
  void Function(CampusStoryEffect effect)? onStoryEffect,
}) {
  // Canonical action IDs select their own authored scene when no scene was
  // specified. An explicit unknown scene must still fail, not be substituted.
  final source = sceneSource ??
      switch (actionId) {
        'class' => 'gcc',
        'research' => 'lab',
        'social' => 'peerMeal',
        'meal' => 'noodlePickup',
        'club' => 'expo',
        'work' => 'fair',
        'life' => 'baySunset',
        _ => actionId,
      };

  if (source.startsWith('network_milestone:')) {
    final explicitMilestone = CampusMilestoneCopyCatalog.parseSceneId(source);
    if (explicitMilestone == null) {
      throw StateError('Invalid milestone scene source "$source".');
    }
    if (suppressStoryMilestone || !includeMilestones) {
      throw StateError(
        'Milestone scene "$source" requires includeMilestones without suppression.',
      );
    }
    final pendingLevels =
        run.socialNetwork[explicitMilestone.nodeId]?.pendingMilestoneLevels;
    if (pendingLevels == null ||
        !pendingLevels.contains(explicitMilestone.level)) {
      throw StateError(
        'Milestone scene "$source" is not pending for '
        '${explicitMilestone.nodeId} at Lv.${explicitMilestone.level}.',
      );
    }
    if (onStoryEffect != null) {
      onStoryEffect((draft, _, __) {
        draft.socialNetwork[explicitMilestone.nodeId]
            ?.pendingMilestoneLevels
            .remove(explicitMilestone.level);
      });
    } else {
      pendingLevels.remove(explicitMilestone.level);
    }
    return _milestoneScene(
      run,
      explicitMilestone.nodeId,
      explicitMilestone.level,
    );
  }

  if (source.startsWith('approved:')) {
    final approvedEvent =
        selectApprovedCampusEvent(run, actionId, sceneSource: source);
    if (approvedEvent == null) {
      throw StateError('Unknown or unavailable approved scene "$source".');
    }
    return approvedEvent.dialogueFor(run);
  }

  if (source == 'peerInvite') {
    final base = _regularScene(run, 'peerInvite');
    return DialogueScene(
      sceneId: base.sceneId,
      speakerNameZh: base.speakerNameZh.replaceAll('{name}', '新朋友'),
      speakerNameEn: base.speakerNameEn.replaceAll('{name}', 'New friend'),
      expressionTag: base.expressionTag,
      linesZh: base.linesZh
          .map((line) => line.replaceAll('{name}', '新朋友'))
          .toList(growable: false),
      linesEn: base.linesEn
          .map((line) => line.replaceAll('{name}', 'New friend'))
          .toList(growable: false),
      choices: base.choices,
      contactId: base.contactId,
      visualVariant: base.visualVariant,
    );
  }

  if (source.startsWith('peerInvite:')) {
    final slotId = source.substring('peerInvite:'.length);
    final base = _regularScene(run, 'peerInvite');
    final name = run.classmateName(slotId);
    return base.withContact(slotId, name.$1, name.$2);
  }

  if (source.startsWith('if_route:')) {
    final (:routeId, :stage) = parseIfRouteSceneSource(source);
    final route = campusIfRoutesById[routeId]!;
    if (campusNextIfStage(run, routeId) != stage) {
      throw StateError('IF route scene "$source" is no longer available.');
    }
    return switch (stage) {
      3 => route.stage3SceneFor(run, showHintTag: run.endingHintsEnabled),
      2 => route.stage2SceneFor(run),
      1 => route.stage1SceneFor(run),
      _ => throw StateError('Invalid IF stage "$stage" for "$source".'),
    };
  }

  final milestone = suppressStoryMilestone || !includeMilestones
      ? null
      : takeCampusNetworkMilestone(run,
          actionId: actionId, consume: onStoryEffect == null);
  if (milestone != null) {
    onStoryEffect?.call((draft, _, __) {
      draft.socialNetwork[milestone.nodeId]
          ?.pendingMilestoneLevels.remove(milestone.level);
    });
    return _milestoneScene(run, milestone.nodeId, milestone.level);
  }

  DialogueScene? approvedScene() {
    if (!allowApproved) return null;
    final event =
        selectApprovedCampusEvent(run, actionId, sceneSource: sceneSource);
    final scene = event?.dialogueFor(run);
    return scene != null &&
            scene.choices.any((choice) => choiceMeetsStatRequirements(run, choice))
        ? scene
        : null;
  }

  return _ensureMetSocialPeerScene(
    run,
    actionId,
    source,
    approvedScene() ?? _regularScene(run, source),
  );
}

DialogueScene _ensureMetSocialPeerScene(
  CampusRun run,
  String actionId,
  String source,
  DialogueScene scene,
) {
  if (actionId != 'social' || source != 'peerMeal') return scene;
  if (scene.isSpecialStoryScene ||
      campusEventRegistry.byId.containsKey(scene.sceneId)) {
    return scene;
  }
  final existingId = scene.contactId;
  if (existingId != null &&
      existingId.isNotEmpty &&
      !isCampusSceneOnlyActorKey(existingId)) {
    if (existingId.startsWith('professor:')) return scene;
    final normalized = campusRelationshipContactId(run, existingId);
    if (normalized == run.activeRoommateId || normalized == 'roommate' || (normalized != null && run.hasMetClassmate(normalized))) {
      return scene;
    }
  }
  if (existingId != null && isCampusSceneOnlyActorKey(existingId)) return scene;
  final pickedId = campusPickMetClassmateId(run, scene.sceneId);
  final name = run.classmateName(pickedId);
  return scene.withContact(
    pickedId,
    name.$1,
    name.$2,
    isWoman: run.contactIsWoman(pickedId),
  );
}

int _stableChoiceSeed(CampusRun run, String choiceId) {
  var choiceCode = 23;
  for (final unit in choiceId.codeUnits) {
    choiceCode = (choiceCode * 41 + unit) & 0x7fffffff;
  }
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  return (run.seed * 100003 +
          run.totalWeekPlayed * 1009 +
          slot * 97 +
          choiceCode) &
      0x7fffffff;
}

void _applyContactDelta(
  CampusRun run,
  String nodeId,
  String actionId,
  int points,
) {
  if (run.crushIds.contains(nodeId) ||
      CampusClassmateRoster.crushSlots.contains(nodeId)) {
    recordCampusCrushInteraction(run, nodeId, actionId, points);
    return;
  }
  final previousLevel = run.socialNetwork[nodeId]?.level ?? 0;
  final target = recordCampusContactInteraction(
    run.socialNetwork, nodeId, actionId, points,
  );
  scheduleCampusNetworkReferral(run, nodeId, previousLevel, target.level);
}

void _applyIfReward(CampusRun run, CampusIfRoute route, int stage,
    [double sparkMultiplier = 1, CampusSparkContext? sparkContext]) {
  final reward = route.stageRewards[stage];
  if (reward == null) {
    CampusFallbackPolicy.failMissingConfig(
      'dialogue.ifReward',
      'Missing IF stage reward for route="${route.id}" stage=$stage',
    );
  }
  for (final entry in reward.entries) {
    final gain = CampusSparkEngine.boostPositiveReward(
        run, entry.key, entry.value, sparkMultiplier, sparkContext: sparkContext);
    _addStat(run, entry.key, gain);
  }
}

void _addStat(CampusRun run, String stat, int delta) {
  switch (stat) {
    case 'academic':
      run.academic = max(0, run.academic + delta);
      break;
    case 'tech':
      run.tech = max(0, run.tech + delta);
      break;
    case 'social':
      run.social = max(0, run.social + delta);
      break;
    case 'energy':
      if (delta > 0) {
        final energyCap = CampusActionRules.energyMaxForRun(run);
        run.energy = max(run.energy, min(energyCap, run.energy + delta));
      } else {
        run.energy = max(0, run.energy + delta);
      }
      break;
    case 'money':
      CampusActionRules.applyMoneyDelta(
        run,
        delta,
        countAsEarned: delta > 0,
      );
      break;
    default:
      CampusFallbackPolicy.failMissingConfig(
        'dialogue.addStat',
        'Unknown dialogue stat "$stat"',
      );
  }
}

String? _routeIdFromChoice(String choiceId) {
  final separator = choiceId.lastIndexOf(':');
  return separator < 0 ? null : choiceId.substring(separator + 1);
}
