import 'campus_appearance.dart' show CampusExpression;

// A week is recorded once on settlement. The receipt may still add social
// actions or mini-game rewards before the player closes the week.
typedef CampusWeekAction = ({
  String id,
  String en,
  String zh,
  String metric,
  int slots
});

class CampusCareerWeek {
  CampusCareerWeek(
      {required this.round,
      required this.actions,
      required this.rest,
      required this.switches,
      this.eventId,
      this.eventEn,
      this.eventZh,
      this.reply});
  final int round, rest, switches;
  final List<CampusWeekAction> actions;
  final String? eventId, eventEn, eventZh, reply;
  Map<String, int> grades = {};
  Map<String, int> stats = {};
  String? interactionId;
  int interactionScore = 0;

  Iterable<String> get triggers => {
        for (final action in actions) action.id,
        if (eventId != null) eventId!,
      };

  Map<String, dynamic> toJson() => {
        'round': round,
        'rest': rest,
        'switches': switches,
        'actions': [
          for (final a in actions) [a.id, a.en, a.zh, a.metric, a.slots]
        ],
        if (eventId != null) ...{
          'eventId': eventId,
          'eventEn': eventEn,
          'eventZh': eventZh,
          'reply': reply
        },
        'grades': grades,
        'stats': stats,
        if (interactionId != null) ...{
          'interaction': interactionId,
          'score': interactionScore
        },
      };

  factory CampusCareerWeek.fromJson(Map data) => CampusCareerWeek(
        round: data['round'] as int,
        rest: data['rest'] as int,
        switches: data['switches'] as int,
        eventId: data['eventId'] as String?,
        eventEn: data['eventEn'] as String?,
        eventZh: data['eventZh'] as String?,
        reply: data['reply'] as String?,
        actions: [
          for (final a in data['actions'] as List)
            (
              id: a[0] as String,
              en: a[1] as String,
              zh: a[2] as String,
              metric: a[3] as String,
              slots: a[4] as int
            )
        ],
      )
        ..interactionId = data['interaction'] as String?
        ..interactionScore =
            data['interaction'] == null ? 0 : data['score'] as int
        ..grades = Map<String, int>.from(data['grades'] as Map)
        ..stats = Map<String, int>.from(data['stats'] as Map);
}

// Week and participant identifiers change for recurring invitations; the
// activity at a specific venue (or study topic) remains the same event.
String campusRecurringEventKey(String id) {
  final parts = id.split(':');
  if (parts.length == 4 &&
      const {'peerMeal', 'peerStudy', 'peerInvite', 'outing'}
          .contains(parts.first)) {
    return '${parts.first}:${parts.last}';
  }
  if (parts.first == 'makeup') return 'makeup';
  return id;
}

/// Stable presentation inputs saved alongside a successfully committed choice.
enum CampusReplayOutcome { success, nearMiss, miss }

final class CampusSceneReplay {
  const CampusSceneReplay({
    required this.sceneKey,
    required this.choiceId,
    required this.title,
    this.variant,
    this.styleKey,
    required this.occurrence,
    this.outcome,
    this.expression,
    this.feedback,
  });

  final String sceneKey, choiceId;
  final (String, String) title;
  final String? variant, styleKey;
  final int occurrence;
  final CampusReplayOutcome? outcome;
  final CampusExpression? expression;
  final (String, String)? feedback;
  String get key => [sceneKey, variant ?? '', choiceId].join('|');

  Map<String, Object?> toJson() => {
        'sceneKey': sceneKey,
        'choiceId': choiceId,
        'title': [title.$1, title.$2],
        if (variant != null) 'variant': variant,
        if (styleKey != null) 'styleKey': styleKey,
        'occurrence': occurrence,
        if (outcome != null) 'outcome': outcome!.name,
        if (expression != null) 'expression': expression!.name,
        if (feedback case (final en, final zh)) 'feedback': [en, zh],
      };

  static CampusSceneReplay? fromJson(Object? value) {
    if (value is! Map) return null;
    final sceneKey = value['sceneKey'];
    final choiceId = value['choiceId'];
    if (sceneKey is! String || sceneKey.isEmpty ||
        choiceId is! String || choiceId.isEmpty) {
      return null;
    }
    if (value['title'] case [final String en, final String zh]) {
      return CampusSceneReplay(
        sceneKey: sceneKey,
        choiceId: choiceId,
        title: (en, zh),
        variant: value['variant'] is String ? value['variant'] as String : null,
        styleKey: value['styleKey'] is String ? value['styleKey'] as String : null,
        occurrence: value['occurrence'] as int,
        outcome: CampusReplayOutcome.values
            .where((e) => e.name == value['outcome']).firstOrNull,
        expression: CampusExpression.values
            .where((e) => e.name == value['expression']).firstOrNull,
        feedback: switch (value['feedback']) {
          [final String feedbackEn, final String feedbackZh] =>
            (feedbackEn, feedbackZh),
          _ => null,
        },
      );
    }
    return null;
  }
}
