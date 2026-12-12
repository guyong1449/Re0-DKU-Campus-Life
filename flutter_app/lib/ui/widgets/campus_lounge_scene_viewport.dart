import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart' show CampusTask;
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../theme.dart';
import 'campus_event_scene.dart'
    show
        CampusLiveEventViewport,
        CampusNpcStyle,
        CampusSceneBackdrop,
        CampusSpriteExpression;
import 'campus_lounge_catalog.dart';

/// Composes the selected setting and a performance in one uncropped stage.
class CampusLoungeSceneViewport extends StatelessWidget {
  const CampusLoungeSceneViewport({
    super.key,
    required this.plan,
    required this.run,
    required this.appearance,
    this.npc,
    this.active = true,
    this.playerFace,
    this.partnerFace,
  });

  final CampusLoungeScenePlan plan;
  final CampusRun run;
  final CampusAppearance appearance;
  final CampusNpcStyle? npc;
  final bool active;
  final CampusSpriteExpression? playerFace;
  final CampusSpriteExpression? partnerFace;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: surfaceCardMuted,
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 300,
            height: 128,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (plan.composeBackdrop)
                  RepaintBoundary(
                      child: CampusSceneBackdrop(spec: plan.backdrop)),
                CampusLiveEventViewport(
                  key: ValueKey(
                      (plan.visualKey, plan.performance, npc, appearance.look)),
                  task: CampusTask(
                    plan.visualKey,
                    ('Scene', '场景'),
                    ('', ''),
                    'academic',
                    0,
                    0,
                  ),
                  appearance: appearance,
                  npc: npc,
                  solo: npc == null,
                  spec: plan.performance,
                  run: run,
                  active: active,
                  previewLayers: (
                    backdropSetting: plan.backdrop.setting,
                    foregroundOnly: plan.composeBackdrop,
                    playerFace: playerFace,
                    partnerFace: partnerFace,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
