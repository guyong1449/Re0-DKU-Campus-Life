import '../engine/campus_balance_config.dart';
import '../engine/campus_fallback_policy.dart';
import '../engine/campus_if_catalog.dart';
import '../engine/campus_catalog.dart'
    show
        campusCanonicalClassmateIds,
        campusRelationshipContactId,
        campusWorkshopSceneEditions,
        resolveCampusStoryNames;
import '../engine/campus_weekly_class.dart';
import '../engine/major_catalog.dart';
import '../models/campus_content_tag.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_story_event.dart';

class ApprovedCampusChoice {
  const ApprovedCampusChoice(this.label, this.result, this.miss, this.deltas,
      this.required, this.riskStat,
      {this.outcomeSceneKey});
  final (String, String) label, result;
  final (String, String)? miss;
  final Map<String, int> deltas, required;
  final String? riskStat;
  final String? outcomeSceneKey;
}

class ScheduledCampusStory extends CampusStoryEvent {
  const ScheduledCampusStory(
      super.id, super.title, super.opening, this.role, this.scene, this.choices,
      {this.tags = const {}, required this.cast});
  @override
  final CampusStoryCast cast;
  (String, String) get body => opening;
  @override
  String get sceneId => id;
  @override
  (String, String) get speaker => switch (cast) {
        CampusRoleStoryCast(name: final name?) => name,
        _ => role ?? ('', ''),
      };
  final (String, String)? role;
  final String? scene;
  final List<ApprovedCampusChoice> choices;
  final Set<CampusContentTag> tags;

  bool get _majorConference => id == 'acad:ballroomConference';

  (String, String) bodyFor(CampusRun run) {
    if (!_majorConference) return body;
    final topic = _majorConferenceTopics[run.majorId] ??
        CampusFallbackPolicy.failMissingConfig(
          'scheduledStory.majorConferenceTopic',
          'Missing conference topic for majorId "${run.majorId}"',
        );
    return (
      'You find an open seat at a round table. Today’s session is about ${topic.$1}. The person next to you slides the program over. Behind the tables, presenters are pinning up their posters.',
      '你在圆桌旁找了个空位。今天这一场讲的是「${topic.$2}」。同桌把会议日程推过来，后排还有人在贴研究海报。',
    );
  }

  @override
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
    if (!workshop) throw StateError('Missing scene binding for $id');
    return campusWorkshopSceneEditions(id.substring('workshop:'.length))
        .map((edition) => edition.key)
        .toList(growable: false);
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
    final mix = approvedStoryHash('${run.seed}/${run.totalWeekPlayed}/$id');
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
    if (courses.isNotEmpty) {
      return courses[(run.totalWeekPlayed - 1) % courses.length];
    }
    final coreCourses = majorPack(run.majorId).coreCourseIds;
    return coreCourses.isEmpty ? null : coreCourses.first;
  }

  int _energyDelta(CampusRun run, ApprovedCampusChoice spec) {
    final base = spec.deltas['energy'] ?? 0;
    final isResearch = approvedResearchFlow.contains(id) || approvedPaperFlow.contains(id);
    if (base < 0 && isResearch && WeeklyClassBuff.practice.remaining(run) > 0) {
      return (base + WeeklyClassBuff.labEnergyDiscount).clamp(base, 0);
    }
    return base;
  }

  @override
  DialogueScene dialogueFor(CampusRun run) {
    final course = facultyCourse(run);
    final roleCast = cast;
    final activeProf = course == null &&
            roleCast is CampusRoleStoryCast &&
            roleCast.styleKey == 'professor:@active'
        ? run.activeProfessor()
        : null;
    final rawCourseProf = course != null ? run.instructor(course) : null;
    final professorContactId = rawCourseProf != null
        ? 'professor:${rawCourseProf.$2}'
        : (activeProf == null ? null : 'professor:${activeProf.$1}');
    final canonicalClassmateId = professorContactId == null &&
            roleCast is CampusRoleStoryCast &&
            !isCampusSceneOnlyActorKey(roleCast.styleKey)
        ? () {
            final normalized =
                campusRelationshipContactId(run, roleCast.styleKey);
            return campusCanonicalClassmateIds(run).contains(normalized)
                ? normalized
                : null;
          }()
        : null;
    final contactId = professorContactId ?? canonicalClassmateId;
    final speaker = course != null
        ? run.instructorDisplayName(course)
        : (activeProf?.$2 ??
            (canonicalClassmateId != null
                ? run.classmateName(canonicalClassmateId)
                : this.speaker));
    final (copyEn, copyZh) = bodyFor(run);
    String resolveZh(String value) =>
        resolveCampusStoryNames(run, value, chinese: true);
    String resolveEn(String value) => resolveCampusStoryNames(run, value);
    return DialogueScene(
      sceneId: id,
      contactId: contactId,
      speakerNameEn: resolveEn(speaker.$1),
      speakerNameZh: resolveZh(speaker.$2).trim(),
      expressionTag: tags.contains(CampusContentTag.romanticDate)
          ? 'shy'
          : id.startsWith('outing:')
              ? 'warm'
              : 'quiet',
      linesEn: [resolveEn(copyEn)],
      linesZh: [resolveZh(copyZh)],
      choices: [
        for (final (index, spec) in choices.indexed)
          DialogueChoice(
            choiceId: '$id:$index',
            outcomeSceneKey: spec.outcomeSceneKey,
            tags: tags,
            labelEn: resolveEn(spec.label.$1),
            labelZh: resolveZh(spec.label.$2),
            resultTextEn: resolveEn(spec.result.$1),
            resultTextZh: resolveZh(spec.result.$2),
            riskStat: spec.riskStat,
            riskNearTextEn:
                spec.miss == null ? null : resolveEn(spec.miss!.$1),
            riskNearTextZh:
                spec.miss == null ? null : resolveZh(spec.miss!.$2),
            riskMissTextEn:
                spec.miss == null ? null : resolveEn(spec.miss!.$1),
            riskMissTextZh:
                spec.miss == null ? null : resolveZh(spec.miss!.$2),
            requiredStats: {
              ...spec.required,
              if (-_energyDelta(run, spec) > (spec.required['energy'] ?? 0))
                'energy': -_energyDelta(run, spec),


            },
            statDeltas: {
              for (final entry in spec.deltas.entries)
                if (entry.key != 'money' &&
                    entry.key != 'crossMajorCourseCount')
                  entry.key: entry.key == 'energy'
                      ? _energyDelta(run, spec)
                      : entry.key == 'social'
                          ? CampusBalanceConfig.scaleApprovedSocialGain(
                              entry.value,
                              sprint: run.campaignWeeks <=
                                  CampusBalanceConfig.sprintCampaignWeeks,
                            )
                          : entry.value,
            },
            storyTags: [
              if (id == 'outing:podcastLive' &&
                  index != 2 &&
                  !campusIsGalaxyListenerLocked(run))
                'mem:started_stream',
            ],
            counterDeltas: {
              if (id == 'outing:podcastLive' &&
                  index != 2 &&
                  !campusIsGalaxyListenerLocked(run))
                'galaxyCount': 1,
              if (spec.deltas['crossMajorCourseCount'] case final value?
                  when tags.contains(CampusContentTag.crossMajor))
                'crossMajorCourseCount': value,
            },
            moneyDelta: spec.deltas['money'] ?? 0,
            fixedEffects: true,
            contactDelta:
                faculty ? CampusBalanceConfig.approvedFacultyAffinityGain : 0,
            requiredContactId: professorContactId,
          ),
      ],
    );
  }
}

const _majorConferenceTopics = <String, (String, String)>{
  'undecided': (
    'how different disciplines frame the same campus question',
    '不同学科怎样看待同一个校园问题'
  ),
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

const approvedResearchFlow = [
  'workshop:research',
  'acad:mathModel',
  'acad:makerShow',
  'acad:ballroomConference',
  'acad:srsPoster',
  'acad:cctTheaterTalk',
];
const approvedClubFlow = [
  'acad:algoRelay',
];
const approvedPaperFlow = [
  'acad:paperDraft',
  'acad:paperSubmit',
  'acad:paperReply',
  'acad:paperDecision',
];
int approvedStoryHash(String id) =>
    id.codeUnits.fold(0, (n, ch) => ((n * 33) ^ ch) & 0x7fffffff);

/// Season is derived from the same term boundaries used by old outings.
