import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog_content.dart' show CampusTask;
import '../../domain/engine/major_catalog.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../campus_dashboard_session.dart';
import 'campus_event_contact.dart';
import 'campus_npc_style.dart';
import 'campus_scene_registry.dart'
    show
        campusOutcomeSceneKeyForChoice,
        campusSceneForDialogue,
        campusSceneSpecWithPartner,
        campusVisualTaskForDialogue,
        campusWeeklyClassSceneSpec;
import 'scene/campus_scene_spec.dart' show CampusSceneSpec, CampusSetting;

typedef CampusDashboardEventPresentation = ({
  CampusTask visualTask,
  CampusSceneSpec spec,
  CampusEventContact? contact,
  CampusNpcStyle? style,
});

class CampusDashboardScenePresentation {
  CampusDashboardScenePresentation({
    required ValueGetter<CampusRun> run,

    required CampusDashboardSceneSession sceneSession,
    required CampusDashboardWeekSession weekSession,
  })  : _getRun = run,

        _sceneSession = sceneSession,
        _weekSession = weekSession;

  final ValueGetter<CampusRun> _getRun;

  final CampusDashboardSceneSession _sceneSession;
  final CampusDashboardWeekSession _weekSession;

  CampusRun get run => _getRun();

  CampusBgmScene musicForPage(bool showingFinale) {
    if (showingFinale) return CampusBgmScene.finale;
    if (_weekSession.showingWeekRecap) return CampusBgmScene.recap;
    final active = _sceneSession.active;
    if (active == null || active.weeklyClass != null) {
      return CampusBgmScene.daily;
    }
    final presentation = eventPresentation(active);
    return CampusBgmScene.forEvent(active.dialogue.sceneId,
        cafeVenue: presentation.visualTask.id != 'campusBreakfast' &&
            presentation.spec.setting == CampusSetting.cafe);
  }

  (CampusTask, String?) _eventSceneTask(CampusDashboardActiveScene active) {
    final task = active.task;
    final scene = active.dialogue;
    final course = active.targetContactId == null &&
            !scene.isSpecialStoryScene &&
            !campusEventRegistry.byId.containsKey(scene.sceneId) &&
            active.actionId == 'class' &&
            task.id == 'gcc'
        ? run.enrolledCourseIds.firstOrNull ??
            majorPack(run.majorId).coreCourseIds.first
        : null;
    final selectedVisualTask = course == null
        ? task
        : CampusTask(
            'classroom:$course', task.title, task.detail, 'academic', 1, 1,
            course: course);
    final sceneTask = active.weeklyClass == null && course == null
        ? campusVisualTaskForDialogue(
            selectedVisualTask,
            scene.sceneId,
            hasInvitedContact: active.targetContactId != null,
          )
        : selectedVisualTask;
    return (sceneTask, course);
  }

  /// Resolves the scene contact in canonical precedence order:
  /// 1. Explicit [CampusSceneSpec.visualContactId] override.
  /// 2. Registered story cast (`campusEventRegistry.byId[sceneId].cast`).
  /// 3. IF-route visual cast.
  /// 4. Weekly class or enrolled course instructor.
  /// 5. Tracked invited/target contact for non-special, non-solo scenes.
  /// 6. Milestone node contact.
  /// 7. Solo gate, then [campusAuthoredEventContact] with `spec.speaker`.
  CampusEventContact? _activeEventContact(CampusRun activeRun,
      CampusDashboardActiveScene active, CampusSceneSpec spec, String? course) {
    final scene = active.dialogue;
    if (spec.visualContactId case final id?) {
      return campusContactById(activeRun, id, fallbackName: spec.speaker);
    }
    final cast = campusEventRegistry.byId[scene.sceneId]?.cast;
    if (cast != null) {
      return campusResolveStoryCast(activeRun, scene, cast,
          isSolo: spec.isSolo);
    }
    if (scene.isIfScene) {
      return spec.isSolo
          ? null
          : campusIfVisualContact(activeRun, scene.sceneId, spec.speaker);
    }
    final instructor = active.weeklyClass?.professor ??
        (course == null ? null : activeRun.instructor(course));
    if (instructor != null) {
      return campusContactById(activeRun, 'professor:${instructor.$2}',
          fallbackName: instructor);
    }
    final targeted = !scene.isSpecialStoryScene && !spec.isSolo
        ? campusTrackedTargetContact(activeRun, active.targetContactId)
        : null;
    if (targeted != null) return targeted;
    if (scene.isMilestoneScene) {
      return campusEventContact(activeRun, scene);
    }
    if (spec.isSolo) return null;
    return campusAuthoredEventContact(activeRun, scene, spec.speaker);
  }

  CampusDashboardEventPresentation eventPresentation(
      CampusDashboardActiveScene active, {String? choiceId}) {
    final opening = _opening[active] ??= _openingPresentation(active);
    final selected = choiceId ?? active.settlement?.choiceId;
    if (selected == null) return opening;
    return (_branches[active] ??= {}).putIfAbsent(selected, () {
      final outcomeKey = active.weeklyClass == null
          ? campusOutcomeSceneKeyForChoice(active.dialogue, selected)
          : null;
      final branchTask = outcomeKey == null
          ? opening.visualTask
          : CampusTask(
              outcomeKey,
              opening.visualTask.title,
              opening.visualTask.detail,
              opening.visualTask.metric,
              opening.visualTask.ap,
              opening.visualTask.points,
              sceneSource: opening.visualTask.sceneSource,
              sceneKey: outcomeKey,
              course: opening.visualTask.course,
              contactBond: opening.visualTask.contactBond,
            );
      var spec = active.weeklyClass != null
          ? campusWeeklyClassSceneSpec(active.weeklyClass!, choiceId: selected)
          : campusSceneForDialogue(opening.visualTask, active.dialogue,
          choiceId: selected);
      if (active.weeklyClass == null &&
          spec.isSolo &&
          !opening.spec.isSolo &&
          opening.contact != null &&
          active.targetContactId != null &&
          !active.dialogue.isSpecialStoryScene &&
          !active.dialogue.isIfScene &&
          !campusEventRegistry.byId.containsKey(active.dialogue.sceneId)) {
        spec = campusSceneSpecWithPartner(spec, opening.contact!.name);
      }
      if (spec == opening.spec && outcomeKey == null) return opening;
      final changedId = spec.visualContactId;
      final changesActor = changedId != null &&
          changedId != opening.spec.visualContactId;
      final contact = spec.isSolo
          ? null
          : changesActor
              ? campusContactById(run, changedId, fallbackName: spec.speaker)
              : opening.contact ??
                  campusAuthoredEventContact(
                      run, active.dialogue, spec.speaker);
      final resolvedStyle = spec.isSolo
          ? null
          : (changesActor || opening.contact == null)
              ? _styleFor(contact)
              : opening.style;
      return (
        visualTask: branchTask,
        spec: spec,
        contact: contact,
        style: resolvedStyle,
      );
    });
  }

  CampusDashboardEventPresentation _openingPresentation(
      CampusDashboardActiveScene active) {
    final (visualTask, course) = _eventSceneTask(active);
    final weekly = active.weeklyClass;
    var spec = weekly == null
        ? campusSceneForDialogue(visualTask, active.dialogue)
        : campusWeeklyClassSceneSpec(weekly);
    final scene = active.dialogue;
    final invited = weekly == null &&
            spec.isSolo &&
            !scene.isSpecialStoryScene &&
            !scene.isIfScene &&
            !campusEventRegistry.byId.containsKey(scene.sceneId)
        ? campusTrackedTargetContact(run, active.targetContactId)
        : null;
    if (invited != null) {
      spec = campusSceneSpecWithPartner(spec, invited.name);
    }
    final contact = _activeEventContact(run, active, spec, course);
    return (visualTask: visualTask, spec: spec, contact: contact,
        style: _styleFor(contact));
  }

  CampusNpcStyle? _styleFor(CampusEventContact? contact) => contact == null
      ? null
      : campusPersonStyle(run, contact.styleKey);

  final _opening = Expando<CampusDashboardEventPresentation>();
  final _branches = Expando<Map<String, CampusDashboardEventPresentation>>();
}
