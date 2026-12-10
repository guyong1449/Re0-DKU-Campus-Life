part of 'campus_run.dart';

class IfRouteProgress {
  factory IfRouteProgress({
    int stage = 0,
    int pityCount = 0,
    bool declinedStage3 = false,
  }) =>
      IfRouteProgress._(
        stage: stage.clamp(0, 3),
        pityCount: pityCount < 0 ? 0 : pityCount,
        declinedStage3: declinedStage3,
      );

  const IfRouteProgress._({
    required this.stage,
    required this.pityCount,
    required this.declinedStage3,
  });

  factory IfRouteProgress.fromJson(Object? value) {
    final json = value is Map ? value : const <String, dynamic>{};
    return IfRouteProgress(
      stage: json['stage'] as int? ?? 0,
      pityCount: json['pityCount'] as int? ?? 0,
      declinedStage3: json['declinedStage3'] == true,
    );
  }

  final int stage;
  final int pityCount;
  final bool declinedStage3;

  Map<String, dynamic> toJson() => {
        'stage': stage,
        'pityCount': pityCount,
        'declinedStage3': declinedStage3,
      };
}

class CampusNetworkNode {
  CampusNetworkNode({
    int level = 0,
    int familiarityPoints = 0,
    Iterable<String> recentInteractions = const [],
    Iterable<int> pendingMilestoneLevels = const [],
  })  : _level = level.clamp(0, 6),
        _familiarityPoints = familiarityPoints < 0 ? 0 : familiarityPoints,
        recentInteractions = List.of(recentInteractions.take(6)),
        pendingMilestoneLevels = {
          for (final value in pendingMilestoneLevels)
            if (const {1, 2, 3, 4}.contains(value)) value,
        }.toList() {
    _level = _levelForPoints(_familiarityPoints)
        .clamp(_level, CampusNetworkBalance.maxLevel);
  }

  factory CampusNetworkNode.fromJson(Object? value) {
    final json = value is Map ? value : const <String, dynamic>{};
    return CampusNetworkNode(
      level: json['level'] as int? ?? 0,
      familiarityPoints: json['familiarityPoints'] as int? ?? 0,
      recentInteractions: _restoredStringList(
        json['recentInteractions'],
      ),
      pendingMilestoneLevels: [
        if (json['pendingMilestoneLevels'] is List)
          for (final item in json['pendingMilestoneLevels'] as List)
            if (item is int) item,
      ],
    );
  }

  static const _thresholds = CampusNetworkBalance.levelThresholds;

  int _level;
  int _familiarityPoints;
  final List<String> recentInteractions;
  final List<int> pendingMilestoneLevels;

  int get level => _level;
  int get familiarityPoints => _familiarityPoints;

  void addInteraction(String actionId, {int points = 10}) {
    if (points <= 0) return;
    _familiarityPoints += points;
    _level = _levelForPoints(_familiarityPoints);
    recentInteractions
      ..add(actionId)
      ..removeRange(
          0, recentInteractions.length > 6 ? recentInteractions.length - 6 : 0);
  }

  int? consumePendingMilestone() {
    if (pendingMilestoneLevels.isEmpty) return null;
    return pendingMilestoneLevels.removeAt(0);
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'familiarityPoints': familiarityPoints,
        'recentInteractions': recentInteractions,
        'pendingMilestoneLevels': pendingMilestoneLevels,
      };

  static int _levelForPoints(int points) {
    var result = 0;
    for (var index = 1; index < _thresholds.length; index++) {
      if (points >= _thresholds[index]) result = index;
    }
    return result;
  }
}

class CampusPendingExtraEvent {
  CampusPendingExtraEvent({
    required this.eventId,
    required this.offeredWeek,
    required this.dueWeek,
    this.delayed = false,
  });

  final String eventId;
  final int offeredWeek;
  final int dueWeek;
  bool delayed;

  int remainingWeeks(int currentWeek) =>
      (dueWeek - currentWeek + 1).clamp(0, 24);

  Map<String, dynamic> toJson() => {
        'eventId': eventId,
        'offeredWeek': offeredWeek,
        'dueWeek': dueWeek,
        'delayed': delayed,
      };

  static CampusPendingExtraEvent? fromJson(Object? value) {
    if (value is! Map) return null;
    final eventId = value['eventId'];
    final offeredWeek = value['offeredWeek'];
    final dueWeek = value['dueWeek'];
    if (eventId is! String ||
        eventId.isEmpty ||
        offeredWeek is! int ||
        dueWeek is! int ||
        offeredWeek < 1 ||
        dueWeek < offeredWeek) {
      return null;
    }
    return CampusPendingExtraEvent(
      eventId: eventId,
      offeredWeek: offeredWeek.clamp(1, 24),
      dueWeek: dueWeek.clamp(offeredWeek, 24),
      delayed: value['delayed'] == true,
    );
  }
}

