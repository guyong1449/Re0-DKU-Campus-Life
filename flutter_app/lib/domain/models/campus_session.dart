import 'campus_run.dart';
import 'game.dart' show Json;

enum SessionFocus { coursework, project, campus }

enum SessionActivity { study, project, club, rest }

enum SessionOpportunity {
  adjustCourses,
  lunchWithTa,
  lateLab,
  clubCover,
  showcase,
  studyTogether,
}

enum SessionDeadline { addDrop, firstAssignment, milestone, lastClass }

enum SessionPhase { planning, review, readingDay, finished }

enum SessionReadingChoice { revise, rest }

typedef SessionChange = ({
  int preparation,
  int project,
  int support,
  int energy,
});

class SessionWeekResult {
  SessionWeekResult({
    required List<SessionActivity> activities,
    required this.opportunity,
    required this.change,
    this.mealId,
  }) : activities = List.unmodifiable(activities);

  final List<SessionActivity> activities;
  final SessionOpportunity? opportunity;
  final String? mealId;
  final SessionChange change;

  factory SessionWeekResult.fromJson(Json json) => SessionWeekResult(
        activities: [
          for (final name in json['activities'] as List)
            SessionActivity.values.byName(name as String),
        ],
        opportunity: json['opportunity'] == null
            ? null
            : SessionOpportunity.values.byName(json['opportunity'] as String),
        mealId: json['mealId'] as String?,
        change: (
          preparation: json['preparation'] as int,
          project: json['project'] as int,
          support: json['support'] as int,
          energy: json['energy'] as int,
        ),
      );

  Json toJson() => {
        'activities': activities.map((activity) => activity.name).toList(),
        'opportunity': opportunity?.name,
        if (mealId != null) 'mealId': mealId,
        'preparation': change.preparation,
        'project': change.project,
        'support': change.support,
        'energy': change.energy,
      };
}

class CampusSession {
  CampusSession({
    required this.id,
    required this.seed,
    required this.focus,
  });

  static const weeks = 7;
  static const timeSlots = 3;
  static const minAllocation = 2;

  final int id;
  final int seed;
  SessionFocus focus;
  SessionPhase phase = SessionPhase.planning;
  int week = 1;
  int? shortenedWeek;
  int preparation = 0;
  int project = 0;
  int support = 0;
  int energy = CampusRun.maxEnergy;
  bool assignmentSubmitted = false;
  bool milestoneMet = false;
  bool showcased = false;
  bool studiedTogether = false;
  SessionWeekResult? lastResult;
  SessionReadingChoice? readingChoice;
  int? finalsMark;

  int get weekBudget => shortenedWeek == week ? timeSlots - 1 : timeSlots;

  bool get goalMet => switch (focus) {
        SessionFocus.coursework => (finalsMark ?? 0) >= 78,
        SessionFocus.project => milestoneMet && showcased,
        SessionFocus.campus => support >= 8 && studiedTogether,
      };

  factory CampusSession.fromJson(Json json) => CampusSession(
        id: json['id'] as int,
        seed: json['seed'] as int,
        focus: SessionFocus.values.byName(json['focus'] as String),
      )
        ..phase = SessionPhase.values.byName(json['phase'] as String)
        ..week = json['week'] as int
        ..shortenedWeek = json['shortenedWeek'] as int?
        ..preparation = json['preparation'] as int
        ..project = json['project'] as int
        ..support = json['support'] as int
        ..energy = json['energy'] as int
        ..assignmentSubmitted = json['assignmentSubmitted'] as bool
        ..milestoneMet = json['milestoneMet'] as bool
        ..showcased = json['showcased'] as bool
        ..studiedTogether = json['studiedTogether'] as bool
        ..lastResult = json['lastResult'] == null
            ? null
            : SessionWeekResult.fromJson(json['lastResult'] as Json)
        ..readingChoice = json['readingChoice'] == null
            ? null
            : SessionReadingChoice.values
                .byName(json['readingChoice'] as String)
        ..finalsMark = json['finalsMark'] as int?;

  Json toJson() => {
        'id': id,
        'seed': seed,
        'focus': focus.name,
        'phase': phase.name,
        'week': week,
        if (shortenedWeek != null) 'shortenedWeek': shortenedWeek,
        'preparation': preparation,
        'project': project,
        'support': support,
        'energy': energy,
        'assignmentSubmitted': assignmentSubmitted,
        'milestoneMet': milestoneMet,
        'showcased': showcased,
        'studiedTogether': studiedTogether,
        'lastResult': lastResult?.toJson(),
        'readingChoice': readingChoice?.name,
        'finalsMark': finalsMark,
      };
}
