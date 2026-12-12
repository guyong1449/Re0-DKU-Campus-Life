import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_fallback_policy.dart';
import '../../domain/engine/campus_if_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_ending_export.dart';
import 'campus_event_scene.dart';
import 'scene_registry/ending_specs.dart';

// Review tooling can read the authored venue without a second source table.
final campusEndingSceneSources = Map<String, String>.unmodifiable({
  for (final entry in campusEndingSpecs.entries)
    entry.key.substring('ending:'.length): entry.value.setting.name,
});

/// Resolves the exact scene key for an ending, including sub-branch variants
/// for multi-branch IF routes so live views and exported PNGs stay in sync.
String campusEndingSceneKeyFor(String endingId, CampusRun run) {
  final routeId = switch (endingId) {
    'if_sloth' => 'sloth',
    'if_vainglory' => 'vainglory',
    'galaxy_railway' => 'galaxy_railway',
    'wanderer' => 'wanderer',
    _ => null,
  };
  if (routeId != null) {
    final variant = campusResolveIfVariant(run, routeId);
    if (variant != null) {
      final variantKey = 'ending:$endingId:$variant';
      if (campusEndingVariantSpecs.containsKey(variantKey)) {
        return variantKey;
      }
    }
  }
  return 'ending:$endingId';
}

class CampusEndingScene extends StatefulWidget {
  const CampusEndingScene({
    super.key,
    required this.endingId,
    required this.run,
    required this.appearance,
    this.play = false,
  });

  final String endingId;
  final CampusRun run;
  final CampusAppearance appearance;
  final bool play;

  @override
  State<CampusEndingScene> createState() => _CampusEndingSceneState();
}

class _CampusEndingSceneState extends State<CampusEndingScene> {
  String? _selectedPartner;
  String get endingId => widget.endingId;
  CampusRun get run => widget.run;
  CampusAppearance get appearance => widget.appearance;

  @override
  Widget build(BuildContext context) {
    final sceneKey = campusEndingSceneKeyFor(endingId, run);
    final spec =
        campusEndingVariantSpecs[sceneKey] ?? campusEndingSpecs['ending:$endingId'];
    if (spec == null) {
      throw StateError('No registered scene for ending "$endingId"');
    }
    final task = CampusTask(
      sceneKey,
      ('', ''),
      ('', ''),
      'life',
      0,
      0,
    );
    final partners = endingId == 'meeting_you' ? run.romancePartnerIds : const <String>[];
    final partnerId = endingId == 'meeting_you'
        ? (partners.contains(_selectedPartner)
            ? _selectedPartner
            : partners.firstOrNull ??
                run.crushIds.firstOrNull ??
                run.activeCrushId)
        : spec.visualContactId;
    if (!spec.isSolo && partnerId == null) {
      CampusFallbackPolicy.failMissingConfig(
        'ending_scene',
        'No resolved partner for non-solo ending "$endingId".',
      );
    }
    final npc = partnerId == null ? null : campusPersonStyle(run, partnerId);
    final exporting = CampusExportScope.isExporting(context);
    final scene = ClipRRect(
      key: ValueKey('ending-scene-$endingId'),
      borderRadius: BorderRadius.circular(9),
      child: widget.play
          ? AspectRatio(
              aspectRatio: 300 / 128,
              child: CampusLiveEventViewport(
                key: ValueKey((sceneKey, partnerId)),
                task: task,
                spec: spec,
                appearance: appearance,
                npc: npc,
                solo: spec.isSolo,
                requirePairedCast: true,
                motion: CampusEntrance.meetAcross, playOnce: true, active: !exporting,
              ),
            )
          : CampusSceneStill(
              key: ValueKey((sceneKey, partnerId)),
              task: task,
              run: run,
              appearance: appearance,
              npc: npc,
              spec: spec,
            ),
    );
    if (partners.length < 2 || exporting) return scene;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final id in partners)
              CampusChoiceChip(
                key: ValueKey('ending-partner-$id'),
                label: context.choose(run.classmateName(id).$1, run.classmateName(id).$2),
                selected: partnerId == id,
                onSelected: (_) => setState(() => _selectedPartner = id),
              ),
          ],
        ),
        const SizedBox(height: 8),
        scene,
      ],
    );
  }
}
