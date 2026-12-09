part of 'campus_career_report.dart';

extension _CareerReportSummary on CampusCareerReport {
  Widget _buildReport(BuildContext context) {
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
    final completedCourses = <String>{
      ...run.completedCourseIds,
      ...run.enrolledCourseIds,
    };
    final completedCredits = currentEnding == null
        ? earnedCredits
        : completedCourses.fold<int>(0, (sum, id) => sum + _courseCredits(id));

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
            accent: perfect ? careerReportAmber : _gameViolet,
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
        ? (
            tr(currentEnding.posterQuoteEn, currentEnding.posterQuoteZh),
            tr(currentEnding.monologueEn, currentEnding.monologueZh),
          )
        : _buildOpeningNarrative(
            context,
            focus: focus,
            summary: summary,
            weeks: weeks,
          );
    final headlineQuoteSource = currentEnding != null
        ? tr(currentEnding.posterQuoteSourceEn,
            currentEnding.posterQuoteSourceZh)
        : '';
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
      'academic': (tr('Study', '学业'), _charPrimary),
      'research': (tr('Research', '科研'), _charSecondary),
      'life': (tr('Campus life', '校园生活'), _charTertiary),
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
    final major = majorPack(run.majorId);

    return ColoredBox(
      color: _reportPaper,
      child: DefaultTextStyle(
        style: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontSize: 14,
          height: 1.48,
          color: careerReportInk,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── 1. TOP HERO BANNER (Character Palette + Portrait + Chibi + Ending Scene) ──
            _buildHeroBanner(
                context, ending, currentEnding, summary, coverAction, coverTask),

            // ── 2. EXPORTABLE CARD BODY (Monologue + Roguelike Event Stats + Highlights) ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _accentCard(
                    accent: _charPrimary,
                    width: 4,
                    padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (headlineQuote.isNotEmpty)
                          Text(
                            headlineQuote,
                            style: careerReportTitleStyle.copyWith(
                              fontSize: context.isChinese ? 15.8 : 15.0,
                              fontStyle: headlineQuoteSource.isNotEmpty
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              color: _charDeepPrimary,
                              height: 1.42,
                            ),
                          ),
                        if (headlineQuote.isNotEmpty &&
                            headlineQuoteSource.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 14,
                                height: 1,
                                color: _charPrimary.withValues(alpha: 0.55),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  headlineQuoteSource,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                    color: _charDeepSecondary.withValues(
                                        alpha: 0.86),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Divider(
                            height: 1,
                            color: _cardBorderColor.withValues(alpha: 0.72),
                          ),
                        ],
                        if (narrativeBody.isNotEmpty) ...[
                          if (headlineQuote.isNotEmpty)
                            const SizedBox(height: 8),
                          Text(
                            narrativeBody,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.62,
                              color: careerReportInk,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionBanner(
                    currentEnding != null
                        ? tr('Run telemetry & events', '本局肉鸽档案')
                        : tr('Academic record', '学业成绩'),
                    currentEnding != null
                        ? tr('W${run.totalWeekPlayed}/${run.campaignWeeks}',
                            '共 ${run.totalWeekPlayed} 周')
                        : null,
                  ),
                  const SizedBox(height: 10),
                  if (currentEnding != null)
                    _buildRoguelikeOverviewCard(
                      context,
                      completedCourses: completedCourses.toList()..sort(),
                      completedCredits: completedCredits,
                    )
                  else
                    _buildAcademicCard(
                      context,
                      summary: summary,
                      earnedCredits: completedCredits,
                      passedCount: passedTranscript.length,
                      transcriptCount: transcriptCount,
                      bestGrades: bestGrades,
                      currentRun: false,
                    ),
                  if (highlights.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _subHeader(tr('Standout moments', '本局高光与趣事')),
                    const SizedBox(height: 8),
                    for (final item in highlights.take(3))
                      _buildHighlightRow(item),
                  ],
                ],
              ),
            ),

            // ── CARD EXPORT CUTOFF (Clean collectible stamp footer) ──
            if (cardEndKey != null)
              Container(
                key: cardEndKey,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: Row(
                  children: [
                    Container(
                      width: 18,
                      height: 3,
                      decoration: BoxDecoration(
                        color: _charPrimary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: 8,
                      height: 3,
                      decoration: BoxDecoration(
                        color: _charSecondary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 1,
                        child: ColoredBox(color: _cardBorderColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        tr(
                          'DKU · ${major.nameEn}',
                          'DKU 这周怎么过 · ${major.nameZh}',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w800,
                          color: _charDeepPrimary.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── 3. FULL CHRONOLOGICAL EVENT LOG & TIMELINE (Long-image section) ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionBanner(
                    tr('Event log & chronicle', '事件记录与时间线'),
                    weeks.isNotEmpty
                        ? tr('${weeks.length} weeks on record',
                            '已记录 ${weeks.length} 周')
                        : tr('Run milestones', '本局脉络'),
                  ),
                  const SizedBox(height: 10),
                  if (!hasAnyTimeline)
                    if (currentEnding != null)
                      _buildRoguelikeEventFallback(context, peers: peers)
                    else
                      _emptyNotice(tr('No dated timeline records in this save.',
                          '该存档未包含按周记录的时间线。'))
                  else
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

                  // ── 4. UNDATED ARCHIVE (Legacy save only) ──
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
                  if (totalSlots > 0 ||
                      totalEvents > 0 ||
                      miniGameWeeks.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    _sectionBanner(
                      tr('Action distribution', '行动分布与统计'),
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
                    if (currentEnding == null) ...[
                      const SizedBox(height: 10),
                      _buildScoreStrip(context),
                    ],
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

                  // ── 8. ENDING COLLECTION GALLERY (Below card cutoff) ──
                  const SizedBox(height: 22),
                  _sectionBanner(
                    tr('Ending collection', '结局图鉴'),
                  ),
                  const SizedBox(height: 8),
                  CampusEndingGallery(
                    run: run,
                    appearance: appearance,
                    showFeaturedHeader: false,
                  ),

                  // ── SCROLL FOOTER SEAL ──
                  const SizedBox(height: 24),
                  _buildFooterSeal(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
