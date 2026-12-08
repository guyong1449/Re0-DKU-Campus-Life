import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/amcs_courses.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_engine.dart';
import '../../domain/engine/campus_expression.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import 'campus_activity_icons.dart';
import 'campus_event_scene.dart';
import 'campus_ending_scene.dart';
import 'campus_item_icon.dart';
import 'campus_portrait.dart';

const _ink = Color(0xff1d2b30);
const _inkSurface = Color(0xff27383e);
const _paper = Color(0xfff5f1e6);
const _card = Color(0xfffdfbf5);
const _tint = Color(0xffece7d9);
const _muted = Color(0xff516062);
const _rule = Color(0xffcfd0c4);
const _gold = Color(0xffeec063);
const _amber = Color(0xff8c5d14);
const _teal = Color(0xff2c6f65);
const _studyBlue = Color(0xff385f7c);
const _lifeTerra = Color(0xffa85d38);
const _romanceRose = Color(0xff9c4d6f);
const _gameViolet = Color(0xff5f5584);
const _restSage = Color(0xff6f7f72);
const _switchSlate = Color(0xff6d5f86);

const _titleStyle = TextStyle(
  fontFamily: 'CampusTitle',
  fontWeight: FontWeight.w900,
  height: 1.26,
);

const _actionStyle = TextStyle(
  fontWeight: FontWeight.w600,
  fontSize: 15,
  height: 1.38,
  color: _ink,
);

const _goalNames = <String, CampusCopy>{
  'open': ('Open campus run', '自由探索'),
  'balanced': ('Balanced campus', '平和校园'),
  'gpa': ('Chase GPA', '冲 GPA'),
  'research': ('Chase research', '冲科研'),
  'romance': ('Fall in love', '谈一场恋爱'),
  'life': ('Free-spirited life', '随性生活'),
};

const _funEventPriority = <String>{
  'posterBlank',
  'washerUnion',
  'dumplingAlibi',
  'gpuAuction',
  'diceThesis',
  'hackSprint',
  'shuttle',
  'cultureAfterparty',
  'farewell',
  'cat',
  'boardLost',
  'takeout',
  'ac',
  'music',
  'band',
  'seminar',
  'exhibit',
};

const _memorableActivityPriority = <String>{
  'wuhanVisit',
  'hangzhouDay',
  'shanghaiDay',
  'nyuChallenge',
  'xjtluCup',
  'algoRelay',
  'mathModel',
  'clubMusical',
  'theatreNight',
  'hackTeam',
  'cultureBooth',
  'micEncore',
  'midAutumn',
  'halloween',
  'friendsgiving',
  'newYearTable',
  'countdown',
  'dragonBoat',
  'gradPhoto',
};

enum _EntryKind {
  action,
  courseAction,
  event,
  interaction,
  peerMeet,
  professor,
  grade,
}

class _TimelineEntry {
  const _TimelineEntry({
    required this.kind,
    required this.title,
    required this.accent,
    required this.icon,
    this.subtitle,
    this.badge,
    this.dateTag,
    this.highlight = false,
    this.useTitleFont = false,
    this.courseCode,
    this.credits,
    this.score,
  });

  final _EntryKind kind;
  final String title;
  final String? subtitle;
  final String? badge;
  final String? dateTag;
  final Color accent;
  final IconData icon;
  final bool highlight;
  final bool useTitleFont;
  final String? courseCode;
  final int? credits;
  final int? score;
}

class _HighlightMoment {
  const _HighlightMoment({
    required this.order,
    required this.timeLabel,
    required this.text,
    required this.tag,
    required this.dedupKey,
  });

  final int order;
  final String? timeLabel;
  final String text;
  final String tag;
  final String dedupKey;
}

class _CourseRecord {
  const _CourseRecord({
    required this.courseId,
    required this.score,
    this.round,
    this.term,
  });

  final String courseId;
  final int score;
  final int? round;
  final int? term;
}

class _WeekBucket {
  _WeekBucket(this.round, this.week);

  final int round;
  final CampusCareerWeek? week;
  final List<_TimelineEntry> entries = [];
  int get rest => week?.rest ?? 0;
  int get switches => week?.switches ?? 0;
}

String formatCampusPlayDuration(int totalSeconds, {required bool chinese}) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = clamped ~/ 3600;
  final minutes = (clamped % 3600) ~/ 60;
  final seconds = clamped % 60;
  if (chinese) {
    if (hours > 0) {
      return '$hours小时${minutes.toString().padLeft(2, '0')}分${seconds.toString().padLeft(2, '0')}秒';
    }
    if (minutes > 0) {
      return '$minutes分${seconds.toString().padLeft(2, '0')}秒';
    }
    return '$seconds秒';
  }
  if (hours > 0) {
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
  }
  if (minutes > 0) {
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }
  return '${seconds}s';
}

class CampusCareerReport extends StatelessWidget {
  const CampusCareerReport({
    super.key,
    required this.run,
    required this.catalog,
    this.appearance = const CampusAppearance(),
    this.cardEndKey,
    this.keepsakes = const [],
    this.keepsakeIcons = const {},
  });

  final CampusRun run;
  final GameCatalog catalog;
  final CampusAppearance appearance;
  final List<CampusCopy> keepsakes;
  final Map<CampusCopy, CampusItemArt> keepsakeIcons;
  final Key? cardEndKey;

  @override
  Widget build(BuildContext context) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final ending = campusEnding(catalog, run);
    final currentEnding = run.phase == CampusPhase.finale &&
            run.enrolledCourseIds.isNotEmpty
        ? evaluateRoguelikeEnding(run)
        : null;
    final summary = campusRouteSummary(catalog, run);
    final weeks = run.careerWeeks.values.toList()
      ..sort((a, b) => a.round.compareTo(b.round));
    final weekByRound = <int, CampusCareerWeek>{
      for (final w in weeks) w.round: w,
    };

    final focus = run.goal == 'open'
        ? switch (ending) {
            CampusEnding.academic => 'gpa',
            CampusEnding.research => 'research',
            CampusEnding.romance => 'romance',
            CampusEnding.life => 'life',
            _ => 'balanced',
          }
        : run.goal;

    // Aggregate time, event, and interaction statistics.
    final totals = <String, int>{};
    final actionCounts = <String, int>{};
    final eventCounts = <String, int>{};
    final allActions = <(int, CampusWeekAction)>[];
    var restSlots = 0;
    var switchSlots = 0;
    var eventTaken = 0;
    var eventSkipped = 0;
    final miniGameWeeks = <CampusCareerWeek>[];
    final weekGradeRecords = <_CourseRecord>[];

    for (final week in weeks) {
      restSlots += week.rest;
      switchSlots += week.switches;
      if (week.reply == 'take') eventTaken++;
      if (week.reply == 'skip') eventSkipped++;
      if (week.eventId != null) {
        final key =
            tr(week.eventEn ?? week.eventId!, week.eventZh ?? week.eventId!);
        eventCounts.update(key, (n) => n + 1, ifAbsent: () => 1);
      }
      if (week.interactionId != null &&
          campusMiniGames.containsKey(week.interactionId)) {
        miniGameWeeks.add(week);
      }
      for (final a in week.actions) {
        allActions.add((week.round, a));
        totals.update(a.metric, (n) => n + a.slots, ifAbsent: () => a.slots);
        actionCounts.update(_actionTitle(context, a), (n) => n + 1,
            ifAbsent: () => 1);
      }
      for (final entry in week.grades.entries) {
        weekGradeRecords.add(_CourseRecord(
          courseId: entry.key,
          score: entry.value,
          round: week.round,
          term: _termOfRound(week.round),
        ));
      }
    }

    // Reconcile transcript entries without fabricating missing timestamps.
    final lastWeekGradeScore = <String, int>{
      for (final g in weekGradeRecords) g.courseId: g.score,
    };
    final lastCourseStudyRound = <String, int>{};
    for (final (round, action) in allActions) {
      if (action.id.startsWith('course:')) {
        lastCourseStudyRound[action.id.substring(7)] = round;
      }
    }
    final termOnlyGrades = <int, List<_CourseRecord>>{};
    final undatedTranscript = <_CourseRecord>[];
    for (final entry in run.transcript.entries) {
      final recordedScore = lastWeekGradeScore[entry.key];
      if (recordedScore == entry.value) continue;
      if (recordedScore != null) {
        undatedTranscript.add(_CourseRecord(
          courseId: entry.key,
          score: entry.value,
        ));
        continue;
      }
      final studiedRound = lastCourseStudyRound[entry.key];
      if (studiedRound != null && studiedRound > 0) {
        final t = _termOfRound(studiedRound);
        termOnlyGrades.putIfAbsent(t, () => []).add(_CourseRecord(
              courseId: entry.key,
              score: entry.value,
              term: t,
            ));
      } else {
        undatedTranscript.add(_CourseRecord(
          courseId: entry.key,
          score: entry.value,
        ));
      }
    }

    // Track highest score across transcript and weekly grade records.
    final combinedBestScores = <String, int>{...run.transcript};
    for (final g in weekGradeRecords) {
      if (g.score > (combinedBestScores[g.courseId] ?? -1)) {
        combinedBestScores[g.courseId] = g.score;
      }
    }
    final rankedScores = combinedBestScores.entries.toList()
      ..sort((a, b) => b.value != a.value
          ? b.value.compareTo(a.value)
          : a.key.compareTo(b.key));
    final bestScoreValue =
        rankedScores.isEmpty ? null : rankedScores.first.value;
    final bestGrades = bestScoreValue == null
        ? const <MapEntry<String, int>>[]
        : rankedScores.where((e) => e.value == bestScoreValue).toList();

    final passedTranscript =
        run.transcript.entries.where((e) => e.value >= 60).toList();
    final earnedCredits = passedTranscript.fold<int>(
        0, (sum, entry) => sum + _courseCredits(entry.key));
    final transcriptCount = run.transcript.length;

    // Parse professor encounters with exact rounds vs. legacy undated entries.
    final profByRoundEvent = <(int, String), RelationshipCopy>{};
    final extraProfByRound = <int, List<(String, RelationshipCopy)>>{};
    final undatedProfessors = <RelationshipCopy>[];
    for (final entry in run.professorEncounters.entries) {
      final slash = entry.key.indexOf('/');
      final parsedRound =
          slash > 0 ? int.tryParse(entry.key.substring(0, slash)) : null;
      if (parsedRound != null && parsedRound > 0) {
        final eventId = entry.key.substring(slash + 1);
        final w = weekByRound[parsedRound];
        if (w != null && w.eventId == eventId) {
          profByRoundEvent[(parsedRound, eventId)] = entry.value;
        } else {
          extraProfByRound
              .putIfAbsent(parsedRound, () => [])
              .add((eventId, entry.value));
        }
      } else {
        undatedProfessors.add(entry.value);
      }
    }

    // Parse student history entries that carry an exact round without duplicating
    // actions already recorded in careerWeeks.
    final peerMeetsByRound = <int, List<CampusRelationshipEpisode>>{};
    final fallbackPeerPlansByRound = <int, List<CampusRelationshipEpisode>>{};
    final peers = run.studentHistory.entries
        .where((entry) => entry.value.isNotEmpty)
        .toList();
    for (final entry in peers) {
      for (final ep in entry.value) {
        final parts = ep.id.split(':');
        if (ep.id.startsWith('meet:')) {
          final r = int.tryParse(parts.elementAtOrNull(1) ?? '');
          if (r != null && r > 0) {
            peerMeetsByRound.putIfAbsent(r, () => []).add(ep);
          }
        } else if (isCampusPeerPlan(ep.id)) {
          final r = int.tryParse(parts.elementAtOrNull(1) ?? '');
          if (r != null && r > 0) {
            final recorded =
                weekByRound[r]?.actions.any((action) => action.id == ep.id) ??
                    false;
            if (!recorded) {
              fallbackPeerPlansByRound.putIfAbsent(r, () => []).add(ep);
            }
          }
        }
      }
    }

    // Assemble chronological week buckets.
    final allRounds = <int>{
      ...weekByRound.keys,
      ...extraProfByRound.keys,
      ...peerMeetsByRound.keys,
      ...fallbackPeerPlansByRound.keys,
    }.where((r) => r > 0).toList()
      ..sort();

    final buckets = <int, _WeekBucket>{};
    for (final round in allRounds) {
      final w = weekByRound[round];
      final bucket = _WeekBucket(round, w);
      var eventEmitted = false;
      final profForEvent =
          (w?.eventId != null) ? profByRoundEvent[(round, w!.eventId!)] : null;

      if (w != null) {
        final festivalDates = {
          for (final (id, date) in campusFestivals(run, round: round)) id: date,
        };
        final actions = w.actions.toList();
        final dated = actions.indexed
            .where((item) => festivalDates.containsKey(item.$2.id))
            .toList();
        final sortedDates = dated.toList()
          ..sort((a, b) {
            final byDate =
                festivalDates[a.$2.id]!.compareTo(festivalDates[b.$2.id]!);
            return byDate == 0 ? a.$1.compareTo(b.$1) : byDate;
          });
        for (var i = 0; i < dated.length; i++) {
          actions[dated[i].$1] = sortedDates[i].$2;
        }

        for (final action in actions) {
          if (!eventEmitted && w.eventId != null && action.id == w.eventId) {
            bucket.entries.add(_buildEventEntry(
              context,
              w,
              slots: action.slots,
              metric: action.metric,
              contact: profForEvent,
            ));
            eventEmitted = true;
            continue;
          }
          bucket.entries.add(
            _buildActionEntry(context, action, festivalDates[action.id]),
          );
        }

        if (!eventEmitted && w.eventId != null) {
          bucket.entries.add(_buildEventEntry(
            context,
            w,
            contact: profForEvent,
          ));
        }

        if (w.interactionId != null &&
            campusMiniGames.containsKey(w.interactionId)) {
          final game = campusMiniGames[w.interactionId]!;
          final perfect = w.interactionScore == 3;
          bucket.entries.add(_TimelineEntry(
            kind: _EntryKind.interaction,
            title: label(game.title),
            subtitle: tr('Campus interaction', '校园互动'),
            badge: perfect
                ? tr('3/3 · Perfect', '3/3 · 满分')
                : '${w.interactionScore}/3',
            accent: perfect ? _amber : _gameViolet,
            icon: campusActivityIcon(
                CampusTask(game.id, game.title, ('', ''), 'life', 1, 0)),
            highlight: perfect,
          ));
        }
      }

      for (final ep in fallbackPeerPlansByRound[round] ?? const []) {
        final isDating = ep.bond == CampusBond.romance;
        bucket.entries.add(_TimelineEntry(
          kind: _EntryKind.action,
          title: label(ep.title),
          subtitle: label(ep.contact),
          badge: isDating ? tr('Romance', '恋爱') : tr('Social', '社交'),
          accent: isDating ? _romanceRose : _lifeTerra,
          icon: isDating ? Icons.favorite_outline : Icons.people_outline,
        ));
      }

      for (final ep in peerMeetsByRound[round] ?? const []) {
        bucket.entries.add(_TimelineEntry(
          kind: _EntryKind.peerMeet,
          title: tr('Met ${label(ep.contact)}', '认识了${label(ep.contact)}'),
          subtitle: label(ep.title),
          badge: tr('New friend', '新朋友'),
          accent: _teal,
          icon: Icons.person_add_alt_1_outlined,
          highlight: focus == 'romance',
        ));
      }

      for (final (eventId, contact)
          in extraProfByRound[round] ?? const <(String, RelationshipCopy)>[]) {
        final title = campusEventTitles[eventId];
        bucket.entries.add(_TimelineEntry(
          kind: _EntryKind.professor,
          title: title == null
              ? tr('Met ${label(contact)}', '与${label(contact)}交流')
              : label(title),
          subtitle: label(contact),
          badge: tr('Faculty', '教授'),
          accent: _studyBlue,
          icon: Icons.school_outlined,
        ));
      }

      if (w != null && w.grades.isNotEmpty) {
        for (final entry in w.grades.entries) {
          bucket.entries.add(_buildGradeEntry(
            context,
            entry.key,
            entry.value,
            isBest: bestScoreValue != null && entry.value == bestScoreValue,
            isTarget: run.goal == 'gpa' && entry.key == summary.targetCourse,
          ));
        }
      }

      if (bucket.entries.isNotEmpty || bucket.rest > 0 || bucket.switches > 0) {
        buckets[round] = bucket;
      }
    }

    // Pick cover scene and up to two distinct mid-scroll still frames.
    final routeMetric = focus == 'gpa' ? 'academic' : focus;
    final coverAction = _pickCoverAction(focus, routeMetric, weeks, allActions);
    final fallbackSceneId = switch (ending) {
      CampusEnding.romance => 'dateWalk',
      CampusEnding.research => 'pilot',
      CampusEnding.academic => 'homework',
      CampusEnding.life => 'club',
      _ => 'lakeWalk',
    };
    final coverTask = coverAction == null
        ? CampusTask(fallbackSceneId, ('', ''), ('', ''), routeMetric, 0, 0)
        : _taskForAction(coverAction.$2);

    final inlineFrames = <int, CampusWeekAction>{};
    final usedSceneKeys = <String>{campusRecurringEventKey(coverTask.id)};
    for (final (round, action) in allActions) {
      final t = _termOfRound(round);
      if ((t == 1 || t == 3) &&
          !inlineFrames.keys.any((r) => _termOfRound(r) == t) &&
          usedSceneKeys.add(campusRecurringEventKey(action.id))) {
        inlineFrames[round] = action;
      }
    }

    // Build opening narrative & real highlights.
    final (headlineQuote, narrativeBody) = currentEnding != null
        ? (tr(currentEnding.posterQuoteEn, currentEnding.posterQuoteZh),
            tr(currentEnding.monologueEn, currentEnding.monologueZh))
        : _buildOpeningNarrative(
            context,
            focus: focus,
            summary: summary,
            weeks: weeks,
          );
    final highlights = _buildHighlights(
      context,
      focus: focus,
      summary: summary,
      weeks: weeks,
      weekGradeRecords: weekGradeRecords,
      bestGrades: bestGrades,
      miniGameWeeks: miniGameWeeks,
      peers: peers,
    );

    // Determine visible terms in chronological order.
    var maxTerm = 4;
    for (final r in buckets.keys) {
      maxTerm = math.max(maxTerm, _termOfRound(r));
    }
    for (final t in termOnlyGrades.keys) {
      maxTerm = math.max(maxTerm, t);
    }

    final hasAnyTimeline = buckets.isNotEmpty ||
        termOnlyGrades.isNotEmpty ||
        run.summerPaths.isNotEmpty ||
        run.memories.any((m) => m.startsWith('summerFestival:'));

    final timePalette = <String, (String, Color)>{
      'academic': (tr('Study', '学业'), _studyBlue),
      'research': (tr('Research', '科研'), _teal),
      'life': (tr('Campus life', '校园活动'), _lifeTerra),
      'romance': (tr('Romance', '恋爱'), _romanceRose),
      'rest': (tr('Rest', '休息'), _restSage),
      'switch': (tr('Task changes', '切换任务'), _switchSlate),
    };
    final allTimeSlots = <String, int>{
      ...totals,
      'rest': restSlots,
      'switch': switchSlots,
    };
    final totalSlots = allTimeSlots.values.fold<int>(0, (a, b) => a + b);
    final frequentActions = actionCounts.entries
        .where((e) => e.value >= 2)
        .toList()
      ..sort((a, b) => b.value != a.value
          ? b.value.compareTo(a.value)
          : a.key.compareTo(b.key));
    final totalEvents = eventCounts.values.fold<int>(0, (a, b) => a + b);
    final completedPaperStages = campusPaperStages
        .where((s) => run.memories.contains('work:$s'))
        .toList();
    final dedupKeepsakes = <String, CampusItemArt>{};
    for (final keepsake in keepsakes) {
      dedupKeepsakes.putIfAbsent(
          label(keepsake), () => keepsakeIcons[keepsake] ?? CampusItemArt.gift);
    }

    final allProfessors = <RelationshipCopy, int>{};
    for (final p in run.professorEncounters.values) {
      allProfessors.update(p, (n) => n + 1, ifAbsent: () => 1);
    }

    return ColoredBox(
      color: _paper,
      child: DefaultTextStyle(
        style: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontSize: 14,
          height: 1.48,
          color: _ink,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── 1. TOP ARCHIVE BANNER (Hero + Ending Title + Portrait) ──
            _buildHeroBanner(context, ending, currentEnding, summary, coverAction, coverTask),

            CampusEndingGallery(run: run, appearance: appearance),

            // ── 2. OPENING OVERVIEW + HIGHLIGHTS + ACADEMIC RECORD (Card Export Area) ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionBanner(tr('The journey', '回顾')),
                  const SizedBox(height: 10),
                  _accentCard(
                    accent: _teal,
                    width: 4,
                    padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (headlineQuote.isNotEmpty) Text(
                          headlineQuote,
                          style: _titleStyle.copyWith(
                            fontSize: context.isChinese ? 18 : 17,
                            color: _ink,
                            height: 1.42,
                          ),
                        ),
                        if (narrativeBody.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            narrativeBody,
                            style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.56,
                              color: _ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (highlights.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _subHeader(tr('Standout moments', '本局高光与趣事')),
                    const SizedBox(height: 8),
                    for (final item in highlights) _buildHighlightRow(item),
                  ],
                  const SizedBox(height: 18),
                  if (currentEnding != null) ...[
                    _sectionBanner(tr('Run results', '本局成绩')),
                    const SizedBox(height: 10),
                    _buildCurrentRunResults(context),
                    const SizedBox(height: 18),
                    _sectionBanner(tr('Run activity', '本局行动统计')),
                    const SizedBox(height: 10),
                    _buildCurrentRunActivity(context),
                  ] else ...[
                    _sectionBanner(tr('Academic record', '学业成绩')),
                    const SizedBox(height: 10),
                    _buildAcademicCard(
                      context,
                      summary: summary,
                      earnedCredits: earnedCredits,
                      passedCount: passedTranscript.length,
                      transcriptCount: transcriptCount,
                      bestGrades: bestGrades,
                    ),
                  ],
                ],
              ),
            ),

            // ── CARD EXPORT CUTOFF (Strictly no buttons inside report) ──
            if (cardEndKey != null)
              Container(
                key: cardEndKey,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  children: [
                    const SizedBox(
                        width: 18, height: 2, child: ColoredBox(color: _teal)),
                    const SizedBox(width: 6),
                    const Expanded(
                        child: SizedBox(
                            height: 1, child: ColoredBox(color: _rule))),
                    const SizedBox(width: 6),
                    Text(
                      'DKU AMCS',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w700,
                        color: _muted.withAlpha(200),
                      ),
                    ),
                  ],
                ),
              ),

            // ── 3. FULL CHRONOLOGICAL TIMELINE (Unfolded Scroll) ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (currentEnding == null || hasAnyTimeline) ...[
                    _sectionBanner(
                      tr('Chronicle', '完整时间线'),
                      weeks.isNotEmpty
                          ? tr('${weeks.length} weeks on record',
                              '已记录 ${weeks.length} 周')
                          : tr('Career log', '按学期展开'),
                    ),
                    const SizedBox(height: 10),
                    if (!hasAnyTimeline)
                      _emptyNotice(tr('No dated timeline records in this save.',
                          '该存档未包含按周记录的时间线。')),
                    for (var term = 0; term <= maxTerm; term++) ...[
                      ..._buildTermChapter(
                        context,
                        term: term,
                        buckets: buckets,
                        termOnlyGrades: termOnlyGrades[term] ?? const [],
                        inlineFrames: inlineFrames,
                        bestScoreValue: bestScoreValue,
                        targetCourse:
                            run.goal == 'gpa' ? summary.targetCourse : null,
                      ),
                      if (term == 1 &&
                          (run.summerPaths.containsKey(1) ||
                              run.memories.contains('summerFestival:1')))
                        _buildSummerChapter(context, 1),
                      if (term == 3 &&
                          (run.summerPaths.containsKey(2) ||
                              run.memories.contains('summerFestival:2')))
                        _buildSummerChapter(context, 2),
                    ],
                  ],

                  // ── 4. UNDATED ARCHIVE (Only if legacy save lacks term/week for courses) ──
                  if (undatedTranscript.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _sectionBanner(
                      tr('Additional course record', '其他课程成绩留档'),
                      tr('No term recorded', '未记学期'),
                    ),
                    const SizedBox(height: 10),
                    for (final record in undatedTranscript)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildTimelineRow(
                          context,
                          _buildGradeEntry(
                            context,
                            record.courseId,
                            record.score,
                            isBest: bestScoreValue != null &&
                                record.score == bestScoreValue,
                            isTarget: run.goal == 'gpa' &&
                                record.courseId == summary.targetCourse,
                          ),
                        ),
                      ),
                  ],

                  // ── 5. TIME ALLOCATION & EVENT SUMMARY ──
                  if (currentEnding == null &&
                      (totalSlots > 0 ||
                          totalEvents > 0 ||
                          miniGameWeeks.isNotEmpty)) ...[
                    const SizedBox(height: 22),
                    _sectionBanner(
                      tr('Time & encounters', '全程统计'),
                    ),
                    const SizedBox(height: 10),
                    _buildStatsCard(
                      context,
                      allTimeSlots: allTimeSlots,
                      totalSlots: totalSlots,
                      timePalette: timePalette,
                      frequentActions: frequentActions,
                      totalEvents: totalEvents,
                      eventTaken: eventTaken,
                      eventSkipped: eventSkipped,
                      miniGameWeeks: miniGameWeeks,
                    ),
                    const SizedBox(height: 10),
                    _buildScoreStrip(context),
                  ],

                  // ── 6. PEOPLE MET ──
                  if (peers.isNotEmpty || allProfessors.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    _sectionBanner(
                      tr('People along the way', '遇见的人'),
                    ),
                    const SizedBox(height: 10),
                    _buildPeopleCard(
                      context,
                      peers: peers,
                      allProfessors: allProfessors,
                      undatedProfessors: undatedProfessors,
                    ),
                  ],

                  // ── 7. RESEARCH & KEEPSAKES ARCHIVE ──
                  if (run.researchTopic != null ||
                      completedPaperStages.isNotEmpty ||
                      dedupKeepsakes.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    _sectionBanner(
                      tr('Archive & keepsakes', '课题与纪念物'),
                    ),
                    const SizedBox(height: 10),
                    _buildArchiveCard(
                      context,
                      completedPaperStages: completedPaperStages,
                      keepsakes: dedupKeepsakes,
                    ),
                  ],

                  // ── SCROLL FOOTER SEAL ──
                  const SizedBox(height: 26),
                  _buildFooterSeal(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context,
    CampusEnding ending,
    RoguelikeEnding? currentEnding,
    CampusRouteSummary summary,
    (int, CampusWeekAction)? coverAction,
    CampusTask coverTask,
  ) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final endingTitle = currentEnding == null
        ? label(ending.titleFor(run))
        : tr(currentEnding.titleEn, currentEnding.titleZh);
    final goalLabel = label(_goalNames[run.goal] ?? _goalNames['open']!);
    final major = majorPack(run.majorId);
    final careerTag = tr(major.nameEn, major.nameZh);
    final playSeconds = run.roguelikeCounters['playSeconds'] ?? 0;

    final statusPill = currentEnding != null || run.goal == 'open'
        ? goalLabel
        : summary.reached
            ? tr('$goalLabel · Reached', '$goalLabel · 已达成')
            : goalLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: _ink,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const SizedBox(
                      width: 22,
                      height: 3,
                      child: ColoredBox(color: _gold),
                    ),
                    Text(
                      tr('CAREER RECORD · $careerTag', '结业档案 · $careerTag'),
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            endingTitle,
                            style: _titleStyle.copyWith(
                              color: _paper,
                              fontSize: context.isChinese ? 28 : 24,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (run.studentName.isNotEmpty)
                                _heroTag(
                                  run.studentName,
                                  bg: _inkSurface,
                                  border: _gold.withAlpha(140),
                                  fg: _paper,
                                  fontSize: 13,
                                ),
                              _heroTag(
                                statusPill,
                                bg: summary.reached && run.goal != 'open'
                                    ? _teal
                                    : _inkSurface,
                                border: summary.reached && run.goal != 'open'
                                    ? _gold
                                    : _paper.withAlpha(70),
                                fg: summary.reached && run.goal != 'open'
                                    ? _gold
                                    : _paper.withAlpha(220),
                              ),
                              if (playSeconds > 0)
                                KeyedSubtree(
                                  key: const ValueKey('career-report-play-duration'),
                                  child: _heroTag(
                                    tr(
                                      'Play time ${formatCampusPlayDuration(playSeconds, chinese: false)}',
                                      '本局用时 ${formatCampusPlayDuration(playSeconds, chinese: true)}',
                                    ),
                                    bg: _inkSurface,
                                    border: _paper.withAlpha(70),
                                    fg: _paper.withAlpha(220),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: _paper.withAlpha(22),
                        border: Border.all(color: _gold.withAlpha(130)),
                      ),
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                      child: CampusPortrait(
                        size: 76,
                        appearance: appearance,
                        expression: campusFinaleExpression(
                          reached: ending != CampusEnding.open,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2, child: ColoredBox(color: _gold)),
        CampusSceneStill(
          task: coverTask,
          run: run,
          appearance: appearance,
        ),
        if (coverAction != null)
          _sceneCaptionBar(
            context,
            coverAction.$1,
            coverAction.$2,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            fontSize: 12.5,
          ),
      ],
    );
  }

  Widget _heroTag(
    String text, {
    required Color bg,
    required Color border,
    required Color fg,
    double fontSize = 12,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, border: Border.all(color: border)),
        child: Text(
          text,
          style: TextStyle(
            color: fg,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _sceneCaptionBar(
    BuildContext context,
    int round,
    CampusWeekAction action, {
    EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    double fontSize = 12,
  }) =>
      ColoredBox(
        color: _inkSurface,
        child: Padding(
          padding: padding,
          child: Text(
            '${_shortRoundTag(context, round)}  /  ${_actionTitle(context, action)}',
            style: TextStyle(
              color: _paper,
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

  Widget _buildHighlightRow(_HighlightMoment item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: _paperCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5, right: 10),
              child: Transform.rotate(
                angle: math.pi / 4,
                child: const SizedBox.square(
                  dimension: 8,
                  child: ColoredBox(color: _amber),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        item.tag,
                        style: const TextStyle(
                          color: _amber,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (item.timeLabel != null)
                        Text(
                          item.timeLabel!,
                          style: const TextStyle(
                            color: _teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.text,
                    style: _actionStyle.copyWith(fontSize: 14.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcademicCard(
    BuildContext context, {
    required CampusRouteSummary summary,
    required int earnedCredits,
    required int passedCount,
    required int transcriptCount,
    required List<MapEntry<String, int>> bestGrades,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final eapPassed = run.transcript.entries
        .where((e) => e.key.startsWith('EAP') && e.value >= 60)
        .length;
    final corePassed = run.transcript.entries
        .where((e) => e.key.startsWith('CCORE') && e.value >= 60)
        .length;
    final targetScore = run.transcript[summary.targetCourse];

    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _statTile(
                summary.gpa?.toStringAsFixed(2) ?? '—',
                'GPA',
                accent: _ink,
              ),
              _statTile(
                '$earnedCredits',
                tr('Credits', '已修学分'),
                accent: _teal,
              ),
              _statTile(
                '$passedCount',
                transcriptCount > passedCount
                    ? tr('Passed / $transcriptCount',
                        '通过 / 共 $transcriptCount 门')
                    : tr('Courses passed', '通过课程'),
                accent: _studyBlue,
              ),
            ],
          ),
          if (bestGrades.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: _rule),
            const SizedBox(height: 10),
            Text(
              tr('Highest course mark', '单科最高成绩'),
              style: const TextStyle(
                color: _amber,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _bestCoursesLine(context, bestGrades),
              style: _titleStyle.copyWith(fontSize: 16, color: _ink),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  bestGrades
                      .take(2)
                      .map((e) => campusCode(catalog, e.key))
                      .join(' / '),
                  style: const TextStyle(color: _muted, fontSize: 13),
                ),
                _gradePill(context, bestGrades.first.value, highlighted: true),
              ],
            ),
          ],
          if (run.goal == 'gpa' && targetScore != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: _rule),
            const SizedBox(height: 8),
            Text(
              tr('Target course', '目标专业课'),
              style: const TextStyle(
                color: _teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _courseName(context, summary.targetCourse),
              style: _titleStyle.copyWith(fontSize: 15, color: _ink),
            ),
            const SizedBox(height: 3),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${campusCode(catalog, summary.targetCourse)} · ${_courseCredits(summary.targetCourse)} ${tr("credits", "学分")}',
                  style: const TextStyle(color: _muted, fontSize: 13),
                ),
                _gradePill(context, targetScore),
              ],
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: _rule),
          const SizedBox(height: 8),
          Text(
            tr(
              'EAP $eapPassed/4 · Common Core $corePassed/3 · PE ${run.pe}/8',
              'EAP $eapPassed/4 · 通识课 $corePassed/3 · 体育章 ${run.pe}/8',
            ),
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (summary.bonus.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final extra in summary.bonus)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _tint,
                      border: Border.all(color: _amber.withAlpha(120)),
                    ),
                    child: Text(
                      label(extra),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _amber,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCurrentRunResults(BuildContext context) {
    final tr = context.choose;
    final entries = [
      ('academic', run.academic, _studyBlue),
      ('tech', run.tech, _teal),
      ('social', run.social, _romanceRose),
      ('money', run.money, _amber),
      ('energy', run.energy, _restSage),
    ];
    return _paperCard(
      child: Wrap(
        key: const ValueKey('campus-report-run-results'),
        spacing: 12,
        runSpacing: 10,
        children: [
          for (final (id, value, color) in entries)
            _statTile(
              id == 'money' ? '¥$value' : '$value',
              tr(CampusSharedCopy.statNames[id]!.$1,
                  CampusSharedCopy.statNames[id]!.$2),
              accent: color,
            ),
          _statTile(
            CampusRoguelikeEngine.gpaForAcademic(run.academic).toStringAsFixed(2),
            tr('Estimated GPA', '折算 GPA'),
            accent: _ink,
          ),
          _statTile(
            '${run.completedCourseIds.length}',
            tr('Courses completed', '已修完课程'),
            accent: _studyBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentRunActivity(BuildContext context) {
    final tr = context.choose;
    final counters = run.counters;
    final entries = [
      (tr('Study actions', '学习行动'), counters.studyActionCount, _studyBlue),
      (tr('Research actions', '科研行动'), counters.researchActionCount, _teal),
      (tr('Social & campus life', '社交与校园活动'), counters.campusLifeActionCount, _lifeTerra),
      (tr('Random events handled', '已处理随机事件'), counters.randomEventHandledCount, _amber),
      (tr('${CampusTerms.spark} triggers', '${CampusTerms.spark} 触发'), run.roguelikeCounters['performanceexceptional'] ?? 0, _studyBlue),
    ];
    return _paperCard(
      child: Wrap(
        key: const ValueKey('campus-report-run-activity'),
        spacing: 12,
        runSpacing: 10,
        children: [
          for (final (name, value, color) in entries)
            _statTile('$value', name, accent: color),
        ],
      ),
    );
  }

  Widget _buildScoreStrip(BuildContext context) {
    final tr = context.choose;
    final items = <(String, int, Color)>[
      (tr('Study', '学业'), run.study, _studyBlue),
      (tr('Research', '科研'), run.research, _teal),
      (tr('Campus life', '校园活动'), run.life, _lifeTerra),
      (tr('Romance', '恋爱'), run.romanceScore, _romanceRose),
    ];
    return _paperCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: _tint,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          for (final (name, value, color) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 4,
                  height: 16,
                  child: ColoredBox(color: color),
                ),
                const SizedBox(width: 6),
                Text(
                  '$name  $value',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _buildTermChapter(
    BuildContext context, {
    required int term,
    required Map<int, _WeekBucket> buckets,
    required List<_CourseRecord> termOnlyGrades,
    required Map<int, CampusWeekAction> inlineFrames,
    required int? bestScoreValue,
    required String? targetCourse,
  }) {
    final tr = context.choose;
    final startRound = term * 4 + 1;
    final endRound = term * 4 + 4;
    final termBuckets = <_WeekBucket>[
      for (var r = startRound; r <= endRound; r++)
        if (buckets[r] case final b?) b,
    ];
    if (termBuckets.isEmpty && termOnlyGrades.isEmpty) {
      return const [];
    }

    // Collect semester grades and activity counts for the matching term summary.
    final termGrades = <_CourseRecord>[
      for (final b in termBuckets)
        if (b.week != null)
          for (final e in b.week!.grades.entries)
            _CourseRecord(
              courseId: e.key,
              score: e.value,
              round: b.round,
              term: term,
            ),
      ...termOnlyGrades,
    ];
    var actionTotal = 0;
    var eventTotal = 0;
    var perfectCount = 0;
    for (final b in termBuckets) {
      for (final entry in b.entries) {
        if (entry.kind == _EntryKind.action ||
            entry.kind == _EntryKind.courseAction) {
          actionTotal++;
        } else if (entry.kind == _EntryKind.event) {
          eventTotal++;
        } else if (entry.kind == _EntryKind.interaction && entry.highlight) {
          perfectCount++;
        }
      }
    }

    final termCredits = termGrades
        .where((g) => g.score >= 60)
        .fold<int>(0, (sum, g) => sum + _courseCredits(g.courseId));
    final termGpa = _computeWeightedGpa(termGrades);
    final bestInTerm = termGrades.isEmpty
        ? null
        : termGrades.reduce((a, b) => b.score > a.score ? b : a);

    return [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 10),
        child: Container(
          color: _ink,
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(
                      width: 10, height: 10, child: ColoredBox(color: _gold)),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _termTitle(context, term),
                      style: _titleStyle.copyWith(color: _paper, fontSize: 19),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${_termWeekRange(context, term)} · ${_termCalendarSpan(context, term)}',
                style: const TextStyle(
                  color: _gold,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      for (final bucket in termBuckets) ...[
        _buildWeekBlock(context, bucket),
        if (inlineFrames[bucket.round] case final frameAction?)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 14),
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: _rule)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CampusSceneStill(
                    task: _taskForAction(frameAction),
                    run: run,
                    appearance: appearance,
                  ),
                  _sceneCaptionBar(context, bucket.round, frameAction),
                ],
              ),
            ),
          ),
      ],
      if (termOnlyGrades.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: _studyBlue, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('Courses recorded for this term', '本学期修读成绩（未记具体周）'),
                  style: const TextStyle(
                    color: _studyBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                for (final record in termOnlyGrades)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildTimelineRow(
                      context,
                      _buildGradeEntry(
                        context,
                        record.courseId,
                        record.score,
                        isBest: bestScoreValue != null &&
                            record.score == bestScoreValue,
                        isTarget: targetCourse == record.courseId,
                        termOnly: true,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      // Term-end summary echoing the chapter above.
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _accentCard(
          accent: _ink,
          color: _tint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  '${_termTitle(context, term)} · Summary',
                  '${_termTitle(context, term)}小结',
                ),
                style: _actionStyle.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  if (termGrades.isNotEmpty)
                    Text(
                      tr(
                        '${termGrades.length} courses · $termCredits credits${termGpa == null ? "" : " · Term GPA ${termGpa.toStringAsFixed(2)}"}',
                        '结课 ${termGrades.length} 门 · 获得 $termCredits 学分${termGpa == null ? "" : " · 学期 GPA ${termGpa.toStringAsFixed(2)}"}',
                      ),
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (actionTotal > 0 || eventTotal > 0)
                    Text(
                      tr(
                        '$actionTotal activities · $eventTotal events${perfectCount > 0 ? " · $perfectCount perfect" : ""}',
                        '完成 $actionTotal 项安排 · 经历 $eventTotal 次事件${perfectCount > 0 ? " · 满分互动 $perfectCount 次" : ""}',
                      ),
                      style: const TextStyle(color: _muted, fontSize: 13),
                    ),
                ],
              ),
              if (bestInTerm != null) ...[
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Top mark this term: ${_courseName(context, bestInTerm.courseId)} (${bestInTerm.score})',
                    '本学期最高分：${_courseName(context, bestInTerm.courseId)} ${bestInTerm.score} 分',
                  ),
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildWeekBlock(BuildContext context, _WeekBucket bucket) {
    final tr = context.choose;
    final hasHighlight = bucket.entries.any((e) => e.highlight);
    final footerBits = <String>[
      if (bucket.rest > 0)
        tr('Rest ${bucket.rest} slots', '休息 ${bucket.rest} 格'),
      if (bucket.switches > 0)
        tr('Task changes ${bucket.switches}', '切换任务 ${bucket.switches} 次'),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: hasHighlight ? _amber : _teal.withAlpha(130),
              width: 3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    color: hasHighlight ? _amber : _ink,
                    child: Text(
                      tr(
                        'W${bucket.round.toString().padLeft(2, "0")}',
                        '第 ${bucket.round.toString().padLeft(2, "0")} 周',
                      ),
                      style: const TextStyle(
                        color: _paper,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    _weekCalendarLabel(context, bucket.round),
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (bucket.entries.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  tr('Kept this week for rest', '这一周留给了休息'),
                  style: _actionStyle.copyWith(color: _muted),
                ),
              )
            else
              for (final entry in bucket.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildTimelineRow(context, entry),
                ),
            if (footerBits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  footerBits.join(' · '),
                  style: const TextStyle(color: _muted, fontSize: 12.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineRow(BuildContext context, _TimelineEntry entry) {
    final tr = context.choose;
    if (entry.kind == _EntryKind.grade) {
      final passed = (entry.score ?? 0) >= 60;
      return _accentCard(
        accent: entry.highlight ? _amber : _studyBlue,
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: 8),
                  child: Icon(
                    entry.icon,
                    size: 17,
                    color: entry.highlight ? _amber : _studyBlue,
                  ),
                ),
                Expanded(
                  child: Text(
                    entry.title,
                    style: _titleStyle.copyWith(
                      fontSize: 16,
                      color: _ink,
                      height: 1.32,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(
                    [
                      if (entry.courseCode != null) entry.courseCode!,
                      if (entry.credits != null && entry.credits! > 0)
                        tr('${entry.credits} credits', '${entry.credits} 学分'),
                      if (entry.subtitle != null) entry.subtitle!,
                    ].join(' · '),
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  _gradePill(
                    context,
                    entry.score ?? 0,
                    highlighted: entry.highlight,
                    passed: passed,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return _accentCard(
      accent: entry.highlight ? _amber : entry.accent,
      width: 3,
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 9),
            child: Icon(
              entry.icon,
              size: 18,
              color: entry.highlight ? _amber : entry.accent,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.dateTag != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      entry.dateTag!,
                      style: const TextStyle(
                        color: _teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                Text(
                  entry.title,
                  style: entry.useTitleFont
                      ? _titleStyle.copyWith(fontSize: 15.5, color: _ink)
                      : _actionStyle,
                ),
                if (entry.subtitle != null || entry.badge != null) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (entry.subtitle != null)
                        Text(
                          entry.subtitle!,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                          ),
                        ),
                      if (entry.badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          color: entry.highlight
                              ? _amber.withAlpha(28)
                              : entry.accent.withAlpha(24),
                          child: Text(
                            entry.badge!,
                            style: TextStyle(
                              color: entry.highlight ? _amber : entry.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummerChapter(BuildContext context, int year) {
    final tr = context.choose;
    final summer = run.summerPaths[year];
    final hasFestival = run.memories.contains('summerFestival:$year');
    final calYear = 2025 + year + 1;
    final dragonDate = summerDragonBoat[calYear];
    final summerTitle =
        tr('Summer after Year $year', year == 1 ? '大一暑假' : '大二暑假');

    String? pathLabel;
    String? showcaseLabel;
    if (summer != null) {
      pathLabel = switch (summer.path) {
        'srs' => tr('Summer Research Scholars (SRS)', '暑期科研项目（SRS）'),
        'intern' => tr('Summer internship', '暑期实习'),
        _ => tr('Personal project or break', '个人项目或休整'),
      };
      if (summer.showcase) {
        showcaseLabel = switch (summer.path) {
          'srs' => tr('Presented research poster', '完成暑期科研海报展示'),
          'intern' => tr('Saved internship portfolio case', '将实习项目收入作品集'),
          _ => tr('Completed a personal project', '完成了一个个人小项目'),
        };
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _accentCard(
        accent: _amber,
        width: 4,
        color: const Color(0xffeae6cf),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$summerTitle · $calYear',
              style: _titleStyle.copyWith(fontSize: 16.5, color: _ink),
            ),
            if (hasFestival) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2, right: 7),
                    child: Icon(Icons.sailing, size: 16, color: _teal),
                  ),
                  Expanded(
                    child: Text(
                      dragonDate != null
                          ? tr(
                              'Jun ${dragonDate.$2} · Shared zongzi for Dragon Boat Festival',
                              '${dragonDate.$1}月${dragonDate.$2}日 · 端午一起吃粽子',
                            )
                          : tr('Shared zongzi for Dragon Boat Festival',
                              '端午一起吃粽子'),
                      style: _actionStyle.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
            if (pathLabel != null) ...[
              const SizedBox(height: 6),
              Text(
                pathLabel,
                style: _actionStyle.copyWith(fontSize: 15),
              ),
              if (showcaseLabel != null) ...[
                const SizedBox(height: 3),
                Text(
                  showcaseLabel,
                  style: const TextStyle(
                    color: _amber,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(
    BuildContext context, {
    required Map<String, int> allTimeSlots,
    required int totalSlots,
    required Map<String, (String, Color)> timePalette,
    required List<MapEntry<String, int>> frequentActions,
    required int totalEvents,
    required int eventTaken,
    required int eventSkipped,
    required List<CampusCareerWeek> miniGameWeeks,
  }) {
    final tr = context.choose;
    final perfectGames =
        miniGameWeeks.where((w) => w.interactionScore == 3).length;

    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (totalSlots > 0) ...[
            SizedBox(
              height: 12,
              child: Row(
                children: [
                  for (final entry
                      in allTimeSlots.entries.where((e) => e.value > 0))
                    Expanded(
                      flex: entry.value,
                      child: ColoredBox(
                        color: timePalette[entry.key]?.$2 ?? _muted,
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final entry
                    in allTimeSlots.entries.where((e) => e.value > 0))
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 9,
                        height: 9,
                        child: ColoredBox(
                            color: timePalette[entry.key]?.$2 ?? _muted),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${timePalette[entry.key]?.$1 ?? entry.key} ${entry.value}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr('$totalSlots action slots recorded', '共投入 $totalSlots 格行动时间'),
              style: const TextStyle(color: _muted, fontSize: 12.5),
            ),
          ],
          if (frequentActions.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: _rule),
            const SizedBox(height: 8),
            Text(
              tr('Most repeated activities', '最常做的安排'),
              style: const TextStyle(
                color: _teal,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            for (final item in frequentActions.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(item.key,
                          style: _actionStyle.copyWith(fontSize: 13.5)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '×${item.value}',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (totalEvents > 0 || miniGameWeeks.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(height: 1, color: _rule),
            const SizedBox(height: 8),
            if (totalEvents > 0)
              Text(
                tr(
                  '$totalEvents events · Accepted $eventTaken · Declined $eventSkipped',
                  '临时事件 $totalEvents 次 · 接受 $eventTaken 次 · 婉拒 $eventSkipped 次',
                ),
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            if (miniGameWeeks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  tr(
                    '${miniGameWeeks.length} interactions · $perfectGames perfect scores',
                    '互动小游戏 ${miniGameWeeks.length} 次 · 满分 $perfectGames 次',
                  ),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildPeopleCard(
    BuildContext context, {
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
    required Map<RelationshipCopy, int> allProfessors,
    required List<RelationshipCopy> undatedProfessors,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in peers) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _personLine(
                name: label(p.value.last.contact),
                detail: [
                  tr('${p.value.length} encounters', '${p.value.length} 次往来'),
                  if (campusPeerRelationship(run, p.key) ==
                      PeerRelationship.dating)
                    tr('Dating', '交往中')
                  else if (campusPeerRelationship(run, p.key) ==
                      PeerRelationship.friends)
                    tr('Close friends', '约好继续当朋友'),
                ].join(' · '),
                accent: campusPeerRelationship(run, p.key) ==
                        PeerRelationship.dating
                    ? _romanceRose
                    : _teal,
              ),
            ),
          ],
          for (final prof in allProfessors.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _personLine(
                name: label(prof.key),
                detail: [
                  tr('Faculty', '教授'),
                  '×${prof.value}',
                  if (undatedProfessors.contains(prof.key) &&
                      run.careerWeeks.isEmpty)
                    tr('Archive record', '历史记录'),
                ].join(' · '),
                accent: _studyBlue,
              ),
            ),
        ],
      ),
    );
  }

  Widget _personLine({
    required String name,
    required String detail,
    required Color accent,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, right: 8),
          child: SizedBox(
            width: 6,
            height: 6,
            child: ColoredBox(color: accent),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: _actionStyle.copyWith(fontSize: 14.5)),
              Text(detail, style: const TextStyle(color: _muted, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArchiveCard(
    BuildContext context, {
    required List<String> completedPaperStages,
    required Map<String, CampusItemArt> keepsakes,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (run.researchTopic case final topic?) ...[
            Text(
              tr('Research question', '研究课题'),
              style: const TextStyle(
                color: _teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              topic,
              style: _titleStyle.copyWith(fontSize: 16, color: _ink),
            ),
            if (completedPaperStages.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                completedPaperStages
                    .map((s) => label(campusRouteTasks[s]!.title))
                    .join(' → '),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (keepsakes.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: _rule),
              const SizedBox(height: 10),
            ],
          ],
          if (keepsakes.isNotEmpty) ...[
            Text(
              tr('Keepsakes', '带走的纪念品'),
              style: const TextStyle(
                color: _amber,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final item in keepsakes.entries)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: _tint,
                      border: Border.all(color: _rule),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      CampusItemIcon(item.value, size: 19),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          item.key,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                      ),
                    ]),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooterSeal(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: _ink, width: 2)),
        ),
        child: Text(
          context.choose('Duke Kunshan University · AMCS', '昆山杜克大学 · AMCS'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  (String, String) _buildOpeningNarrative(
    BuildContext context, {
    required String focus,
    required CampusRouteSummary summary,
    required List<CampusCareerWeek> weeks,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final selectedGoal = run.goal != 'open';
    final targetName = _courseName(context, summary.targetCourse);
    final targetCode = campusCode(catalog, summary.targetCourse)
        .replaceFirst('COMPSCI ', 'CS ');
    final targetScore = run.transcript[summary.targetCourse];
    final storyKinds = campusDistinctLifeStories(run).length;
    final datingPeers = run.studentHistory.entries
        .where((p) =>
            p.value.isNotEmpty &&
            campusPeerRelationship(run, p.key) == PeerRelationship.dating)
        .toList();
    final researchStage = summary.milestones
        .where((m) =>
            m.done &&
            (m.id == 'lab:baseline' ||
                m.id == 'lab:compared' ||
                m.id == 'topic' ||
                campusPaperStages.contains(m.id)))
        .lastOrNull;

    final String quote;
    final body = <String>[];

    switch (focus) {
      case 'gpa':
        quote = selectedGoal
            ? tr(
                'I set out to finish $targetCode and keep my GPA steady.',
                '开局想修完 $targetCode，也想稳住绩点。',
              )
            : tr(
                'Without a preset goal, coursework became the steadying thread of this run.',
                '开局没有预设路线。课业成了这一程最扎实的一笔。',
              );
        if (targetScore != null) {
          body.add(tr(
            '$targetName ($targetCode) finished at $targetScore/100.',
            '$targetName（$targetCode）最终拿到了 $targetScore 分。',
          ));
        }
      case 'research':
        quote = selectedGoal
            ? tr(
                'I came in wanting to try research for myself.',
                '开局想亲手做一项研究。',
              )
            : tr(
                'Without a fixed plan at the start, lab work and experiments gradually took center stage.',
                '最初没有给自己设限。实验室与一次次对照实验却慢慢成了这局的主线。',
              );
        if (run.researchTopic case final topic?) {
          body.add(tr('I chose “$topic” as my topic.', '我选的课题是「$topic」。'));
        }
        if (researchStage != null) {
          body.add(tr(
            'I pushed the work through “${label(researchStage.label)}”.',
            '研究一路推进到了「${label(researchStage.label)}」。',
          ));
        } else if (run.research > 0) {
          body.add(tr(
            'By the end I had built up ${run.research} research points.',
            '到结局时科研累计达到了 ${run.research} 点。',
          ));
        }
      case 'romance':
        final partner = datingPeers.isNotEmpty
            ? label(datingPeers.first.value.last.contact)
            : null;
        quote = selectedGoal
            ? (partner != null
                ? tr(
                    'Between classes and lakeside walks, $partner and I ended up together.',
                    '在课表与湖边散步之间，我和$partner走在了一起。',
                  )
                : tr(
                    'I entered campus hoping to meet someone special.',
                    '开局时想在校园里谈一场恋爱。',
                  ))
            : (partner != null
                ? tr(
                    'I began with no set route, yet meeting $partner became the heart of these years.',
                    '原本只是顺着校历慢慢过日子。和$partner的相遇却成了最难忘的主线。',
                  )
                : tr(
                    'I started without a preset target, and shared moments slowly took over the story.',
                    '最初没有设定目标。一路上珍贵的相处却成了这段时光的中心。',
                  ));
        if (partner == null && run.romanceScore > 0) {
          body.add(tr(
            'Romance finished at ${run.romanceScore} points.',
            '到结局时恋爱值停在了 ${run.romanceScore}。',
          ));
        }
      case 'life':
        quote = selectedGoal
            ? tr(
                'I wanted to see what campus offered outside class and filled the calendar with it.',
                '开局就想看看课表之外的校园。',
              )
            : tr(
                'With no goal locked in at the start, clubs, festivals and outings wrote the brightest chapters.',
                '没有提前画定轨道。课外一场场活动却拼出了最鲜活的校园记忆。',
              );
        if (storyKinds > 0) {
          body.add(tr(
            'Across the run I explored $storyKinds distinct kinds of campus activities.',
            '整段历程体验了 $storyKinds 类不同的校园活动。',
          ));
        }
      default:
        quote = selectedGoal
            ? tr(
                'I wanted room for both coursework and campus life, with space left to breathe.',
                '开局想兼顾功课和课外生活，也给自己留一点休息时间。',
              )
            : tr(
                'My campus years took shape one week and one decision at a time.',
                '最初没有定死方向。校园生活就在一周周的选择里慢慢成形。',
              );
        final quietWeeks = weeks
            .where((w) => w.actions.isEmpty && w.rest > 0 && w.reply != 'take')
            .length;
        if (quietWeeks > 0) {
          body.add(tr(
            'In $quietWeeks weeks I kept my schedule clear for rest.',
            '其中有 $quietWeeks 周把空闲时间完整留给了休息。',
          ));
        }
    }

    final summers = run.summerPaths.keys.toList()..sort();
    if (summers.isNotEmpty) {
      final summerText = summers.map((year) {
        final s = run.summerPaths[year]!;
        final tag = tr('Year $year summer', year == 1 ? '大一暑假' : '大二暑假');
        final act = switch (s.path) {
          'srs' => s.showcase
              ? tr('SRS research with a poster', '参加暑期科研并展示了海报')
              : tr('SRS research', '参加了暑期科研'),
          'intern' => s.showcase
              ? tr('an internship with a portfolio piece', '去实习并留下了作品集案例')
              : tr('an internship', '去实习了一整个夏天'),
          _ => s.showcase
              ? tr('a personal project', '完成了一个个人小项目')
              : tr('time for my own plans', '把时间留给了休整与自学'),
        };
        return tr('$tag went to $act', '$tag$act');
      }).join(tr('. ', '。'));
      body.add('$summerText${tr(".", "。")}');
    }

    return (quote, body.join(tr(' ', '')));
  }

  List<_HighlightMoment> _buildHighlights(
    BuildContext context, {
    required String focus,
    required CampusRouteSummary summary,
    required List<CampusCareerWeek> weeks,
    required List<_CourseRecord> weekGradeRecords,
    required List<MapEntry<String, int>> bestGrades,
    required List<CampusCareerWeek> miniGameWeeks,
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final candidates = <_HighlightMoment>[];
    final seenKeys = <String>{};

    void addMoment(_HighlightMoment m) {
      if (seenKeys.add(m.dedupKey)) candidates.add(m);
    }

    // 1. Best course mark (dated if recorded in weekly grades).
    if (bestGrades.isNotEmpty) {
      final top = bestGrades.first;
      final dated = weekGradeRecords
          .where((g) => g.courseId == top.key && g.score == top.value)
          .firstOrNull;
      final round = dated?.round;
      addMoment(_HighlightMoment(
        order: round == null ? 900 : round * 10 + 7,
        timeLabel: round == null ? null : _shortTermWeekTag(context, round),
        tag: tr('Top mark', '单科最高'),
        text: tr(
          '${_courseName(context, top.key)} reached ${top.value}/100 (${campusGrade(top.value).letter}).',
          '${_courseName(context, top.key)}拿到了 ${top.value} 分（${campusGrade(top.value).letter}）',
        ),
        dedupKey: 'grade:${top.key}',
      ));
    }

    // 2. Fun or memorable unexpected event (not limited to characters).
    CampusCareerWeek? funWeek;
    for (final w in weeks) {
      if (w.eventId != null &&
          _funEventPriority.contains(w.eventId) &&
          w.reply == 'take') {
        funWeek = w;
        break;
      }
    }
    funWeek ??=
        weeks.where((w) => w.eventId != null && w.reply == 'take').firstOrNull;
    if (funWeek != null) {
      final eventName = tr(funWeek.eventEn ?? funWeek.eventId!,
          funWeek.eventZh ?? funWeek.eventId!);
      final punchline = campusPunchlines[funWeek.eventId];
      addMoment(_HighlightMoment(
        order: funWeek.round * 10 + 3,
        timeLabel: _shortTermWeekTag(context, funWeek.round),
        tag: tr('Memorable episode', '校园趣事'),
        text: punchline != null
            ? tr(
                '“$eventName” — came away with “${label(punchline.keepsake)}”.',
                '遇到「$eventName」并留下了「${label(punchline.keepsake)}」',
              )
            : tr('Took on “$eventName”.', '接下了「$eventName」'),
        dedupKey: 'event:${funWeek.eventId}',
      ));
    }

    // 3. First perfect mini-game score.
    final firstPerfect =
        miniGameWeeks.where((w) => w.interactionScore == 3).firstOrNull;
    if (firstPerfect != null) {
      final game = campusMiniGames[firstPerfect.interactionId]!;
      addMoment(_HighlightMoment(
        order: firstPerfect.round * 10 + 5,
        timeLabel: _shortTermWeekTag(context, firstPerfect.round),
        tag: tr('Perfect score', '满分互动'),
        text: tr(
          'Scored 3/3 in “${label(game.title)}”.',
          '在「${label(game.title)}」打出了 3/3 满分',
        ),
        dedupKey: 'game:${game.id}',
      ));
    }

    // 4. Route-aligned milestone or memorable activity.
    if (focus == 'gpa') {
      final targetScore = run.transcript[summary.targetCourse];
      if (targetScore != null) {
        final targetRecord = weekGradeRecords
            .where((g) => g.courseId == summary.targetCourse)
            .lastOrNull;
        final round = targetRecord?.round;
        addMoment(_HighlightMoment(
          order: round == null ? 910 : round * 10 + 6,
          timeLabel: round == null ? null : _shortTermWeekTag(context, round),
          tag: tr('Target course', '目标专业课'),
          text: tr(
            'Completed ${_courseName(context, summary.targetCourse)} with $targetScore/100.',
            '修完${_courseName(context, summary.targetCourse)}并拿到 $targetScore 分',
          ),
          dedupKey: 'grade:${summary.targetCourse}',
        ));
      }
    } else if (focus == 'research') {
      for (final w in weeks.reversed) {
        final stage = w.actions
            .where((a) =>
                campusPaperStages.contains(a.id) ||
                a.id == 'topicExperiment' ||
                a.id == 'share' ||
                a.id == 'compare')
            .lastOrNull;
        if (stage != null) {
          addMoment(_HighlightMoment(
            order: w.round * 10 + 4,
            timeLabel: _shortTermWeekTag(context, w.round),
            tag: tr('Research milestone', '科研里程碑'),
            text: _actionTitle(context, stage),
            dedupKey: 'action:${campusRecurringEventKey(stage.id)}',
          ));
          break;
        }
      }
    } else if (focus == 'romance') {
      final datingPeer = peers
          .where((p) =>
              campusPeerRelationship(run, p.key) == PeerRelationship.dating)
          .firstOrNull;
      if (datingPeer != null) {
        final firstMeet =
            datingPeer.value.where((e) => e.id.startsWith('meet:')).firstOrNull;
        final meetRound = firstMeet == null
            ? null
            : int.tryParse(firstMeet.id.split(':').elementAtOrNull(1) ?? '');
        addMoment(_HighlightMoment(
          order: meetRound == null ? 920 : meetRound * 10 + 6,
          timeLabel:
              meetRound == null ? null : _shortTermWeekTag(context, meetRound),
          tag: tr('Turning point', '心动时刻'),
          text: tr(
            'Met ${label(datingPeer.value.last.contact)} and later started dating.',
            '与${label(datingPeer.value.last.contact)}相识并最终走到了一起',
          ),
          dedupKey: 'peer:${datingPeer.key}',
        ));
      }
    }

    // Memorable seasonal / off-campus / club activity.
    for (final w in weeks) {
      final notable = w.actions
          .where((a) =>
              _memorableActivityPriority.contains(a.id) ||
              (focus == 'life' &&
                  campusActivityStory(a.id) != null &&
                  campusActivityStory(a.id) != 'relationships'))
          .firstOrNull;
      if (notable != null) {
        final date = campusFestivals(run, round: w.round)
            .where((festival) => festival.$1 == notable.id)
            .firstOrNull
            ?.$2;
        final exactDate =
            date == null ? null : _festivalDateLabel(context, date);
        addMoment(_HighlightMoment(
          order: w.round * 10 + 2,
          timeLabel: exactDate != null
              ? '${_shortTermWeekTag(context, w.round)} · $exactDate'
              : _shortTermWeekTag(context, w.round),
          tag: tr('Campus highlight', '难忘经历'),
          text: _actionTitle(context, notable),
          dedupKey: 'action:${campusRecurringEventKey(notable.id)}',
        ));
        break;
      }
    }

    // 5. Summer highlight (prefer showcased summer).
    final summerKeys = run.summerPaths.keys.toList()..sort();
    final featuredSummer =
        summerKeys.where((y) => run.summerPaths[y]!.showcase).firstOrNull ??
            summerKeys.firstOrNull;
    if (featuredSummer != null) {
      final s = run.summerPaths[featuredSummer]!;
      final text = switch (s.path) {
        'srs' => s.showcase
            ? tr('Presented summer research on a poster.', '完成暑期科研并展出研究海报')
            : tr('Spent the summer in SRS research.', '在暑期科研项目度过一整个夏天'),
        'intern' => s.showcase
            ? tr('Turned summer internship work into a portfolio case.',
                '把暑期实习做过的项目收进作品集')
            : tr('Completed a summer internship.', '完成了一段暑期实习'),
        _ => s.showcase
            ? tr('Built and finished a personal summer project.',
                '趁暑假独立做完了一个小项目')
            : tr('Kept the summer open for personal plans.', '把暑假留给了自己的节奏与休整'),
      };
      addMoment(_HighlightMoment(
        order: featuredSummer == 1 ? 89 : 169,
        timeLabel: tr(
          'Summer after Year $featuredSummer',
          featuredSummer == 1 ? '大一暑假' : '大二暑假',
        ),
        tag: tr('Summer milestone', '暑期节点'),
        text: text,
        dedupKey: 'summer:$featuredSummer',
      ));
    }

    candidates.sort((a, b) => a.order.compareTo(b.order));
    return candidates.take(5).toList();
  }

  _TimelineEntry _buildActionEntry(
    BuildContext context,
    CampusWeekAction action,
    DateTime? festivalDate,
  ) {
    final tr = context.choose;
    final task = _taskForAction(action);
    final icon = campusActivityIcon(task);
    final slotsText = tr('${action.slots} slots', '${action.slots} 格');

    if (action.id.startsWith('course:')) {
      final courseId = action.id.substring(7);
      final rawName = tr(action.en, action.zh);
      return _TimelineEntry(
        kind: _EntryKind.courseAction,
        title: _courseName(context, courseId),
        subtitle: '${campusCode(catalog, courseId)} · $rawName',
        badge: slotsText,
        accent: _studyBlue,
        icon: Icons.menu_book_outlined,
        useTitleFont: true,
      );
    }

    final accent = _metricColor(action.metric);
    final categoryLabel = _metricLabel(context, action.metric);
    final dateTag =
        festivalDate == null ? null : _festivalDateLabel(context, festivalDate);
    final isResearchMilestone =
        campusPaperStages.contains(action.id) || action.id == 'topicExperiment';

    return _TimelineEntry(
      kind: _EntryKind.action,
      title: _actionTitle(context, action),
      subtitle: categoryLabel,
      badge: slotsText,
      dateTag: dateTag,
      accent: accent,
      icon: icon,
      highlight: isResearchMilestone,
    );
  }

  _TimelineEntry _buildEventEntry(
    BuildContext context,
    CampusCareerWeek week, {
    int? slots,
    String? metric,
    RelationshipCopy? contact,
  }) {
    final tr = context.choose;
    final id = week.eventId!;
    final title = tr(week.eventEn ?? id, week.eventZh ?? id);
    final replyLabel = switch (week.reply) {
      'take' => slots != null
          ? tr('Accepted · $slots slots', '接受 · $slots 格')
          : tr('Accepted', '接受'),
      'skip' => tr('Declined', '婉拒'),
      _ => tr('Event', '遇到事件'),
    };
    final subtitleParts = <String>[
      tr('Campus event', '临时事件'),
      if (contact != null) tr(contact.$1, contact.$2),
    ];
    final task = CampusTask(
      id,
      (week.eventEn ?? id, week.eventZh ?? id),
      ('', ''),
      metric ?? 'life',
      slots ?? 1,
      0,
    );
    final isHighlight = week.reply == 'take' && _funEventPriority.contains(id);

    return _TimelineEntry(
      kind: _EntryKind.event,
      title: title,
      subtitle: subtitleParts.join(' · '),
      badge: replyLabel,
      accent: week.reply == 'skip' ? _muted : _amber,
      icon: campusActivityIcon(task),
      highlight: isHighlight,
    );
  }

  _TimelineEntry _buildGradeEntry(
    BuildContext context,
    String courseId,
    int score, {
    required bool isBest,
    required bool isTarget,
    bool termOnly = false,
  }) {
    final tr = context.choose;
    final subtitle = termOnly
        ? tr('Recorded by term', '本学期修读')
        : isTarget
            ? tr('Target course', '目标课程')
            : tr('Course result', '结课考核');
    return _TimelineEntry(
      kind: _EntryKind.grade,
      title: _courseName(context, courseId),
      subtitle: subtitle,
      accent: _studyBlue,
      icon: Icons.school_outlined,
      highlight: isBest || isTarget,
      useTitleFont: true,
      courseCode: campusCode(catalog, courseId),
      credits: _courseCredits(courseId),
      score: score,
    );
  }

  (int, CampusWeekAction)? _pickCoverAction(
    String focus,
    String metric,
    List<CampusCareerWeek> weeks,
    List<(int, CampusWeekAction)> allActions,
  ) {
    final mainActions = [
      for (final w in weeks)
        if (w.actions.isNotEmpty) (w.round, w.actions.first),
    ];
    final routeScene = focus == 'life'
        ? allActions
            .where((e) =>
                e.$2.metric == 'life' &&
                campusActivityStory(e.$2.id) != null &&
                campusActivityStory(e.$2.id) != 'relationships')
            .lastOrNull
        : null;
    return routeScene ??
        mainActions.where((e) => e.$2.metric == metric).lastOrNull ??
        allActions.where((e) => e.$2.metric == metric).lastOrNull ??
        mainActions.lastOrNull;
  }

  CampusTask _taskForAction(CampusWeekAction a) =>
      campusRouteTasks[a.id] ??
      CampusTask(
        a.id,
        (a.en, a.zh),
        ('', ''),
        a.metric,
        a.slots,
        0,
        sceneSource:
            a.id.startsWith('peerInvite:') ? a.id.split(':').last : null,
      );

  String _actionTitle(BuildContext context, CampusWeekAction a) {
    final name = context.choose(a.en, a.zh);
    if (a.id.startsWith('course:')) {
      final courseId = a.id.substring(7);
      return '${_courseName(context, courseId)} · $name';
    }
    return name;
  }

  String _courseName(BuildContext context, String id) {
    final zh = campusCore[id]?.$2.$2 ?? catalog.courses[id]?.name ?? id;
    final en =
        amcsCourses[id]?.title ?? campusCore[id]?.$2.$1 ?? context.tr(zh);
    return context.choose(en, zh);
  }

  int _courseCredits(String id) =>
      amcsCourses[id]?.credits ??
      campusCore[id]?.$3 ??
      catalog.courses[id]?.credits ??
      0;

  String _bestCoursesLine(
      BuildContext context, List<MapEntry<String, int>> bestGrades) {
    final tr = context.choose;
    final names = [
      for (final e in bestGrades.take(2)) _courseName(context, e.key),
    ].join(tr(' / ', '、'));
    if (bestGrades.length <= 2) return names;
    return '$names${tr(" and ${bestGrades.length - 2} more", " 等 ${bestGrades.length} 门")}';
  }

  double? _computeWeightedGpa(List<_CourseRecord> records) {
    var credits = 0;
    var points = 0.0;
    for (final r in records) {
      final c = _courseCredits(r.courseId);
      credits += c;
      points += c * campusGrade(r.score).points;
    }
    if (credits == 0) return null;
    return points / credits;
  }

  bool get _usesCampaignTerms =>
      run.campaignWeeks == 24 && run.enrolledCourseIds.isNotEmpty;

  int _termOfRound(int round) => _usesCampaignTerms
      ? CampusRun.termForCampaignWeek(round)
      : (round - 1) ~/ 4;

  ({int yearNum, String cnYear, String enTerm, String zhTerm}) _termCopy(
      int term) {
    final yearIndex = term ~/ 2;
    const cnYears = ['大一', '大二', '大三', '大四'];
    return (
      yearNum: yearIndex + 1,
      cnYear: yearIndex < cnYears.length
          ? cnYears[yearIndex]
          : '第 ${yearIndex + 1} 学年',
      enTerm: term.isEven ? 'Fall' : 'Spring',
      zhTerm: term.isEven ? '上' : '下',
    );
  }

  String _termTitle(BuildContext context, int term) {
    final meta = _termCopy(term);
    return context.choose(
      'Year ${meta.yearNum} · ${meta.enTerm}',
      '${meta.cnYear}${meta.zhTerm}学期',
    );
  }

  String _termWeekRange(BuildContext context, int term) {
    final weeks = _usesCampaignTerms
        ? CampusRun.campaignTermWeeks(term)
        : (term * 4 + 1, term * 4 + 4);
    final start = weeks.$1.toString().padLeft(2, '0');
    final end = weeks.$2.toString().padLeft(2, '0');
    return context.choose('Weeks $start–$end', '第 $start–$end 周');
  }

  String _termCalendarSpan(BuildContext context, int term) {
    final yearNum = term ~/ 2 + 1;
    final calYear = term.isEven ? 2025 + yearNum : 2026 + yearNum;
    return term.isEven
        ? context.choose('Sep–Dec $calYear', '$calYear年9月–12月')
        : context.choose('Jan–May $calYear', '$calYear年1月–5月');
  }

  String _weekCalendarLabel(BuildContext context, int round) {
    final sessionInYear = ((round - 1) ~/ 2) % 4 + 1;
    final (en, zh) = campusMonthLabel(run, round: round);
    return 'S$sessionInYear · ${context.choose(en, zh)}';
  }

  String _shortRoundTag(BuildContext context, int round) =>
      context.choose('Week $round', '第 $round 周');

  String _shortTermWeekTag(BuildContext context, int round) {
    final meta = _termCopy(_termOfRound(round));
    return context.choose(
      'Y${meta.yearNum} ${meta.enTerm} · W$round',
      '${meta.cnYear}${meta.zhTerm} · 第 $round 周',
    );
  }

  String _festivalDateLabel(BuildContext context, DateTime date) {
    const enMonths = {
      1: 'Jan',
      2: 'Feb',
      4: 'Apr',
      5: 'May',
      6: 'Jun',
      9: 'Sep',
      10: 'Oct',
      11: 'Nov',
      12: 'Dec',
    };
    return context.choose(
      '${enMonths[date.month] ?? date.month} ${date.day}',
      '${date.month}月${date.day}日',
    );
  }

  Color _metricColor(String metric) => switch (metric) {
        'academic' => _studyBlue,
        'research' => _teal,
        'life' => _lifeTerra,
        'romance' => _romanceRose,
        _ => _muted,
      };

  String _metricLabel(BuildContext context, String metric) => switch (metric) {
        'academic' => context.choose('Study', '学业'),
        'research' => context.choose('Research', '科研'),
        'life' => context.choose('Campus life', '校园活动'),
        'romance' => context.choose('Romance', '恋爱'),
        _ => context.choose('Activity', '活动'),
      };

  Widget _paperCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    Color color = _card,
  }) =>
      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: _rule),
        ),
        child: child,
      );

  Widget _accentCard({
    required Color accent,
    required Widget child,
    double width = 3.5,
    Color color = _card,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(13, 11, 13, 11),
  }) =>
      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border(
            left: BorderSide(color: accent, width: width),
            top: const BorderSide(color: _rule),
            right: const BorderSide(color: _rule),
            bottom: const BorderSide(color: _rule),
          ),
        ),
        child: child,
      );

  Widget _sectionBanner(String title, [String? tag]) {
    return Container(
      padding: const EdgeInsets.only(bottom: 7),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _ink, width: 2)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 10,
        runSpacing: 4,
        children: [
          Text(title, style: _titleStyle.copyWith(fontSize: 22, color: _ink)),
          if (tag != null)
            Text(
              tag,
              style: const TextStyle(
                color: _teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }

  Widget _subHeader(String title) {
    return Row(
      children: [
        const SizedBox(width: 4, height: 15, child: ColoredBox(color: _amber)),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: _titleStyle.copyWith(fontSize: 17, color: _ink),
          ),
        ),
      ],
    );
  }

  Widget _statTile(String value, String caption, {required Color accent}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 82),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 30,
              height: 1.05,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradePill(
    BuildContext context,
    int score, {
    bool highlighted = false,
    bool passed = true,
  }) {
    final letter = campusGrade(score).letter;
    final bg = !passed
        ? const Color(0xfff4dedb)
        : highlighted
            ? const Color(0xfff6e7c4)
            : const Color(0xffe1ece8);
    final fg = !passed
        ? const Color(0xff96362d)
        : highlighted
            ? _amber
            : _teal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: fg.withAlpha(110)),
      ),
      child: Text(
        '$letter · $score${context.choose("/100", " 分")}',
        style: TextStyle(
          color: fg,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _emptyNotice(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        border: Border.all(color: _rule),
      ),
      child: Text(text, style: const TextStyle(color: _muted)),
    );
  }
}

class CampusEndingGallery extends StatelessWidget {
  const CampusEndingGallery({
    super.key,
    required this.run,
    this.appearance = const CampusAppearance(),
  });

  final CampusRun run;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final composite = evaluateCompositeRoguelikeEnding(run);
    final current = composite.primaryEnding;
    final compositeUnlockedIds = composite.allUnlockedIds;
    final finished = run.phase == CampusPhase.finale ||
        run.roguelikeCounters['campaignComplete'] == 1;
    final regularEndings =
        roguelikeEndingCatalog.values.where((ending) => !ending.isHiddenIf).toList();
    final hiddenEndings =
        roguelikeEndingCatalog.values.where((ending) => ending.isHiddenIf).toList();
    final unlockedIfIds = {
      for (final entry in run.ifProgress.entries)
        if (entry.value.stage == 3 && !entry.value.declinedStage3) entry.key,
    };
    return Padding(
      key: const ValueKey('ending-gallery'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (finished) ...[
          CampusEndingScene(
            endingId: current.id,
            run: run,
            appearance: appearance,
          ),
          const SizedBox(height: 10),
          Text(context.choose(current.titleEn, current.titleZh),
              style: _titleStyle.copyWith(color: _amber, fontSize: 24)),
          const SizedBox(height: 7),
          Text(
            context.choose(current.monologueEn, current.monologueZh),
            style: const TextStyle(color: _ink, fontSize: 13.5, height: 1.72),
          ),
          const SizedBox(height: 18),
        ],
        Text(context.choose(
                'Regular endings · ${regularEndings.length}',
                '常规结局 · ${regularEndings.length}'),
            style: _titleStyle.copyWith(color: _ink, fontSize: 20)),
        const SizedBox(height: 9),
        _endingGrid([
          for (final ending in regularEndings)
            _endingCard(
              context.choose(r101EndingFor(ending.id, run).titleEn, r101EndingFor(ending.id, run).titleZh),
              unlocked: finished && compositeUnlockedIds.contains(ending.id),
              progress: _regularEndingProgress(context, ending.id),
            ),
        ]),
        const SizedBox(height: 18),
        Text(context.choose(
                'Hidden IF · ${unlockedIfIds.length} / ${hiddenEndings.length}',
                '隐藏 IF · ${unlockedIfIds.length} / ${hiddenEndings.length}'),
            style: _titleStyle.copyWith(color: _ink, fontSize: 20)),
        const SizedBox(height: 9),
        _endingGrid([
          for (final ending in hiddenEndings)
            _endingCard(
              unlockedIfIds.contains(_routeIdForEnding(ending.id))
                  ? context.choose(ending.titleEn, ending.titleZh)
                  : '??? IF',
              unlocked: unlockedIfIds.contains(_routeIdForEnding(ending.id)),
              progress:
                  _ifEndingProgress(context, _routeIdForEnding(ending.id)),
            ),
        ]),
      ]),
    );
  }

  String _routeIdForEnding(String id) =>
      id.startsWith('if_') ? id.substring(3) : id;

  Widget _endingGrid(List<Widget> cards) => LayoutBuilder(
        builder: (_, constraints) {
          final columns = constraints.maxWidth >= 500 ? 3 : 2;
          return Column(
            children: [
              for (var first = 0; first < cards.length; first += columns) ...[
                if (first > 0) const SizedBox(height: 8),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var offset = 0; offset < columns; offset++) ...[
                        if (offset > 0) const SizedBox(width: 8),
                        Expanded(
                          child: first + offset < cards.length
                              ? cards[first + offset]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      );

  ({String label, bool active}) _regularEndingProgress(
      BuildContext context, String id) {
    final acadMin = campusEndingThreshold(run, full: CampusEndingBalance.academicMinFull, sprint: CampusEndingBalance.academicMinSprint);
    final acadPeak = campusEndingThreshold(run, full: CampusEndingBalance.academicPeakFull, sprint: CampusEndingBalance.academicPeakSprint);
    final techPeak = campusEndingThreshold(run, full: CampusEndingBalance.techPeakFull, sprint: CampusEndingBalance.techPeakSprint);
    final careerTech = campusEndingThreshold(run, full: CampusEndingBalance.careerTechFull, sprint: CampusEndingBalance.careerTechSprint);
    final careerSoc = campusEndingThreshold(run, full: CampusEndingBalance.careerSocialFull, sprint: CampusEndingBalance.careerSocialSprint);
    final socialPeak = campusEndingThreshold(run, full: CampusEndingBalance.socialPeakFull, sprint: CampusEndingBalance.socialPeakSprint);
    const danceHallMinLife = CampusEndingBalance.danceHallMinLifeActions;
    final tycoonMoney = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinMoneyFull, sprint: CampusEndingBalance.tycoonMinMoneySprint);
    final tycoonEarned = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinTotalEarnedFull, sprint: CampusEndingBalance.tycoonMinTotalEarnedSprint);
    const brokeMaxMoney = CampusEndingBalance.brokeMaxMoney;
    const brokeMinEarned = CampusEndingBalance.brokeMinTotalEarned;
    return switch (id) {
      'meeting_you' => (
          label: context.choose(
            'Lv.${run.highestCrushLevel}/3 · Acad ${run.academic}/$acadMin',
            '心动 ${run.highestCrushLevel}/3 · 学业 ${run.academic}/$acadMin',
          ),
          active: run.highestCrushLevel > 0,
        ),
      'this_war_of_mine' => (
          label: context.choose(
              'Acad ${run.academic}/$acadPeak', '学业 ${run.academic}/$acadPeak'),
          active: run.academic >= acadPeak ~/ 2,
        ),
      'dream_within_dream' => (
          label: context.choose('Skill ${run.tech}/$techPeak', '技能 ${run.tech}/$techPeak'),
          active: run.tech >= techPeak ~/ 2,
        ),
      'trade_time_for_world' => (
          label: context.choose(
            'Skill ${run.tech}/$careerTech · Social ${run.social}/$careerSoc',
            '技能 ${run.tech}/$careerTech · 人际 ${run.social}/$careerSoc',
          ),
          active: run.tech >= careerTech ~/ 2 && run.social >= careerSoc ~/ 2,
        ),
      'dance_hall' => (
          label: context.choose(
            'Social ${run.social}/$socialPeak · Life ${run.roguelikeCounters['lifeTravelClubActions'] ?? 0}/$danceHallMinLife',
            '人际 ${run.social}/$socialPeak · 生活 ${run.roguelikeCounters['lifeTravelClubActions'] ?? 0}/$danceHallMinLife',
          ),
          active: run.social >= socialPeak ~/ 2,
        ),
      'broke_survivor' => (
          label: context.choose(
            '¥${run.money}≤$brokeMaxMoney · Earned ¥${run.totalMoneyEarned}/$brokeMinEarned',
            '余额 ¥${run.money}≤$brokeMaxMoney · 赚取 ¥${run.totalMoneyEarned}/$brokeMinEarned',
          ),
          active: run.money <= brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned ~/ 2,
        ),
      'campus_tycoon' => (
          label: context.choose(
            '¥${run.money}/$tycoonMoney · Earned ¥${run.totalMoneyEarned}/$tycoonEarned',
            '存款 ¥${run.money}/$tycoonMoney · 赚取 ¥${run.totalMoneyEarned}/$tycoonEarned',
          ),
          active: run.money >= tycoonMoney * 2 ~/ 5 ||
              run.totalMoneyEarned >= tycoonEarned * 2 ~/ 5,
        ),
      _ => (
          label: context.choose(
            'W${run.totalWeekPlayed}/${run.campaignWeeks}',
            '${run.totalWeekPlayed}/${run.campaignWeeks} 周',
          ),
          active: false,
        ),
    };
  }

  ({String label, bool active}) _ifEndingProgress(
      BuildContext context, String routeId) {
    final p = run.ifProgress[routeId];
    final stage = (p?.stage ?? 0).clamp(0, 3);
    final declined = p?.declinedStage3 == true;
    return (
      label: declined
          ? context.choose('$stage/3 · Declined', '$stage/3 · 已婉拒')
          : '$stage/3',
      active: stage > 0 && !declined,
    );
  }

  Widget _endingCard(
    String title, {
    required bool unlocked,
    String? clue,
    ({String label, bool active})? progress,
  }) =>
      Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: unlocked ? const Color(0xfffff0cf) : _tint,
          border: Border.all(color: unlocked ? _gold : _rule),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(
            unlocked ? Icons.auto_awesome : Icons.person_outline_rounded,
            color: unlocked ? _amber : _muted,
            size: 18,
          ),
          const SizedBox(height: 5),
          Text(title,
              style: _titleStyle.copyWith(
                color: _ink,
                fontSize: 13,
              )),
          if (progress != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                progress.label,
                style: TextStyle(
                  color: unlocked || progress.active ? _amber : _muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (clue != null)
            Text(clue, style: const TextStyle(color: _muted, fontSize: 10)),
        ]),
      );
}
