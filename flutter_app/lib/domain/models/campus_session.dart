import 'campus_run.dart';
import 'game.dart' show Json;

enum SessionActivity { study, project, club, rest }

enum SessionOpportunity {
  adjustCourses,
  lunchWithTa,
  lateLab,
  clubCover,
  showcase,
  studyTogether,
}

enum SessionPhase { planning, review, finished }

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
  });

  static const weeks = 7;
  static const timeSlots = 3;
  static const minAllocation = 2;

  final int id;
  final int seed;
  SessionPhase phase = SessionPhase.planning;
  int week = 1;
  int preparation = 0;
  int project = 0;
  int support = 0;
  int energy = CampusRun.maxEnergy;
  SessionWeekResult? lastResult;

  int get weekBudget => timeSlots;

  factory CampusSession.fromJson(Json json) => CampusSession(
        id: json['id'] as int,
        seed: json['seed'] as int,
      )
        ..phase = json['phase'] == 'readingDay'
            ? SessionPhase.finished
            : SessionPhase.values.byName(json['phase'] as String)
        ..week = json['week'] as int
        ..preparation = json['preparation'] as int
        ..project = json['project'] as int
        ..support = json['support'] as int
        ..energy = json['energy'] as int
        ..lastResult = json['lastResult'] == null
            ? null
            : SessionWeekResult.fromJson(json['lastResult'] as Json);

  Json toJson() => {
        'id': id,
        'seed': seed,
        'phase': phase.name,
        'week': week,
        'preparation': preparation,
        'project': project,
        'support': support,
        'energy': energy,
        'lastResult': lastResult?.toJson(),
      };
}
