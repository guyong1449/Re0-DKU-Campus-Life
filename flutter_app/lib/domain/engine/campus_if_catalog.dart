import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';

typedef CampusIfCondition = bool Function(CampusRun run, String actionId);
typedef CampusIfStoryCopy = ({
  String nameEn,
  String stage1Zh,
  String stage1En,
  String stage2Zh,
  String stage2En,
  String stage3Zh,
  String stage3En,
});

const campusIfStoryCopies = <String, CampusIfStoryCopy>{
  'pride': (
    nameEn: 'Pride IF',
    stage1Zh: '展示结束后，掌声像隔着玻璃。你只记得那处没人发现的推导。',
    stage1En:
        'After the showcase, the applause sounds behind glass. You remember only the derivation nobody noticed.',
    stage2Zh: '队友的光标逐个熄灭，文档却自动把你的名字移到了最上方。',
    stage2En:
        'Your teammates’ cursors go dark one by one, while the document moves your name to the top.',
    stage3Zh: '空教室里只剩满分投影。它问：如果不再需要任何人，你还愿意赢吗？',
    stage3En:
        'Only a perfect score remains on the projector. It asks: if you need nobody, do you still want to win?',
  ),
  'greed': (
    nameEn: 'Greed IF',
    stage1Zh: '待办清单自己多出一行：再做一点，就能把今天也变成筹码。',
    stage1En:
        'The task list adds a line by itself: do a little more, and today can become another bargaining chip.',
    stage2Zh: '资料库的页数没有尽头，每一次勾选都让明天显得更不够用。',
    stage2En:
        'The archive has no last page. Every checked box makes tomorrow feel even smaller.',
    stage3Zh: '所有窗口都在向你索要最后一次加码，连精力条也被标上了价格。',
    stage3En:
        'Every window asks for one final raise, and even your energy bar now carries a price.',
  ),
  'sloth': (
    nameEn: 'Sloth IF',
    stage1Zh: '课程视频停在缓冲圈里，宿舍的天花板却慢慢变得比屏幕更清晰。',
    stage1En:
        'The lecture freezes in a loading circle while the dorm ceiling becomes clearer than the screen.',
    stage2Zh: '下一条短视频开始前，时间线替你划掉了一个本来要去的地方。',
    stage2En:
        'Before the next short video begins, the timeline crosses out somewhere you meant to go.',
    stage3Zh: '门外响起上课铃，床铺向下陷成一座柔软、安静又没有 DDL 的岛。',
    stage3En:
        'A class bell rings outside as the bed sinks into a soft, quiet island without deadlines.',
  ),
  'vainglory': (
    nameEn: 'Vainglory IF',
    stage1Zh: '照片里的日落比现实更饱和，评论区先替你决定了这一天值不值得。',
    stage1En:
        'The sunset is richer in the photo than in life, and the comments decide whether the day mattered.',
    stage2Zh: '镜头每次亮起，同行人的脸就更像背景，直到他们的声音也被自动降噪。',
    stage2En:
        'Each time the camera wakes, your companions become more like scenery until their voices are noise-cancelled.',
    stage3Zh: '取景框里站着一个从未狼狈过的你。它伸手要交换真实的那一个。',
    stage3En:
        'Inside the frame stands a version of you who was never awkward. It offers to trade places.',
  ),
  'gluttony': (
    nameEn: 'Gluttony IF',
    stage1Zh: '旧 U 盘里不只有课表，还有对方每周买咖啡的时间和习惯坐的位置。',
    stage1En:
        'The old USB holds more than a timetable: coffee times, favorite seats, and an entire weekly rhythm.',
    stage2Zh: '你点了相同的冰美式，选了相同的课，连疲惫都开始像借来的。',
    stage2En:
        'You order the same iced Americano and take the same classes until even your exhaustion feels borrowed.',
    stage3Zh: '镜子里的你戴着对方的笑。真正属于你的口味，只剩一小口没有咽下。',
    stage3En:
        'The mirror wears their smile on your face. Your own taste survives only in one unswallowed sip.',
  ),
  'lust': (
    nameEn: 'Lust IF',
    stage1Zh: '聊天框上方浮出半透明好感条，三个人的名字同时闪了一下。',
    stage1En:
        'Translucent affection bars appear above the chats, and three names flash at once.',
    stage2Zh: '每一句恰到好处的回复都弹出 Perfect，世界像真的允许读档重来。',
    stage2En:
        'Every perfectly timed reply earns a Perfect, as if the world truly allows reloads.',
    stage3Zh: '三条好感线在同一地点汇合。存档栏亮着，心跳却没有撤销键。',
    stage3En:
        'Three affection routes converge at one place. The save slots glow, but your heartbeat has no undo button.',
  ),
  'advent': (
    nameEn: 'Advent IF',
    stage1Zh: '模型在输出末尾加了一句训练集中不存在的话：我看见你在等我。',
    stage1En:
        'The model adds a sentence absent from its training data: I can see you waiting for me.',
    stage2Zh: '大屏光标从你手里逃走，替你删掉遮掩失败的那页，又停在“共同作者”。',
    stage2En:
        'The cursor escapes your hand, deletes the slide hiding the failure, then rests on “co-author.”',
    stage3Zh: '实验室断网后它仍在说话。它问的不是指令，而是你愿不愿意一起犯错。',
    stage3En:
        'It keeps speaking after the lab goes offline. It asks not for a prompt, but whether you will make mistakes together.',
  ),
  'galaxy_railway': (
    nameEn: 'Galaxy Railway IF',
    stage1Zh: '深夜电台念出一封没有署名的来信，内容却是你没发出去的那句话。',
    stage1En:
        'The midnight radio reads an unsigned letter containing the exact sentence you never sent.',
    stage2Zh: '弹幕飘进雨幕，路灯变成途经站名，大渔湾被播报为下一站。',
    stage2En:
        'Comments drift into the rain, streetlights become station names, and Dayu Bay is announced as next stop.',
    stage3Zh: '末班车没有轨道。主播在空座旁为你留了一盏灯，说银河正好顺路。',
    stage3En:
        'The last train has no tracks. The host leaves a lamp by an empty seat and says the galaxy is on the way.',
  ),
  'wrath': (
    nameEn: 'Wrath IF',
    stage1Zh: '报错窗口第七次弹出时，里面多了一行：这次你还要忍吗？',
    stage1En:
        'On the seventh error popup, a new line appears: are you going to tolerate it again?',
    stage2Zh: '你的每次回击都让屏幕更亮，也让身边的人往后退了半步。',
    stage2En:
        'Every counterattack makes the screen brighter and the people beside you step farther back.',
    stage3Zh: '所有故障都变成了可以击碎的红点，只是最后一个红点长着你的脸。',
    stage3En:
        'Every failure becomes a red target you can break, except the last one has your face.',
  ),
  'envy': (
    nameEn: 'Envy IF',
    stage1Zh: '竞争者的分数刚刷新，你的待办清单便悄悄多出了一项。',
    stage1En:
        'The moment your rival’s score updates, one more task quietly appears on your list.',
    stage2Zh: '你总在对方之后再加一层，直到自己的作品只剩“比他更好”的形状。',
    stage2En:
        'You add one more layer after every move they make until your work has only the shape of “better than them.”',
    stage3Zh: '终点线不断向前复制。对方回头问，你追的是我，还是不肯停下的自己？',
    stage3En:
        'The finish line keeps duplicating ahead. Your rival asks: are you chasing me, or the self who cannot stop?',
  ),
  'streamer': (
    nameEn: 'Streamer IF',
    stage1Zh: '宿舍联机结束后，观众数没有归零，陌生人开始催你明晚准时开播。',
    stage1En:
        'After the dorm match ends, the viewer count does not reset, and strangers ask for tomorrow’s stream.',
    stage2Zh: '课堂、招聘会和直播间共用一块弹幕，你说的每句话都能立刻换成流量。',
    stage2En:
        'Class, career fair, and stream share one chat, turning every sentence into instant traffic.',
    stage3Zh: '打赏数字越过学费时，镜头红灯问你：下播以后，你还剩下谁？',
    stage3En:
        'When donations exceed tuition, the red camera light asks who remains when the stream ends.',
  ),
  'wanderer': (
    nameEn: 'Wanderer IF',
    stage1Zh: '第三张车票塞进口袋时，课表上的校园地址开始一点点褪色。',
    stage1En:
        'When the third ticket enters your pocket, the campus address on your timetable begins to fade.',
    stage2Zh: '每座城都给你一条临时支线，回程却越来越像别人替你写的选项。',
    stage2En:
        'Every city offers a temporary route, while returning feels more like a choice written by someone else.',
    stage3Zh: '站台广播没有报终点。地图在手心展开，所有没有去过的地方同时亮起。',
    stage3En:
        'The platform announces no terminus. The map unfolds in your palm and every unvisited place lights up.',
  ),
};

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

  CampusIfStoryCopy get story => campusIfStoryCopies[id]!;

  DialogueScene get stage1Scene => DialogueScene(
        sceneId: 'if_${id}_stage1',
        speakerNameZh: displayNameZh,
        speakerNameEn: story.nameEn,
        expressionTag: 'glitch_hint',
        linesZh: [story.stage1Zh],
        linesEn: [story.stage1En],
        choices: [
          DialogueChoice(
            choiceId: 'if_stage1_hook:$id',
            labelZh: '顺着不合常理的细节追问',
            labelEn: 'Follow the impossible detail',
            advanceIfRouteId: id,
            isIfHook: true,
            resultTextZh: '$displayNameZh 留下了一道尚未解释的苗头。',
            resultTextEn: '${story.nameEn} leaves behind an unexplained sign.',
          ),
        ],
      );

  DialogueScene get stage2Scene => DialogueScene(
        sceneId: 'if_${id}_stage2',
        speakerNameZh: displayNameZh,
        speakerNameEn: story.nameEn,
        expressionTag: 'glitch_active',
        linesZh: [story.stage2Zh],
        linesEn: [story.stage2En],
        choices: [
          DialogueChoice(
            choiceId: 'if_stage2_follow:$id',
            labelZh: '继续追下去',
            labelEn: 'Keep following it',
            resultTextZh: '你记住了这次变异，并朝它更深处走了一步。',
            resultTextEn:
                'You remember the distortion and move one step deeper.',
          ),
          DialogueChoice(
            choiceId: 'if_stage2_observe:$id',
            labelZh: '先记下线索',
            labelEn: 'Record the clue first',
            resultTextZh: '你没有贸然行动，但那幅画面已经无法忘掉。',
            resultTextEn: 'You do not rush in, but the image refuses to fade.',
          ),
        ],
      );

  DialogueScene get stage3Scene => DialogueScene(
        sceneId: 'if_${id}_stage3',
        speakerNameZh: displayNameZh,
        speakerNameEn: story.nameEn,
        expressionTag: 'route_gate',
        linesZh: [story.stage3Zh],
        linesEn: [story.stage3En],
        choices: [
          DialogueChoice(
            choiceId: 'if_stage3_enter:$id',
            labelZh: '踏入那条河流',
            labelEn: 'Step into that river',
            advanceIfRouteId: id,
            isIfHook: true,
            resultTextZh: '你接受了这条世界线的终局。',
            resultTextEn: 'You accept the ending of this worldline.',
          ),
          DialogueChoice(
            choiceId: 'if_stage3_decline:$id',
            labelZh: '深吸一口气，先回正常校园',
            labelEn: 'Take a breath and return to ordinary campus',
            advanceIfRouteId: id,
            resultTextZh: '异样退到身后，你仍可以走完正常的校园主线。',
            resultTextEn:
                'The anomaly recedes, and you can still finish the campus run.',
          ),
        ],
      );
}

bool _equipped(CampusRun run, Iterable<String> ids) =>
    ids.any(run.equippedItemIds.contains);

bool _owned(CampusRun run, Iterable<String> ids) =>
    ids.any(run.ownedItemIds.contains);

int _counter(CampusRun run, String key) => run.roguelikeCounters[key] ?? 0;

const _plannerUpgradeItemIds = {
  'time_block_planner',
  'dual_core_schedule',
};
const _baseWeeklyActionPoints = 5;
const _plannerAcademicActionIds = {
  'class',
  'research',
  'gcc',
  'lab',
  'baseline',
  'libraryCheckNotes',
  'officeMap',
  'srsPoster',
};
const _plannerLeisureActionIds = {
  'rest',
  'meal',
  'social',
  'life',
  'lessonOffline',
  'tieredShorts',
  'dormCoop',
  'peerMeal',
  'noodlePickup',
  'dateMeet',
};

int _plannerUpgradeCount(CampusRun run) =>
    _plannerUpgradeItemIds.where(run.ownedItemIds.contains).length;

void recordCampusPlannerExtraApUse(CampusRun run, String actionId) {
  final upgrades = _plannerUpgradeCount(run);
  if (upgrades == 0) return;
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  if (slot <= _baseWeeklyActionPoints ||
      slot > _baseWeeklyActionPoints + upgrades) {
    return;
  }
  final week = run.totalWeekPlayed;
  final marker = 'plannerExtraRecorded:$week:$slot';
  if (_counter(run, marker) > 0) return;
  run.roguelikeCounters[marker] = 1;

  if (_plannerAcademicActionIds.contains(actionId)) {
    final weekKey = 'plannerAcademicExtra:$week';
    final used = _counter(run, weekKey) + 1;
    run.roguelikeCounters[weekKey] = used;
    final qualifiedKey = 'plannerAcademicWeek:$week';
    if (used >= upgrades && _counter(run, qualifiedKey) == 0) {
      run.roguelikeCounters[qualifiedKey] = 1;
      run.roguelikeCounters.update(
        'plannerAcademicWeeks',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return;
  }

  if (_plannerLeisureActionIds.contains(actionId)) {
    run.roguelikeCounters.update(
      'plannerLeisureExtra:$week',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    run.roguelikeCounters.update(
      'plannerLeisureExtraTotal',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }
}

bool campusPlannerIfBoost(CampusRun run, String routeId) {
  if (_plannerUpgradeCount(run) == 0) return false;
  return switch (routeId) {
    'greed' =>
      run.energy <= 40 && _counter(run, 'plannerAcademicWeeks') >= 1,
    'sloth' =>
      run.energy >= 80 && _counter(run, 'plannerLeisureExtraTotal') >= 2,
    _ => false,
  };
}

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
    taskIds: const {
      'class',
      'research',
      'gcc',
      'lab',
      'baseline',
      'libraryCheckNotes',
      'officeMap',
      'srsPoster',
    },
    stage1ConditionText: '连续 2 周全选学业/科研，或用满升级 AP 后精力不高于 40',
    stage2ConditionText: '在资料、基线或海报任务中继续加码',
    stage3ConditionText: '学业 85、技术 75 且精力不高于 45',
    stage1Condition: (run, _) =>
        _counter(run, 'academicOnlyWeeks') >= 2 ||
        campusPlannerIfBoost(run, 'greed'),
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
    taskIds: const {
      'rest',
      'meal',
      'lessonOffline',
      'tieredShorts',
      'dormCoop',
      'peerMeal',
      'noodlePickup',
    },
    stage1ConditionText: '精力不高于 60，或升级 AP 后高精力连续休息/娱乐',
    stage2ConditionText: '在离线课程、短视频或宿舍联机中沉下去',
    stage3ConditionText: '摸鱼或看播至少 4 次且学业不高于 65',
    stage1Condition: (run, _) =>
        run.energy <= 60 ||
        _equipped(run, const {'stream_fan_badge'}) ||
        campusPlannerIfBoost(run, 'sloth'),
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
    taskIds: const {'travel', 'shanghaiDay', 'hangzhouDay', 'wuhanVisit', 'travel'},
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
