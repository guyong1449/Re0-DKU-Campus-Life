import '../models/campus_run.dart';
import 'campus_catalog.dart' show campusLabMember;
import 'campus_requirements.dart' show campusHasProject;

/// Causal progression stages for the campus research system.
enum CampusResearchStage {
  /// Neither independent project work nor professor-mentored lab work started.
  unstarted,

  /// Player has run independent experiments/projects without joining a lab.
  independentOnly,

  /// Player has emailed/joined a professor's lab, but has not yet completed
  /// prerequisite project/experiment work for papers/posters/conferences.
  labJoined,

  /// Player has joined a professor's lab AND completed prerequisite
  /// project/experiment work; posters, conferences, talks, and paper chain
  /// are unlocked.
  projectReady,
}

/// Logical track classification for scheduled research events.
enum CampusResearchEventTrack {
  /// Independent project showcase; requires at least 1 project/experiment.
  independent,

  /// Professor-mentored lab activity; requires joining a professor's lab.
  professorLab,

  /// Professor-mentored research outputs (poster, conference, talk); requires
  /// both lab membership and completed project/experiment work.
  professorOutput,

  /// Sequential paper submission pipeline; requires both lab membership and
  /// completed project/experiment work.
  paperChain,
}

/// Single source of truth for research progression across domain rules and UI.
class CampusResearchState {
  const CampusResearchState._({
    required this.hasProfessorResearch,
    required this.researchActionCount,
    required this.hasAnyProjectWork,
    required this.hasCompletedProjectWork,
  });

  factory CampusResearchState.of(CampusRun run) {
    final count = run.counters.researchActionCount;
    final hasProfessorResearch = campusLabMember(run) ||
        run.researchMentorKeys.isNotEmpty ||
        run.hasResearchMentor;
    final hasProjectRecord = campusHasProject(run);
    final hasAnyProjectWork = count >= 1 ||
        run.memories.contains('roguelike:research') ||
        run.memories.contains('lab:baseline') ||
        hasProjectRecord;
    final hasCompletedProjectWork = count >= 2 ||
        run.memories.contains('lab:baseline') ||
        run.memories.contains('lab:compared') ||
        hasProjectRecord;
    return CampusResearchState._(
      hasProfessorResearch: hasProfessorResearch,
      researchActionCount: count,
      hasAnyProjectWork: hasAnyProjectWork,
      hasCompletedProjectWork: hasCompletedProjectWork,
    );
  }

  static const Set<String> professorOutputEventIds = {
    'acad:srsPoster',
    'acad:ballroomConference',
    'acad:cctTheaterTalk',
  };

  static const Set<String> paperChainEventIds = {
    'acad:paperDraft',
    'acad:paperSubmit',
    'acad:paperReply',
    'acad:paperDecision',
  };

  final bool hasProfessorResearch;
  final int researchActionCount;
  final bool hasAnyProjectWork;
  final bool hasCompletedProjectWork;

  /// True once the player has either joined a lab or done real project work.
  bool get hasAnyResearchWork => hasProfessorResearch || hasAnyProjectWork;

  /// True when professor-mentored paper submission stages can advance.
  bool get canAdvancePaperChain =>
      hasProfessorResearch && hasCompletedProjectWork;

  /// True when the professor picker button is allowed on mentored research cards.
  bool get canPickProfessorForResearch => hasProfessorResearch;

  CampusResearchStage get stage {
    if (hasProfessorResearch) {
      return hasCompletedProjectWork
          ? CampusResearchStage.projectReady
          : CampusResearchStage.labJoined;
    }
    return hasAnyProjectWork
        ? CampusResearchStage.independentOnly
        : CampusResearchStage.unstarted;
  }

  static CampusResearchEventTrack? trackForScheduledEvent(String eventId) {
    if (eventId == 'workshop:research') {
      return CampusResearchEventTrack.professorLab;
    }
    if (professorOutputEventIds.contains(eventId)) {
      return CampusResearchEventTrack.professorOutput;
    }
    if (paperChainEventIds.contains(eventId)) {
      return CampusResearchEventTrack.paperChain;
    }
    if (eventId == 'acad:makerShow') {
      return CampusResearchEventTrack.independent;
    }
    return null;
  }

  /// Causal gate for both weekly rotation and fixed-week scheduled milestones.
  bool isScheduledEventUnlocked(String eventId) =>
      switch (trackForScheduledEvent(eventId)) {
        CampusResearchEventTrack.professorLab => hasProfessorResearch,
        CampusResearchEventTrack.professorOutput =>
          hasProfessorResearch && hasCompletedProjectWork,
        CampusResearchEventTrack.paperChain =>
          hasProfessorResearch && hasCompletedProjectWork,
        CampusResearchEventTrack.independent => hasAnyProjectWork,
        null => true,
      };

  /// Only ordinary professor-mentored research cards show the professor picker.
  bool isProfessorMentoredResearchCard({
    required String actionId,
    required bool isOrdinary,
    required String? eventId,
    required String sceneSource,
  }) =>
      canPickProfessorForResearch &&
      actionId == 'research' &&
      isOrdinary &&
      eventId == null &&
      (sceneSource.isEmpty ||
          sceneSource == 'lab' ||
          sceneSource == 'research');
}
