import 'package:flutter/material.dart';

import '../../domain/engine/campus_activity_tab_map.dart';
import '../../domain/engine/campus_copy_config.dart' show CampusTerms;
import '../../domain/engine/campus_fallback_policy.dart';
import 'campus_stat_value.dart';

({String en, String zh, IconData icon}) campusActivityTabPresentation(
    String tab) {
  final (en, zh, icon) = switch (tab) {
    CampusActivityTab.food => ('Food', '吃饭', Icons.ramen_dining_outlined),
    CampusActivityTab.rest => ('Rest', '休整', Icons.bedtime_outlined),
    CampusActivityTab.study => (
        CampusTerms.study,
        '学习',
        CampusStatMark.academic.icon
      ),
    CampusActivityTab.research => (
        CampusTerms.research,
        '科研',
        CampusActionMark.research.icon
      ),
    CampusActivityTab.social => (
        'Social & Friends',
        '社交与朋友',
        CampusStatMark.social.icon
      ),
    CampusActivityTab.clubs => (
        CampusTerms.club,
        '社团',
        Icons.groups_2_outlined
      ),
    CampusActivityTab.outings => ('Outings', '出游', Icons.park_outlined),
    CampusActivityTab.work => (
        CampusTerms.work,
        '兼职',
        CampusStatMark.money.icon
      ),
    CampusActivityTab.special => ('Special', '特殊', Icons.auto_stories_outlined),
    _ => CampusFallbackPolicy.failMissingConfig(
        'activity.tab', 'Unknown activity tab "$tab".'),
  };
  return (en: en, zh: zh, icon: icon);
}
