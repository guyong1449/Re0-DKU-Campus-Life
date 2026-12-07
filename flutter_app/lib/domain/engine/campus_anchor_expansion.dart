part of 'campus_extra_events.dart';

/// Second batch of authored campus events, each with a stable scene key.
bool isCampusAnchorExpansionScene(String sceneId) =>
    _campusAnchorExpansion.any((event) => event.dialogue.sceneId == sceneId);

bool _campusAnchorWithinJuniorFall(CampusRun run) => run.campaignWeeks == 7
    ? run.totalWeekPlayed <= 5
    : CampusRun.termForSession(run.sessionIndex) <= 4 &&
        CampusRun.termForCampaignWeek(run.totalWeekPlayed) <= 4;

CampusExtraEvent _campusAnchorEvent({
  required String id,
  required CampusCopy title,
  required CampusCopy body,
  required CampusCopy speaker,
  required String action,
  required CampusEventPool pool,
  required String route,
  required List<DialogueChoice> choices,
}) =>
    CampusExtraEvent(
      id: id,
      group: 'anchor_expansion',
      titleEn: title.$1,
      titleZh: title.$2,
      lineEn: body.$1,
      lineZh: body.$2,
      actionId: action,
      sceneSource: id,
      pool: pool,
      anchorRouteIds: {route},
      oneShot: true,
      eligibility: (run) =>
          _campusAnchorWithinJuniorFall(run) &&
          (id != 'extra_iced_coffee' || run.money >= 18),
      dialogue: DialogueScene(
          sceneId: 'extra:$id',
          contactId: campusExtraEventContactId(id),
          speakerNameEn: speaker.$1,
          speakerNameZh: speaker.$2,
          expressionTag: 'anchor_expansion',
          linesZh: [body.$2],
          linesEn: [body.$1],
          choices: choices),
    );

final _campusAnchorExpansion = <CampusExtraEvent>[
  _campusAnchorEvent(
    id: "late_study_stream_first",
    title: ("First Late-Night Study Stream", "第一次开深夜伴学直播"),
    body: (
      "At ten, you keep losing focus on your homework. You prop your phone beside the lamp and try a faceless study stream. Within half an hour, a few people drop in and chat casually with you through the night.",
      "晚上十点写作业实在容易走神，你把手机架在台灯旁边试着开了场不露脸的深夜伴学直播。没想到才半小时，直播间陆续来了些人，大家有一搭没一搭聊了一晚上。"
    ),
    speaker: ("", ""),
    action: 'life',
    pool: CampusEventPool.opportunity,
    route: 'galaxy_railway',
    choices: [
      DialogueChoice(
        choiceId: 'late_study_stream_first:a',
        labelZh: "顺势定个番茄钟，带着弹幕一块专心写完今晚两项任务",
        labelEn: "Set a timer and finish two tasks with the chat",
        resultTextZh: "计时器响了两轮，两项任务都划掉了。",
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
        resultTextZh: "弹幕攒出一份选课清单，还问你下次什么时候播。",
        resultTextEn:
            "Chat puts together a course list and asks when you are streaming next.",
        fixedEffects: true,
        statDeltas: {'social': 4, 'tech': 1, 'energy': -2},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:started_stream'],
        riskStat: 'social',
        riskNearTextEn:
            "The chat turns into a small Q&A, but you still wrap up on time.",
        riskNearTextZh: "十分钟聊成了小问答，最后还是按时收场。",
        riskMissTextEn:
            "The mic is too quiet, so you pin the tips as a message.",
        riskMissTextZh: "麦克风收音太小，你把心得打成一条置顶消息。",
      ),
      DialogueChoice(
        choiceId: 'late_study_stream_first:c',
        labelZh: "到点礼貌道晚安下播，留着这份新鲜感早点睡",
        labelEn: "Wish everyone goodnight and end the stream on time",
        resultTextZh: "屏幕暗下来，你带着一点新鲜劲儿上床了。",
        resultTextEn:
            "The screen goes dark, and you head to bed in a good mood.",
        fixedEffects: true,
        statDeltas: {'academic': 1, 'energy': 6},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:started_stream'],
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "podcast_comment_dm",
    title: ("A Long Message After the Podcast", "录完播客收到一条长私信"),
    body: (
      "A campus audio diary you made last week lands on the front page. Before bed, a listener tells you that your line about letting yourself slow down got them through an anxious week.",
      "上周随便录的一期校园音频随笔居然被推上了首页，睡前刷后台时收到一条很长的陌生听众私信，说你那句关于“允许自己慢半拍”的话刚好陪他熬过了最焦虑的一周。"
    ),
    speaker: ("", ""),
    action: 'social',
    pool: CampusEventPool.turnaround,
    route: 'galaxy_railway',
    choices: [
      DialogueChoice(
        choiceId: 'podcast_comment_dm:a',
        labelZh: "认真写一段走心回复，顺口问对方下期想听什么话题",
        labelEn:
            "Write a thoughtful reply and ask what they’d like to hear next",
        resultTextZh: "对方回了两个想听的话题，你顺手记进备忘录。",
        resultTextEn: "They send two ideas, and you add both to your notes.",
        fixedEffects: true,
        statDeltas: {'social': 4, 'energy': 4},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:podcast_listener_reply'],
      ),
      DialogueChoice(
        choiceId: 'podcast_comment_dm:b',
        labelZh: "干脆把这条留言念进下期深夜电台，做一期专门的听众来信",
        labelEn:
            "Read their message on the next show and make a listener-mail episode",
        resultTextZh: "对方同意匿名分享，这期来信也让更多人说起了自己的经历。",
        resultTextEn:
            "They agree to share it anonymously, and other listeners tell their own stories.",
        fixedEffects: true,
        statDeltas: {'social': 5, 'tech': 2, 'energy': -1},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:started_stream'],
        riskStat: 'social',
        riskNearTextEn:
            "They want to hear the edit first, so you hold it for next time.",
        riskNearTextZh: "对方想先看看剪辑，你决定留到下期再播。",
        riskMissTextEn:
            "They prefer to keep it private, so it stays off the air.",
        riskMissTextZh: "对方不希望公开，你保留私信，也没有播出。",
      ),
      DialogueChoice(
        choiceId: 'podcast_comment_dm:c',
        labelZh: "截张图悄悄存进收藏夹当动力，回个笑脸表情就去睡",
        labelEn: "Save a screenshot, send a smile, and go to bed",
        resultTextZh: "你把截图和那期节目存在一起。",
        resultTextEn: "You save the screenshot alongside the episode.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 6},
        counterDeltas: {'galaxyCount': 1},
        storyTags: ['mem:podcast_listener_reply'],
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "campus_scrim_sub",
    title: ("A Last-Minute Campus Scrim Sub", "校内水友赛临时抓人"),
    body: (
      "A club gaming tournament is about to start. Someone rushes off to make up a lab, and the group chat tags you: “Can you sub in? Milk tea after the match!”",
      "社团周末办的校内电竞水友赛刚要开打，其中一支队伍突然有队员临时赶去补实验，群里满屏艾特你：“大神救个场，打完请你喝奶茶！”"
    ),
    speaker: ("Teammate", "队友"),
    action: 'club',
    pool: CampusEventPool.opportunity,
    route: 'esports',
    choices: [
      DialogueChoice(
        choiceId: 'campus_scrim_sub:a',
        labelZh: "痛快顶上打完两局，顺手帮队伍稳住节奏拿了胜场",
        labelEn: "Sub in for two games and help steady the team",
        resultTextZh: "最后一局稳了下来，队友在语音里一起欢呼。",
        resultTextEn: "The team settles down and cheers together at the end.",
        fixedEffects: true,
        statDeltas: {'social': 3, 'tech': 2, 'energy': -2},
        counterDeltas: {'esportsCount': 1},
      ),
      DialogueChoice(
        choiceId: 'campus_scrim_sub:b',
        labelZh: "干脆选个冷门绝活英雄放飞打法，直接把观战席看沸腾",
        labelEn: "Pick an off-meta favorite and put on a show",
        resultTextZh: "冷门英雄拿下关键团战，观战席一下炸开。",
        resultTextEn:
            "Your off-meta pick turns the fight, and the crowd erupts.",
        fixedEffects: true,
        statDeltas: {'social': 5, 'tech': 3, 'energy': -2},
        counterDeltas: {'esportsCount': 1},
        riskStat: 'tech',
        riskNearTextEn:
            "The pick works early, and the team changes pace in time.",
        riskNearTextZh: "新打法只在前半局有用，好在队里及时换了节奏。",
        riskMissTextEn:
            "The opponents read the pick, and you note the mistake for review.",
        riskMissTextZh: "这一手被对面看穿了，你把失误记到复盘里。",
      ),
      DialogueChoice(
        choiceId: 'campus_scrim_sub:c',
        labelZh: "先当一局场外解说帮大家复盘 BP，打完正好去吃晚饭",
        labelEn: "Commentate a round, recap the draft, then go to dinner",
        resultTextZh: "解说结束，有人跑来问你刚才那套选人思路。",
        resultTextEn:
            "After commentary, someone asks you to explain the draft.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 5},
        counterDeltas: {'esportsCount': 1},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "esports_replay_review",
    title: ("Rewatching the Decider", "输掉关键局后的连夜复盘"),
    body: (
      "Your regular team loses an intercollegiate decider after a messy teamfight. Voice chat goes quiet. The captain posts the replay and asks for ten minutes while it is fresh.",
      "和固定车队打校际线上赛，决胜局一波团战失误惜败。语音里大家都有点闷闷不乐，队长把录像文件甩进群里问：“要不要趁热看十分钟回放？”"
    ),
    speaker: ("Team captain", "队长"),
    action: 'life',
    pool: CampusEventPool.pressure,
    route: 'esports',
    choices: [
      DialogueChoice(
        choiceId: 'esports_replay_review:a',
        labelZh: "拉上大家逐帧看完那波团战，笑着把失误拆明白约好下周再战",
        labelEn: "Review the fight together and agree to try again next week",
        resultTextZh: "暂停在同一帧时，大家终于说清了各自看见什么。",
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
        resultTextZh: "你从回放里找到了对面开团前的固定信号。",
        resultTextEn:
            "You find a tell the opponent uses before starting fights.",
        fixedEffects: true,
        statDeltas: {'tech': 4, 'academic': 1, 'energy': -3},
        counterDeltas: {'esportsCount': 1},
        riskStat: 'tech',
        riskNearTextEn:
            "Some notes need another match to verify, so you put them in the shared doc.",
        riskNearTextZh: "几条笔记还需要下一场验证，你先放进共享文档。",
        riskMissTextEn:
            "Several viewpoints are missing, so you only note what you can confirm.",
        riskMissTextZh: "几个视角没录进去，你只能先记下确认过的部分。",
      ),
      DialogueChoice(
        choiceId: 'esports_replay_review:c',
        labelZh: "先在群里发个表情包缓和气氛，睡饱明天再看回放",
        labelEn: "Send a meme to lighten the mood and review tomorrow",
        resultTextZh: "群里有人接了你的梗，约好明天再一起看。",
        resultTextEn:
            "Someone riffs on the joke, and you agree to watch tomorrow.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 6},
        counterDeltas: {'esportsCount': 1},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "top_student_notes_share",
    title: ("Borrowed Notes, Better Than Expected", "借来的满分笔记太香了"),
    body: (
      "Before midterms, you borrow a top student’s core-course notes. The logic is airtight, and they have marked all the traps from earlier exams.",
      "期中前借到年级大佬整理的一整套核心课笔记，逻辑密不透风、连往年考题陷阱都标得清清楚楚，看得你直呼“原来还能这么学”。"
    ),
    speaker: ("Classmate", "同学"),
    action: 'class',
    pool: CampusEventPool.opportunity,
    route: 'gluttony',
    choices: [
      DialogueChoice(
        choiceId: 'top_student_notes_share:a',
        labelZh: "只摘出最核心的框架，结合自己理解重写一遍变成自己的东西",
        labelEn: "Rewrite the essential framework in your own words",
        resultTextZh: "重新写完一遍，你不用看原版也能讲清思路了。",
        resultTextEn:
            "After rewriting it, you can explain the logic without the original.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'tech': 1},
      ),
      DialogueChoice(
        choiceId: 'top_student_notes_share:b',
        labelZh: "干脆照着大佬的批注和刷题清单原封不动猛冲一轮",
        labelEn: "Follow their annotations and practice list to the letter",
        resultTextZh: "清单里的两道难题刚好卡在你原来容易丢分的地方。",
        resultTextEn:
            "Two problems on the list hit exactly where you used to lose marks.",
        fixedEffects: true,
        statDeltas: {'academic': 5, 'energy': -3},
        counterDeltas: {'imitationCount': 1},
        riskStat: 'academic',
        riskNearTextEn:
            "The practice goes well, though one topic still needs your own method.",
        riskNearTextZh: "刷题节奏很顺，但其中一类题还得按你的方法再做。",
        riskMissTextEn:
            "The copied steps fail on a variation, so you switch back to your own pace.",
        riskMissTextZh: "照着抄下来的步骤卡在变式题上，你改回自己的节奏。",
      ),
      DialogueChoice(
        choiceId: 'top_student_notes_share:c',
        labelZh: "把重点拍下来还回去，顺手请大佬喝杯咖啡请教两句",
        labelEn:
            "Photograph the key pages, return the notes, and ask over coffee",
        resultTextZh: "对方慢慢讲了两处批注，你把自己漏掉的条件补上了。",
        resultTextEn:
            "They explain two annotations, and you fill in the conditions you missed.",
        fixedEffects: true,
        statDeltas: {'academic': 2, 'social': 3},
        moneyDelta: -18,
        requiredStats: {'money': 18},
        counterDeltas: {'imitationCount': 1},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "copy_mentor_schedule",
    title: ("Chatting About a Senior After the Talk", "讲座后和主讲人聊起认识的学长"),
    body: (
      "After a guest talk, you chat with the speaker as the room clears and happen to mention a senior you already know. The speaker lights up, recalling how sharply that senior used to tackle projects, and adds, “If you got along with them, your own instincts must be solid too.”",
      "听完一场经验分享讲座，散场后你顺路和台上的主讲人聊了几句，聊着聊着提到之前认识的那位学长。主讲人眼睛一亮，说起他当年做项目时那套干脆利落的路数，顺口也夸了你几句：“能跟他聊得来，你的眼光和功底肯定也不差。”"
    ),
    speaker: ("Guest speaker", "主讲人"),
    action: 'research',
    pool: CampusEventPool.opportunity,
    route: 'gluttony',
    choices: [
      DialogueChoice(
        choiceId: 'copy_mentor_schedule:a',
        labelZh: "顺着主讲人的话记下几条关键启发，回头融合进自己的研究方向",
        labelEn: "Keep the ideas that fit and fold them into your own research",
        resultTextZh: "你记下一条值得试的建议，原来的研究方向也更清楚了。",
        resultTextEn:
            "You note one suggestion to try and see your own direction more clearly.",
        fixedEffects: true,
        statDeltas: {'academic': 2, 'social': 2, 'energy': 3},
      ),
      DialogueChoice(
        choiceId: 'copy_mentor_schedule:b',
        labelZh: "听得心里一热，干脆把主讲人提起的那套学长路数全盘照着练一轮",
        labelEn:
            "Borrow the senior’s approach mentioned by the speaker and try it out",
        resultTextZh: "整套方法跑完第一轮，你也看出了能单独留下的几个步骤。",
        resultTextEn:
            "The full method runs, and you identify a few steps worth keeping.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'tech': 3, 'energy': -2},
        counterDeltas: {'imitationCount': 1},
        riskStat: 'academic',
        riskNearTextEn:
            "It works, but two steps need adapting to your project.",
        riskNearTextZh: "做法能用，但有两个步骤得按你自己的项目重调。",
        riskMissTextEn:
            "The whole approach does not fit, so you test it piece by piece.",
        riskMissTextZh: "整套照搬并不适合手头的问题，你拆回一条条验证。",
      ),
      DialogueChoice(
        choiceId: 'copy_mentor_schedule:c',
        labelZh: "笑着道谢，顺口问主讲人改天有空能不能再慢慢请教",
        labelEn: "Thank them and ask if you can talk again sometime",
        resultTextZh: "主讲人笑着答应改天再聊，临走前给你留了一个问题。",
        resultTextEn:
            "They agree to talk again and leave you with a question to think about.",
        fixedEffects: true,
        statDeltas: {'social': 3, 'energy': 5},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "library_opposite_seat",
    title: ("A Familiar Face Across the Library", "图书馆对面坐着熟悉的人"),
    body: (
      "You settle into a free window seat in the afternoon. The person you’ve had on your mind is diagonally across from you. They look up and smile.",
      "下午在图书馆找了个靠窗空位刚坐下，一抬头却发现斜对面正坐着你一直挺在意的那个人，对方刚好也抬眼冲你笑了笑。"
    ),
    speaker: ("Someone special", "心动对象"),
    action: 'class',
    pool: CampusEventPool.opportunity,
    route: 'meeting_you',
    choices: [
      DialogueChoice(
        choiceId: 'library_opposite_seat:a',
        labelZh: "轻轻点个头继续各自专心自习，顺手在草稿纸角落多写了半页笔记",
        labelEn: "Nod and study, adding half a page to your notes",
        resultTextZh: "草稿纸多了半页，抬头时对方也刚好翻到下一页。",
        resultTextEn: "You fill half a page just as they turn to the next one.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'social': 1},
      ),
      DialogueChoice(
        choiceId: 'library_opposite_seat:b',
        labelZh: "趁对方去接水的功夫，顺手递张小便签约下课后一起走去食堂",
        labelEn:
            "Leave a small note asking if they want to walk to the canteen after class",
        resultTextZh: "对方回来看到便签，提笔写了个好，往你的方向推了一下。",
        resultTextEn: "They read the note, write yes, and slide it back.",
        fixedEffects: true,
        statDeltas: {'social': 5, 'energy': 2},
        requiredContactId: 'crush',
        contactDelta: 1,
        riskSuccessStoryTags: ['mem:lust_invitation', 'mem:romantic_choice'],
        riskStat: 'social',
        riskNearTextEn:
            "They cannot make it that day, so they write down another time.",
        riskNearTextZh: "那天时间对不上，对方在便签上补了另一个时间。",
        riskMissTextEn:
            "They rush to class, and you tuck the note into your notebook.",
        riskMissTextZh: "对方先赶下一节课，你把便签收回了草稿本。",
      ),
      DialogueChoice(
        choiceId: 'library_opposite_seat:c',
        labelZh: "装作淡定低头刷题，结果一整小时效率莫名翻倍",
        labelEn:
            "Keep your eyes on the problems and get an unusually productive hour",
        resultTextZh: "一小时过去，最难的那几题居然先做完了。",
        resultTextEn: "An hour later, the hardest problems are already done.",
        fixedEffects: true,
        statDeltas: {'academic': 2, 'energy': 4},
        requiredContactId: 'crush',
        contactDelta: 1,
        storyTags: ['mem:lust_invitation'],
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "extra_iced_coffee",
    title: ("An Extra Milk Tea", "多买了一杯奶茶"),
    body: (
      "On a break, you buy cheese-foam milk tea and the second cup is half price. Just outside, you spot the person you like carrying a thick pile of books.",
      "课间顺路去买奶茶，正好赶上第二杯半价，手里多拎出一杯热乎乎的芝士奶绿。刚走出来，正好在走廊碰上对方抱着厚厚一叠书路过。"
    ),
    speaker: ("Someone special", "心动对象"),
    action: 'social',
    pool: CampusEventPool.turnaround,
    route: 'meeting_you',
    choices: [
      DialogueChoice(
        choiceId: 'extra_iced_coffee:a',
        labelZh: "顺手把多出来的那杯递过去，笑着说“刚好活动多买了一杯，分你喝”",
        labelEn: "Hand them the extra cup and explain the deal",
        resultTextZh: "对方腾出一只手接过热奶茶，笑着跟你道谢。",
        resultTextEn:
            "They free a hand for the warm cup and thank you with a smile.",
        fixedEffects: true,
        statDeltas: {'social': 4, 'energy': 4},
        moneyDelta: -18,
        requiredStats: {'money': 18},
        requiredContactId: 'crush',
        contactDelta: 1,
        storyTags: ['mem:lust_invitation'],
      ),
      DialogueChoice(
        choiceId: 'extra_iced_coffee:b',
        labelZh: "边递奶茶边顺手帮对方分担半摞书，一路聊到教学楼门口",
        labelEn: "Offer the tea, take half the books, and talk on the way",
        resultTextZh: "你们一路聊到教学楼门口，书和奶茶都没洒。",
        resultTextEn:
            "You talk all the way to the building and nothing spills.",
        fixedEffects: true,
        statDeltas: {'social': 5, 'energy': 2},
        moneyDelta: -18,
        requiredStats: {'money': 18},
        requiredContactId: 'crush',
        contactDelta: 1,
        riskSuccessStoryTags: ['mem:lust_invitation'],
        riskStat: 'social',
        riskNearTextEn:
            "They take the tea but only have a moment before class.",
        riskNearTextZh: "对方接过奶茶，但忙着赶课，只来得及聊两句。",
        riskMissTextEn:
            "They are rushing to return the books and politely decline.",
        riskMissTextZh: "对方赶着还书，笑着婉拒，你把第二杯留了下来。",
      ),
      DialogueChoice(
        choiceId: 'extra_iced_coffee:c',
        labelZh: "跟对方打个招呼聊两句近况，两杯都拎回自习室慢慢喝",
        labelEn: "Say hi, catch up briefly, then take both cups back to study",
        resultTextZh: "回到自习室，第二杯留到晚点慢慢喝。",
        resultTextEn:
            "Back in the study room, you keep the second cup for later.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 6},
        moneyDelta: -18,
        requiredStats: {'money': 18},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "local_model_breakthrough",
    title: ("Local Small Model Finally Up", "本地小模型终于跑起来了"),
    body: (
      "After fighting dependency conflicts and VRAM errors all afternoon, the small local model on your laptop finally outputs a clean reply. It still hallucinates on hard proofs, but it is already handy for checking syntax, tidying scattered notes, and walking through code logic.",
      "折腾了一下午环境依赖和显存报错，笔记本上挂的本地小模型总算吐出了第一行正常回复。复杂推导它还是会一本正经地胡说八道，但拿来查语法、理清零碎笔记和顺一遍代码逻辑已经够顺手了。"
    ),
    speaker: ("", ""),
    action: 'research',
    pool: CampusEventPool.opportunity,
    route: 'advent',
    choices: [
      DialogueChoice(
        choiceId: 'local_model_breakthrough:a',
        labelZh: "拿它把这周课程里的几个概念顺一遍，顺手挑出它答错的地方",
        labelEn: "Review this week’s concepts with it and catch its mistakes",
        resultTextZh: "顺着它的回答逐条核对，反而把几个原本含糊的概念理清楚了。",
        resultTextEn:
            "Fact-checking its answers cleared up a few fuzzy concepts along the way.",
        fixedEffects: true,
        statDeltas: {'academic': 2, 'tech': 3},
        counterDeltas: {'adventCount': 1},
      ),
      DialogueChoice(
        choiceId: 'local_model_breakthrough:b',
        labelZh: "顺手调一轮量化参数和提示词，摸清这台笔记本显存的承受边界",
        labelEn: "Tune quantization and prompts to find your laptop’s VRAM limit",
        resultTextZh: "测完几组参数后，你摸清了速度和稳定性的平衡点。",
        resultTextEn:
            "A few quick runs showed the sweet spot between speed and stability.",
        fixedEffects: true,
        statDeltas: {'tech': 5, 'energy': -2},
        counterDeltas: {'adventCount': 1},
        riskStat: 'tech',
        riskNearTextEn:
            "The largest context length stalled, but the medium preset runs smoothly.",
        riskNearTextZh: "最长上下文卡住了，不过中档配置跑得挺稳。",
        riskMissTextEn:
            "VRAM overflowed halfway through, so you roll back to the default preset.",
        riskMissTextZh: "显存跑到一半爆了，只好先退回默认配置。",
      ),
      DialogueChoice(
        choiceId: 'local_model_breakthrough:c',
        labelZh: "把能跑通的配置文件备份好先去吃顿饭，省得下次重装环境",
        labelEn: "Back up the working config and grab dinner first",
        resultTextZh: "配置存好以后，下一次打开就能直接用。",
        resultTextEn:
            "With the working config backed up, you can jump straight in next time.",
        fixedEffects: true,
        statDeltas: {'tech': 2, 'energy': 5},
        counterDeltas: {'adventCount': 1},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "semester_notes_rag",
    title: ("Half a Term of Notes, One New Thread", "把半学期笔记喂给 AI 之后"),
    body: (
      "You ask an AI knowledge base to organize half a term of scattered class notes and readings. It connects three courses into a research thread you had never noticed.",
      "你试着把半个学期零散的课堂笔记和阅读摘录全塞进知识库让 AI 整理，没想到它居然跨着三门不同课程，帮你拼出了一条自己都没意识到的研究脉络。"
    ),
    speaker: ("", ""),
    action: 'research',
    pool: CampusEventPool.turnaround,
    route: 'advent',
    choices: [
      DialogueChoice(
        choiceId: 'semester_notes_rag:a',
        labelZh: "顺着这条跨课脉络整理出一份漂亮的复习思维导图",
        labelEn: "Make a review mind map around the new connection",
        resultTextZh: "复习图上，三门课第一次能用同一条线串起来。",
        resultTextEn:
            "For the first time, one line on your mind map connects all three courses.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'tech': 2},
        counterDeltas: {'adventCount': 1},
      ),
      DialogueChoice(
        choiceId: 'semester_notes_rag:b',
        labelZh: "干脆基于这条新线索写一页小提案，准备下周去问教授意见",
        labelEn:
            "Draft a one-page proposal to discuss with the professor next week",
        resultTextZh: "提案写完，你在末尾留了两个要当面问的问题。",
        resultTextEn:
            "You finish the proposal with two questions for the professor.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'tech': 4, 'energy': -2},
        counterDeltas: {'adventCount': 1},
        riskStat: 'academic',
        riskNearTextEn:
            "The outline is there, but it still needs one solid reference.",
        riskNearTextZh: "大纲已经有了，只差再补一条能支撑它的原文。",
        riskMissTextEn:
            "One citation turns out to be mismatched, so the proposal stays a draft.",
        riskMissTextZh: "回头核对才发现一处引用接错了，你把提案先留在草稿里。",
      ),
      DialogueChoice(
        choiceId: 'semester_notes_rag:c',
        labelZh: "把精华摘要存下来，省出一下午时间好好歇口气",
        labelEn: "Save the useful summary and take the afternoon off",
        resultTextZh: "精华留在笔记里，下午终于能空出来。",
        resultTextEn: "You save the key points and reclaim the afternoon.",
        fixedEffects: true,
        statDeltas: {'academic': 1, 'energy': 6},
        counterDeltas: {'adventCount': 1},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "friday_suzhou_impulse",
    title: ("The Japan Trip Adds Up", "日签实在太贵了..."),
    body: (
      "At night you find a tempting Japan itinerary on your phone. You have already explored Shanghai, Suzhou, and Hangzhou and want to go farther over break. Then you add up the visa, flight, and hotel.",
      "晚上刷手机看到一篇超心动的日本自由行攻略，上海苏州杭州周边都逛遍了，真想趁假期飞远一点；结果一查签证费加机酒价格，钱包瞬间凉了半截。"
    ),
    speaker: ("", ""),
    action: 'life',
    pool: CampusEventPool.opportunity,
    route: 'wanderer',
    choices: [
      DialogueChoice(
        choiceId: 'friday_suzhou_impulse:a',
        labelZh: "咬咬牙下定决心先把签证办下来，给大学留一场真正的远行",
        labelEn: "Commit to the visa and make room for one proper trip abroad",
        resultTextZh: "手续和预算拆开以后，这趟远行总算有了第一步。",
        resultTextEn:
            "Separating the paperwork and budget gives the trip a first step.",
        fixedEffects: true,
        statDeltas: {'social': 2, 'energy': 8},
        moneyDelta: -800,
        requiredStats: {'money': 800},
        counterDeltas: {'wandererCount': 1},
      ),
      DialogueChoice(
        choiceId: 'friday_suzhou_impulse:b',
        labelZh: "理智劝退但心痒难耐，把签证材料和路线攻略仔仔细细存进收藏夹慢慢攒钱",
        labelEn:
            "Save the visa checklist and itinerary, then keep putting money away",
        resultTextZh: "路线和材料分开收好，等钱包宽裕一点再翻。",
        resultTextEn:
            "You save the itinerary and paperwork separately for when the budget allows.",
        fixedEffects: true,
        statDeltas: {'academic': 1, 'energy': 6},
        counterDeltas: {'wandererCount': 1},
      ),
      DialogueChoice(
        choiceId: 'friday_suzhou_impulse:c',
        labelZh: "算了太贵了，关掉攻略先睡个好觉省下这笔钱",
        labelEn: "Close the itinerary and keep the money for now",
        resultTextZh: "你关了页面，今晚不用再跟机票价格较劲。",
        resultTextEn:
            "You close the page and stop fighting with flight prices for tonight.",
        fixedEffects: true,
        statDeltas: {'energy': 7, 'social': 1},
      ),
    ],
  ),
  _campusAnchorEvent(
    id: "station_waiting_homework",
    title: ("Finishing Homework in the Waiting Hall", "高铁候车室里赶完最后一段"),
    body: (
      "Your train home is delayed half an hour. Amid the noise, you balance a laptop on your knees, put on noise-cancelling headphones, and finish the last paragraph.",
      "周末短途出门返程时高铁晚点了半小时，候车室里人声嘈杂，你索性把笔记本架在膝盖上，戴上降噪耳机把作业最后一段收尾敲完了。"
    ),
    speaker: ("", ""),
    action: 'life',
    pool: CampusEventPool.turnaround,
    route: 'wanderer',
    choices: [
      DialogueChoice(
        choiceId: 'station_waiting_homework:a',
        labelZh: "趁着候车室莫名专注的氛围，一口气把全文排版也顺完",
        labelEn: "Use the unexpected focus to finish formatting too",
        resultTextZh: "排版检查一遍没问题，你合上电脑等广播。",
        resultTextEn:
            "One last formatting pass looks good, and you close the laptop.",
        fixedEffects: true,
        statDeltas: {'academic': 3, 'energy': 3},
        counterDeltas: {'wandererCount': 1},
      ),
      DialogueChoice(
        choiceId: 'station_waiting_homework:b',
        labelZh: "写完刚好发车，顺手拍张站台夕阳发动态记录这趟小出走",
        labelEn:
            "Take a sunset photo on the platform just as the train is called",
        resultTextZh: "最后一笔写完刚好开始检票，站台夕阳也拍到了。",
        resultTextEn:
            "Boarding starts just as you finish, and you still catch the platform sunset.",
        fixedEffects: true,
        statDeltas: {'academic': 2, 'social': 3, 'energy': 5},
        counterDeltas: {'wandererCount': 1},
        riskStat: 'energy',
        riskNearTextEn:
            "You manage one photo before packing the laptop and joining the queue.",
        riskNearTextZh: "只来得及拍一张，你边收电脑边跟着队伍进站。",
        riskMissTextEn:
            "The boarding call sends you straight to the gate without stopping for a photo.",
        riskMissTextZh: "广播催检票，你先收好电脑，没再停下来拍照。",
      ),
      DialogueChoice(
        choiceId: 'station_waiting_homework:c',
        labelZh: "合上电脑去站内买杯热饮发会儿呆，慢慢等检票",
        labelEn: "Close the laptop, buy a hot drink, and wait to board",
        resultTextZh: "热饮捧在手里，候车的半小时没那么难熬了。",
        resultTextEn: "A hot drink makes the extra half hour easier.",
        fixedEffects: true,
        statDeltas: {'academic': 1, 'energy': 7},
        moneyDelta: -18,
        requiredStats: {'money': 18},
        counterDeltas: {'wandererCount': 1},
      ),
    ],
  ),
];
