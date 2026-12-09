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
        ..interactionScore = data['score'] as int? ?? 0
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
