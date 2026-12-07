import 'campus_weekly_class.dart';
import 'campus_task_board.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_catalog.dart';
import 'major_catalog.dart';

part 'campus_approved_event_data.dart';

class ApprovedCampusChoice {
  const ApprovedCampusChoice(this.label, this.result, this.miss, this.deltas,
      this.required, this.riskStat);
  final (String, String) label, result;
  final (String, String)? miss;
  final Map<String, int> deltas, required;
  final String? riskStat;
}

class ApprovedCampusEvent {
  const ApprovedCampusEvent(
      this.id, this.title, this.body, this.role, this.scene, this.choices);
  final String id;
  final (String, String) title, body;
  final (String, String)? role;
  final String? scene;
  final List<ApprovedCampusChoice> choices;

  (String, String)? get location => switch (id) {
        'festival:midAutumnRiddle' => (
            'Autumn night · Campus plaza',
            '秋夜 · 校园广场'
          ),
        'festival:winterReturn' => ('Outside the dorm', '宿舍楼下'),
        'festival:nationalDay' => ('Quiet campus', '安静的校园'),
        'outing:gardenWalk' => ('Afternoon · Campus garden', '午后 · 校园花园'),
        'outing:nightRun' => ('Night · Lakeside track', '夜晚 · 环湖跑道'),
        'acad:guestLecture' => ('Lecture hall', '阶梯报告厅'),
        'acad:paperDecision' => ('Inbox', '邮箱收件箱'),
        'outing:poolSwim' => ('Sports center pool', '体育馆泳池'),
        'outing:pianoRoom' => ('Arts building practice room', '艺术楼琴房'),
        _ => null,
      };

  bool get workshop => id.startsWith('workshop:');
  bool get faculty => id == 'acad:profCoffee' || id == 'acad:profLunch';

  List<String> get sceneKeys {
    if (scene case final key?) return [key];
    final theme = id.split(':').last;
    final rooms = switch (theme) {
      'code' => ['computerClass', 'cubicles', 'digitalHub'],
      'film' => ['hybridForum', 'mediaClass', 'screeningRoom'],
      'interview' => ['clubroom', 'mediaBooth', 'seminarRoom'],
      'photo' => ['atrium', 'gallery', 'posterHall'],
      'reading' => ['readingSteps', 'teaRoom', 'teamStudy'],
      'research' => ['computerClass', 'digitalHub', 'teamStudy'],
      _ => throw StateError('Missing workshop scene set for $id'),
    };
    return [
      for (var beat = 0; beat < 4; beat++)
        for (final room in rooms) 'workshop/$theme/$room/$beat'
    ];
  }

  String sceneKeyFor(CampusRun run) {
    final keys = sceneKeys;
    if (keys.length == 1) return keys.single;
    if (run.roguelikeCounters['approvedOpenedScene:$id'] case final index?
        when run.roguelikeCounters['approvedOpenedWeek:$id'] ==
                run.totalWeekPlayed &&
            index >= 0 &&
            index < keys.length) {
      return keys[index];
    }
    final next = run.sceneSeenCount(id);
    final mix = _stableFold('${run.seed}/${run.totalWeekPlayed}/$id');
    final start = run.roguelikeCounters['approvedSceneStart:$id'] ??
        (mix ^ (mix >> 13) ^ (mix >> 21)) % keys.length;
    final preferred = (next + start) % keys.length;
    for (var i = 0; i < keys.length; i++) {
      final k = keys[(preferred + i) % keys.length];
      if (run.sceneSeenCount(k) == 0) return k;
    }
    return keys[preferred];
  }

  String? facultyCourse(CampusRun run) {
    if (!faculty) return null;
    final courses = run.enrolledCourseIds;
    return courses.isEmpty
        ? majorPack(run.majorId).coreCourseIds.first
        : courses[(run.totalWeekPlayed - 1) % courses.length];
  }

  int _energyDelta(CampusRun run, ApprovedCampusChoice spec) {
    final base = spec.deltas['energy'] ?? 0;
    final isResearch = _researchFlow.contains(id) || _paper.contains(id);
    if (base < 0 && isResearch && WeeklyClassBuff.practice.remaining(run) > 0) {
      return (base + WeeklyClassBuff.labEnergyDiscount).clamp(base, 0);
    }
    return base;
  }

  DialogueScene dialogueFor(CampusRun run) {
    final course = facultyCourse(run);
    final speaker = course == null ? role : run.instructor(course);
    return DialogueScene(
      sceneId: id,
      speakerNameEn: speaker?.$1 ?? '',
      speakerNameZh: speaker?.$2 ?? '',
      expressionTag: 'focused',
      linesEn: [body.$1],
      linesZh: [body.$2],
      choices: [
        for (final (index, spec) in choices.indexed)
          DialogueChoice(
            choiceId: '$id:$index',
            labelEn: spec.label.$1,
            labelZh: spec.label.$2,
            resultTextEn: spec.result.$1,
            resultTextZh: spec.result.$2,
            riskStat: spec.riskStat,
            riskNearTextEn: spec.miss?.$1,
            riskNearTextZh: spec.miss?.$2,
            riskMissTextEn: spec.miss?.$1,
            riskMissTextZh: spec.miss?.$2,
            requiredStats: {
              ...spec.required,
              if (-_energyDelta(run, spec) > (spec.required['energy'] ?? 0))
                'energy': -_energyDelta(run, spec),
              if ((spec.deltas['money'] ?? 0) < 0)
                'money': -spec.deltas['money']!,
            },
            statDeltas: {
              for (final entry in spec.deltas.entries)
                if (entry.key != 'money' &&
                    entry.key != 'crossMajorCourseCount')
                  entry.key: entry.key == 'energy'
                      ? _energyDelta(run, spec)
                      : entry.value,
            },
            storyTags: [
              if (id == 'outing:podcastLive' && index != 2) 'mem:started_stream',
            ],
            counterDeltas: {
              if (id == 'outing:podcastLive' && index != 2) 'galaxyCount': 1,
              if (spec.deltas['crossMajorCourseCount'] case final value?)
                'crossMajorCourseCount': value,
            },
            moneyDelta: spec.deltas['money'] ?? 0,
            fixedEffects: true,
            contactDelta: faculty ? 10 : 0,
            requiredContactId:
                course == null ? null : 'professor:${speaker!.$2}',
          ),
      ],
    );
  }
}

final approvedLegacyFestivalEvents = [
  for (final id in ['couplets', 'dragonBoat']) _legacyFestival(id),
];

ApprovedCampusEvent _legacyFestival(String id) {
  final task = campusRotatingOuting(id)!;
  final option = campusOutingChoice(id)!;
  return ApprovedCampusEvent(
      'legacyFestival:$id', task.title, task.detail, null, id, [
    ApprovedCampusChoice(option.label, option.result, null,
        {...option.stats, if (option.cost > 0) 'money': -option.cost}, {}, null)
  ]);
}

final approvedCampusEventsById = {
  for (final e in [...approvedCampusEvents, ...approvedLegacyFestivalEvents])
    e.id: e,
};

const _studyFlow = [
  'workshop:code',
  'workshop:reading',
  'workshop:interview',
  'acad:majorMixer',
  'acad:ecoHumanities',
  'acad:guestLecture',
  'acad:profCoffee',
];
const _researchFlow = [
  'workshop:research',
  'acad:algoRelay',
  'acad:mathModel',
  'acad:makerShow',
];
const _lifeFlow = [
  'workshop:film',
  'workshop:photo',
  'outing:galleryTour',
  'outing:kunquOpera',
  'outing:theatreBackstage',
  'outing:podcastLive',
  'outing:gardenWalk',
  'outing:cultureFest',
  'outing:nightRun',
  'outing:nyuQiantan',
  'outing:xjtluCup',
  'outing:wuhanCherry',
  'outing:poolSwim',
  'outing:pianoRoom',
  'outing:arcadePlay',
];
const _socialFlow = [
  'outing:bayBoardGame',
  'acad:profLunch',
  'outing:parcelKit',
  'outing:mammamiaPizza',
  'outing:goobneChicken',
  'outing:arcadePlay',
];
const _paper = [
  'acad:paperDraft',
  'acad:paperSubmit',
  'acad:paperReply',
  'acad:paperDecision',
];
const approvedSeasonalEvents = {
  'festival:midAutumnRiddle': (true, 2),
  'festival:mooncake': (true, 2),
  'festival:nationalDay': (true, 3),
  'festival:hauntedHouse': (true, 4),
  'festival:halloweenPumpkin': (true, 4),
  'festival:thanksgivingKitchen': (true, 5),
  'festival:newYearDumpling': (true, 6),
  'festival:winterReturn': (false, 1),
  'festival:springPicnic': (false, 2),
  'festival:earthDay': (false, 3),
  'festival:mayDayTrip': (false, 4),
};
const _socialFestivals = {
  'festival:mooncake',
  'festival:thanksgivingKitchen',
  'festival:newYearDumpling',
};
const approvedCoreChoiceApplied = 'approvedCoreChoiceApplied';

String approvedActionFamily(String actionId) => switch (actionId) {
      'life' || 'club' => 'life',
      'social' || 'meal' => 'social',
      _ => actionId,
    };

bool approvedCoreEntry(String actionId, String? source) => switch (actionId) {
      'class' => source == null || source == 'gcc',
      'research' => source == null || source == 'lab',
      'life' => source == null || source == 'baySunset',
      'club' => source == null || source == 'expo',
      'social' || 'meal' => source == null || source == 'peerMeal',
      _ => false,
    };

int _stableFold(String id) =>
    id.codeUnits.fold(0, (n, ch) => ((n * 33) ^ ch) & 0x7fffffff);

/// Season is derived from the same term boundaries used by old outings.
List<String> approvedFestivalsForWeek(CampusRun run, String family) {
  final term = CampusRun.termForCampaignWeek(run.totalWeekPlayed);
  final sprint = run.campaignWeeks == 7;
  final (first, last) = sprint
      ? (run.totalWeekPlayed <= 5 ? (1, 5) : (6, 7))
      : CampusRun.campaignTermWeeks(term);
  final fall = sprint ? first == 1 : term.isEven;
  final week = run.totalWeekPlayed - first + 1;
  return [
    for (final entry in approvedSeasonalEvents.entries)
      if (entry.value.$1 == fall &&
          (entry.value.$2 - 1).clamp(0, last - first) + 1 <= week &&
          (family == 'life' || _socialFestivals.contains(entry.key)) &&
          run.sceneSeenCount(entry.key) == 0)
        entry.key,
  ].reversed.toList(growable: false);
}

/// Auto-shown seasonal festival for the current week (presented like weekly class).
ApprovedCampusEvent? autoFestivalForWeek(CampusRun run) {
  if (run.demo || run.phase == CampusPhase.finale) return null;
  if (run.roguelikeCounters['autoFestivalShownWeek'] == run.totalWeekPlayed) {
    return null;
  }
  final legacy = campusSeasonalOutingId(run);
  if (legacy != null) {
    final event = approvedCampusEventsById['legacyFestival:$legacy'];
    if (event != null &&
        run.sceneSeenCount(event.id) == 0 &&
        run.sceneSeenCount(legacy) == 0) {
      return event;
    }
  }
  final season = approvedFestivalsForWeek(run, 'life');
  if (season.isNotEmpty) {
    return approvedCampusEventsById[season.first];
  }
  return null;
}

ApprovedCampusEvent? selectApprovedCampusEvent(CampusRun run, String actionId,
    {String? sceneSource}) {
  if (!approvedCoreEntry(actionId, sceneSource) ||
      run.demo ||
      run.phase == CampusPhase.finale) {
    return null;
  }
  final family = approvedActionFamily(actionId);
  final pending = run.roguelikeCounters['approvedPending:$family'];
  if (run.roguelikeCounters['approvedPendingWeek:$family'] ==
          run.totalWeekPlayed &&
      pending != null) {
    final id = approvedCampusEventsById.keys
        .where((id) => _stableFold(id) == pending)
        .firstOrNull;
    if (id != null) return approvedCampusEventsById[id];
  }
  if (family == 'research') {
    for (final (i, id) in _paper.indexed) {
      if (run.memories.contains('approvedCompleted:$id')) continue;
      final count = run.roguelikeCounters['researchActionCount'] ?? 0;
      if (count >= (i + 1) * 2 &&
          (i == 0 ||
              run.memories.contains('approvedCompleted:${_paper[i - 1]}'))) {
        return approvedCampusEventsById[id];
      }
      break;
    }
  }
  final candidates = switch (family) {
    'class' => _studyFlow,
    'research' => _researchFlow,
    'life' when actionId == 'club' =>
      _lifeFlow.where((id) => id != 'outing:poolSwim').toList(),
    'life' => _lifeFlow,
    'social' => _socialFlow,
    _ => const <String>[],
  };
  if (candidates.isEmpty) return null;
  final freshThisWeek = candidates
      .where((id) =>
          run.roguelikeCounters['approvedOpenedWeek:$id'] !=
          run.totalWeekPlayed)
      .toList();
  final pool = freshThisWeek.isNotEmpty ? freshThisWeek : candidates;
  final ordinal = run.roguelikeCounters['approvedCoreStarts:$family'] ?? 0;
  final offset = (run.seed + run.totalWeekPlayed * 3 + ordinal) % pool.length;
  final rotated = [...pool.skip(offset), ...pool.take(offset)];
  int exposure(String id) {
    final seen = run.sceneSeenCount(id);
    final skillMajor =
        const {'amcs', 'ds', 'comp_design'}.contains(run.majorId) ||
            run.enrolledCourseIds
                .any((c) => c.startsWith('CS') || c.startsWith('DATA'));
    if (seen == 0) return 0;
    if (id.startsWith('workshop:') && seen < 12) return 1;
    if (skillMajor && (id == 'acad:algoRelay' || id == 'acad:mathModel')) {
      return 2 + seen ~/ 2;
    }
    return 2 + seen;
  }

  return approvedCampusEventsById[
      rotated.reduce((a, b) => exposure(a) <= exposure(b) ? a : b)];
}

/// Discovery is separate from completion: backing out keeps the footprint,
/// but reopening the same action does not re-roll the event or its artwork.
void recordApprovedCampusVisit(CampusRun run, ApprovedCampusEvent event,
    String actionId, String sceneKey) {
  final family = approvedActionFamily(actionId);
  final counters = run.roguelikeCounters;
  if (counters['approvedOpenedWeek:${event.id}'] == run.totalWeekPlayed) return;
  final index = event.sceneKeys.indexOf(sceneKey);
  if (index < 0) throw StateError('Invalid approved scene key');
  if (event.workshop && run.sceneSeenCount(event.id) == 0) {
    counters['approvedSceneStart:${event.id}'] = index;
  }
  counters['approvedOpenedWeek:${event.id}'] = run.totalWeekPlayed;
  counters['approvedOpenedScene:${event.id}'] = index;
  counters['approvedPending:$family'] = _stableFold(event.id);
  counters['approvedPendingWeek:$family'] = run.totalWeekPlayed;
  run.markSceneSeen(event.id);
  run.markSceneSeen(sceneKey);
}

/// The authored option replaces the base action's cost and payout, but does
/// not bypass the usual action progression, inventory or save transaction.
void settleApprovedCampusOption(CampusRun run, ApprovedCampusEvent event,
    String actionId, String sceneKey, DialogueChoice choice,
    {required bool earnedRewards,
    required int energyCap,
    double sparkMultiplier = 1}) {
  final family = approvedActionFamily(actionId);
  if (!event.sceneKeys.contains(sceneKey) ||
      !choice.choiceId.startsWith('${event.id}:')) {
    throw StateError('Invalid approved campus event settlement');
  }
  final cost = -choice.moneyDelta;
  final energy = choice.statDeltas['energy'] ?? 0;
  if (cost > run.money || -energy > run.energy) {
    throw StateError('Unaffordable option');
  }
  recordApprovedCampusVisit(run, event, actionId, sceneKey);
  final counters = run.roguelikeCounters;
  counters.remove('approvedPending:$family');
  counters.remove('approvedPendingWeek:$family');
  if (!event.id.startsWith('legacyFestival:')) {
    counters['approvedLastWeek:$family'] = run.totalWeekPlayed;
  }
  counters.update('approvedCoreStarts:$family', (n) => n + 1,
      ifAbsent: () => 1);
  counters[approvedCoreChoiceApplied] = 1;
  final energyDelta = earnedRewards || energy < 0 ? energy : 0;
  if (energyDelta < 0) {
    run.energy += energyDelta;
  } else if (energyDelta > 0 && run.energy < energyCap) {
    run.energy = (run.energy + energyDelta).clamp(0, energyCap);
  }
  if (cost > 0 || earnedRewards) {
    final moneyGain = choice.moneyDelta > 0 && earnedRewards
        ? CampusTaskBoardEngine.boostPositiveReward(
            run, 'money', choice.moneyDelta, sparkMultiplier)
        : choice.moneyDelta;
    run.money += moneyGain;
    if (moneyGain > 0) run.totalMoneyEarned += moneyGain;
  }
  if (earnedRewards) {
    final academicGain = CampusTaskBoardEngine.boostPositiveReward(
        run, 'academic', choice.statDeltas['academic'] ?? 0, sparkMultiplier);
    final techGain = CampusTaskBoardEngine.boostPositiveReward(
        run, 'tech', choice.statDeltas['tech'] ?? 0, sparkMultiplier);
    final socialGain = CampusTaskBoardEngine.boostPositiveReward(
        run, 'social', choice.statDeltas['social'] ?? 0, sparkMultiplier);
    run
      ..academic += academicGain
      ..tech += techGain
      ..social += socialGain;
    for (final entry in choice.counterDeltas.entries) {
      counters.update(entry.key, (n) => n + entry.value,
          ifAbsent: () => entry.value);
    }
    if (choice.requiredContactId case final id? when choice.contactDelta > 0) {
      run.socialNetwork
          .putIfAbsent(id, CampusNetworkNode.new)
          .addInteraction(event.id, points: choice.contactDelta);
    }
  }
  // All three options for each step leave that milestone complete, including
  // the authored late submission and partial-results alternatives.
  final memory = 'approvedCompleted:${event.id}';
  if (!run.memories.contains(memory)) run.memories.add(memory);
}
