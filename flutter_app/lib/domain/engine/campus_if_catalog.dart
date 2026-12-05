import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';

typedef CampusIfCondition = bool Function(CampusRun run, String actionId);

class CampusIfRoute {
  const CampusIfRoute({
    required this.id,
    required this.displayNameZh,
    required this.taskIds,
    required this.stage1ConditionText,
    required this.stage2ConditionText,
    required this.stage3ConditionText,
    required this.stage1Condition,
    required this.stage2Condition,
    required this.stage3Condition,
    required this.counterKey,
    required this.stageRewards,
  });

  final String id;
  final String displayNameZh;
  final Set<String> taskIds;
  final String stage1ConditionText;
  final String stage2ConditionText;
  final String stage3ConditionText;
  final CampusIfCondition stage1Condition;
  final CampusIfCondition stage2Condition;
  final CampusIfCondition stage3Condition;
  final String counterKey;
  final Map<int, Map<String, int>> stageRewards;

  DialogueScene get stage1Scene => DialogueScene(
        sceneId: 'if_${id}_stage1',
        speakerNameZh: displayNameZh,
        expressionTag: 'glitch_hint',
        linesZh: ['动画结束的一瞬，画面里有个细节像是在等你回头。'],
        choices: [
          DialogueChoice(
            choiceId: 'if_stage1_hook:$id',
            labelZh: '顺着不合常理的细节追问',
            advanceIfRouteId: id,
            isIfHook: true,
            resultTextZh: '$displayNameZh 留下了一道尚未解释的苗头。',
          ),
        ],
      );

  DialogueScene get stage2Scene => DialogueScene(
        sceneId: 'if_${id}_stage2',
        speakerNameZh: displayNameZh,
        expressionTag: 'glitch_active',
        linesZh: ['熟悉的校园突然错开半拍，这一次，异样没有立刻消失。'],
        choices: [
          DialogueChoice(
            choiceId: 'if_stage2_follow:$id',
            labelZh: '继续追下去',
            resultTextZh: '你记住了这次变异，并朝它更深处走了一步。',
          ),
          DialogueChoice(
            choiceId: 'if_stage2_observe:$id',
            labelZh: '先记下线索',
            resultTextZh: '你没有贸然行动，但那幅画面已经无法忘掉。',
          ),
        ],
      );

  DialogueScene get stage3Scene => DialogueScene(
        sceneId: 'if_${id}_stage3',
        speakerNameZh: displayNameZh,
        expressionTag: 'route_gate',
        linesZh: ['第 18 周之后，分岔终于完整显现。门后不再是普通校园。'],
        choices: [
          DialogueChoice(
            choiceId: 'if_stage3_enter:$id',
            labelZh: '踏入 $displayNameZh',
            advanceIfRouteId: id,
            isIfHook: true,
            resultTextZh: '你接受了这条世界线的终局。',
          ),
          DialogueChoice(
            choiceId: 'if_stage3_decline:$id',
            labelZh: '深吸一口气，先回正常校园',
            advanceIfRouteId: id,
            resultTextZh: '异样退到身后，你仍可以走完正常的第 24 周。',
          ),
        ],
      );
}

bool _equipped(CampusRun run, Iterable<String> ids) =>
    ids.any(run.equippedItemIds.contains);

bool _owned(CampusRun run, Iterable<String> ids) =>
    ids.any(run.ownedItemIds.contains);

int _counter(CampusRun run, String key) => run.roguelikeCounters[key] ?? 0;

int _networkLevel(CampusRun run, String key) =>
    run.socialNetwork[key]?.level ?? 0;

bool _between(int value, int minimum, int maximum) =>
    value >= minimum && value <= maximum;

final campusIfRoutes = List<CampusIfRoute>.unmodifiable([
  CampusIfRoute(
    id: 'pride',
    displayNameZh: '傲慢 IF',
    taskIds: const {'gcc', 'peer', 'hackSprint', 'courseShowcase'},
    stage1ConditionText: '学业达到 65，或佩戴 LaTeX / Notion 效率库',
    stage2ConditionText: '在课程协作或展示中继续追问',
    stage3ConditionText: '学业达到 80 且人际不高于 45',
    stage1Condition: (run, _) =>
        run.academic >= 65 ||
        _equipped(run, const {'latex_notion_library', 'latex_notion_kit'}),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => run.academic >= 80 && run.social <= 45,
    counterKey: 'pridePursuit',
    stageRewards: const {
      1: {'academic': 2},
      2: {'academic': 3},
      3: {'academic': 5},
    },
  ),
  CampusIfRoute(
    id: 'greed',
    displayNameZh: '强欲 IF',
    taskIds: const {'baseline', 'libraryCheckNotes', 'officeMap', 'srsPoster'},
    stage1ConditionText: '连续 2 周全选学业或科研且未休息',
    stage2ConditionText: '在资料、基线或海报任务中继续加码',
    stage3ConditionText: '学业 85、技术 75 且精力不高于 45',
    stage1Condition: (run, _) => _counter(run, 'academicOnlyWeeks') >= 2,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >= 85 && run.tech >= 75 && run.energy <= 45,
    counterKey: 'greedPursuit',
    stageRewards: const {
      1: {'academic': 2},
      2: {'tech': 3},
      3: {'academic': 4, 'tech': 4},
    },
  ),
  CampusIfRoute(
    id: 'sloth',
    displayNameZh: '怠惰 IF',
    taskIds: const {'lessonOffline', 'tieredShorts', 'dormCoop'},
    stage1ConditionText: '精力不高于 60，或佩戴直播间粉丝牌',
    stage2ConditionText: '在离线课程、短视频或宿舍联机中沉下去',
    stage3ConditionText: '摸鱼或看播至少 4 次且学业不高于 65',
    stage1Condition: (run, _) =>
        run.energy <= 60 || _equipped(run, const {'stream_fan_badge'}),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'idleStreamCount') >= 4 && run.academic <= 65,
    counterKey: 'idleStreamCount',
    stageRewards: const {
      1: {'energy': 5},
      2: {'social': 2},
      3: {'energy': 12},
    },
  ),
  CampusIfRoute(
    id: 'vainglory',
    displayNameZh: '虚饰 IF',
    taskIds: const {'baySunset', 'shareTable', 'shanghaiDay'},
    stage1ConditionText: '佩戴 CCD、云台，或累计打卡至少 2 次',
    stage2ConditionText: '在日落、拼桌或城市短途里继续经营镜头',
    stage3ConditionText: '人际 65 且发帖或打卡至少 4 次',
    stage1Condition: (run, _) =>
        _equipped(run, const {'retro_ccd_camera', 'handheld_gimbal'}) ||
        _counter(run, 'checkinCount') >= 2,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.social >= 65 && _counter(run, 'postCheckinCount') >= 4,
    counterKey: 'postCheckinCount',
    stageRewards: const {
      1: {'social': 2},
      2: {'social': 3},
      3: {'social': 6},
    },
  ),
  CampusIfRoute(
    id: 'gluttony',
    displayNameZh: '暴食 IF',
    taskIds: const {'majorMixer', 'gradPhoto', 'officeMap', 'cafe'},
    stage1ConditionText: '学长或学姐人脉 Lv2，且持有旧 U 盘',
    stage2ConditionText: '连续照搬对方课表与咖啡习惯',
    stage3ConditionText: '模仿计数至少 3',
    stage1Condition: (run, _) =>
        _networkLevel(run, 'senior') >= 2 &&
        _owned(run, const {'senior_usb_drive', 'senior_usb'}),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => _counter(run, 'imitationCount') >= 3,
    counterKey: 'imitationCount',
    stageRewards: const {
      1: {'academic': 1, 'tech': 1},
      2: {'academic': 2},
      3: {'academic': 4},
    },
  ),
  CampusIfRoute(
    id: 'lust',
    displayNameZh: '色欲 IF',
    taskIds: const {'dateMeet', 'peerMeal', 'peerInvite', 'outing'},
    stage1ConditionText: '与至少 2 位心动对象互动，或佩戴 Galgame 攻略笔记',
    stage2ConditionText: '在约饭、邀约与出游中维持多条心动线',
    stage3ConditionText: '人际 75 且多线心动标记至少 3',
    stage1Condition: (run, _) =>
        run.crushTargets.values
                .where((target) => target.familiarityPoints > 0)
                .length >=
            2 ||
        _equipped(run, const {'galgame_guide', 'galgame_notes'}),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.social >= 75 && _counter(run, 'multiCrushFlags') >= 3,
    counterKey: 'multiCrushFlags',
    stageRewards: const {
      1: {'social': 2},
      2: {'social': 3},
      3: {'social': 6},
    },
  ),
  CampusIfRoute(
    id: 'advent',
    displayNameZh: '降临 IF',
    taskIds: const {'lab', 'data', 'demoProjection'},
    stage1ConditionText: '技术 35，或佩戴云端 GPU 且持有本地开源小模型',
    stage2ConditionText: '实验室与大屏演示出现 AI 抢光标互动',
    stage3ConditionText: '技术 65 且模型进化至少 2 次',
    stage1Condition: (run, _) =>
        run.tech >= 35 ||
        (_equipped(run, const {'cloud_gpu_pack'}) &&
            _owned(run, const {'local_open_model'})),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.tech >= 65 && _counter(run, 'modelEvolutionCount') >= 2,
    counterKey: 'modelEvolutionCount',
    stageRewards: const {
      1: {'tech': 2},
      2: {'tech': 4},
      3: {'tech': 7},
    },
  ),
  CampusIfRoute(
    id: 'galaxy_railway',
    displayNameZh: '银河铁道 IF',
    taskIds: const {'noodlePickup', 'baySunset', 'filmScoreRoom', 'rain'},
    stage1ConditionText: '精力不高于 35 时听见深夜匿名电台',
    stage2ConditionText: '弹幕与现实逐渐倒置',
    stage3ConditionText: '电台推进 2 次，并在大渔湾或雨夜触发终局',
    stage1Condition: (run, _) => run.energy <= 35,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, actionId) =>
        _counter(run, 'lateNightRadioCount') >= 2 &&
        const {'baySunset', 'rain'}.contains(actionId),
    counterKey: 'lateNightRadioCount',
    stageRewards: const {
      1: {'energy': 4},
      2: {'social': 2},
      3: {'energy': 10},
    },
  ),
  CampusIfRoute(
    id: 'wrath',
    displayNameZh: '愤怒 IF',
    taskIds: const {'makeupReview', 'cloudHold', 'peer', 'gcc'},
    stage1ConditionText: '连续遭遇故障，或低精力时选择硬刚',
    stage2ConditionText: '在故障与冲突中继续正面回击',
    stage3ConditionText: '硬刚至少 3 次且人际不高于 40',
    stage1Condition: (run, _) =>
        _counter(run, 'consecutiveNegativeEvents') >= 2 ||
        (run.energy <= 40 && _counter(run, 'hardReplyCount') >= 1),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'hardReplyCount') >= 3 && run.social <= 40,
    counterKey: 'hardReplyCount',
    stageRewards: const {
      1: {'tech': 1},
      2: {'academic': 2},
      3: {'tech': 5},
    },
  ),
  CampusIfRoute(
    id: 'envy',
    displayNameZh: '嫉妒 IF',
    taskIds: const {
      'courseShowcase',
      'srsPoster',
      'algoRelay',
      'libraryCheckNotes',
    },
    stage1ConditionText: '竞争者 Lv2，且学业或技术处于 65 至 88',
    stage2ConditionText: '每次都在竞争者之后暗中加码',
    stage3ConditionText: '追逐计数至少 3',
    stage1Condition: (run, _) =>
        _networkLevel(run, 'rival') >= 2 &&
        (_between(run.academic, 65, 88) || _between(run.tech, 65, 88)),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => _counter(run, 'chaseCount') >= 3,
    counterKey: 'chaseCount',
    stageRewards: const {
      1: {'academic': 1, 'tech': 1},
      2: {'academic': 2, 'tech': 2},
      3: {'academic': 4, 'tech': 4},
    },
  ),
  CampusIfRoute(
    id: 'streamer',
    displayNameZh: '主播 IF',
    taskIds: const {'dormCoop', 'studyRoomCoop', 'expo', 'fair'},
    stage1ConditionText: '佩戴电竞外设，或接私单至少 2 次',
    stage2ConditionText: '在宿舍、学习室与活动现场推进副业',
    stage3ConditionText: '累计收入 1200 且副业推进至少 2 次',
    stage1Condition: (run, _) =>
        _equipped(run, const {'esports_accelerator', 'esports_gear_box'}) ||
        _counter(run, 'freelanceCount') >= 2,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.totalMoneyEarned >= 1200 &&
        _counter(run, 'sideHustleProgress') >= 2,
    counterKey: 'sideHustleProgress',
    stageRewards: const {
      1: {'money': 60},
      2: {'money': 100},
      3: {'money': 200},
    },
  ),
  CampusIfRoute(
    id: 'wanderer',
    displayNameZh: '漫游 IF',
    taskIds: const {'travel', 'shanghaiDay', 'hangzhouDay', 'wuhanVisit'},
    stage1ConditionText: '累计外出旅行至少 3 次',
    stage2ConditionText: '在不同城市继续偏离固定日程',
    stage3ConditionText: '金钱 600，且厌倦日常或出游至少 5 次',
    stage1Condition: (run, _) => _counter(run, 'travelCount') >= 3,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.money >= 600 &&
        (run.chosenSeasonPlans.contains('bored_of_routine') ||
            _counter(run, 'travelCount') >= 5),
    counterKey: 'travelCount',
    stageRewards: const {
      1: {'social': 2},
      2: {'energy': 5},
      3: {'social': 5, 'energy': 8},
    },
  ),
]);

final campusIfRoutesById = Map<String, CampusIfRoute>.unmodifiable({
  for (final route in campusIfRoutes) route.id: route,
});
