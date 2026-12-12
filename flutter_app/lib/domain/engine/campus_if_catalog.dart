import 'dart:convert';

import 'campus_metadata.g.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_activity_tab_map.dart';
import 'campus_balance_config.dart';
import 'campus_fallback_policy.dart';
import 'campus_shop_engine.dart' show CampusShopEngine;
import 'campus_social.dart';

part 'campus_if_scene_copy.dart';
part 'campus_if_route_conditions.dart';
part 'campus_if_route_definitions.dart';


class CampusIfRoute {
  const CampusIfRoute({
    required this.id,
    required this.displayNameZh,
    required this.actionId,
    required this.activityTab,
    this.stageActivityTabs = const {},
    this.variantActivityTabs = const {},
    required this.counterKey,
    required this.stage1Condition,
    required this.stageRewards,
    String? endingId,
    this.lowEnergyBoostEligible = false,
  }) : endingId = endingId ?? 'if_$id';

  final String id;
  final String endingId;
  final bool lowEnergyBoostEligible;
  final String displayNameZh;
  final String actionId;
  final String activityTab;
  final Map<int, String> stageActivityTabs;
  final Map<String, String> variantActivityTabs;
  final String counterKey;
  final bool Function(CampusRun run) stage1Condition;
  final Map<int, Map<String, int>> stageRewards;

  CampusIfStoryCopy get story => campusIfStoryCopies[id]!;

  String activityTabFor(CampusRun run, int stage) =>
      variantActivityTabs[variantKeyFor(run)] ??
      stageActivityTabs[stage] ??
      activityTab;

  String? variantKeyFor(CampusRun? run) {
    final resolved = campusResolveIfVariant(run, id);
    return switch (id) {
      'vainglory' => resolved == 'vainglory_data' ? 'vainglory_data' : null,
      'sloth' =>
        resolved == 'sloth_game' || resolved == 'sloth_stream' ? resolved : null,
      'galaxy_railway' => resolved == 'galaxy_stream' ? 'galaxy_stream' : null,
      'wanderer' => resolved == 'wanderer_light' ? 'wanderer_light' : null,
      _ => null,
    };
  }
  CampusIfActionCopy get actionCopy => _ifActionCopies[id]!;

  String _resolveZh(CampusRun? run, String value) =>
      run == null ? value : resolveCampusStoryNames(run, value, chinese: true);

  String _resolveEn(CampusRun? run, String value) =>
      run == null ? value : resolveCampusStoryNames(run, value);

  DialogueScene get stage1Scene => stage1SceneFor(null);

  DialogueScene stage1SceneFor(CampusRun? run) {
    final variant = variantKeyFor(run);
    final copy = _variantStageCopy(variant);
    return _stageScene(
      1,
      variant,
      _resolveZh(run, copy.stage1Zh),
      _resolveEn(run, copy.stage1En),
      [
        DialogueChoice(
          choiceId: 'if_stage1_hook:$id',
          labelZh: _resolveZh(run, copy.hookZh),
          labelEn: _resolveEn(run, copy.hookEn),
          advanceIfRouteId: id,
          isIfHook: true,
          resultTextZh: _resolveZh(run, copy.hookResultZh),
          resultTextEn: _resolveEn(run, copy.hookResultEn),
        ),
        DialogueChoice(
          choiceId: 'if_stage1_skip:$id',
          labelZh: _resolveZh(run, copy.skipZh),
          labelEn: _resolveEn(run, copy.skipEn),
          fixedEffects: true,
          statDeltas: const {'energy': 2},
          resultTextZh: _resolveZh(run, copy.skipResultZh),
          resultTextEn: _resolveEn(run, copy.skipResultEn),
        ),
      ],
    );
  }

  DialogueScene get stage2Scene => stage2SceneFor(null);

  DialogueScene stage2SceneFor(CampusRun? run) {
    final variant = variantKeyFor(run);
    final copy = _variantStageCopy(variant);
    return _stageScene(
      2,
      variant,
      _resolveZh(run, copy.stage2Zh),
      _resolveEn(run, copy.stage2En),
      [
        DialogueChoice(
          choiceId: 'if_stage2_follow:$id',
          labelZh: _resolveZh(run, copy.followZh),
          labelEn: _resolveEn(run, copy.followEn),
          resultTextZh: _resolveZh(run, copy.followResultZh),
          resultTextEn: _resolveEn(run, copy.followResultEn),
        ),
        DialogueChoice(
          choiceId: 'if_stage2_hesitate:$id',
          labelZh: _resolveZh(run, copy.hesitateZh),
          labelEn: _resolveEn(run, copy.hesitateEn),
          resultTextZh: _resolveZh(run, copy.hesitateResultZh),
          resultTextEn: _resolveEn(run, copy.hesitateResultEn),
        ),
      ],
    );
  }

  DialogueScene get stage3Scene => stage3SceneFor(null);

  DialogueScene stage3SceneFor(CampusRun? run, {bool showHintTag = true}) {
    final variant = variantKeyFor(run);
    final copy = _variantStageCopy(variant);
    return DialogueScene(
      sceneId: 'if_${id}_stage3',
      visualVariant: variant,
      speakerNameZh: _requireIfSceneTitleZh(id, variant),
      speakerNameEn: _requireIfSceneTitleEn(id, variant),
      expressionTag: _ifMoodForRoute(id),
      linesZh: [
        _resolveZh(run, copy.stage3Zh),
        if (copy.promptZh.trim().isNotEmpty) _resolveZh(run, copy.promptZh),
      ],
      linesEn: [
        _resolveEn(run, copy.stage3En),
        if (copy.promptEn.trim().isNotEmpty) _resolveEn(run, copy.promptEn),
      ],
      choices: [
        DialogueChoice(
          choiceId: 'if_stage3_enter:$id',
          labelZh: _resolveZh(run, copy.enterZh),
          labelEn: _resolveEn(run, copy.enterEn),
          advanceIfRouteId: id,
          isIfHook: true,
          resultTextZh: _resolveZh(run, copy.enterResultZh),
          resultTextEn: _resolveEn(run, copy.enterResultEn),
        ),
        DialogueChoice(
          choiceId: 'if_stage3_decline:$id',
          labelZh: _resolveZh(run, copy.declineZh),
          labelEn: _resolveEn(run, copy.declineEn),
          advanceIfRouteId: id,
          resultTextZh: _resolveZh(run, copy.declineResultZh),
          resultTextEn: _resolveEn(run, copy.declineResultEn),
        ),
      ],
    );
  }

  ({
    String stage1Zh,
    String stage1En,
    String stage2Zh,
    String stage2En,
    String stage3Zh,
    String stage3En,
    String promptZh,
    String promptEn,
    String hookZh,
    String hookEn,
    String hookResultZh,
    String hookResultEn,
    String skipZh,
    String skipEn,
    String skipResultZh,
    String skipResultEn,
    String followZh,
    String followEn,
    String followResultZh,
    String followResultEn,
    String hesitateZh,
    String hesitateEn,
    String hesitateResultZh,
    String hesitateResultEn,
    String enterZh,
    String enterEn,
    String declineZh,
    String declineEn,
    String enterResultZh,
    String enterResultEn,
    String declineResultZh,
    String declineResultEn,
  }) _variantStageCopy(String? variantKey) {
    final variant = variantKey == null
        ? null
        : (_ifCopyData['stageVariants'] as Map<String, dynamic>)[variantKey]
            as Map<String, dynamic>? ??
            CampusFallbackPolicy.failMissingConfig(
              'if.stageVariant',
              'Missing IF stage variant "$variantKey" for route="$id"',
            );
    String authored(String key, String common) =>
        variant == null
            ? common
            : (variant[key] as String?) ??
                CampusFallbackPolicy.failMissingConfig(
                  'if.stageVariant',
                  'Missing key "$key" for IF stage variant "$variantKey" (route="$id")',
                );

    final stage1Zh = authored('stage1Zh', story.stage1Zh);
    final stage1En = authored('stage1En', story.stage1En);
    final stage2Zh = authored('stage2Zh', story.stage2Zh);
    final stage2En = authored('stage2En', story.stage2En);
    final stage3Zh = authored('stage3Zh', story.stage3Zh);
    final stage3En = authored('stage3En', story.stage3En);
    final promptZh = authored('promptZh', story.promptZh);
    final promptEn = authored('promptEn', story.promptEn);
    final hookZh = authored('hookZh', actionCopy.hookZh);
    final hookEn = authored('hookEn', actionCopy.hookEn);
    final hookResultZh = authored('hookResultZh', actionCopy.hookResultZh);
    final hookResultEn = authored('hookResultEn', actionCopy.hookResultEn);
    final skipZh = authored('skipZh', actionCopy.skipZh);
    final skipEn = authored('skipEn', actionCopy.skipEn);
    final skipResultZh = authored('skipResultZh', actionCopy.skipResultZh);
    final skipResultEn = authored('skipResultEn', actionCopy.skipResultEn);
    final followZh = authored('followZh', actionCopy.followZh);
    final followEn = authored('followEn', actionCopy.followEn);
    final followResultZh = authored('followResultZh', actionCopy.followResultZh);
    final followResultEn = authored('followResultEn', actionCopy.followResultEn);
    final hesitateZh = authored('hesitateZh', actionCopy.hesitateZh);
    final hesitateEn = authored('hesitateEn', actionCopy.hesitateEn);
    final hesitateResultZh =
        authored('hesitateResultZh', actionCopy.hesitateResultZh);
    final hesitateResultEn =
        authored('hesitateResultEn', actionCopy.hesitateResultEn);
    final enterZh = authored('enterZh', story.enterZh);
    final enterEn = authored('enterEn', story.enterEn);
    final declineZh = authored('declineZh', story.declineZh);
    final declineEn = authored('declineEn', story.declineEn);
    final enterResultZh = authored('enterResultZh', story.enterResultZh);
    final enterResultEn = authored('enterResultEn', story.enterResultEn);
    final declineResultZh = authored('declineResultZh', story.declineResultZh);
    final declineResultEn = authored('declineResultEn', story.declineResultEn);

    return (
      stage1Zh: stage1Zh,
      stage1En: stage1En,
      stage2Zh: stage2Zh,
      stage2En: stage2En,
      stage3Zh: stage3Zh,
      stage3En: stage3En,
      promptZh: promptZh,
      promptEn: promptEn,
      hookZh: hookZh,
      hookEn: hookEn,
      hookResultZh: hookResultZh,
      hookResultEn: hookResultEn,
      skipZh: skipZh,
      skipEn: skipEn,
      skipResultZh: skipResultZh,
      skipResultEn: skipResultEn,
      followZh: followZh,
      followEn: followEn,
      followResultZh: followResultZh,
      followResultEn: followResultEn,
      hesitateZh: hesitateZh,
      hesitateEn: hesitateEn,
      hesitateResultZh: hesitateResultZh,
      hesitateResultEn: hesitateResultEn,
      enterZh: enterZh,
      enterEn: enterEn,
      declineZh: declineZh,
      declineEn: declineEn,
      enterResultZh: enterResultZh,
      enterResultEn: enterResultEn,
      declineResultZh: declineResultZh,
      declineResultEn: declineResultEn,
    );
  }

  DialogueScene _stageScene(
    int stage,
    String? variant,
    String lineZh,
    String lineEn,
    List<DialogueChoice> choices,
  ) {
    return DialogueScene(
      sceneId: 'if_${id}_stage$stage',
      visualVariant: variant,
      speakerNameZh: _requireIfSceneTitleZh(id, variant),
      speakerNameEn: _requireIfSceneTitleEn(id, variant),
      expressionTag: _ifMoodForRoute(id),
      linesZh: [lineZh],
      linesEn: [lineEn],
      choices: choices,
    );
  }
}

/// Parses and validates an explicit `if_route:<routeId>:<stage>` scene source.
({String routeId, int stage}) parseIfRouteSceneSource(String sceneSource) {
  final parts = sceneSource.split(':');
  if (parts.length != 3 || parts[0] != 'if_route') {
    throw StateError('Invalid IF route scene source "$sceneSource".');
  }
  final routeId = parts[1];
  final stage = int.tryParse(parts[2]);
  if (!campusIfRoutesById.containsKey(routeId) ||
      stage == null ||
      stage < 1 ||
      stage > CampusIfRouteBalance.maxStage) {
    throw StateError('Unknown IF route scene source "$sceneSource".');
  }
  return (routeId: routeId, stage: stage);
}

String campusIfActivityTabFor(CampusRun run, String sceneSource) {
  final (:routeId, :stage) = parseIfRouteSceneSource(sceneSource);
  return campusIfRoutesById[routeId]!.activityTabFor(run, stage);
}
