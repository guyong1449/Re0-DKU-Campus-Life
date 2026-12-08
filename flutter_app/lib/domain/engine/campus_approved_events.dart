import '../models/campus_content_tag.dart';
import '../models/campus_spark_context.dart';
import 'campus_balance_config.dart';
import 'campus_catalog.dart';
import 'campus_engine.dart';
import 'campus_weekly_class.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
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
      this.id, this.title, this.body, this.role, this.scene, this.choices, {this.tags = const {}});
  final String id;
  final (String, String) title, body;
  final (String, String)? role;
  final String? scene;
  final List<ApprovedCampusChoice> choices;
  final Set<CampusContentTag> tags;

  bool get _majorConference => id == 'acad:ballroomConference';

  (String, String) bodyFor(CampusRun run) {
    if (!_majorConference) return body;
    final topic = _majorConferenceTopics[run.majorId] ??
        ('how different fields test an idea', '不同专业怎么检验一个想法');
    return (
      'You find an open seat at a round table. Today’s session is about ${topic.$1}. The person next to you slides the program over. Behind the tables, presenters are pinning up their posters.',
      '你在圆桌旁找了个空位。今天这一场讲的是「${topic.$2}」。同桌把会议日程推过来，后排还有人在贴研究海报。',
    );
  }

  (String, String)? get location => switch (id) {
        'festival:midAutumnRiddle' => (
            'Autumn night · Campus plaza',
            '秋夜 · 校园广场'
          ),
        'acad:ballroomConference' => ('AB Ballroom', 'AB 宴会厅'),
        'acad:srsPoster' => ('Student research poster session', 'SRS 学生研究海报展'),
        'acad:cctTheaterTalk' => ('CCT · Third-floor theater', 'CCT 三楼剧场'),
        'festival:baySpringFireworks' => (
            'Lunar New Year · Dayuwan waterfront',
            '春节夜 · 大渔湾湖边'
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
    final (copyEn, copyZh) = bodyFor(run);
    return DialogueScene(
      sceneId: id,
      contactId: course == null ? null : 'professor:${speaker!.$2}',
      speakerNameEn: speaker?.$1 ?? '',
      speakerNameZh: speaker?.$2 ?? '',
      expressionTag: 'focused',
      linesEn: [copyEn],
      linesZh: [copyZh],
      choices: [
        for (final (index, spec) in choices.indexed)
          DialogueChoice(
            choiceId: '$id:$index',
            tags: tags,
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
              if (spec.deltas['crossMajorCourseCount'] case final value?
                  when tags.contains(CampusContentTag.crossMajor))
                'crossMajorCourseCount': value,
            },
            moneyDelta: spec.deltas['money'] ?? 0,
            fixedEffects: true,
            contactDelta:
                faculty ? CampusBalanceConfig.approvedFacultyAffinityGain : 0,
            requiredContactId:
                course == null ? null : 'professor:${speaker!.$2}',
          ),
      ],
    );
  }
}

final approvedLegacyFestivalEvents = <ApprovedCampusEvent>[];

const _majorConferenceTopics = <String, (String, String)>{
  'amcs': ('making numerical work reproducible', '怎么让数值实验可以复现'),
  'ds': ('how sampling changes a prediction', '抽样方式怎样改变预测结果'),
  'comp_design': ('how people navigate interactive spaces', '人在交互空间里怎么找方向'),
  'mol_bio': ('measuring how cells respond to stress', '怎样测量细胞的应激反应'),
  'materials': ('how surface treatments affect wear', '表面处理怎样改变材料的磨损'),
  'env_sci': ('tracking nutrients in campus waterways', '如何追踪校园水体里的营养盐'),
  'global_health': ('who can reach a primary care clinic', '谁能方便地看上基层门诊'),
  'behavioral': ('how defaults influence decisions', '默认选项怎样影响人的决定'),
  'econ_pe': ('how transit access affects local businesses', '交通可达性怎样影响沿线商户'),
  'ppe': ('what a fair allocation rule protects', '公平的分配规则究竟在保护什么'),
  'inst_gov': ('what changes when a local policy is put into practice', '地方政策落地以后哪里发生了变化'),
  'cultures_soc': ('how people share space in a neighborhood', '邻里怎样共享公共空间'),
  'media_arts': ('how sound reshapes a spectator’s experience', '声音怎样改变观众的观看体验'),
  'humanities': ('reading the same archive from different perspectives', '同一份档案怎样读出不同的历史'),
  'global_china': ('how local cities relate to regional trade', '地方城市怎样参与区域贸易'),
};

const _photoAcademicEvents = [
  ApprovedCampusEvent(
    'acad:ballroomConference',
    ('Academic Conference', '学术会议'),
    (
      'You find a seat at a round table. Along the back wall, presenters are pinning up their posters.',
      '你在圆桌旁找了个空位。靠后墙的展板旁，还有人在贴研究海报。',
    ),
    ('Tablemate', '同桌'),
    'ballroomConference',
    [
      ApprovedCampusChoice(
        ('Listen and talk through one question with the table', '听完主讲，和同桌对一下刚才的疑问'),
        ('Your tablemate circles the part of the study you were puzzled by, then uses an example to explain why it matters.', '同桌圈出你没听懂的那一步，拿了个例子讲清楚为什么那一步重要。'),
        null, {'academic': 3, 'social': 1, 'energy': -4}, {}, null,
      ),
      ApprovedCampusChoice(
        ('Walk the poster rows after the talk', '散场后去展板那边看看'),
        ('A presenter shows you the raw figure behind the plot; it makes much more sense now.', '展板旁的人给你翻出图表背后的原图，你这才看明白。'),
        null, {'tech': 3, 'social': 2, 'energy': -5}, {}, null,
      ),
    ],
  ),
  ApprovedCampusEvent(
    'acad:srsPoster',
    ('SRS Poster Session', 'SRS 研究海报展'),
    (
      'You straighten the blue-and-white poster on its stand. A student stops at the figure in the middle and asks, “What changed between these two groups?”',
      '你把立式展架上的蓝白海报扶正。有人停在中间那张图前问：“这两组之间，你们只改了哪个条件？”',
    ),
    ('Poster visitor', '看展的同学'),
    'srsPoster',
    [
      ApprovedCampusChoice(
        ('Point to the figure and explain one result', '指着图讲清一个结果'),
        ('They follow the comparison and ask for the title of the paper.', '对方顺着图看明白了，还把论文题目记了下来。'),
        null, {'academic': 3, 'social': 2, 'energy': -4}, {}, null,
      ),
      ApprovedCampusChoice(
        ('Ask what was unclear and mark it for revision', '问哪里看不明白，记下来回去改'),
        ('You write a clearer legend in the margin before the next visitor arrives.', '下一位观众过来之前，你在页边先写下了更清楚的图例。'),
        null, {'tech': 3, 'social': 1, 'energy': -4}, {}, null,
      ),
    ],
  ),
  ApprovedCampusEvent(
    'acad:cctTheaterTalk',
    ('A Talk in the CCT Theater', '去 CCT 三楼剧场听讲座'),
    (
      'You head down the stepped aisle and take a seat halfway to the stage. During the talk, a figure on the screen makes you think of a problem you have been working on.',
      '你顺着台阶往下走，在离舞台还有一半的地方坐下。听到一半，屏幕上一张图让你想起自己正在做的题。',
    ),
    ('Classmate', '同学'),
    'cctTheaterTalk',
    [
      ApprovedCampusChoice(
        ('Write down the connection before you forget', '趁没忘，把想到的联系记下来'),
        ('Your note ends with one concrete thing to try tomorrow.', '你在笔记最后补了一条，打算明天就试试。'),
        null, {'academic': 2, 'tech': 2, 'energy': -4}, {}, null,
      ),
      ApprovedCampusChoice(
        ('Compare notes with your classmate on the way out', '散场时和同学对一对笔记'),
        ('You each caught a different part of the answer.', '你们两个人正好各记下了回答的一半。'),
        null, {'academic': 2, 'social': 2, 'energy': -4}, {}, null,
      ),
    ],
  ),
];

const _baySpringFireworks = ApprovedCampusEvent(
  'festival:baySpringFireworks',
  ('Fireworks at Dayuwan', '大渔湾看春节烟花'),
  (
    'The trees across Dayuwan flash gold. A beat later the sound rolls across the water, and your friend tugs your sleeve: “Look, they’re starting again!”',
    '大渔湾对岸的树突然亮了一下，过了一拍，响声才从水面传过来。朋友拽拽你的袖子：“看，又要放了！”',
  ),
  ('Friend', '朋友'),
  'baySpringFireworks',
  [
    ApprovedCampusChoice(
      ('Stay by the lake for one more round', '在湖边再站一会儿，看完这一轮'),
      ('When the last sparks go out, you can hear the water again.', '最后几点火星落下去，湖边又能听见水声了。'),
      null, {'energy': 2, 'social': 2}, {}, null,
    ),
    ApprovedCampusChoice(
      ('Take a picture for the group chat', '拍一张发到群里'),
      ('The photo comes out a little blurry. Everyone still asks which spot you found.', '照片有点糊，群里还是有人问你在哪儿找到的这个位置。'),
      null, {'social': 3}, {}, null,
    ),
  ],
);

final approvedCampusEventsById = {
  for (final e in [
    ...approvedCampusEvents, ...approvedLegacyFestivalEvents,
  ])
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
  'acad:ballroomConference',
  'acad:srsPoster',
  'acad:cctTheaterTalk',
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
  'festival:baySpringFireworks': (false, 1),
  'festival:springPicnic': (false, 2),
  'festival:earthDay': (false, 3),
  'festival:mayDayTrip': (false, 4),
};
const _socialFestivals = {
  'festival:mooncake',
  'festival:thanksgivingKitchen',
  'festival:newYearDumpling',
};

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

/// Fixed semester-node campus milestones (auto-shown like seasonal festivals).
const approvedScheduledMilestones = <String, (bool, int)>{
  'acad:majorMixer': (true, 1),
  'outing:goobneChicken': (true, 4),
  'outing:cultureFest': (true, 5),
  'outing:xjtluCup': (true, 6),
  'outing:wuhanCherry': (false, 1),
  'outing:nyuQiantan': (false, 4),
  'acad:srsPoster': (false, 5),
  'acad:ballroomConference': (false, 6),
};

List<String> approvedMilestonesForWeek(CampusRun run) {
  final term = CampusRun.termForCampaignWeek(run.totalWeekPlayed);
  final sprint = run.campaignWeeks == 7;
  final (first, last) = sprint
      ? (run.totalWeekPlayed <= 5 ? (1, 5) : (6, 7))
      : CampusRun.campaignTermWeeks(term);
  final fall = sprint ? first == 1 : term.isEven;
  final week = run.totalWeekPlayed - first + 1;
  return [
    for (final entry in approvedScheduledMilestones.entries)
      if (entry.value.$1 == fall &&
          (entry.value.$2 - 1).clamp(0, last - first) + 1 <= week &&
          isApprovedEventUnlockedForWeek(run, entry.key) &&
          run.sceneSeenCount(entry.key) == 0)
        entry.key,
  ];
}

/// Auto-shown seasonal festival or fixed semester milestone for the current week.
ApprovedCampusEvent? autoFestivalForWeek(CampusRun run) {
  if (run.demo || run.phase == CampusPhase.finale) return null;
  if (run.roguelikeCounters['autoFestivalShownWeek'] == run.totalWeekPlayed) {
    return null;
  }
  final season = approvedFestivalsForWeek(run, 'life');
  if (season.isNotEmpty) {
    return approvedCampusEventsById[season.first];
  }
  final milestones = approvedMilestonesForWeek(run);
  if (milestones.isNotEmpty) {
    return approvedCampusEventsById[milestones.first];
  }
  return null;
}

const approvedInterSchoolEvents = {
  'outing:nyuQiantan',
  'outing:xjtluCup',
  'outing:wuhanCherry',
};

const approvedOffCampusPersonalEvents = {
  'outing:bayBoardGame',
  'outing:mammamiaPizza',
  'outing:goobneChicken',
  'outing:arcadePlay',
  'outing:kunquOpera',
  'outing:theatreBackstage',
};

int interSchoolUnlockWeek(CampusRun run) => run.campaignWeeks <= 7 ? 3 : 4;

bool isApprovedEventUnlockedForWeek(CampusRun run, String id) {
  final week = run.totalWeekPlayed;
  if (approvedInterSchoolEvents.contains(id)) {
    return week >= interSchoolUnlockWeek(run);
  }
  if (approvedOffCampusPersonalEvents.contains(id)) return week >= 2;
  return true;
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
        .where((id) =>
            _stableFold(id) == pending &&
            isApprovedEventUnlockedForWeek(run, id))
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
  final rawCandidates = switch (family) {
    'class' => _studyFlow,
    'research' => _researchFlow,
    'life' when actionId == 'club' =>
      _lifeFlow.where((id) => id != 'outing:poolSwim').toList(),
    'life' => _lifeFlow,
    'social' => _socialFlow,
    _ => const <String>[],
  };
  final candidates = rawCandidates
      .where((id) => isApprovedEventUnlockedForWeek(run, id))
      .toList(growable: false);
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
    double sparkMultiplier = 1,
    CampusSparkContext? sparkContext}) {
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
  final energyDelta = earnedRewards || energy < 0 ? energy : 0;
  if (energyDelta < 0) {
    run.energy += energyDelta;
  } else if (energyDelta > 0 && run.energy < energyCap) {
    run.energy = (run.energy + energyDelta).clamp(0, energyCap);
  }
  if (cost > 0 || earnedRewards) {
    final moneyGain = choice.moneyDelta > 0 && earnedRewards
        ? CampusSparkEngine.boostPositiveReward(
            run, 'money', choice.moneyDelta, sparkMultiplier, sparkContext: sparkContext)
        : choice.moneyDelta;
    CampusRoguelikeEngine.applyMoneyDelta(run, moneyGain);
  }
  if (earnedRewards) {
    final academicGain = CampusSparkEngine.boostPositiveReward(
        run, 'academic', choice.statDeltas['academic'] ?? 0, sparkMultiplier, sparkContext: sparkContext);
    final techGain = CampusSparkEngine.boostPositiveReward(
        run, 'tech', choice.statDeltas['tech'] ?? 0, sparkMultiplier, sparkContext: sparkContext);
    final socialGain = CampusSparkEngine.boostPositiveReward(
        run, 'social', choice.statDeltas['social'] ?? 0, sparkMultiplier, sparkContext: sparkContext);
    run
      ..academic += academicGain
      ..tech += techGain
      ..social += socialGain;
    for (final entry in choice.counterDeltas.entries) {
      counters.update(entry.key, (n) => n + entry.value,
          ifAbsent: () => entry.value);
    }
    for (final tag in choice.storyTags) {
      if (!run.memories.contains(tag)) run.memories.add(tag);
    }
    if (choice.requiredContactId case final id? when choice.contactDelta > 0) {
      recordCampusContactInteraction(
        run.socialNetwork, id, event.id, choice.contactDelta,
      );
    }
  }
  // All three options for each step leave that milestone complete, including
  // the authored late submission and partial-results alternatives.
  final memory = 'approvedCompleted:${event.id}';
  if (!run.memories.contains(memory)) run.memories.add(memory);
}
