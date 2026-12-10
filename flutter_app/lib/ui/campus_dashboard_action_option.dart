import 'package:flutter/material.dart' show Color, IconData;

enum CampusDashboardEntryKind {
  ordinary,
  ifOpportunity,
  milestone,
  queued;

  bool get isStoryOpportunity => this == ifOpportunity || this == milestone;
}

typedef CampusDashboardActionOption = ({
  String actionId,
  String title,
  String detail,
  IconData icon,
  String sceneSource,
  Color color,
  String? eventId,
  CampusDashboardEntryKind entryKind,
});

typedef CampusDashboardActionKey = ({
  String actionId,
  String sceneSource,
  String? eventId,
  CampusDashboardEntryKind entryKind,
});

extension CampusDashboardActionOptionKey on CampusDashboardActionOption {
  bool get isFriendMeal =>
      entryKind == CampusDashboardEntryKind.ordinary &&
      actionId == 'meal' &&
      sceneSource == 'peerMeal';

  CampusDashboardActionKey get selectionKey => (
        actionId: actionId,
        sceneSource: sceneSource,
        eventId: eventId,
        entryKind: entryKind,
      );
}
