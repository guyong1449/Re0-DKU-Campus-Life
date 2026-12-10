import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_actor_action_gestures.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart' as painter;
import 'package:dku_amcs_os_simulator/ui/widgets/campus_scene_registry.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_actor_rig.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_scene_spec.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene_registry/ending_specs.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene_registry/if_stage_specs.dart';
import 'package:flutter_test/flutter_test.dart';

CampusTask _sceneTask(String id) => CampusTask(
      id,
      ('Scene $id', '场景 $id'),
      ('Detail', '详情'),
      'social',
      1,
      0,
    );

void main() {
  test('backdrop furniture is separated from built-in foreground surface', () {
    const rearWallOnlySettings = <CampusSetting>[
      CampusSetting.kitchen,
      CampusSetting.dining,
      CampusSetting.cafe,
      CampusSetting.dorm,
      CampusSetting.rainyDorm,
      CampusSetting.parcelDesk,
      CampusSetting.printCorner,
      CampusSetting.library,
      CampusSetting.teamStudy,
      CampusSetting.facultyOffice,
      CampusSetting.computerClass,
      CampusSetting.dormGaming,
      CampusSetting.groupGaming,
    ];

    for (final setting in rearWallOnlySettings) {
      final anchors = setting.stageAnchors;
      expect(anchors.hasBackdropFurniture, isTrue, reason: setting.name);
      expect(anchors.builtInForegroundSurface, isNull, reason: setting.name);
      expect(anchors.allowForegroundTable, isTrue, reason: setting.name);
    }

    expect(
      CampusSetting.kitchen.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.kitchenPrepIsland,
    );
    expect(
      CampusSetting.dining.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.diningWood,
    );
    expect(
      CampusSetting.cafe.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.cafeBistro,
    );
    expect(
      CampusSetting.library.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.studyDesk,
    );
    expect(
      CampusSetting.dormGaming.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.studyDesk,
    );
    expect(
      CampusSetting.lab.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.labBench,
    );
    expect(
      CampusSetting.parcelDesk.stageAnchors.foregroundTableStyle,
      CampusForegroundTableStyle.foldingBooth,
    );

    final arcadeAnchors = CampusSetting.arcade.stageAnchors;
    expect(arcadeAnchors.builtInForegroundSurface, isNotNull);
    expect(
      arcadeAnchors.builtInForegroundSurface!.top,
      inInclusiveRange(114.0, 134.0),
    );
    expect(arcadeAnchors.allowForegroundTable, isFalse);
  });

  test(
    'every non-custom-drawer CampusSceneSpec with requiredForegroundTable has a foreground surface',
    () {
      final specs = <String, CampusSceneSpec>{
        ...campusSceneRegistry,
        ...campusEndingSpecs,
        for (final entry in ifStageSceneSpecs.entries)
          'if_${entry.key.$1}_stage${entry.key.$2}': entry.value,
        for (final entry in ifStageVariantSpecs.entries)
          'if_${entry.key.$1}_stage${entry.key.$2}@${entry.key.$3}': entry.value,
        for (final entry in ifStageChoiceSpecs.entries)
          'if_${entry.key.$1}_stage${entry.key.$2}#${entry.key.$3}': entry.value,
        for (final entry in choiceSceneSpecs.entries)
          '${entry.key.$1}#${entry.key.$2}': entry.value,
      };

      final violations = <String>[];
      for (final entry in specs.entries) {
        final spec = entry.value;
        if (spec.drawer != CampusSceneDrawer.scene &&
            spec.drawer != CampusSceneDrawer.shared) {
          continue;
        }
        if (spec.activity.surfaceRequirement !=
            CampusSurfaceRequirement.requiredForegroundTable) {
          continue;
        }
        final stage = spec.setting.stageAnchors;
        if (stage.builtInForegroundSurface == null &&
            !stage.allowForegroundTable) {
          violations.add(
            'Scene "${entry.key}" (${spec.setting.name} + ${spec.activity.name})',
          );
        }
      }
      expect(
        violations,
        isEmpty,
        reason:
            'Scenes requiring a foreground table lack builtInForegroundSurface '
            'and allowForegroundTable:\n${violations.join('\n')}',
      );
    },
  );

  test(
    'campusSceneTaskGesture never returns CampusHandPose.desk when hasSurface is false and fails fast for requiredForegroundTable',
    () {
      const phases = <double>[0.0, 0.26, 0.55, 0.78];
      for (final action in CampusSceneActivity.values) {
        for (final phase in phases) {
          for (final partner in const [false, true]) {
            if (action.surfaceRequirement ==
                CampusSurfaceRequirement.requiredForegroundTable) {
              expect(
                () => campusSceneTaskGesture(
                  action,
                  phase,
                  partner: partner,
                  hasSurface: false,
                ),
                throwsStateError,
                reason: '${action.name} @ $phase (partner=$partner)',
              );
              // Succeeds cleanly when a foreground surface is present.
              campusSceneTaskGesture(
                action,
                phase,
                partner: partner,
                hasSurface: true,
              );
            } else {
              final pose = campusSceneTaskGesture(
                action,
                phase,
                partner: partner,
                hasSurface: false,
              );
              if (pose != null) {
                expect(
                  pose.front,
                  isNot(CampusHandPose.desk),
                  reason: '${action.name} front @ $phase (partner=$partner)',
                );
                expect(
                  pose.rear,
                  isNot(CampusHandPose.desk),
                  reason: '${action.name} rear @ $phase (partner=$partner)',
                );
              }
            }
          }
        }
      }
    },
  );

  test('key regression scenes satisfy the foreground surface contract', () {
    const expected = <String, ({
      CampusSetting setting,
      CampusSceneActivity activity,
      CampusSurfaceRequirement requirement,
      CampusForegroundTableStyle style,
    })>{
      'newYearTable': (
        setting: CampusSetting.kitchen,
        activity: CampusSceneActivity.dumpling,
        requirement: CampusSurfaceRequirement.requiredForegroundTable,
        style: CampusForegroundTableStyle.kitchenPrepIsland,
      ),
      'thanksKitchen': (
        setting: CampusSetting.kitchen,
        activity: CampusSceneActivity.prep,
        requirement: CampusSurfaceRequirement.requiredForegroundTable,
        style: CampusForegroundTableStyle.kitchenPrepIsland,
      ),
      'dragonBoat': (
        setting: CampusSetting.dining,
        activity: CampusSceneActivity.zongzi,
        requirement: CampusSurfaceRequirement.requiredForegroundTable,
        style: CampusForegroundTableStyle.diningWood,
      ),
      'alumniCoffee': (
        setting: CampusSetting.cafe,
        activity: CampusSceneActivity.drink,
        requirement: CampusSurfaceRequirement.optionalTableOrHandheld,
        style: CampusForegroundTableStyle.cafeBistro,
      ),
      'course:practice': (
        setting: CampusSetting.library,
        activity: CampusSceneActivity.write,
        requirement: CampusSurfaceRequirement.requiredForegroundTable,
        style: CampusForegroundTableStyle.studyDesk,
      ),
      'dormCoop': (
        setting: CampusSetting.dormGaming,
        activity: CampusSceneActivity.arcadePlay,
        requirement: CampusSurfaceRequirement.requiredForegroundTable,
        style: CampusForegroundTableStyle.studyDesk,
      ),
      'parcelKit': (
        setting: CampusSetting.parcelDesk,
        activity: CampusSceneActivity.booth,
        requirement: CampusSurfaceRequirement.requiredForegroundTable,
        style: CampusForegroundTableStyle.foldingBooth,
      ),
    };

    for (final entry in expected.entries) {
      final spec = campusSceneSpec(_sceneTask(entry.key));
      final info = entry.value;
      expect(spec.setting, info.setting, reason: entry.key);
      expect(spec.activity, info.activity, reason: entry.key);
      expect(
        spec.activity.surfaceRequirement,
        info.requirement,
        reason: entry.key,
      );
      final stage = spec.setting.stageAnchors;
      expect(stage.builtInForegroundSurface, isNull, reason: entry.key);
      expect(stage.allowForegroundTable, isTrue, reason: entry.key);
      expect(stage.foregroundTableStyle, info.style, reason: entry.key);
    }
  });
}
