import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';

IconData campusAchievementIcon(String id, {bool domainFallback = true}) {
  return switch (id) {
    'academic_evergreen' => Icons.school_rounded,
    'deadline_master' => Icons.timer_rounded,
    'code_sleepless' => Icons.terminal_rounded,
    'full_stack_generalist' => Icons.hub_rounded,
    'campus_popularity' => Icons.groups_rounded,
    'dayuwan_regular' => Icons.ramen_dining_rounded,
    'money_maker' => Icons.savings_rounded,
    'shop_regular' => Icons.shopping_bag_rounded,
    'dorm_mushroom' => Icons.night_shelter_rounded,
    'treasure_bag' => Icons.backpack_rounded,
    'parallel_self' => Icons.alt_route_rounded,
    'study_checkin' => Icons.menu_book_rounded,
    'research_progress' => Icons.science_rounded,
    'campus_life_regular' => Icons.park_rounded,
    'event_handler' => Icons.bolt_rounded,
    'first_equipment' => Icons.checkroom_rounded,
    'inspiration_combo' => Icons.auto_awesome_rounded,
    'hidden_spark' => Icons.visibility_rounded,
    'route_walker' => Icons.alt_route_rounded,
    _ when !domainFallback => Icons.workspace_premium_rounded,
    _ when id.contains('time') || id.contains('deadline') => Icons.schedule_rounded,
    _ when id.contains('course') || id.contains('study') => Icons.menu_book_rounded,
    _ when id.contains('lab') || id.contains('research') => Icons.science_rounded,
    _ when id.contains('compute') || id.contains('gpu') => Icons.memory_rounded,
    _ when id.contains('social') || id.contains('friend') => Icons.volunteer_activism_rounded,
    _ when id.contains('money') || id.contains('wealth') => Icons.payments_rounded,
    _ => switch (campusAchievementTracksById[id]?.domain) {
        'academic' => Icons.school_rounded,
        'tech' => Icons.code_rounded,
        'social' => Icons.volunteer_activism_rounded,
        'wealth' => Icons.savings_rounded,
        'life' => Icons.explore_rounded,
        'collection' => Icons.inventory_2_rounded,
        'endings' => Icons.flag_rounded,
        _ => Icons.emoji_events_rounded,
      },
  };
}
