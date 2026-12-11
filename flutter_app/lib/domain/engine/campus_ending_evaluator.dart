part of 'campus_requirements.dart';

enum CampusEnding {
  research(
    ('I’m Curious', '我很好奇'),
    ('Research was my strongest area.', '科研积累最突出。'),
  ),
  academic(
    ('This War of Mine', '这是我的战争'),
    ('Coursework was my strongest area.', '近期的课业表现最突出。'),
  ),
  life(
    ('Youth', '青春'),
    ('Campus activities earned the most points.', '社团、聚餐和出游等活动的累计得分最突出。'),
  ),
  romance(
    ('The Moon Is Beautiful', '月色真美'),
    ('Romance was my strongest focus.', '感情线的投入最突出。'),
  ),
  balanced(
    ('Daily Lives of College Students', '大学生的日常'),
    ('No single area stood out.', '各条路线的得分没有明显拉开。'),
  ),
  open(
    ('Sudden Art Style Change', '本集画风突变'),
    ('This record falls outside the usual routes.', '这段经历落在常规路线之外。'),
  );

  const CampusEnding(this._title, this.detail);
  final CampusCopy _title;
  final CampusCopy detail;

  CampusCopy titleFor(CampusRun run) {
    if (this != balanced) return _title;
    if (run.hasCustomPronoun ||
        run.pronouns == 'he' ||
        run.pronouns == 'she' ||
        run.gender == 'man' ||
        run.gender == 'woman') {
      return collegeDailyLifeTitleFor(run);
    }
    return _title;
  }
}

CampusCopy collegeDailyLifeTitleFor(CampusRun run) {
  if (run.hasCustomPronoun) {
    final custom = run.pronouns.trim();
    final needsSpace = RegExp(r'[A-Za-z0-9]$').hasMatch(custom);
    final zh = needsSpace ? '$custom 大学生的日常' : '$custom大学生的日常';
    return ('Daily Lives of College $custom', zh);
  }
  if (run.pronouns == 'he') {
    return ('Daily Lives of College Boys', '男子大学生的日常');
  }
  if (run.pronouns == 'she') {
    return ('Daily Lives of College Girls', '女子大学生的日常');
  }
  return switch (run.gender) {
    'man' => ('Daily Lives of College Boys', '男子大学生的日常'),
    'woman' => ('Daily Lives of College Girls', '女子大学生的日常'),
    _ => ('Daily Lives of College Students', '男子/女子大学生的日常'),
  };
}

CampusEnding campusEnding(GameCatalog catalog, CampusRun run) {
  // Use integer units (1/160 of the reference scale) for exact boundary ties.
  // Routine coursework is already included in Study; only study above 75 counts.
  final scores = [
    (CampusEnding.research, run.research * 5),
    (CampusEnding.life, run.life * 5),
    (CampusEnding.academic, (run.study - 75).clamp(0, 25) * 8),
    (CampusEnding.romance, run.metrics['romance']! * 20),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  final lead = scores[0].$2 - scores[1].$2;
  if (lead >= 32 && lead * 5 >= scores[1].$2) return scores.first.$1;
  return campusIsBalanced(run) ? CampusEnding.balanced : CampusEnding.open;
}

class RoguelikeEnding {
  const RoguelikeEnding({
    required this.id,
    required this.titleZh,
    this.titleEn = '',
    this.monologueZh = '',
    this.monologueEn = '',
    this.posterQuoteZh = '',
    this.posterQuoteEn = '',
    this.posterQuoteSourceZh = '',
    this.posterQuoteSourceEn = '',
    this.isHiddenIf = false,
  });

  final String id;
  final String titleZh;
  final String titleEn;
  final String monologueZh;
  final String monologueEn;
  final String posterQuoteZh;
  final String posterQuoteEn;
  final String posterQuoteSourceZh;
  final String posterQuoteSourceEn;
  final bool isHiddenIf;

  @override
  bool operator ==(Object other) =>
      other is RoguelikeEnding &&
      id == other.id &&
      titleZh == other.titleZh &&
      isHiddenIf == other.isHiddenIf;

  @override
  int get hashCode => Object.hash(id, titleZh, isHiddenIf);
}

RoguelikeEnding _endingFromCatalog(String id, [CampusRun? run]) {
  return r101EndingFor(id, run);
}

class CompositeEndingReport {
  const CompositeEndingReport({
    required this.primaryEnding,
    required this.eligibleMainEndings,
    required this.completedIfEndings,
    required this.secondaryArcs,
  });

  final RoguelikeEnding primaryEnding;
  final List<RoguelikeEnding> eligibleMainEndings;
  final List<RoguelikeEnding> completedIfEndings;
  final List<RoguelikeEnding> secondaryArcs;

  List<RoguelikeEnding> get allAchievedEndings => [
        primaryEnding,
        ...secondaryArcs,
      ];

  /// Stable-order list of every achieved ending in this run so the finale
  /// picker does not reorder chips when the player switches primary ending.
  List<RoguelikeEnding> get selectableEndings {
    final seen = <String>{};
    final ordered = <RoguelikeEnding>[];
    for (final ending in [
      ...completedIfEndings.reversed,
      ...eligibleMainEndings,
      primaryEnding,
    ]) {
      if (seen.add(ending.id)) {
        ordered.add(ending);
      }
    }
    return List.unmodifiable(ordered);
  }

  Set<String> get allUnlockedIds => {
        for (final ending in allAchievedEndings)
          if (ending.id != sprintUnfinishedEnding.id) ending.id,
      };
}

String _ifEndingIdForRoute(String routeId) =>
    const {'advent', 'galaxy_railway', 'esports', 'wanderer'}.contains(routeId)
        ? routeId
        : 'if_$routeId';

int _boundedEndingMemory(CampusRun run, String id) {
  final score = _endingMemoryScore(run, id);
  return score > CampusEndingBalance.endingMemoryBonusCap ? CampusEndingBalance.endingMemoryBonusCap : score;
}

CompositeEndingReport evaluateCompositeRoguelikeEnding(CampusRun run) {
  final completedIfIds = <String>[];
  final orderedRouteIds = <String>[
    ...run.enteredIfRouteIds,
    if (run.enteredIfRouteId != null &&
        !run.enteredIfRouteIds.contains(run.enteredIfRouteId))
      run.enteredIfRouteId!,
    for (final entry in run.ifProgress.entries)
      if (entry.value.stage == CampusIfRouteBalance.maxStage &&
          !entry.value.declinedStage3 &&
          !run.enteredIfRouteIds.contains(entry.key) &&
          run.enteredIfRouteId != entry.key)
        entry.key,
  ];
  for (final routeId in orderedRouteIds) {
    final route = campusIfRoutesById[routeId];
    final progress = route == null ? null : run.ifProgress[route.id];
    if (route != null &&
        progress?.stage == CampusIfRouteBalance.maxStage &&
        progress?.declinedStage3 != true) {
      final endingId = _ifEndingIdForRoute(route.id);
      if (!completedIfIds.contains(endingId)) completedIfIds.add(endingId);
    }
  }
  final completedIfEndings = [
    for (final id in completedIfIds) _endingFromCatalog(id, run),
  ];

  final acadMin = campusEndingThreshold(run, full: CampusEndingBalance.academicMinFull, sprint: CampusEndingBalance.academicMinSprint);
  final acadPeak = campusEndingThreshold(run, full: CampusEndingBalance.academicPeakFull, sprint: CampusEndingBalance.academicPeakSprint);
  final techPeak = campusEndingThreshold(run, full: CampusEndingBalance.techPeakFull, sprint: CampusEndingBalance.techPeakSprint);
  final careerTech = campusEndingThreshold(run, full: CampusEndingBalance.careerTechFull, sprint: CampusEndingBalance.careerTechSprint);
  final careerSoc = campusEndingThreshold(run, full: CampusEndingBalance.careerSocialFull, sprint: CampusEndingBalance.careerSocialSprint);
  final socialPeak = campusEndingThreshold(run, full: CampusEndingBalance.socialPeakFull, sprint: CampusEndingBalance.socialPeakSprint);
  final tycoonMinMoney = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinMoneyFull, sprint: CampusEndingBalance.tycoonMinMoneySprint);
  final tycoonMinEarned = campusEndingThreshold(run, full: CampusEndingBalance.tycoonMinTotalEarnedFull, sprint: CampusEndingBalance.tycoonMinTotalEarnedSprint);
  final workActions = run.roguelikeCounters['workActionCount'] ?? 0;
  final lifeActions = run.roguelikeCounters['lifeTravelClubActions'] ?? 0;
  final totalCoreActions = run.counters.studyActionCount +
      run.counters.researchActionCount +
      lifeActions +
      workActions;
  final coreDenom = totalCoreActions > 0 ? totalCoreActions : 1;
  int normalizedExcess(int value, int peak) {
    final span = peak > 0 ? peak : 1;
    const maxExcess = CampusEndingBalance.compositeNormalizedExcessMax;
    if (span <= 0) return value >= peak ? maxExcess : 0;
    return (((value - peak) * maxExcess) ~/ span).clamp(0, maxExcess);
  }
  final careerTechProg = normalizedExcess(run.tech, careerTech);
  final careerSocProg = normalizedExcess(run.social, careerSoc);
  final careerBottleneck =
      careerTechProg < careerSocProg ? careerTechProg : careerSocProg;
  final careerDualBonus = (run.tech >= techPeak && run.social >= socialPeak)
      ? CampusEndingBalance.compositeCareerDualPeakBonus
      : 0;
  final romancePartners = run.romancePartnerIds;
  final romanceLevel = romancePartners.fold<int>(0, (best, id) {
    final level = run.socialNetwork[id]?.level ?? 0;
    return level > best ? level : best;
  });
  const baseScore = CampusEndingBalance.compositeBaseScore;
  const shareWeight = CampusEndingBalance.compositeActionShareWeight;
  final candidates = <(String, int)>[
    if (romancePartners.isNotEmpty && run.academic >= acadMin)
      (
        'meeting_you',
        CampusEndingBalance.compositeRomanceBaseBonus +
            baseScore +
            ((romanceLevel - CampusEndingBalance.compositeRomanceLevelOffset) *
                    CampusEndingBalance.compositeRomancePointsPerLevel)
                .clamp(0, CampusEndingBalance.compositeRomanceLevelBonusCap) +
            _boundedEndingMemory(run, 'meeting_you')
      ),
    if (run.academic >= acadPeak)
      (
        'this_war_of_mine',
        baseScore +
            normalizedExcess(run.academic, acadPeak) +
            ((run.counters.studyActionCount * shareWeight) ~/ coreDenom) +
            _boundedEndingMemory(run, 'this_war_of_mine')
      ),
    if (run.tech >= techPeak && _hasResearchCoreEvent(run))
      (
        'dream_within_dream',
        baseScore +
            normalizedExcess(run.tech, techPeak) +
            ((run.counters.researchActionCount * shareWeight) ~/ coreDenom) +
            _boundedEndingMemory(run, 'dream_within_dream')
      ),
    if (run.tech >= careerTech && run.social >= careerSoc && _hasCareerOrShowcaseEvent(run))
      (
        'trade_time_for_world',
        baseScore +
            careerBottleneck + careerDualBonus +
            _boundedEndingMemory(run, 'trade_time_for_world')
      ),
    if (run.social >= socialPeak &&
        (run.roguelikeCounters['lifeTravelClubActions'] ?? 0) >=
            campusEndingThreshold(
              run,
              full: CampusEndingBalance.danceHallMinLifeActionsFull,
              sprint: CampusEndingBalance.danceHallMinLifeActionsSprint,
            ) &&
        run.academic >= acadMin)
      (
        'dance_hall',
        baseScore +
            normalizedExcess(run.social, socialPeak) +
            ((lifeActions * shareWeight) ~/ coreDenom) +
            _boundedEndingMemory(run, 'dance_hall')
      ),
    if (run.money >= tycoonMinMoney && run.totalMoneyEarned >= tycoonMinEarned && run.academic >= acadMin)
      (
        'campus_tycoon',
        baseScore +
            normalizedExcess(run.money, tycoonMinMoney) +
            ((workActions * shareWeight) ~/ coreDenom) +
            _boundedEndingMemory(run, 'campus_tycoon')
      ),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  final brokeMinEarned = campusEndingThreshold(
    run,
    full: CampusEndingBalance.brokeMinTotalEarnedFull,
    sprint: CampusEndingBalance.brokeMinTotalEarnedSprint,
  );
  final eligibleMainEndings = [
    for (final item in candidates) _endingFromCatalog(item.$1, run),
    if (completedIfEndings.isEmpty && candidates.isEmpty && run.campaignWeeks > CampusBalanceConfig.sprintCampaignWeeks && run.academic <= campusEndingThreshold(run, full: CampusEndingBalance.unresolvableMaxAcademicFull, sprint: CampusEndingBalance.unresolvableMaxAcademicSprint)) _endingFromCatalog('unresolvable', run),
    if (run.money <= CampusEndingBalance.brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned)
      _endingFromCatalog('broke_survivor', run),
  ];

  final achievedPool = <RoguelikeEnding>[
    ...completedIfEndings.reversed,
    ...eligibleMainEndings,
  ];
  final overrideId = run.primaryEndingOverrideId;
  RoguelikeEnding? primary;
  if (overrideId != null) {
    for (final candidate in achievedPool) {
      if (candidate.id == overrideId) {
        primary = candidate;
        break;
      }
    }
  }
  if (primary == null) {
    if (completedIfEndings.isNotEmpty) {
      primary = completedIfEndings.last;
    } else if (candidates.isNotEmpty) {
      primary = _endingFromCatalog(candidates.first.$1, run);
    } else if (run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks) {
      primary = (run.money <= CampusEndingBalance.brokeMaxMoney &&
              run.totalMoneyEarned >= brokeMinEarned)
          ? _endingFromCatalog('broke_survivor', run)
          : sprintUnfinishedEnding;
    } else {
      final outsideMainstreamTrack =
          run.academic <= campusEndingThreshold(run, full: CampusEndingBalance.unresolvableMaxAcademicFull, sprint: CampusEndingBalance.unresolvableMaxAcademicSprint);
      if (outsideMainstreamTrack) {
        primary = _endingFromCatalog('unresolvable', run);
      } else if (run.money <= CampusEndingBalance.brokeMaxMoney && run.totalMoneyEarned >= brokeMinEarned) {
        primary = _endingFromCatalog('broke_survivor', run);
      } else {
        primary = _endingFromCatalog('college_daily_life', run);
      }
    }
  }

  final seenSecondary = <String>{primary.id};
  final secondaryArcs = <RoguelikeEnding>[];
  for (final ending in achievedPool) {
    if (seenSecondary.add(ending.id)) {
      secondaryArcs.add(ending);
    }
  }

  return CompositeEndingReport(
    primaryEnding: primary,
    eligibleMainEndings: List.unmodifiable(eligibleMainEndings),
    completedIfEndings: List.unmodifiable(completedIfEndings),
    secondaryArcs: List.unmodifiable(secondaryArcs),
  );
}

int campusEndingThreshold(
  CampusRun run, {
  required int full,
  required int sprint,
}) =>
    run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks
        ? sprint
        : full;

RoguelikeEnding evaluateRoguelikeEnding(CampusRun run) =>
    evaluateCompositeRoguelikeEnding(run).primaryEnding;

bool campusHasResearchCoreEvent(CampusRun run) => _hasResearchCoreEvent(run);

bool campusHasCareerOrShowcaseEvent(CampusRun run) =>
    _hasCareerOrShowcaseEvent(run);

bool _hasResearchCoreEvent(CampusRun run) =>
    (run.roguelikeCounters['researchPosterCoreEvents'] ?? 0) > 0 ||
    _hasRecordedAction(run, const {
      'lab',
      'data',
      'baseline',
      'srsPoster',
      'courseShowcase',
    });

bool _hasCareerOrShowcaseEvent(CampusRun run) =>
    (run.roguelikeCounters['careerShowcaseEvents'] ?? 0) > 0 ||
    _hasRecordedAction(
      run,
      const {
        'fair',
        'expo',
        'courseShowcase',
        'srsPoster',
        'makerShow',
        'majorMixer',
        'ballroomConference',
        'nyuQiantan',
        'podcastLive',
      },
    );

bool _hasRecordedAction(CampusRun run, Set<String> actionIds) =>
    run.memories.any((memory) {
      final normalized = memory.contains(':')
          ? memory.substring(memory.lastIndexOf(':') + 1)
          : memory;
      return actionIds.contains(normalized);
    });

bool campusIsBalanced(CampusRun run) =>
    run.metrics.values.every((value) => value >= 0);

List<CampusMilestone> _balancedMilestones(CampusRun run) => [
      (
        id: 'balance',
        label: ('All six stats at zero or above', '六项数值均 ≥ 0'),
        detail: (
          'Research and romance can both stay at zero.',
          '科研和恋爱可以一直保持为 0'
        ),
        done: campusIsBalanced(run)
      ),
    ];

CampusRouteSummary campusRouteSummary(GameCatalog catalog, CampusRun run) {
  final target = campusTargetCourse(run);
  final targetCode =
      campusCode(catalog, target).replaceFirst('COMPSCI ', 'CS ');
  final gpa = campusGpa(catalog, run);
  final gates = campusGates(run, target, run.courses);
  final missingPrereqs = [
    for (final gate in gates)
      if (gate.kind == GateKind.before || gate.kind == GateKind.together)
        gate.ids
            .map(
                (id) => campusCode(catalog, id).replaceFirst('COMPSCI ', 'CS '))
            .join('/'),
  ];
  final targetPassed = campusPassed(run, target);
  final targetUnlocked = gates.isEmpty;
  final hasProject = campusHasProject(run);
  final hasShowcase = campusHasResearchShowcase(run);
  final hasResearchStory = campusHasResearchStory(run);
  final lifeStories = campusDistinctLifeStories(run);
  final gpaOk = gpa != null && gpa >= 3.50;
  final datingPeerIds = run.romancePartnerIds;
  final milestones = switch (run.goal) {
    'open' => <CampusMilestone>[],
    'gpa' => <CampusMilestone>[
        (
          id: 'study',
          label: ('Keep recent Study at 75+', '近期学业达到 75'),
          detail: (
            'Study ${run.study}/$campusStudyEndingMinimum',
            '学业 ${run.study}/$campusStudyEndingMinimum'
          ),
          done: run.study >= campusStudyEndingMinimum,
        ),
        (
          id: 'gpa',
          label: ('Keep GPA at 3.50+', '守住 GPA 3.50+'),
          detail: (
            gpa == null
                ? 'Current GPA: — / 3.50'
                : 'Current GPA: ${gpa.toStringAsFixed(2)} / 3.50',
            gpa == null
                ? '当前 GPA：— / 3.50'
                : '当前 GPA：${gpa.toStringAsFixed(2)} / 3.50',
          ),
          done: gpaOk,
        ),
        (
          id: 'prereqs',
          label: ('Unlock $targetCode', '解锁目标课 $targetCode'),
          detail: (
            targetUnlocked
                ? 'Prerequisites ready for $targetCode'
                : 'Missing: ${missingPrereqs.join(', ')}',
            targetUnlocked
                ? '$targetCode 先修已齐，可以选课'
                : '还缺先修：${missingPrereqs.join('、')}',
          ),
          done: targetUnlocked || targetPassed,
        ),
        (
          id: 'target',
          label: ('Pass $targetCode', '攻克并修完 $targetCode'),
          detail: (
            targetPassed
                ? '$targetCode passed (${run.transcript[target]}/100)'
                : 'Pass $targetCode before Junior Fall ends',
            targetPassed
                ? '$targetCode 已通过（${run.transcript[target]}/100）'
                : '在大三上结束前修完 $targetCode',
          ),
          done: targetPassed,
        ),
      ],
    'research' => <CampusMilestone>[
        for (final (id, label, detail) in [
          (
            'lab:baseline',
            ('Record the baseline', '跑完并记录基线'),
            (
              'Hold the evaluation conditions constant and record the reference result.',
              '固定评测条件，记下参照结果和你要观察的指标'
            )
          ),
          (
            'lab:compared',
            ('Compare one change', '只改一个因素跑对照'),
            (
              'Keep the baseline settings and record the difference.',
              '用同一套评测条件对照，记录改动前后的差异'
            )
          )
        ])
          (
            id: id,
            label: label,
            detail: detail,
            done: run.memories.contains(id)
          ),
        (
          id: 'fullRun',
          label: ('Build research momentum', '跑完完整实验，积累科研进度'),
          detail: (
            'Research ${run.research}/$campusRoutePointsMinimum',
            '科研进度 ${run.research}/$campusRoutePointsMinimum',
          ),
          done: run.research >= campusRoutePointsMinimum,
        ),
        (
          id: 'showcase',
          label: ('Run an experiment and share it', '做过实验，并分享成果'),
          detail: (
            hasResearchStory
                ? 'Result recorded (SRS presentation / poster / GPU benchmark)'
                : 'Run an experiment, then show it at a poster session or rehearsal',
            hasResearchStory ? '已完成实验和成果展示' : '跑基线、做同条件对照，再去组会或暑期科研成果展示',
          ),
          done: hasResearchStory,
        ),
        (
          id: 'topic',
          label: ('Investigate my own question', '验证自己填写的研究问题'),
          detail: run.researchTopic == null
              ? (
                  'Enter your research direction in the weekly plan.',
                  '在周计划中填写自己的研究方向'
                )
              : (run.researchTopic!, run.researchTopic!),
          done: run.memories.contains('work:topicExperiment'),
        ),
        for (final id in campusPaperStages)
          (
            id: id,
            label: campusRouteTasks[id]!.title,
            detail: campusRouteTasks[id]!.detail,
            done: run.memories.contains('work:$id')
          ),
      ],
    'romance' => <CampusMilestone>[
        for (final peerId in datingPeerIds)
          (
            id: 'relationship:$peerId:dating',
            label: (
              'Dating ${campusPeerName(run, peerId).$1}',
              '和${campusPeerName(run, peerId).$2}在一起'
            ),
            detail: ('In our contact history', '记在我们的人物卡里'),
            done: true
          ),
        for (final step in campusDateSteps.entries)
          if (datingPeerIds.isEmpty || run.memories.contains('met:${step.key}'))
            (
              id: step.key,
              label: step.value,
              detail: run.memories.contains('met:${step.key}')
                  ? ('In our diary', '已经写进日记')
                  : ('Upcoming invitation', '等待下一次邀约'),
              done: run.memories.contains('met:${step.key}')
            ),
      ],
    'life' => <CampusMilestone>[
        (
          id: 'lifeScore',
          label: ('Enjoy campus life', '把校园生活过热乎'),
          detail: (
            'Life ${run.life}/$campusRoutePointsMinimum',
            '生活 ${run.life}/$campusRoutePointsMinimum',
          ),
          done: run.life >= campusRoutePointsMinimum,
        ),
        (
          id: 'stories',
          label: ('Collect two kinds of campus stories', '留下两类校园经历'),
          detail: (
            '${lifeStories.length}/$campusLifeStoryMinimum kinds of stories',
            '已留下 ${lifeStories.length}/$campusLifeStoryMinimum 类校园经历',
          ),
          done: lifeStories.length >= campusLifeStoryMinimum,
        ),
        (
          id: 'followUp',
          label: ('Take a follow-up invitation', '赴一次后续邀约'),
          detail: (
            'Help at a stall or get to know someone, then meet again',
            '一起摆摊或认识朋友，再赴下一次约'
          ),
          done: campusHasLifeFollowUp(run),
        ),
      ],
    _ => _balancedMilestones(run),
  };

  final bonus = <CampusCopy>[
    if (run.goal != 'gpa' && gpaOk)
      (
        'Bonus · Honor GPA (${gpa.toStringAsFixed(2)})',
        '额外达成 · 高绩点（GPA ${gpa.toStringAsFixed(2)}）'
      ),
    if (run.goal != 'research' && hasShowcase)
      ('Bonus · Research artifact saved', '额外达成 · 留下科研成果'),
    if (run.goal != 'life' && lifeStories.length >= 2)
      (
        'Bonus · ${lifeStories.length} campus stories collected',
        '额外达成 · 收集 ${lifeStories.length} 段校园经历'
      ),
    if (run.goal != 'balanced' && hasProject)
      ('Bonus · Personal project completed', '额外达成 · 完成一个项目'),
  ];

  return (
    goal: run.goal,
    targetCourse: target,
    gpa: gpa,
    missingPrereqs: missingPrereqs,
    milestones: milestones,
    bonus: bonus,
    reached: milestones.isNotEmpty && milestones.every((item) => item.done),
  );
}
