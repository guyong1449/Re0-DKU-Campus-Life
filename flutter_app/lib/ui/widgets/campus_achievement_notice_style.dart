import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart'
    show campusAchievementTracksById;
import '../theme.dart';

Color campusAchievementNoticeInk(String id) {
  final domain = campusAchievementTracksById[id]?.domain;
  return switch (domain) {
    'academic' || 'tech' || 'social' => campusStatInk(domain!),
    'wealth' => moneyAccent,
    'life' => seafoam,
    'collection' => achievementGoldInk,
    'endings' => energyAccent,
    _ => achievementGoldInk,
  };
}

Color campusAchievementNoticeFill(String id) {
  final domain = campusAchievementTracksById[id]?.domain;
  return switch (domain) {
    'academic' || 'tech' || 'social' => campusStatFill(domain!),
    'wealth' => moneyMist,
    'life' => academicMist,
    'collection' => achievementGoldFill,
    'endings' => energyMist,
    _ => achievementGoldFill,
  };
}
