import '../../models/campus_dialogue.dart';
import '../campus_story_event.dart';

import '../queued_story.dart';
import '../scheduled_story.dart';

final careerCrisisStories2 = List<(int, QueuedCampusStory)>.unmodifiable(<(int, QueuedCampusStory)>[
  (96,
  campusAnchorEvent(
    id: "late_study_stream_first",
    cast: const CampusSoloStoryCast(),
    title: ("First Late-Night Study Stream", "第一次开深夜伴学直播"),
    body: (
      "At ten, you keep losing focus on your homework. You prop your phone beside the lamp and try a faceless study stream. Within half an hour, a few people drop in and chat casually with you through the night.",
      "晚上十点写作业实在容易走神，你把手机架在台灯旁边试着开了场不露脸的深夜伴学直播。没想到才半小时，直播间陆续来了些人，大家有一搭没一搭聊了一晚上。"
    ),
    speaker: ("", ""),
    action: 'life',
    pool: CampusEventPool.opportunity,
    route: 'galaxy_railway',
    expressionTag: 'warm',
    choices: [
      DialogueChoice(
        choiceId: 'late_study_stream_first:a',
        labelZh: "顺势定个番茄钟，带着弹幕一块专心写完今晚两项任务",
        labelEn: "Set a timer and finish two tasks with the chat",
        resultTextZh: "计时器响了两轮，两项任务都划掉了",
        resultTextEn: "Two timers ring, and both tasks are off the list.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'social': 2},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:started_stream'],
      ),
      DialogueChoice(
        choiceId: 'late_study_stream_first:b',
        labelZh: "写完一轮后开麦聊十分钟选课和复习心得，把直播间氛围炒热",
        labelEn: "Turn on the mic for ten minutes of course and study tips",
        resultTextZh: "弹幕攒出一份选课清单，还问你下次什么时候播",
        resultTextEn:
            "Chat puts together a course list and asks when you are streaming next.",
        fixedEffects: true,
        statDeltas: {'social': 4, 'tech': 1, 'energy': -2},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:started_stream'],
        riskStat: 'social',
        riskNearTextEn:
            "The chat turns into a small Q&A, but you still wrap up on time.",
        riskNearTextZh: "十分钟聊成了小问答，最后还是按时收场",
        riskMissTextEn:
            "The mic is too quiet, so you pin the tips as a message.",
        riskMissTextZh: "麦克风收音太小，你把心得打成一条置顶消息",
      ),
      DialogueChoice(
        choiceId: 'late_study_stream_first:c',
        labelZh: "到点礼貌道晚安下播，留着这份新鲜感早点睡",
        labelEn: "Wish everyone goodnight and end the stream on time",
        resultTextZh: "屏幕暗下来，你带着一点新鲜劲儿上床了",
        resultTextEn:
            "The screen goes dark, and you head to bed in a good mood.",
        fixedEffects: true,
        statDeltas: {'academic': 1, 'energy': 6},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:started_stream'],
      ),
    ],
  )),
  (98,
  campusAnchorEvent(
    id: "campus_scrim_sub",
    cast: const CampusSoloStoryCast(),
    title: ("A Last-Minute Campus Scrim Sub", "校内水友赛临时抓人"),
    body: (
      "A club gaming tournament is about to start. Someone rushes off to make up a lab, and the group chat tags you: “Can you sub in? Milk tea after the match!”",
      "社团周末办的校内电竞水友赛刚要开打，其中一支队伍突然有队员临时赶去补实验，群里满屏艾特你：“大神救个场，打完请你喝奶茶！”"
    ),
    speaker: ("Teammate", "队友"),
    action: 'club',
    pool: CampusEventPool.opportunity,
    route: 'esports',
    expressionTag: 'competitive',
    choices: [
      DialogueChoice(
        choiceId: 'campus_scrim_sub:a',
        labelZh: "痛快顶上打完两局，帮队伍把落后那波翻盘赢了下来",
        labelEn: "Sub in for two games and help steady the team",
        resultTextZh: "最后一局稳了下来，队友在语音里一起欢呼",
        resultTextEn: "The team settles down and cheers together at the end.",
        fixedEffects: true,
        statDeltas: {'social': 3, 'tech': 2, 'energy': -2},
        counterDeltas: {'esportsCount': 1},
      ),
      DialogueChoice(
        choiceId: 'campus_scrim_sub:b',
        labelZh: "干脆选个冷门绝活英雄放飞打法，直接把观战席看沸腾",
        labelEn: "Pick an off-meta favorite and put on a show",
        resultTextZh: "冷门英雄拿下关键团战，观战席一下炸开",
        resultTextEn:
            "Your off-meta pick turns the fight, and the crowd erupts.",
        fixedEffects: true,
        statDeltas: {'social': 5, 'tech': 3, 'energy': -2},
        counterDeltas: {'esportsCount': 1},
        riskStat: 'tech',
        riskNearTextEn:
            "The pick works early, and the team changes pace in time.",
        riskNearTextZh: "新打法只在前半局有用，好在队里及时换了节奏",
        riskMissTextEn:
            "The opponents read the pick, and you note the mistake for review.",
        riskMissTextZh: "这一手被对面看穿了，你把失误记到复盘里",
      ),
      DialogueChoice(
        choiceId: 'campus_scrim_sub:c',
        labelZh: "先当一局场外解说帮大家复盘 BP，打完正好去吃晚饭",
        labelEn: "Commentate a round, recap the draft, then go to dinner",
        resultTextZh: "解说结束，有人跑来问你刚才那套选人思路",
        resultTextEn:
            "After commentary, someone asks you to explain the draft.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 5},
        counterDeltas: {'esportsCount': 1},
      ),
    ],
  )),
  (99,
  campusAnchorEvent(
    id: "esports_replay_review",
    cast: const CampusSoloStoryCast(),
    title: ("Rewatching the Decider", "输掉关键局后的连夜复盘"),
    body: (
      "Your regular team loses an intercollegiate decider after a messy teamfight. Voice chat goes quiet. The captain posts the replay and asks for ten minutes while it is fresh.",
      "和固定车队打校际线上赛，决胜局一波团战失误惜败。语音里大家都有点闷闷不乐，队长把录像文件甩进群里问：“要不要趁热看十分钟回放？”"
    ),
    speaker: ("Team captain", "队长"),
    action: 'life',
    pool: CampusEventPool.pressure,
    route: 'esports',
    expressionTag: 'pressure',
    choices: [
      DialogueChoice(
        choiceId: 'esports_replay_review:a',
        labelZh: "拉上大家逐帧看完那波团战，笑着把失误拆明白约好下周再战",
        labelEn: "Review the fight together and agree to try again next week",
        resultTextZh: "暂停在同一帧上，大家把各自看到的细节对了一遍",
        resultTextEn:
            "Pausing on the same frame finally lets everyone compare what they saw.",
        fixedEffects: true,
        statDeltas: {'tech': 3, 'social': 2, 'energy': -2},
        counterDeltas: {'esportsCount': 1},
      ),
      DialogueChoice(
        choiceId: 'esports_replay_review:b',
        labelZh: "自己多留二十分钟把对面打法拆成笔记，准备下轮针对",
        labelEn: "Stay twenty extra minutes and write notes on their strategy",
        resultTextZh: "你从回放里找到了对面开团前的固定信号",
        resultTextEn:
            "You find a tell the opponent uses before starting fights.",
        fixedEffects: true,
        statDeltas: {'tech': 4, 'academic': 1, 'energy': -3},
        counterDeltas: {'esportsCount': 1},
        riskStat: 'tech',
        riskNearTextEn:
            "Some notes need another match to verify, so you put them in the shared doc.",
        riskNearTextZh: "几条笔记还需要下一场验证，你先放进共享文档",
        riskMissTextEn:
            "Several viewpoints are missing, so you only note what you can confirm.",
        riskMissTextZh: "几个视角没录进去，你只能先记下确认过的部分",
      ),
      DialogueChoice(
        choiceId: 'esports_replay_review:c',
        labelZh: "先在群里发个表情包缓和气氛，睡饱明天再看回放",
        labelEn: "Send a meme to lighten the mood and review tomorrow",
        resultTextZh: "群里有人接了你的梗，约好明天再一起看",
        resultTextEn:
            "Someone riffs on the joke, and you agree to watch tomorrow.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 6},
        counterDeltas: {'esportsCount': 1},
      ),
    ],
  )),
]);

const careerCrisisScheduledStories = <(int, ScheduledCampusStory)>[
  (26,
  ScheduledCampusStory(
      "outing:xjtluCup",
      ("XJTLU Cup", "西浦杯校际赛"),
      (
        "Both schools are cheering from the stands. The score is tight with ten minutes left, and a teammate wipes their face and tells you to get ready.",
        "看台上两校加油声此起彼伏，下半场还剩十分钟比分咬死，队友擦着汗喊你做好准备。"
      ),
      ("Teammate", "校队队友"),
      "xjtluCup",
      [
        ApprovedCampusChoice(
            (
              "Hand out water, note tactics, and cheer from the sideline",
              "在场边帮着递水记战术、大声加油"
            ),
            (
              "You end up hoarse, but the team keeps its spirits up.",
              "嗓子喊得有点哑，但全队士气一直在线"
            ),
            null,
            {'energy': 10, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Sub in and give it everything for the last ten minutes",
          "替补上场拼最后十分钟"
        ), (
          "You intercept on the wing and set up the winning goal. The team crowds around you at the whistle.",
          "边路抢断助攻锁定胜局，终场全队把你围在中间"
        ), (
          "Out of energy, you misplace a pass, but the keeper saves it.",
          "体力见底传偏了一脚，好在守门员把球扑了出来"
        ), {
          'social': 5,
          'energy': -12
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Organize a group photo and dinner for both teams after the match",
              "赛后牵头两校队员一起拍合照约饭"
            ),
            (
              "The game was fierce, but off the pitch you get on like friends.",
              "场上拼得凶，场下一下聊成了朋友"
            ),
            null,
            {'social': 5, 'energy': 9},
            {"social": 60},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:xjtluCup:teammate'),
  )),
  (30,
  ScheduledCampusStory(
      "acad:algoRelay",
      ("Algorithm Contest", "算法竞赛"),
      (
        "The last test case is red again. With twenty-five minutes left, your teammate rubs their forehead and pushes the keyboard over: “Can you check the boundary conditions?”",
        "最后一组样例又报红了，倒计时只剩二十五分钟，队友揉着眉心把键盘推过来：“换你来看一眼边界条件？”"
      ),
      ("Contest teammate", "竞赛队友"),
      "algoRelay",
      [
        ApprovedCampusChoice(
            (
              "Protect the problems you’ve passed and tidy the comments and submissions",
              "先保住已通过的题，把注释和提交整理好"
            ),
            (
              "You hold your ranking instead of breaking earlier answers while chasing the last one.",
              "保住了排名，没因为贪最后一道把前面弄乱"
            ),
            null,
            {'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Rewrite the transition logic and chase an Accepted verdict in the last twenty-five minutes",
          "盯紧最后二十五分钟重写状态转移死磕 AC"
        ), (
          "With three minutes left, Accepted lights up in green and the team pounds the table cheering.",
          "倒计时三分钟跳出绿色的 Accepted，全队直接拍桌欢呼。"
        ), (
          "One extreme case still times out. You’re disappointed, but the approach finally makes sense.",
          "还差一个极端用例超时，遗憾收场但思路彻底通了"
        ), {
          'tech': 5,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Spot the array that wasn’t cleared and fix it in five minutes",
              "一眼定位到数组初始化漏清零，五分钟直接秒杀"
            ),
            (
              "You finish twenty minutes early, and a teammate buys you a drink on the spot.",
              "提前二十分钟完赛，队友当场请你喝饮料"
            ),
            null,
            {'tech': 5, 'social': 3, 'energy': -14},
            {"tech": 70},
            null)
      ],
    cast: CampusRoleStoryCast('role:acad:algoRelay:contest-teammate'),
  )),
  (31,
  ScheduledCampusStory(
      "acad:mathModel",
      ("Mathematical Modeling Contest Sprint", "数模竞赛冲刺"),
      (
        "It’s one in the morning. Modeling, code and the paper cover the whiteboard. A yawning teammate asks whether to finish sensitivity analysis or protect the paper layout first.",
        "凌晨一点，建模、代码和论文三摊活堆在白板上，队友打着哈欠问：“今晚先把灵敏度分析跑完，还是先保论文排版？”"
      ),
      ("Modeling teammate", "数模队友"),
      "mathModel",
      [
        ApprovedCampusChoice(
            (
              "Align figure numbers and formatting so the submission is safe",
              "先对齐图表编号和排版，确保交稿不翻车"
            ),
            (
              "The layout looks clean and won’t cost you points on formatting.",
              "版面干净利落，至少不会因为格式丢冤枉分"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Stay up to run an extra sensitivity comparison and strengthen the conclusion",
          "通宵补跑一组灵敏度对照，把结论坐实"
        ), (
          "The new chart makes the paper considerably more convincing.",
          "图表一放上去，整篇论文说服力直接升了一档"
        ), (
          "The parameters diverge halfway through. At three in the morning, you go back to the safer plan.",
          "跑了一半参数发散，凌晨三点赶紧改回稳妥方案"
        ), {
          'academic': 5,
          'tech': 3,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Divide the work and use a template to lock down graphics and equations in half an hour",
              "分工并行，用模板半小时把图文和公式全锁死"
            ),
            (
              "You finish two hours early and the whole team actually gets a full night’s sleep.",
              "比原计划早两小时收工，全队难得睡了个整觉"
            ),
            null,
            {'academic': 4, 'tech': 4, 'energy': -14},
            {"academic": 65},
            null)
      ],
    cast: CampusRoleStoryCast('role:acad:mathModel:modelling-teammate'),
  )),
];
