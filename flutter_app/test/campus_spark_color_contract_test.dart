import 'dart:io';

import 'package:dku_amcs_os_simulator/ui/theme.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_stat_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Spark theme tokens stay solid blue (sparkAccent / sparkMist)', () {
    expect(sparkAccent, const Color(0xff1b66d4));
    expect(sparkMist, const Color(0xffdfeeff));
    expect((sparkAccent.b * 255).round(),
        greaterThan((sparkAccent.r * 255).round()));
    expect((sparkAccent.b * 255).round(),
        greaterThan((sparkAccent.g * 255).round()));
    expect(CampusStatMark.spark.color, sparkAccent);
    expect(campusStatInk('spark'), sparkAccent);
    expect(campusStatFill('spark'), sparkMist);
  });

  test('Spark UI surfaces never mix non-blue colors or hue-shifted rays', () {
    final overlay =
        File('lib/ui/widgets/campus_dialogue_overlay.dart').readAsStringSync();
    final achievement =
        File('lib/ui/campus_achievement_page.dart').readAsStringSync();
    final dashboard =
        File('lib/ui/campus_roguelike_dashboard.dart').readAsStringSync();
    final homeProfile =
        File('lib/ui/widgets/campus_home_profile.dart').readAsStringSync();

    // _SparkBurstBadge must use solid sparkMist (no LinearGradient)
    final badgeStart = overlay.indexOf('class _SparkBurstBadge');
    final raysStart = overlay.indexOf('class _SparkRaysPainter');
    expect(badgeStart, greaterThan(0));
    expect(raysStart, greaterThan(badgeStart));
    final badgeBlock = overlay.substring(badgeStart, raysStart);
    expect(badgeBlock, contains('fill: sparkMist'));
    expect(badgeBlock, isNot(contains('LinearGradient')));

    // _SparkRaysPainter must use solid accent (no hue-shifting campusFxTone)
    final raysEnd = overlay.indexOf('/// Uses the same star glyph', raysStart);
    final raysBlock = overlay.substring(
        raysStart, raysEnd > raysStart ? raysEnd : overlay.length);
    expect(raysBlock, isNot(contains('campusFxTone')));
    expect(raysBlock, contains('accent.withValues'));

    // Buff & Bonuses pills must not reuse Spark's auto_awesome_rounded with non-blue colors
    expect(
        overlay,
        isNot(contains(
            'Icons.auto_awesome_rounded,\r\n                              size: 12, color: seafoam')));
    expect(
        overlay,
        isNot(contains(
            'Icons.auto_awesome_rounded,\n                              size: 12, color: seafoam')));
    expect(
        overlay,
        isNot(contains(
            'Icons.auto_awesome_rounded,\r\n                              size: 12, color: moneyAccent')));
    expect(
        overlay,
        isNot(contains(
            'Icons.auto_awesome_rounded,\n                              size: 12, color: moneyAccent')));
    expect(achievement,
        contains('AchievementBonusKind.academicSpark => sparkAccent'));
    expect(achievement,
        contains('AchievementBonusKind.researchSpark => sparkAccent'));

    // Dashboard CampusMiniWalk must be beside Activities heading, not inside status card
    final actHeadingIdx =
        dashboard.indexOf("ValueKey('campus-activity-heading')");
    final miniWalkIdx = dashboard.indexOf("ValueKey('campus-activity-player')");
    expect(homeProfile, contains("'campus-avatar-status-summary'"));
    expect(dashboard, isNot(contains("'campus-avatar-status-summary'")));
    expect(actHeadingIdx, greaterThan(0));
    expect(miniWalkIdx, greaterThan(actHeadingIdx));
  });

  test('club cards and controls use the shared teal token', () {
    final dashboard =
        File('lib/ui/campus_roguelike_dashboard.dart').readAsStringSync();
    expect(campusActionAccent('club'), actionClubAccent);
    expect(campusActionAccent('clubs'), actionClubAccent);
    expect(dashboard, isNot(contains('0xff168a78')));
    expect(dashboard, contains('color: actionClubAccent'));
  });
}
