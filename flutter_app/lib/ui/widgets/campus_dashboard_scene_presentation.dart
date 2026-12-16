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
  CampusEventContact? guest,
});

const _invitedSoloOutings = {
  'outing:gardenWalk',
  'outing:poolSwim',
  'outing:pianoRoom',
};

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
  /// 1. Explicit [CampusSceneSpec.visualContactId] override (including non-solo IF scenes).
  /// 2. Registered story cast (`campusEventRegistry.byId[sceneId].cast`).
  /// 3. Weekly class or enrolled course instructor.
  /// 4. Tracked invited/target contact for non-special, non-solo scenes.
  /// 5. Milestone node contact.
  /// 6. Solo gate, then [campusAuthoredEventContact] with `spec.speaker`.
  CampusEventContact? _activeEventContact(CampusRun activeRun,
      CampusDashboardActiveScene active, CampusSceneSpec spec, String? course) {
    final scene = active.dialogue;
    if (spec.visualContactId case final id?) {
      return campusContactById(activeRun, id, fallbackName: spec.speaker);
    }
    // An invited Q&A uses the selected professor. The standalone lecture
    // retains its authored host.
    if (scene.sceneId == 'acad:guestLecture' &&
        active.targetContactId == scene.contactId &&
        active.targetContactId?.startsWith('professor:') == true) {
      return campusTrackedTargetContact(activeRun, active.targetContactId);
    }
    final cast = campusEventRegistry.byId[scene.sceneId]?.cast;
    if (cast != null) {
      return campusResolveStoryCast(activeRun, scene, cast,
          isSolo: spec.isSolo);
    }
    final courseId = active.weeklyClass?.courseId ?? course;
    if (courseId != null) {
      final instructor = activeRun.instructor(courseId);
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
          _canStageInvitedPartner(active)) {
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
        guest: opening.guest,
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
    final invited = weekly == null
        ? campusTrackedTargetContact(run, active.targetContactId)
        : null;
    final stageInvited = invited != null && _canStageInvitedPartner(active);
    if (stageInvited && spec.isSolo) {
      spec = campusSceneSpecWithPartner(spec, invited.name);
    }
    final contact = stageInvited && _invitedSoloOutings.contains(scene.sceneId)
        ? invited
        : _activeEventContact(run, active, spec, course);
    return (
      visualTask: visualTask,
      spec: spec,
      contact: contact,
      style: _styleFor(contact),
      guest: scene.sceneId == 'outing:galleryTour' ? invited : null,
    );
  }

  bool _canStageInvitedPartner(CampusDashboardActiveScene active) {
    final scene = active.dialogue;
    return !scene.isSpecialStoryScene &&
        (_invitedSoloOutings.contains(scene.sceneId) ||
            !campusEventRegistry.byId.containsKey(scene.sceneId));
  }

  CampusNpcStyle? _styleFor(CampusEventContact? contact) => contact == null
      ? null
      : campusPersonStyle(run, contact.styleKey);

  final _opening = Expando<CampusDashboardEventPresentation>();
  final _branches = Expando<Map<String, CampusDashboardEventPresentation>>();
}
