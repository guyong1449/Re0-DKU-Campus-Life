import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_achievement_engine.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_weekly_rewards.dart';
import '../../domain/models/campus_item.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_achievement_icon.dart';
import 'campus_achievement_notice_style.dart';
import 'campus_event_contact.dart';
import 'campus_item_icon.dart' show campusItemRarityAccent;
import 'campus_stat_value.dart';
import 'campus_weekly_notice_content.dart' show CampusWeekNoticeLine;
import 'campus_weekly_notice_strip.dart' show buildCampusWeekNoticeStrip;

export 'campus_achievement_receipt.dart' show CampusAchievementReceipt;

class CampusWeekNotices extends ValueNotifier<Widget?> {
  CampusWeekNotices() : super(null);

  Completer<void>? _finished;
  bool _disposed = false;
  int? _lastStartedWeek;

  Future<void> rewards(BuildContext context, CampusRun run,
      {String? met, bool showAchievements = true}) async {
    final lines = [
      if (met != null) _meeting(context, met),
      if (showAchievements)
        for (final unlock in pendingWeeklyAchievementUnlocks(run))
        _achievement(context, unlock, run: run),
      for (final reward in pendingWeeklyBreakthroughs(run))
        (
          icon: reward.isHighEnergy
              ? CampusStatMark.energy.icon
              : CampusStatMark.forKey(reward.stat)!.icon,
          color: _statColor(reward.stat),
          detail: null,
          detailWidget: null,
          text: _breakthroughLabel(context, reward),
        ),
    ];
    // Keep a big batch from taking over a small phone screen.
    for (var i = 0; i < lines.length && !_disposed; i += 3) {
      await _show('weekly-rewards-strip', lines.skip(i).take(3).toList());
    }
  }

  Future<void> achievements(
    BuildContext context,
    List<AchievementUnlockToast> unlocks, {
    String? met,
    CampusRun? run,
    List<(String, int)> drops = const [],
    CampusEventContact? contact,
    bool playSound = true,
  }) async {
    if (!_disposed && playSound && unlocks.isNotEmpty) {
      CampusAudio.playAchievementUnlock();
    }
    final lines = [
      if (met != null) _meeting(context, met),
      for (final unlock in unlocks) _achievement(context, unlock, run: run),
      for (final (id, amount) in drops)
        if (campusItemsById[id] case final item?)
          _droppedItem(context, item, amount, contact: contact),
    ];
    if (lines.isEmpty) return;
    final label = unlocks.isNotEmpty
        ? 'achievement-unlock-strip'
        : drops.isNotEmpty
            ? 'item-drop-strip'
            : 'campus-met-classmate';
    await _showBatches(context, label, lines);
  }

  Future<void> _showBatches(
    BuildContext context,
    String label,
    List<CampusWeekNoticeLine> lines,
  ) async {
    final size = MediaQuery.sizeOf(context);
    final fontSize = MediaQuery.textScalerOf(context).scale(14);
    // Keep overlay strips short even when several achievements unlock.
    final batch = size.height < 540 || fontSize > 19
        ? 1
        : size.width < 400 || fontSize > 16
            ? 2
            : 3;
    for (var i = 0; i < lines.length && !_disposed; i += batch) {
      await _show(label, lines.skip(i).take(batch).toList());
    }
  }

  CampusWeekNoticeLine _achievement(
    BuildContext context,
    AchievementUnlockToast unlock, {
    CampusRun? run,
  }) {
    final kind = AchievementBonusKind.forTrack(unlock.trackId);
    final total = run == null || kind == null
        ? 0
        : AchievementBonusSnapshot.fromRun(run).points(kind);
    final noticeColor = campusAchievementNoticeInk(unlock.trackId);
    return (
      icon: campusAchievementIcon(unlock.trackId, domainFallback: false),
      color: noticeColor,
      detail: total == 0 || kind == null
          ? _achievementTarget(context, unlock)
          : null,
      detailWidget: total > 0 && kind != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CampusAchievementBonusView(
                  kind: kind,
                  points: total,
                  color: noticeColor,
                  iconSize: 13,
                  fontSize: 11.5,
                ),
                Text(
                  kind == AchievementBonusKind.startingMoney
                      ? context.choose(' · next run', ' · 下局生效')
                      : context.choose(' · active now', ' · 已生效'),
                  style: TextStyle(
                    color: noticeColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            )
          : null,
      text: unlock.isHiddenTier
          ? context.choose(
              'Hidden tier unlocked · ${campusAchievementTitleEn(unlock.trackId)} Lv.${unlock.level}',
              '解锁隐藏档位 · ${unlock.titleZh} Lv.${unlock.level}',
            )
          : context.choose(
              'Achievement unlocked · ${campusAchievementTitleEn(unlock.trackId)} Lv.${unlock.level}',
              '解锁成就 · ${unlock.titleZh} Lv.${unlock.level}',
            ),
    );
  }

  CampusWeekNoticeLine _droppedItem(
    BuildContext context,
    CampusItem item,
    int amount, {
    CampusEventContact? contact,
  }) {
    final accent = campusItemRarityAccent(item.rarity);
    final detail = contact != null
        ? context.choose(
            'From ${campusContactDisplayName(contact.name, false)}',
            '来自 ${campusContactDisplayName(contact.name, true)}',
          )
        : context.choose(
            item.isConsumable
                ? 'Consumable · Use in bag'
                : 'Gear · Equip in bag',
            item.isConsumable ? '消耗品 · 背包可用' : '装备道具 · 背包可装备',
          );
    return (
      icon: Icons.card_giftcard_rounded,
      color: accent,
      text: context.choose(
        'Item obtained · ${item.nameEn} +$amount',
        '获得物品 · ${item.nameZh} +$amount',
      ),
      detail: detail,
      detailWidget: null,
    );
  }

  CampusWeekNoticeLine _meeting(BuildContext context, String name) => (
        icon: Icons.person_add_alt_1_rounded,
        color: sky,
        text: context.choose('Met $name', '认识了 $name'),
        detail: null,
        detailWidget: null,
      );

  Future<void> meet(BuildContext context, String name) =>
      _show('campus-met-classmate', [_meeting(context, name)]);

  Future<void> lowEnergyReminder(
    BuildContext context, {
    required String speaker,
    required String line,
    String? detail,
  }) =>
      _show('campus-low-energy-chatter', [
        (
          icon: Icons.local_cafe_rounded,
          color: energyAccent,
          text: '$speaker：$line',
          detail: detail,
          detailWidget: null,
        ),
      ]);

  Future<void> nextWeek(BuildContext context, int week,
      {bool interSchoolUnlocked = false}) {
    if (!_disposed && _lastStartedWeek != week) {
      _lastStartedWeek = week;
      CampusAudio.playWeekStart();
    }
    if (!interSchoolUnlocked) return Future.value();
    return _show('campus-next-week-strip', [
      (
        icon: Icons.public_rounded,
        color: seafoam,
        detail: null,
        detailWidget: null,
        text: context.choose(
          'Inter-school exchange unlocked',
          '外校交流活动已开放',
        ),
      ),
    ]);
  }

  Future<void> dailyEventsPhase(BuildContext context, int week) =>
      _show('campus-daily-events-banner', [
        (
          icon: Icons.wb_sunny_rounded,
          color: seafoam,
          detail: null,
          detailWidget: null,
          text: context.choose(
            'Week $week · Free Time',
            '第 $week 周 · 自由安排',
          ),
        ),
      ]);

  Future<void> _show(String label, List<CampusWeekNoticeLine> lines) {
    if (_disposed) return Future.value();
    dismiss();
    final done = Completer<void>();
    _finished = done;
    value = buildCampusWeekNoticeStrip(
      key: UniqueKey(),
      label: label,
      lines: lines,
      onFinished: () {
        if (identical(_finished, done)) dismiss();
      },
    );
    return done.future;
  }

  void dismiss() {
    final finished = _finished;
    if (finished == null) return;
    _finished = null;
    value = null;
    finished.complete();
  }

  @override
  void dispose() {
    _disposed = true;
    final finished = _finished;
    _finished = null;
    finished?.complete();
    super.dispose();
  }
}

String _breakthroughLabel(
  BuildContext context,
  WeeklyBreakthrough breakthrough,
) {
  if (breakthrough.isHighEnergy) {
    return context.choose(
      'High energy · ${breakthrough.threshold}',
      '精力充沛 · ${breakthrough.threshold}',
    );
  }
  final mark = CampusStatMark.forKey(breakthrough.stat);
  final label = mark == null
      ? breakthrough.stat
      : context.choose(mark.en, mark.zh);
  return context.choose(
    '$label breakthrough · ${breakthrough.threshold}',
    '$label突破 · ${breakthrough.threshold}',
  );
}

Color _statColor(String stat) =>
    CampusStatMark.forKey(stat)?.color ?? energyAccent;

String? _achievementTarget(
    BuildContext context, AchievementUnlockToast unlock) {
  final tier = campusAchievementTracksById[unlock.trackId]
      ?.tiers
      .where((tier) => tier.level == unlock.level)
      .firstOrNull;
  if (tier == null) return null;
  final n = tier.targetValue;
  return switch (unlock.trackId) {
    'academic_evergreen' => context.choose('${CampusStatMark.academic.en} · $n points', '${CampusStatMark.academic.zh} · $n 分'),
    'campus_popularity' => context.choose('${CampusStatMark.social.en} · $n points', '${CampusStatMark.social.zh} · $n 分'),
    'code_sleepless' => context.choose('${CampusStatMark.tech.en} · $n points', '${CampusStatMark.tech.zh} · $n 分'),
    'money_maker' => context.choose('Earned ¥$n', '累计赚到 ¥$n'),
    'deadline_master' ||
    'full_stack_generalist' ||
    'dayuwan_regular' ||
    'dorm_mushroom' ||
    'shop_regular' ||
    'treasure_bag' ||
    'parallel_self' =>
      context.choose('Milestone · $n', '达标 · $n'),
    'study_checkin' ||
    'research_progress' ||
    'campus_life_regular' ||
    'event_handler' ||
    'first_equipment' ||
    'inspiration_combo' ||
    'hidden_spark' ||
    'route_walker' =>
      context.choose('Milestone · $n', '达标 · $n'),
    _ => null,
  };
}
