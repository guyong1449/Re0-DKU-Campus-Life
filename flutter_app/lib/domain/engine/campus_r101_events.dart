part of 'campus_extra_events.dart';

const _r101ReplacedEventIds = <String>{
  'summer_research_rival',
  'rain_bus_breakdown',
  'anonymous_treehole',
  'two_crushes_table',
  'encrypted_usb',
  'concert_ticket_dm',
  'used_textbook_resale',
  'event_photography',
  'takeout_mystery',
  'study_room_socket',
};

DialogueChoice _r101Choice(
  String id,
  String labelZh,
  String resultZh, {
  String? labelEn,
  String? resultEn,
  Map<String, int> stats = const {},
  int money = 0,
  int energyRecovery = 0,
  bool fixedEffects = false,
  int contactDelta = 0,
  String? contactId,
  String? grantItem,
  List<String> tags = const [],
  Map<String, int> counters = const {},
  String? requiredMemory,
  Map<String, int> requiredStats = const {},
  String? riskStat,
  double riskChance = .55,
  String? riskSupport,
  String? nearZh,
  String? nearEn,
  String? missZh,
  String? missEn,
  List<String> successTags = const [],
  List<String> nearTags = const [],
  List<String> missTags = const [],
  Map<String, int> successCounters = const {},
  Map<String, int> nearCounters = const {},
  Map<String, int> missCounters = const {},
}) =>
    DialogueChoice(
      choiceId: id,
      labelZh: labelZh,
      labelEn: labelEn ?? _defaultR101ChoiceLabelEn(id),
      requiredMemoryTag: requiredMemory,
      requiredStats: requiredStats,
      requiredContactId: contactId,
      statDeltas: stats,
      moneyDelta: money,
      energyRecovery: energyRecovery,
      fixedEffects: fixedEffects,
      contactDelta: contactDelta,
      grantItemId: grantItem,
      storyTags: tags,
      counterDeltas: counters,
      riskStat: riskStat,
      riskBaseChance: riskChance,
      riskSupportNodeId: riskSupport,
      resultTextZh: resultZh,
      resultTextEn: resultEn ??
          (riskStat == null
              ? _defaultR101ChoiceResultEn(id)
              : throw StateError('Missing authored risk success result for $id')),
      riskNearTextZh: nearZh,
      riskNearTextEn: nearEn,
      riskMissTextZh: missZh,
      riskMissTextEn: missEn,
      riskSuccessStoryTags: successTags,
      riskNearStoryTags: nearTags,
      riskMissStoryTags: missTags,
      riskSuccessCounterDeltas: successCounters,
      riskNearCounterDeltas: nearCounters,
      riskMissCounterDeltas: missCounters,
    );

CampusExtraEvent _r101Event({
  required String id,
  required String titleZh,
  required String lineZh,
  String? titleEn,
  String? lineEn,
  required String actionId,
  required String sceneSource,
  required CampusEventPool pool,
  required List<DialogueChoice> choices,
  Set<String> anchorRoutes = const {},
  bool Function(CampusRun run)? eligibility,
  int deadlineWeeks = 1,
  CampusDelayStrategy delayStrategy = CampusDelayStrategy.none,
}) {
  final review = _finalReviewV3[id];
  final bodyEn = review?.line.$1 ?? lineEn ?? _r101EventEnglish[id]?.line ??
      'A small campus moment asks you to decide what matters next.';
  return CampusExtraEvent(
      id: id,
      group: 'r101',
      titleZh: review?.title.$2 ?? titleZh,
      titleEn:
          review?.title.$1 ?? titleEn ?? _r101EventEnglish[id]?.title ?? 'A Campus Turning Point',
      lineZh: review?.line.$2 ?? lineZh,
      lineEn: bodyEn,
      actionId: actionId,
      sceneSource: sceneSource,
      pool: review?.pool ?? pool,
      anchorRouteIds: anchorRoutes,
      oneShot: true,
      eligibility: eligibility,
      deadlineWeeks: deadlineWeeks,
      delayStrategy: delayStrategy,
      dialogue: DialogueScene(
        sceneId: 'extra:$id',
        speakerNameZh: switch (id) {
          'campus_livehouse_encore' => '小王',
          'lawson_oden_midnight' => '熟人',
          'offcampus_shoot_referral' => '咖啡馆店主',
          _ => '',
        },
        speakerNameEn: switch (id) {
          'campus_livehouse_encore' => 'Xiao Wang',
          'lawson_oden_midnight' => 'Familiar face',
          'offcampus_shoot_referral' => 'Café owner',
          _ => '',
        },
        expressionTag: 'r101',
        linesZh: [review?.line.$2 ?? lineZh],
        linesEn: [bodyEn],
        choices: _reviewedChoices(id, actionId, choices),
      ),
    );
}

String _defaultR101ChoiceLabelEn(String id) => switch (id.split(':').last) {
      'a' => 'Take the measured path',
      'b' => 'Take the bold path',
      _ => 'Choose a gentler way out',
    };

String _defaultR101ChoiceResultEn(String id) => switch (id.split(':').last) {
      'a' => 'You steady the moment and carry the choice through.',
      'b' => 'You commit to the gamble, and the scene shifts around it.',
      _ => 'You step back before the moment can harden into another problem.',
    };

typedef _R101EventEnglish = ({String title, String line});

const _r101EventEnglish = <String, _R101EventEnglish>{
  'crisis_rainy_door': (
    title: 'The Night the Door Slammed',
    line:
        'After three sleepless nights, you and your partner explode over the core idea. They shut the laptop, walk into the cold rain, and leave tomorrow morning\'s presentation hanging by a thread.',
  ),
  'crisis_midnight_call': (
    title: 'The Call You Failed to Catch',
    line:
        'Twenty minutes before your midnight deadline, a trembling voice call comes in. Your partner asks whether you can stay on the line for a while.',
  ),
  'crisis_autumn_crossroad': (
    title: 'The Crossroad Where Everyone Drifted Apart',
    line:
        'By the fifth autumn week, the dinner group has gone quiet. Everyone is tired or changing direction, and one more cancellation may scatter the group for good.',
  ),
  'canteen_microwave_rewind': (
    title: 'The Canteen Microwave Chime',
    line:
        'At 10:30 p.m., the empty canteen microwave spins backward. The lights flicker, it chimes, and the week on your phone calendar slips back by one.',
  ),
  'ev_outlier': (
    title: 'The Outlier',
    line:
        'At 2 a.m., the main curve finally settles—except for a few stubborn points that refuse to make sense before tomorrow\'s lab meeting.'
  ),
  'ev_presentation_2am': (
    title: 'Presentation at 2 A.M.',
    line:
        'Tomorrow\'s presentation is close, but your teammate\'s slides are collapsing and they have already gone offline.'
  ),
  'ev_825_morning': (
    title: 'It Is Already 8:25!',
    line:
        'The alarm somehow disappeared. The morning quiz has started, and another assignment is due this afternoon.'
  ),
  'ev_thursday_clash': (
    title: 'Thursday Night Collision',
    line:
        'You promised to meet your companion for dinner, but your course team suddenly schedules another meeting that afternoon.'
  ),
  'ev_midnight_dm': (
    title: 'The Midnight Message',
    line:
        'A classmate has tested your prototype and wants to build a second version, just as detailed TA comments arrive on another assignment.'
  ),
  'ev_ai_neuro_quip': (
    title: 'The Extra Line on the Screen',
    line:
        'At 1 a.m., the AI fixes your prose, teases your third however, and tells you to sleep while the group chat floods with new AGI and RSI posts.'
  ),
  'ev_sleepless_friday': (
    title: 'A Sleepless Friday Night',
    line:
        'A spare microphone sits on the desk while a last-minute ticket out of Kunshan becomes available for tomorrow morning.'
  ),
  'ev_dayuwan_new_spot': (
    title: 'A New Place in Dayuwan',
    line:
        'Friends book a table at a new restaurant in Dayuwan. Everyone agrees to split the dinner bill. Some want dessert by the lake, but your assignment is still open on your laptop back on campus. After the main course, you’ll have to decide how much of the evening to spend out.'
  ),
  'ev_silent_group_chat': (
    title: 'The Silent Group Chat',
    line:
        'A teammate asks for help in the project chat. Everyone has read it, but no one answers.'
  ),
  'ev_album_full': (
    title: 'Photo Storage Full',
    line:
        'Your phone is packed with blurred slides, sunsets, campus cats, schedules, portraits, and street scenes from outside Kunshan.'
  ),
  'ev_canteen_gpa_anxiety': (
    title: 'GPA Talk at the Next Table',
    line:
        'Over dinner, the next table compares grading curves, replies from summer research supervisors, and fall recruiting timelines. You still have half a bowl of rice, but you are already counting the emails you have sent and the work you have left this week.'
  ),
  'anonymous_treehole': (
    title: 'Half a Screenshot on the Anonymous Wall',
    line:
        'An anonymous campus post mocks a cropped slide from your club showcase. The comments are already guessing who you are.'
  ),
  'two_crushes_table': (
    title: 'Shared table turns into a reunion',
    line:
        'You hope for a quiet meal, but one familiar face waves, then a roommate and two club friends pull over chairs until the small table becomes a reunion.'
  ),
  'showcase_topic_clash': (
    title: 'A Showcase Topic Collision',
    line:
        'The strongest team in your cohort chose almost the same dataset and angle—and they present immediately before you.'
  ),
  'encrypted_usb': (
    title: 'The Senior\'s Old USB Drive',
    line:
        'A senior you admire leaves you their notes, reading lists, and schedule on an old drive, with one warning: do not live exactly as they did.'
  ),
  'library_rain_walk': (
    title: 'Rain After the Library Closes',
    line:
        'At eleven, the library goes dark. Under the awning, the last student from your floor is listening to the same obscure late-night show you use for sleepless nights.'
  ),
  'concert_ticket_scam': (
    title: 'The Marked-Up Concert Ticket',
    line:
        'A resale account offers the front-row ticket you wanted at twice face value, but insists on an immediate private transfer before anyone else takes it.'
  ),
  'ai_bluff_report': (
    title: 'The Report the AI Is Bluffing Through',
    line:
        'Your analysis produced no significant result. The AI offers a polished conclusion and several confident citations you have not checked, with the deadline less than an hour away.'
  ),
  'esports_scrim_invite': (
    title: 'A Late-Night Tryout Referral',
    line:
        'Your roommate\'s teammate needs one more player for an online cup tonight. A strong showing could lead to a semiprofessional practice group.'
  ),
  'dayuwan_sunset_bike': (
    title: 'Two Bars of Battery at Dayuwan',
    line:
        'You bike toward the orange sunset with someone close, but halfway down the boardwalk the battery indicator begins flashing at two bars.'
  ),
  'lawson_oden_midnight': (
    title: 'The Last Two Daikon Pieces',
    line:
        'You leave the study room at 11:30 p.m. At FamilyMart, two pieces of daikon are left in the oden pot. Someone you know walks in after class. You ask the clerk for two small portions, one for each of you. The clerk ladles daikon and hot broth into two straight-sided paper cups and hands them over.'
  ),
  'gym_badminton_deuce': (
    title: 'Badminton at 20–20',
    line:
        'Your court has five minutes left. Two veterans tie the score at twenty, and even the next court pauses to watch the deciding rally.'
  ),
  'campus_livehouse_encore': (
    title: 'The Backup Microphone Stand',
    line:
        'Twenty minutes before the campus livehouse opens, the lead microphone stand breaks and Xiao Wang waves you backstage for help.'
  ),
  'dorm_mahjong_after_midterm': (
    title: 'One Seat Short in the Common Room',
    line:
        'After a brutal midterm, your roommate calls you into a no-stakes mahjong game that only needs one more player.'
  ),
  'course_reg_freeze': (
    title: 'The Spinning Registration Page',
    line:
        'The registration page freezes while your core course drops to two remaining seats and your roommate has already secured a place.'
  ),
  'lib_security_eleven_pm': (
    title: 'The Flashlight at Eleven',
    line:
        'The closing bell rings just as your proof reaches its final two steps, and the security guard\'s flashlight crosses the shelves.'
  ),
  'sem_grid_drop': (
    title: 'The Jammed Sample Stage',
    line:
        'With twenty-five minutes of microscope time left, the sample-stage clamp jams while the next group waits outside.'
  ),
  'senior_group_meeting_invite': (
    title: 'A Seat in the Next Lab Meeting',
    line:
        'A senior offers to bring you into a neighboring lab meeting where the supervisor may remember a thoughtful new face.'
  ),
  'kunshan_parent_tutoring': (
    title: 'A Tutoring Trial from a Parent Group',
    line:
        'A local parent offers a well-paid two-hour trial lesson and expects you to unpack an olympiad-level problem on the spot.'
  ),
  'offcampus_shoot_referral': (
    title: 'Xiao Chen\'s Urgent Off-Campus Photo Job',
    line:
        'A Dayuwan café needs opening-day photos within forty-eight hours after its photographer falls ill.'
  ),
  'locker_wrong_meal_code': (
    title: 'The Extra-Spicy Meal in Your Locker',
    line:
        'You open the pickup locker expecting tomato beef and find a bowl of extra-spicy malatang instead.'
  ),
  'laundry_rain_tumble': (
    title: 'Hang Up the Shirt',
    line:
        'The rain has just stopped. Your shirt is still damp, and you present tomorrow morning. You find a hanger and look for a spot with a breeze.'
  ),
  'roommate_late_lamp': (
    title: 'One Small Lamp in a Two-Person Dorm',
    line:
        'At half past midnight, your roommate types under the dimmest warm lamp with a towel under the keyboard so you can sleep.'
  ),
  'shanghai_weekend_last_train': (
    title: 'The Last Train Back to Kunshan',
    line:
        'The final train leaves in twenty-four minutes just as the bakery by the metro brings out its last hot tray.'
  ),
};

bool _hasRegret(CampusRun run) =>
    run.memories.any((memory) => memory.startsWith('regret:'));

final campusR101Events = <CampusExtraEvent>[
  _r101Event(
    id: 'crisis_rainy_door',
    titleZh: '摔门出去的那一晚',
    lineZh:
        '连续熬了三个通宵，展示前夜你和同伴因为核心思路彻底吵翻。对方红着眼合上电脑，丢下一句“那就全按你的来”摔门走了。外头下着冷雨，明天一早就要上台。',
    actionId: 'social',
    sceneSource: 'rainyHallwayDoor',
    pool: CampusEventPool.pressure,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.coreCrisis,
    anchorRoutes: const {'envy', 'dance_hall'},
    eligibility: (run) => run.totalWeekPlayed >= 2,
    choices: [
      _r101Choice(
        'crisis_rainy_door:a',
        '追出去递把伞，把卡死的方案当场拆开重谈',
        '你在走廊尽头追上了人。没说客套话，也没把错全往自己身上揽，只是把两份思路摆在一起各退半步。虽然熬到凌晨两点，但台上的默契保住了。',
        stats: const {'energy': -3, 'social': 3},
        tags: const ['mem:caught_in_rain'],
        resultEn: 'You catch up at the end of the hall, lay both ideas side by side and meet halfway. You work until two, but stay in sync onstage.',
        riskStat: 'social',
        riskChance: .62,
        riskSupport: 'study_partner',
        nearZh: '你在雨里追上了人，话虽说软了些，但彼此还是憋着一口气熬完了这一夜。',
        nearEn: 'You catch up in the rain. Your words soften, but you both stay tense through the night.',
        missZh: '你冲出去时雨太大，人已经拐进了宿舍楼。消息发出去半天没回，第二天展示冷冰冰地走完了流程。',
        missEn: 'By the time you run out, they have turned into the dorm. They never answer your message, and the next day\'s presentation is painfully stiff.',
        missTags: const ['regret:broken_partner'],
      ),
      _r101Choice(
        'crisis_rainy_door:b',
        '留在原地先改自己的部分，等明天再说',
        '第二天展示冷冰冰地走完了流程。之后两周，你们在走廊碰面只剩礼貌点头。',
        stats: const {'academic': 1, 'social': -3},
        tags: const ['regret:broken_partner'],
      ),
      _r101Choice(
        'crisis_rainy_door:c',
        '在话还没说重之前，先喊停去倒两杯热水',
        '你提前避开了那句最伤人的话。对方愣了一秒，紧绷的肩膀慢慢松了下来。',
        requiredMemory: 'mem:microwave_rewind',
        stats: const {'social': 4, 'energy': -1},
        tags: const ['mem:rewound_rainy_door'],
        counters: const {'envyCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'crisis_midnight_call',
    titleZh: '没接住的那通电话',
    lineZh: '深夜十二点，你正卡在作业死线前最后二十分钟，手机突然响起语音来电。同伴声音发颤，带着哭腔问你现在方不方便说会儿话。',
    actionId: 'social',
    sceneSource: 'midnightCallScreen',
    pool: CampusEventPool.pressure,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.coreCrisis,
    anchorRoutes: const {'envy', 'dance_hall'},
    eligibility: (run) => run.totalWeekPlayed >= 2,
    choices: [
      _r101Choice(
        'crisis_midnight_call:a',
        '先接电话，安静陪着把最难熬的半小时撑过去',
        '你没讲大道理，只是安静听着、偶尔应一声。作业最后卡着迟交线交了上去，但电话挂断前，对方的呼吸终于平稳下来。',
        stats: const {'academic': -2, 'social': 4, 'energy': -2},
        tags: const ['mem:answered_midnight_call'],
        resultEn: 'You listen quietly. The assignment goes in just before the late cutoff, and their breathing steadies before they hang up.',
        riskStat: 'energy',
        riskChance: .62,
        riskSupport: 'roommate',
        nearZh: '你一边听电话一边手忙脚乱传文件，最后两边都算勉强接住，只是挂断后累得说不出话。',
        nearEn: 'You juggle the call and the upload. Both just about work out, but you are too tired to speak after hanging up.',
        missZh: '你接起来却因为太困分了神，只顾着盯死线倒计时。对方听出你的心不在焉，轻声说了句“算了你先忙”便挂了电话。',
        missEn: 'You pick up, but fatigue keeps your eyes on the countdown. They hear you getting distracted and hang up, telling you to finish your work.',
        missTags: const ['regret:missed_call'],
      ),
      _r101Choice(
        'crisis_midnight_call:b',
        '按掉电话，回一句“我赶完死线马上回你”',
        '交完作业再打过去已经没人接了。第二天对方只回了句“没事了，睡一觉就好”，从此再没找你聊过心事。',
        stats: const {'academic': 2, 'social': -3},
        tags: const ['regret:missed_call'],
      ),
      _r101Choice(
        'crisis_midnight_call:c',
        '提前半小时收尾，主动发去一句“下楼走走吗”',
        '电话还没来得及打过来，你已经在楼下等到了人。对方没问你怎么知道，只是并肩走了两圈。',
        requiredMemory: 'mem:microwave_rewind',
        stats: const {'social': 4},
        tags: const ['mem:rewound_midnight_call'],
        counters: const {'envyCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'crisis_autumn_crossroad',
    titleZh: '各自走散的路口',
    lineZh:
        '深秋的第五周，原本说好期中后一起吃顿饭的小群安静了好几天。有人忙着转方向，有人被连续熬夜拖垮，群里陆续冒出两句“这周太忙就不去了”，眼看这局就要彻底散了。',
    actionId: 'social',
    sceneSource: 'autumnCrossroad',
    pool: CampusEventPool.turnaround,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.coreCrisis,
    anchorRoutes: const {'envy', 'dance_hall'},
    eligibility: (run) =>
        run.totalWeekPlayed >= 5 &&
        run.totalWeekPlayed <= (run.campaignWeeks == 7 ? 6 : 18),
    choices: [
      _r101Choice(
        'crisis_autumn_crossroad:a',
        '不催大群，逐个私聊把没说开的话递过去，约个轻松的短局',
        '你没有硬把所有人的日程塞进同一晚，只是把几处拧巴的误会轻声挑破。最后大家各自挤出了一小时，在冷风里吃完了这顿饭。',
        stats: const {'energy': -2, 'social': 3},
        tags: const ['mem:held_everyone_together'],
        resultEn: 'You clear up a few misunderstandings. Everyone makes an hour, and you finish dinner together in the cold.',
        riskStat: 'social',
        riskChance: .62,
        riskSupport: 'mentor_club',
        nearZh: '最后只凑齐了一半人，大家吃得匆忙，但至少没让小群彻底冷掉。',
        nearEn: 'Only half the group makes it, and dinner is rushed, but the group chat stays alive.',
        missZh: '私聊发出去一轮，大家各自撞期实在凑不齐。小群很快沉到了列表最底下，直到期末都没再约成。',
        missEn: 'Everyone has a clash. The chat sinks to the bottom of the list, and nobody gets dinner together before finals.',
        missTags: const ['regret:drifted_apart'],
      ),
      _r101Choice(
        'crisis_autumn_crossroad:b',
        '大家都忙，就算了吧',
        '群聊很快沉到了列表最底下。直到第七周快结束，都没再凑齐过一次。',
        stats: const {'energy': 1, 'social': -2},
        tags: const ['regret:drifted_apart'],
      ),
      _r101Choice(
        'crisis_autumn_crossroad:c',
        '借着重来的记忆，在各自错开前把时间线悄悄对齐',
        '你早一步帮两边错开了最忙的那个傍晚。没人知道原本这里会是一场散场，大家笑着约好第七周拍张合照。',
        requiredMemory: 'mem:microwave_rewind',
        stats: const {'social': 5},
        tags: const ['mem:rewound_crossroad'],
        counters: const {'envyCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'canteen_microwave_rewind',
    titleZh: '食堂微波炉的“叮”',
    lineZh:
        '晚上十点半，食堂空得只剩角落那台微波炉还在亮着微弱的绿字。你把凉掉的饭放进去，按下加热。转盘逆时针转过最后三秒，顶灯突然闪了一阵频，耳边响起低沉的嗡鸣——“叮”的一声，手机屏幕上的周历数字竟往回跳了一格。',
    actionId: 'meal',
    sceneSource: 'canteenMicrowaveRewind',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'envy'},
    eligibility: (run) =>
        run.totalWeekPlayed >= 4 &&
        run.totalWeekPlayed <= (run.campaignWeeks == 7 ? 6 : 18) &&
        _hasRegret(run) &&
        run.lv2ContactCount >= 1,
    choices: [
      _r101Choice(
        'canteen_microwave_rewind:a',
        '端起热好的饭转身，回到还没留下遗憾的那一周',
        '“叮”的余音还没散，顶灯和人声便沿着原路退回。手机周历停在遗憾发生前的那一格，你端着重新温热的饭，记住了这一次该在哪个夜晚提前伸手。',
        labelEn: 'Carry the warm meal back to the week before the regret',
        resultEn:
            'The chime lingers as lights and voices run backward. Your calendar stops one week before the regret, and this time you know where to arrive early.',
        tags: const ['mem:microwave_rewind'],
        counters: const {'envyCount': 1},
      ),
      _r101Choice(
        'canteen_microwave_rewind:b',
        '摇摇头当自己太困看花了眼，照常回寝',
        '热气扑在脸上，手机时间恢复正常。你决定接受已经发生的一切。',
        stats: const {'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_outlier',
    titleZh: '离群值',
    lineZh: '凌晨两点，主曲线终于跑顺了，最右边却冒出几个解释不通的离群值，明早就要组会。',
    actionId: 'research',
    sceneSource: 'data',
    pool: CampusEventPool.pressure,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.waitForThreshold,
    anchorRoutes: const {'dream_within_dream', 'vainglory'},
    choices: [
      _r101Choice('ev_outlier:a', '红框标出，组会照实说', '你把离群值标了出来。数据不算完美，但至少经得起问。'),
      _r101Choice(
        'ev_outlier:b',
        '熬夜顺着离群值查下去',
        '翻出一条没人注意过的规律，备忘录里记满新的 idea',
        stats: const {'tech': 3, 'energy': -2},
        tags: const ['mem:kept_outlier'],
        resultEn: 'You find a pattern no one noticed and fill your notes with new ideas.',
        riskStat: 'tech',
        nearZh: '没彻底解开，但排除了代码 bug',
        nearEn: 'You do not solve it completely, but you rule out a bug in the code.',
        missZh: '没彻底解开，但排除了代码 bug',
        missEn: 'You do not solve it completely, but you rule out a bug in the code.',
      ),
      _r101Choice(
        'ev_outlier:c',
        '顺手把离群值删了',
        '图瞬间干净得像论文配图，汇报一路绿灯',
        stats: const {'academic': 2},
        tags: const ['mem:hid_outlier'],
        resultEn: 'The plot looks ready for publication, and the presentation goes smoothly.',
        riskStat: 'academic',
        nearZh: '老师盯着坐标轴停了两秒，问右半边样本怎么少了三个',
        nearEn: 'The instructor pauses at the axes and asks why three samples are missing from the right side.',
        missZh: '老师盯着坐标轴停了两秒，问右半边样本怎么少了三个',
        missEn: 'The instructor pauses at the axes and asks why three samples are missing from the right side.',
        counters: const {'vaingloryBCount': 1},
        missCounters: const {'vaingloryBCount': 1},
      ),
      _r101Choice(
        'ev_outlier:d',
        '写个诊断脚本定位采样偏差，反手把离群值做成组会亮点',
        '组会现场你直接放出诊断脚本和分层对照，导师当场把你的图放进了下周组会范例。',
        labelEn:
            'Write a quick diagnostic script and turn the outliers into the highlight',
        resultEn:
            'Your diagnostic breakdown impresses the advisor and becomes next week’s lab example.',
        requiredStats: const {'tech': 65},
        stats: const {'tech': 4, 'academic': 2},
        tags: const ['mem:kept_outlier'],
      ),
    ],
  ),
  _r101Event(
    id: 'ev_presentation_2am',
    titleZh: '熬夜赶 Presentation',
    lineZh: '明天上午 Presentation，队友负责的那几页明显写崩，消息发过去已经离线。',
    actionId: 'class',
    sceneSource: 'studyRoomCoop',
    pool: CampusEventPool.pressure,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.rollingDeadline,
    anchorRoutes: const {'pride', 'wrath'},
    choices: [
      _r101Choice(
          'ev_presentation_2am:a', '留好批注，明早课前拉人一起改', '你标出几处硬伤，定了明早七点的闹钟。'),
      _r101Choice(
        'ev_presentation_2am:b',
        '清干净自己重写，顺手锁了编辑',
        '按自己的思路敲到凌晨三点，发了句“我改完了，你们看一下”。',
        stats: const {'academic': 3, 'social': -2},
        tags: const ['mem:rewrote_alone'],
        counters: const {'prideCount': 1},
      ),
      _r101Choice(
        'ev_presentation_2am:c',
        '把分工记录和修改历史截进课程群',
        '群里安静了十分钟，对方早上醒来疯狂私信解释，组里气氛彻底冷了下来。',
        stats: const {'tech': 1, 'social': -3},
        tags: const ['mem:called_out_group'],
        counters: const {'wrathCount': 1},
      ),
      _r101Choice(
        'ev_presentation_2am:d',
        '十分钟重排逻辑骨架并留好演讲提示，明早带全组稳稳拿捏',
        '你没推翻队友的心血，而是把骨架理顺并留了三句过渡词。第二天上台流畅得像彩排过三遍，课后队友主动请全组喝了奶茶。',
        labelEn:
            'Restructure the deck in ten minutes and leave crisp cues for everyone',
        resultEn:
            'The presentation lands smoothly without alienating anyone, and your teammates treat you to milk tea.',
        requiredStats: const {'academic': 75, 'social': 50},
        stats: const {'academic': 4, 'social': 3},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_825_morning',
    titleZh: '早八要迟到了！',
    lineZh: '闹钟不知道什么时候滑掉了，睁眼已经 8:25，早八小测已经开始，下午还有一份作业截止。',
    actionId: 'rest',
    sceneSource: 'dormCurtainMorning',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'sloth', 'vainglory', 'unresolvable'},
    choices: [
      _r101Choice(
        'ev_825_morning:a',
        '抓起电脑先赶下午作业，找搭子要录屏笔记',
        '早八彻底凉了，好在搭子发来了重点，下午那份卡着线交了上去。',
        stats: const {'academic': -1, 'energy': -2},
        tags: const ['mem:emergency_save'],
      ),
      _r101Choice(
        'ev_825_morning:b',
        '硬着头皮发邮件说突发肠胃炎请病假',
        '教授回了句“好好休息”，没要证明',
        tags: const ['mem:fake_sick_leave'],
        resultEn: 'The professor tells you to rest and asks for no proof.',
        riskStat: 'academic',
        riskChance: .50,
        nearZh: '教授要求补交医院单据，只能认栽扣分',
        nearEn: 'The professor asks for a medical note, and you have to accept the deduction.',
        missZh: '教授要求补交医院单据，只能认栽扣分',
        missEn: 'The professor asks for a medical note, and you have to accept the deduction.',
        counters: const {'vaingloryBCount': 1},
        missTags: const ['mem:emergency_save'],
        missCounters: const {'vaingloryBCount': 1},
      ),
      _r101Choice(
        'ev_825_morning:c',
        '手机静音，拉严床帘继续睡',
        '走廊脚步声很快远了，一觉睡到下午三点。',
        stats: const {'energy': 4, 'academic': -3},
        tags: const ['mem:skipped_morning'],
        counters: const {'sleepCount': 1},
      ),
      _r101Choice(
        'ev_825_morning:d',
        '一跃而起冲刺进教室，凭平时底子当场稳切小测和下午作业',
        '冲进教室还剩十五分钟，你脑子异常清醒，一口气写完小测还顺手把下午作业收了尾。',
        labelEn:
            'Sprint to class at full energy and ace both the quiz and afternoon deadline',
        resultEn:
            'You arrive with fifteen minutes left, breeze through the quiz, and finish the afternoon submission early.',
        requiredStats: const {'energy': 65},
        stats: const {'academic': 3},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_thursday_clash',
    titleZh: '周四晚上的撞车',
    lineZh: '明明和{对象名}约好了周四吃晚饭，下午课程小组却临时加了一场会。',
    actionId: 'social',
    sceneSource: 'canteenNight',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'meeting_you', 'greed', 'envy'},
    choices: [
      _r101Choice(
        'ev_thursday_clash:a',
        '加会和杂活全接，晚饭一推再推',
        '群里连改三次时间，最后自己在楼下啃了根玉米肠。',
        stats: const {'academic': 2, 'energy': -3},
        tags: const ['mem:overbooked'],
        counters: const {'greedCount': 1},
      ),
      _r101Choice(
        'ev_thursday_clash:b',
        '推掉杂活，迟到也冲下楼赴约',
        '{周四赴约结果}',
        stats: const {'social': 3},
        tags: const ['mem:friend_dinner'],
      ),
      _r101Choice(
        'ev_thursday_clash:c',
        '先开完会，明早拎着对方常喝的饮料去楼下补救',
        '第二天一早算准时间递过去，对方愣了一下笑出声。',
        stats: const {'social': 3},
        tags: const ['mem:made_it_up'],
        counters: const {'envyCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_midnight_dm',
    titleZh: '半夜弹出来的私信',
    lineZh: '课程项目已稳拿高分，半夜收到隔壁同学私信说试跑了你的原型，问能不能一起做第二版；同时助教也刚批完你另一份作业的细碎修改建议。',
    actionId: 'research',
    sceneSource: 'demoProjection',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'this_war_of_mine', 'trade_time_for_world'},
    choices: [
      _r101Choice(
        'ev_midnight_dm:a',
        '彻底不睡了，照着批注死磕到满格',
        '折腾到凌晨两点，平板里的红批一条条划掉，桌面清得干干净净。',
        stats: const {'academic': 3, 'energy': -2},
        tags: const ['mem:perfected_draft'],
      ),
      _r101Choice(
        'ev_midnight_dm:b',
        '连夜修完 bug，认真回复对方约第二版',
        '凌晨一点推完修复版，对面秒回“能跑了”，约好了下周继续推进。',
        stats: const {'tech': 2, 'social': 2, 'energy': -2},
        tags: const ['mem:prototype_user'],
      ),
      _r101Choice('ev_midnight_dm:c', '回句明早看，合上电脑先睡', '已经够交差了，今晚先放过自己。',
          stats: const {'energy': 2}),
      _r101Choice(
        'ev_midnight_dm:d',
        '半小时高效清完批注顺手修掉原型 bug，两边一起稳稳拿下',
        '思路全开时效率高得惊人，十二点半前你把满格修改稿和可运行第二版一并推了上去，还能按时睡觉。',
        labelEn:
            'Clear the revision notes and patch the prototype in half an hour',
        resultEn:
            'In peak flow, you submit the polished draft and push the v2 fix before 12:30 a.m.',
        requiredStats: const {'academic': 75, 'tech': 60},
        stats: const {'academic': 3, 'tech': 3, 'social': 2},
        tags: const ['mem:perfected_draft', 'mem:prototype_user'],
      ),
    ],
  ),
  _r101Event(
    id: 'ev_ai_neuro_quip',
    titleZh: '屏幕多回的那半句',
    lineZh:
        '凌晨一点把英文草稿丢给 AI 顺语病，它改完突然毒舌又贴心地补了一句：“第三段 however 用了三次，你是不是又边刷视频边写？困了就去睡，别硬撑了。”同时群聊里正热闹地转着 AGI 与 RSI 的最新帖子。',
    actionId: 'research',
    sceneSource: 'adventGlowingScreen',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'advent', 'vainglory'},
    choices: [
      _r101Choice(
        'ev_ai_neuro_quip:a',
        '顺着话头跟它斗两句嘴，继续深度协作',
        '它居然精准接住了你随口抛的梗，你划掉群聊推送，重新把思路敲进输入框。',
        stats: const {'tech': 2},
        tags: const ['mem:ai_banter'],
        counters: const {'adventCount': 1},
      ),
      _r101Choice(
        'ev_ai_neuro_quip:b',
        '干脆让它把最后一段结论直接扩写完交上去',
        '三十秒吐出一段很顺眼的收尾，没核对引用直接交了上去。',
        stats: const {'academic': 1},
        tags: const ['mem:ai_bluff_quick'],
        counters: const {'vaingloryBCount': 1},
      ),
      _r101Choice('ev_ai_neuro_quip:c', '改完语病直接关网页睡觉', '把工具当工具用完就关，刷牙上床。',
          stats: const {'energy': 2}),
    ],
  ),
  _r101Event(
    id: 'ev_sleepless_friday',
    titleZh: '睡不着的周五晚上',
    lineZh: '周五深夜睡不着，桌上摆着闲置的麦，手机弹出随手候补的明早昆山南站短途票兑现通知。',
    actionId: 'rest',
    sceneSource: 'lateNightMicStream',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'galaxy_railway', 'wanderer', 'sloth'},
    choices: [
      _r101Choice(
        'ev_sleepless_friday:a',
        '把麦插上，开个深夜伴学杂谈小播',
        '陆续进来七八个同样失眠的陌生人，你对着弹幕扯了两个钟头倒霉事。',
        stats: const {'energy': -1, 'social': 1},
        tags: const ['mem:started_stream'],
        counters: const {'streamCount': 1, 'galaxyCount': 1},
      ),
      _r101Choice(
        'ev_sleepless_friday:b',
        '直接付款，明早背上包去昆山南站',
        '管它下周有什么组会，先把这两天从课表里切出去。',
        stats: const {'energy': 3},
        money: -120,
        grantItem: 'saturday_rail_ticket',
        tags: const ['mem:impulse_train'],
        counters: const {'wandererCount': 1},
      ),
      _r101Choice(
        'ev_sleepless_friday:c',
        '退掉车票，挂个陌生人的深夜直播当白噪音',
        '耳机里声音轻轻的，不知什么时候睡着了。',
        stats: const {'energy': 2},
        tags: const ['mem:listened_stream'],
        counters: const {'streamCount': 1, 'galaxyCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_dayuwan_new_spot',
    titleZh: '大渔湾新开的店',
    lineZh: '周末大家在大渔湾新开的店订了一桌，来之前就在群里说好晚饭 AA。主菜刚上齐，有人已经在看湖边甜品店的菜单。你的作业还开在宿舍电脑上，今晚是接着逛、散完步再回，还是吃完主菜就先走，得趁大家商量下一站的时候决定。',
    actionId: 'social',
    sceneSource: 'dinner',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'vainglory', 'envy'},
    choices: [
      _r101Choice(
        'ev_dayuwan_new_spot:a',
        '吃完饭去湖边甜品店续摊',
        '你付了自己的饭钱和甜品钱。大家坐到店里快打烊，临走把下次聚餐也约好了。',
        labelEn: 'Go for dessert by the lake after dinner',
        resultEn: 'You pay your share of dinner and order dessert. You talk until closing time and make plans to meet again.',
        fixedEffects: true,
        stats: const {'energy': -3, 'social': 4},
        money: -120,
        tags: const ['mem:splurged_dinner'],
        counters: const {'vaingloryACount': 1},
      ),
      _r101Choice(
        'ev_dayuwan_new_spot:b',
        '正常 AA 吃晚饭，饭后一起散步',
        '你们各自付了晚饭钱，沿着大渔湾走了一段。吹过湖风回校时，你觉得人也松快了些。',
        labelEn: 'Split dinner and go for a walk together',
        resultEn: 'Everyone pays their share. A walk along the lake leaves you feeling refreshed by the time you head back.',
        fixedEffects: true,
        stats: const {'energy': -1, 'social': 2},
        energyRecovery: 2,
        money: -85,
        counters: const {'tailwindRiskChecks': 1},
      ),
      _r101Choice(
        'ev_dayuwan_new_spot:c',
        '吃完主菜先回校收尾作业',
        '你在群里转了自己那份饭钱，回校把作业最后一段改完。朋友还发来一张湖边合照。',
        labelEn: 'Head back to campus after the main course to finish your assignment',
        resultEn: 'You send your share of the bill and finish the last section back on campus. Your friends send you a photo from the lake.',
        fixedEffects: true,
        stats: const {'energy': -2, 'academic': 2, 'social': 1},
        money: -75,
      ),
    ],
  ),
  _r101Event(
    id: 'ev_silent_group_chat',
    titleZh: '群里没人回的那条消息',
    lineZh: '社团/课程群里问今晚七点谁能顶半小时收尾，二十分钟没人回。',
    actionId: 'social',
    sceneSource: 'music',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'dance_hall', 'greed', 'pride', 'sloth'},
    choices: [
      _r101Choice(
        'ev_silent_group_chat:a',
        '私信拉熟人一起去搭把手，顺便收摊瞎聊',
        '散场后边搬桌子边瞎扯，认识了好几个新面孔。',
        stats: const {'social': 3, 'energy': -2},
        tags: const ['mem:livehouse_pack'],
      ),
      _r101Choice(
        'ev_silent_group_chat:b',
        '直接回“我来”，顺手把收尾全揽了',
        '一个人把流程和收尾全跑通，负责人问下学期要不要带队。',
        stats: const {'tech': 1, 'energy': -3},
        tags: const ['mem:solo_carry_event'],
        counters: const {'greedCount': 1, 'prideCount': 1},
      ),
      _r101Choice(
        'ev_silent_group_chat:c',
        '把群折叠了，当没看见',
        '屏幕清净了，只是晚上点开群列表时又扫到那条消息。',
        tags: const ['mem:muted_group'],
        counters: const {'sleepCount': 1, 'prideCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_album_full',
    titleZh: '相册空间不足',
    lineZh: '手机提示存储见底，点开相册全是这几周攒的图：拍糊的课堂 PPT、晚霞、校园猫、课表截图，还有几百张自己精心拍的出片和外地街景。',
    actionId: 'rest',
    sceneSource: 'phoneStorageAlbum',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'vainglory', 'wanderer', 'college_daily_life'},
    choices: [
      _r101Choice(
        'ev_album_full:a',
        '翻着翻着越看越沉醉，几百张出片一张都舍不得删，顺手又挑了几张发出去',
        '看着满屏自己精心拍下的画面有点沉醉，心底却隐隐有点乱，又补发了一条动态。',
        stats: const {'social': 1},
        tags: const ['mem:admired_photos'],
        counters: const {'vaingloryACount': 1},
      ),
      _r101Choice(
        'ev_album_full:b',
        '只清重复报错图，拍糊的 PPT、校园猫和晚霞全留着',
        '删了半天只清掉几张废图，那些零碎的日常照片一张没动。',
        stats: const {'energy': 1},
        tags: const ['mem:kept_daily_photos'],
      ),
      _r101Choice(
        'ev_album_full:c',
        '发现外地定位比教学楼还多，顺手搜起下周车票',
        '地图上昆山以外的红点亮了一大片，又开始盘算下周五往哪儿坐两小时车。',
        tags: const ['mem:more_travel_photos'],
        counters: const {'wandererCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'ev_canteen_gpa_anxiety',
    titleZh: '食堂邻桌聊起绩点',
    lineZh: '晚饭吃到一半，邻桌先聊起这学期的给分曲线，又开始对各自的暑研套磁回信和秋招进度。有人已经约了面试，有人还在等第一封回复。你低头看着剩下的半碗饭，也忍不住在心里数起自己还有几封邮件没发、几份材料没交。',
    actionId: 'meal',
    sceneSource: 'canteenNight',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'this_war_of_mine', 'sloth'},
    choices: [
      _r101Choice(
        'ev_canteen_gpa_anxiety:a',
        '吃完饭回自习室加一轮复习',
        '你把最没把握的两道题重新做了一遍，一抬头已经快十一点。',
        labelEn: 'Finish dinner and do another review session',
        resultEn: 'You redo the two problems you were least sure about. It is nearly eleven when you look up.',
        stats: const {'academic': 2, 'energy': -2},
        tags: const ['mem:gpa_anxiety_push'],
      ),
      _r101Choice(
        'ev_canteen_gpa_anxiety:b',
        '回寝室戴耳机刷会儿轻松视频放空',
        '你看完几个轻松的视频，缓过劲来以后把明天要做的事记在了便签上。',
        labelEn: 'Put on headphones in the dorm and decompress with a few light videos',
        resultEn: 'A few light videos help you unwind. Once you feel calmer, you jot down what you need to do tomorrow.',
        fixedEffects: true,
        stats: const {'energy': 2},
        tags: const ['mem:watch_to_escape'],
        counters: const {'streamCount': 1},
      ),
      _r101Choice(
        'ev_canteen_gpa_anxiety:c',
        '笑着插一句“先吃饭，菜要凉了”',
        '大家笑着换了话题，你也把剩下的饭慢慢吃完了。',
        labelEn: 'Smile and say, “Let’s eat before it gets cold”',
        resultEn: 'Everyone laughs and moves on to another topic. You take your time finishing dinner.',
        stats: const {'social': 1, 'energy': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'anonymous_treehole',
    titleZh: '匿名墙的半张截图',
    lineZh:
        '午饭排取餐时手机连震六下——校园墙刚发了一条匿名投稿，截了你上周在社团展示上说错话的半张 PPT，配文阴阳怪气，底下已经盖了二十楼吃瓜，还有人隐约在猜你的名字。',
    actionId: 'social',
    sceneSource: 'canteenNight',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'vainglory', 'unresolvable'},
    choices: [
      _r101Choice(
        'anonymous_treehole:a',
        '不回应，私下把修正版资料发到社团群并联系管理员核查',
        '你没下场对线。两天后新瓜把帖子顶了下去，群里几个真干活的同学顺手给你点了个赞。',
        stats: const {'social': -1, 'academic': 1, 'energy': -2},
      ),
      _r101Choice(
        'anonymous_treehole:b',
        '直接实名在评论区自嘲玩梗，顺便贴出完整版链接',
        '自嘲把节奏彻底接住了，评论区风向一转，反而多了几个来问项目招不招人的私信。',
        stats: const {'social': 5, 'tech': 2},
        resultEn: 'Your joke turns the comments around, and a few people message you about joining the project.',
        riskStat: 'social',
        riskChance: .50,
        riskSupport: 'mentor_club',
        contactId: 'mentor_club',
        contactDelta: 4,
        nearZh: '风波是压下去了，但你一整晚忍不住每隔十分钟刷一次点赞数。',
        nearEn: 'The uproar dies down, but you keep checking the like count every ten minutes.',
        missZh: '解释越写越长，被截进第二条匿名帖当成了“急了”样本。',
        missEn: 'Your explanation gets screenshotted into a second anonymous post as an example of taking the bait.',
        successCounters: const {'vaingloryACount': 1},
        nearCounters: const {'vaingloryACount': 1},
        missCounters: const {'vaingloryACount': 2},
      ),
      _r101Choice(
        'anonymous_treehole:c',
        '把校园墙免打扰，端着热汤找室友吐槽十分钟',
        '室友听完只说了一句“这人截得真糊”，你突然觉得那二十楼也没多吓人。',
        stats: const {'energy': 3, 'social': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'two_crushes_table',
    titleZh: '饭桌上的那句真心话',
    titleEn: 'The Quiet Rift at Dinner',
    lineZh:
        '原本约好一起吃晚饭，刚坐下没十分钟，你最信任的那位同伴突然把手机屏幕转过来——里面是你之前在另一个小群里随口抱怨过的一句截图。对方声音很轻，却听得出在压着火：“我一直以为有事你会直接跟我说，没想到是从别人那儿看到的。”整张桌子的空气瞬间冷了下来。',
    lineEn:
        'Ten minutes into dinner, the person you trust most turns their phone toward you—showing a screenshot of a careless complaint you once sent in another chat. Their voice is quiet and tight: “I thought you would tell me directly instead of letting me hear it from someone else.”',
    actionId: 'social',
    sceneSource: 'dinner',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'meeting_you', 'envy', 'wrath'},
    choices: [
      _r101Choice(
        'two_crushes_table:a',
        '不找借口，直接承认是自己说错了话，当场把来龙去脉摊开道歉',
        '沉默持续了很久，对方才把手机扣回桌上：“下次别在背后说，直接骂我都行。”关系保住了，只是彼此都需要时间消化。',
        labelEn: 'Own the mistake without excuses and apologize on the spot',
        resultEn:
            'After a long silence, they put the phone face down: “Next time say it to my face.” The bond survives, though both of you need time.',
        stats: const {'social': 2, 'energy': -3},
        contactId: 'crush',
        contactDelta: 2,
      ),
      _r101Choice(
        'two_crushes_table:b',
        '先认错，再把这几周彼此攒下的误会和委屈一次说透',
        '你们在快打烊的食堂长谈了一个钟头，把积压已久的疙瘩全拆开。散场时对方替你拎起包，说“至少这次没躲”。',
        labelEn: 'Apologize and unpack weeks of unspoken tension right now',
        resultEn:
            'You talk for an hour until the canteen closes and clear the air completely. On the way out, they carry your bag: “At least you didn’t run.”',
        stats: const {'social': 5},
        riskStat: 'social',
        riskChance: .48,
        riskSupport: 'crush',
        contactId: 'crush',
        contactDelta: 5,
        nearZh: '误会解开了一大半，但你顺嘴翻出的那句旧账让对方明显怔了一下，回寝路上谁都没再开口。',
        nearEn:
            'Most of the tension clears, but one old grievance slips out and leaves the walk back quiet.',
        missZh: '越解释越像在推卸责任。对方丢下一句“算我自作多情”便端走餐盘，之后两周消息只回单字。',
        missEn:
            'Every explanation sounds defensive. They pick up their tray and leave, answering only in single words for two weeks.',
        missTags: const ['regret:broken_trust'],
        missCounters: const {'wrathCount': 1},
      ),
      _r101Choice(
        'two_crushes_table:c',
        '含糊说句“当时只是随口吐槽，别太较真”，草草吃完散场',
        '这顿饭不到二十分钟就散了。回寝后你点开聊天框，那个原本置顶的头像安静了整整一周。',
        labelEn: 'Brush it off as a casual vent and end dinner early',
        resultEn:
            'Dinner ends in twenty minutes. Back in the dorm, that pinned chat stays silent for an entire week.',
        stats: const {'energy': 1, 'social': -3},
        tags: const ['regret:broken_trust'],
      ),
    ],
  ),
  _r101Event(
    id: 'showcase_topic_clash',
    titleZh: '糟了，展示撞题了',
    titleEn: 'A showcase topic clash with the seniors',
    lineEn: 'You are helping senior students prepare a showcase when another team submits almost the same dataset and angle, and gets the slot right before yours.',
    lineZh:
        '你和组员正准备阶段展示。翻开教授发来的选题表，你发现另一组选了几乎一样的数据集，连切入角度都撞了一大半，而且排在你们前面。',
    actionId: 'class',
    sceneSource: 'courseShowcase',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'envy', 'trade_time_for_world', 'dream_within_dream'},
    choices: [
      _r101Choice(
        'showcase_topic_clash:a',
        '保留主数据，连夜把分析视角往更细的对照组收窄，错开正面对比',
        '展示那天虽然少了点宏大叙事，但你的切片足够扎实，台下问的问题全落在准备范围内。',
        stats: const {'academic': 2, 'tech': 2, 'energy': -2},
      ),
      _r101Choice(
        'showcase_topic_clash:b',
        '课后直接去找对方聊，提议两份展示互相引用、拼成上下半场',
        '对方听完直接把白板笔递给你：“那我做前半段建模，你接后半段误差拆解。”教授评语里单独夸了你们两组的衔接。',
        stats: const {'tech': 4, 'social': 4, 'academic': 3},
        resultEn: 'They hand you the marker and offer to cover the model while you unpack the errors. The professor praises how well the talks fit together.',
        riskStat: 'tech',
        riskChance: .52,
        riskSupport: 'rival',
        contactId: 'rival',
        contactDelta: 5,
        nearZh: '对方同意各做一块，但顺手点出你图表里一个统计口径漏洞，让你当晚重跑了三遍。',
        nearEn: 'They agree to split the work but spot a statistical flaw in your chart; you rerun it three times that night.',
        missZh: '对方礼貌回绝说“我们这边已经定稿了”。排在他们后面上台时，你听着台下掌声手心发凉。',
        missEn: 'They politely say their version is already final. Your palms go cold as you hear the applause right before your turn.',
        nearCounters: const {'envyCount': 1},
        missCounters: const {'envyCount': 2},
      ),
      _r101Choice(
        'showcase_topic_clash:c',
        '趁还来得及，约教授 Office Hour 快速换一个轻巧的备选题',
        '少了一次正面硬碰硬，也保住了这周正常的作息。',
        stats: const {'academic': 1, 'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'encrypted_usb',
    titleZh: '学长留下的旧 U 盘',
    lineZh:
        '你一直很佩服的那位学长毕业前把几本参考书转送给你，夹层里滑出一个贴着旧标签的 U 盘。你发消息问他要不要寄回，他回了一句：“里面是我这几年攒的课表笔记、书单和作息表，留着参考吧——不过别真照着我过。”',
    actionId: 'research',
    sceneSource: 'dormCoop',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'gluttony'},
    eligibility: (run) => (run.socialNetwork['senior']?.level ?? 0) >= 2,
    choices: [
      _r101Choice(
        'encrypted_usb:a',
        '只挑其中两份公共课笔记看，其余文件夹干脆不点开',
        '你拿到了真正省事的参考，也没打乱自己原本的选课节奏。',
        stats: const {'academic': 2, 'social': 1},
      ),
      _r101Choice(
        'encrypted_usb:b',
        '照着日程表和作息硬跑一周',
        '节奏确实顺得惊人，效率明显拔高了一截。',
        labelEn: 'Follow the senior\'s schedule for a full week',
        resultEn:
            'The borrowed rhythm works almost too well, and your efficiency jumps within days.',
        stats: const {'academic': 3, 'tech': 3},
        riskStat: 'academic',
        riskChance: .56,
        riskSupport: 'senior',
        contactId: 'senior',
        contactDelta: 3,
        grantItem: 'senior_usb_drive',
        nearZh: '照搬到第三天就有点水土不服，你一边删掉不适用的条目，一边还是忍不住翻看“如果换作他会怎么选”。',
        nearEn: 'The routine stops fitting by day three. Even while deleting entries, you still wonder what they would have chosen.',
        missZh: '别人的时间表根本套不进你的课表，周中直接乱了套。',
        missEn: 'Their routine does not fit your schedule, and your week falls apart by Wednesday.',
        successTags: const ['mem:senior_usb_drive'],
        nearTags: const ['mem:senior_usb_drive'],
        successCounters: const {'imitationCount': 1, 'gluttonyCount': 1},
        nearCounters: const {'imitationCount': 1, 'gluttonyCount': 1},
        missCounters: const {'gluttonyCount': 1},
      ),
      _r101Choice(
        'encrypted_usb:c',
        '道谢后把 U 盘收进抽屉角落，按自己的节奏过完这周',
        '好用的路很多，不一定要踩进别人的脚印里。',
        stats: const {'energy': 3},
      ),
    ],
  ),
  _r101Event(
    id: 'library_rain_walk',
    titleZh: '闭馆清场后的雨夜',
    lineZh:
        '十一点闭馆铃响完，保安大叔把大厅的灯一排排按暗。你撑伞走出图书馆，发现外头不知什么时候下起了细雨。同层最后离开的那个同学站在屋檐下收耳机，听筒里漏出一小段你失眠时常听的深夜匿名电台片尾曲。',
    actionId: 'life',
    sceneSource: 'rain',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'galaxy_railway', 'college_daily_life'},
    choices: [
      _r101Choice(
        'library_rain_walk:a',
        '顺口问对方要不要拼一把伞走到宿舍区路口',
        '伞面不大，两个人的外侧肩膀都淋湿了一点，一路聊的却是明天食堂吃什么。',
        stats: const {'social': 2, 'energy': 1},
      ),
      _r101Choice(
        'library_rain_walk:b',
        '趁雨声不大，轻声接了一句那档电台里很冷门的晚安词',
        '对方停住脚步回头看你，愣了两秒笑出声：“原来每天半夜两点发‘还没睡’的是你？”',
        stats: const {'social': 4, 'energy': 3},
        resultEn: 'They turn around and laugh, finally recognizing who posts Still awake at two every night.',
        riskStat: 'social',
        riskChance: .48,
        riskSupport: 'crush',
        contactId: 'crush',
        contactDelta: 4,
        nearZh: '对方似乎听见了，又像没听清，只是朝你点了下头，转身走进了雨里。',
        nearEn: 'They seem to hear you, nod once, and disappear into the rain.',
        missZh: '对方礼貌摘下耳机问了句“同学你说啥”，你脚下一滑差点踩进水洼。',
        missEn: 'They take out an earbud and ask what you said. You slip and nearly step in a puddle.',
        successCounters: const {'galaxyCount': 2},
        nearCounters: const {'galaxyCount': 1},
        missCounters: const {'galaxyCount': 1},
      ),
      _r101Choice(
        'library_rain_walk:c',
        '什么也不说，戴上自己的耳机听着雨声快步回寝洗热水澡',
        '热水冲下来那一刻，一整晚的脑雾跟着蒸汽散了。',
        stats: const {'energy': 4},
      ),
    ],
  ),
  _r101Event(
    id: 'concert_ticket_scam',
    titleZh: '演唱会溢价转票',
    lineZh:
        '开票没抢到的演唱会突然有人私信转前排票，价格翻了一倍，还催你五分钟内脱离平台直接转账。头像和主页看着都像真粉丝，可付款链接不是官方页面。',
    actionId: 'life',
    sceneSource: 'music',
    pool: CampusEventPool.pressure,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.coolingInterest,
    anchorRoutes: const {'vainglory'},
    choices: [
      _r101Choice(
        'concert_ticket_scam:a',
        '回官方平台蹲回流',
        '你关掉私聊，把提醒只留给官方平台。半夜放出一张回流看台票，位置不算完美，但订单和心都稳稳落了地。',
        labelEn: 'Wait for an official ticket return',
        resultEn:
            'A legitimate seat returns after midnight. The view is not perfect, but both the order and your pulse are secure.',
      ),
      _r101Choice(
        'concert_ticket_scam:b',
        '先垫钱秒转二手前排',
        '转账回执刚跳出来，对方就发来一张能查验的实名票。你盯着前排座号心跳加快，也开始认真算下个月的伙食费。',
        labelEn: 'Transfer the money now for the front-row seat',
        resultEn:
            'The verified ticket appears with a front-row seat number, along with a painful hole in next month\'s food budget.',
        money: -420,
        riskStat: 'social',
        riskChance: .50,
        nearZh: '票是真的，但临演前两天才完成实名转赠。你抱着手机悬了整整一周。',
        nearEn:
            'The ticket is real, but the name transfer clears only two days before the show after a week of suspense.',
        missZh: '付款后头像和聊天记录一起消失。你保存证据报了警，终于明白那句“五分钟内转账”为什么催得那么急。',
        missEn:
            'The account and chat vanish after payment. You save the evidence and report the scam, finally understanding the five-minute pressure.',
        counters: const {'vaingloryACount': 1},
        missCounters: const {'vaingloryACount': 2},
      ),
      _r101Choice(
        'concert_ticket_scam:c',
        '周末在寝室看录屏',
        '你买了喜欢的夜宵，把直播投到寝室墙上。少了现场的尖叫，倒也不用为一张票赌掉整月生活费。',
        labelEn: 'Watch the recording from the dorm this weekend',
        resultEn:
            'You project the show on the dorm wall with late-night snacks, trading the crowd for a month without ticket debt.',
      ),
    ],
  ),
  _r101Event(
    id: 'ai_bluff_report',
    titleZh: 'AI 硬撑的课程报告',
    lineZh:
        '课程报告的统计结果始终不显著，截止只剩四十分钟。AI 却替你写出一段斩钉截铁的结论，还列了三篇看起来很像真的引用——你一篇都没来得及点开。',
    actionId: 'class',
    sceneSource: 'adventGlowingScreen',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'vainglory', 'advent'},
    choices: [
      _r101Choice(
        'ai_bluff_report:a',
        '老实写未得出显著结论并附原始过程',
        '你把“不显著”写进结论，并附上完整分析过程。分数没有惊喜，教授却在批注里肯定了你没有拿漂亮措辞替代证据。',
        labelEn: 'Report the null result and attach the full process',
        resultEn:
            'The grade is ordinary, but the professor explicitly praises you for choosing evidence over a polished bluff.',
      ),
      _r101Choice(
        'ai_bluff_report:b',
        '未核对引用直接润色上交',
        '成稿读起来流畅得近乎无懈可击，你在倒计时结束前按下提交，却没敢再点开那三条参考文献。',
        labelEn: 'Submit the polished version without checking the citations',
        resultEn:
            'The report reads flawlessly when you submit it, but you cannot bring yourself to open the three references afterward.',
        riskStat: 'tech',
        riskChance: .50,
        nearZh: '助教只追问了其中一条引用。你连夜补上真实来源，报告保住了，心虚也跟着留了下来。',
        nearEn:
            'The TA questions one citation. You replace it overnight and save the report, but not your peace of mind.',
        missZh: '教授当场点开了不存在的论文。你撤回报告重写，整晚把每一句结论重新对回原始数据。',
        missEn:
            'The professor opens a paper that does not exist. You withdraw the report and spend the night rebuilding every claim from the data.',
        counters: const {'vaingloryBCount': 1, 'adventCount': 1},
        successCounters: const {'imitationCount': 1},
        missCounters: const {'vaingloryBCount': 2},
      ),
      _r101Choice(
        'ai_bluff_report:c',
        '发邮件申请迟交半天自己重核',
        '教授同意扣一点迟交分。你用半天删掉虚构引用，把模糊结论改成经得起追问的版本。',
        labelEn: 'Ask for half a day and verify the report yourself',
        resultEn:
            'You accept a small late penalty, remove the invented citations, and submit a version that can survive questions.',
        counters: const {'adventCount': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'esports_scrim_invite',
    titleZh: '队友引荐的深夜试训',
    lineZh:
        '室友认识的车队临时缺一人，周末线上杯赛正好拿来试训。对方发来语音：“打满三轮有出场费，发挥好我把你拉进半职业训练群。”可你第二天早上还有作业截止。',
    actionId: 'life',
    sceneSource: 'dormCoop',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'esports'},
    eligibility: (run) => (run.socialNetwork['roommate']?.level ?? 0) >= 2,
    choices: [
      _r101Choice(
        'esports_scrim_invite:a',
        '周末客串一把纯娱乐',
        '你只打了约好的那一局，赢完在队友起哄前准时下线，手感和第二天的作业都没丢。',
        labelEn: 'Sub in for one match, just for fun',
        resultEn:
            'You win the promised match and log off on time, keeping both the good form and tomorrow\'s assignment.',
        counters: const {'gameCount': 1},
      ),
      _r101Choice(
        'esports_scrim_invite:b',
        '请假去打完整线上杯赛试训',
        '决胜局最后一波你守住了高地。奖金到账时，赛训经理把你拉进新群，群公告第一行就是下周训练表。',
        labelEn: 'Play the full online cup as a tryout',
        resultEn:
            'You hold the base in the final game. The prize arrives, followed by an invitation to the semiprofessional practice group.',
        money: 180,
        riskStat: 'tech',
        riskChance: .50,
        riskSupport: 'roommate',
        counters: const {'esportsCount': 1},
        successCounters: const {'gameCount': 1},
        nearZh: '队伍打完了三轮。经理让你留下录像，下次训练再叫你来。',
        nearEn: 'The team finishes all three rounds. The manager asks for your replay and says they will invite you to another practice.',
        missZh: '决胜局没守住高地，试训没过。你摘下耳机，打开还没写完的作业。',
        missEn: 'The base falls in the last match and you do not make the team. You take off your headset and reopen the unfinished assignment.',
        nearCounters: const {'gameCount': 1},
      ),
      _r101Choice(
        'esports_scrim_invite:c',
        '谢过好意先清作业',
        '你把邀请留在收藏夹，先清空作业。凌晨群里传来战报，你有点手痒，但第二天醒来没有欠新的截止。',
        labelEn: 'Thank them and finish the assignment first',
        resultEn:
            'You save the invite and clear the assignment. The match report still makes your hands itch, but morning brings no new deadline debt.',
      ),
    ],
  ),
  _r101Event(
    id: 'dayuwan_sunset_bike',
    titleZh: '电量还剩两格的大渔湾',
    lineZh: '课间云层裂开橘红缝隙，你们临时扫车去大渔湾看晚霞，骑到木栈道一半，车把上的电量格跳成了闪烁的两格。',
    actionId: 'social',
    sceneSource: 'baySunset',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'meeting_you'},
    eligibility: (run) => (run.socialNetwork['crush']?.level ?? 0) >= 2,
    choices: [
      _r101Choice(
        'dayuwan_sunset_bike:a',
        '就近停在桥头石阶看完最后十分钟晚霞',
        '你们把车停在桥头，肩并肩看橘红一点点沉进水面。回程还有余电，谁也没急着先开口。',
        stats: const {'social': 2, 'energy': 2},
      ),
      _r101Choice(
        'dayuwan_sunset_bike:b',
        '冲去最北头拍全景，赌顺风能滑回校门',
        '赶上日落+剩一格电锁车',
        stats: const {'social': 4, 'energy': 3},
        resultEn: 'You catch the sunset and dock the bike with one bar left.',
        riskStat: 'energy',
        riskChance: .55,
        riskSupport: 'crush',
        contactId: 'crush',
        contactDelta: 4,
        counters: const {'wandererCount': 1},
        nearZh: '最后八百米断电轮流推车',
        nearEn: 'The battery dies with eight hundred meters to go, so you take turns pushing.',
        missZh: '赶到时云灰了还得换车',
        missEn: 'The clouds have gone gray by the time you arrive, and you still have to swap bikes.',
      ),
      _r101Choice(
        'dayuwan_sunset_bike:c',
        '掉头去便利店买两瓶热饮慢慢走回去',
        '晚霞没追上，热饮却一路暖着手。你们推车走回校门，把没看到的日落约到了下一次。',
        stats: const {'energy': 3, 'social': 1},
        money: -18,
      ),
    ],
  ),
  _r101Event(
    id: 'lawson_oden_midnight',
    titleZh: '关东煮最后两块白萝卜',
    lineZh: '十一点半从自习室出来，你在全家便利店的关东煮锅里看见最后两块炖透的白萝卜。刚下晚课的熟人推门进来。你对店员说：“麻烦帮我们一人装一小桶。”店员把白萝卜和热汤装进两个直筒纸杯，递给你们。',
    actionId: 'life',
    sceneSource: 'familyMartOden',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'meeting_you', 'college_daily_life'},
    choices: [
      _r101Choice(
        'lawson_oden_midnight:a',
        '一人一杯，再请店员加串魔芋丝',
        '你们捧着纸杯坐到窗边，把这周最难写的那份作业聊完了。',
        labelEn: 'Share the two cups and ask the clerk to add a konjac skewer',
        resultEn: 'You sit by the window with your paper cups and talk through the week’s toughest assignment.',
        stats: const {'energy': 3, 'social': 2},
        money: -16,
        grantItem: 'energy_drink',
        counters: const {'steadyMindWeek': 1},
      ),
      _r101Choice(
        'lawson_oden_midnight:b',
        '请对方吃萝卜，顺口约明早一起吃饭',
        '对方接过纸杯，笑着设了第二天八点半的闹钟。',
        labelEn: 'Offer them the daikon and ask about breakfast tomorrow',
        resultEn: 'They take a cup and smile as they set an 8:30 alarm for tomorrow.',
        stats: const {'social': 4, 'energy': 2},
        money: -10,
        riskStat: 'social',
        riskChance: .56,
        riskSupport: 'crush',
        contactId: 'crush',
        contactDelta: 4,
        nearZh: '早饭约成了。你半夜饿醒，到桌上找了一包苏打饼干。',
        nearEn: 'Breakfast is on, but you wake up hungry and reach for crackers.',
        missZh: '对方说明早想补觉，转给你一份萝卜钱。',
        missEn: 'They want to sleep in and send you their share for the daikon.',
      ),
      _r101Choice(
        'lawson_oden_midnight:c',
        '把萝卜留给对方，请店员热个饭团带回寝室',
        '你拎着热饭团走出全家便利店。对方捧着纸杯隔窗向你挥手。',
        labelEn: 'Leave them the daikon and ask the clerk to heat a rice ball for you',
        resultEn: 'You head back with a warm rice ball. They wave through the window with a paper cup in hand.',
        stats: const {'energy': 2},
        money: -9,
      ),
    ],
  ),
  _r101Event(
    id: 'gym_badminton_deuce',
    titleZh: '室内场 20:20 加分球',
    lineZh: '好不容易抢到的室内羽毛球场还剩最后五分钟，对面两个老手把比分追成 20 平，隔壁场也停下来看这颗球。',
    actionId: 'social',
    sceneSource: 'gym',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'dance_hall'},
    choices: [
      _r101Choice(
        'gym_badminton_deuce:a',
        '拉高远球磨耐心等对面失误',
        '第六拍终于逼出一记出界。场边的欢呼不算炸裂，却让你们把最后五分钟打得稳稳当当。',
        stats: const {'social': 2, 'energy': -2},
      ),
      _r101Choice(
        'gym_badminton_deuce:b',
        '抓对面发球偏高，网前扑杀赌一拍定胜负',
        '被拉进羽毛球核心抢场群',
        stats: const {'social': 5, 'energy': -2},
        resultEn: 'The badminton regulars invite you into their court-booking group.',
        riskStat: 'energy',
        riskChance: .50,
        riskSupport: 'roommate',
        contactId: 'roommate',
        contactDelta: 3,
        nearZh: '赢了但小腿酸到扶楼梯',
        nearEn: 'You win, but your calves are so sore that you need the handrail.',
        missZh: '挥拍太猛直接下网被笑到关灯',
        missEn: 'You swing too hard and send it into the net. The others are still laughing when the lights go out.',
      ),
      _r101Choice(
        'gym_badminton_deuce:c',
        '到点收拍认真拉伸十分钟',
        '比分停在二十平。你们把场地让给下一组，靠墙拉伸时看见对面也冲你竖了下拇指。',
        stats: const {'energy': 2, 'social': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'campus_livehouse_encore',
    titleZh: '试音前的备用麦克风',
    lineZh: '校园乐队和脱口秀拼盘夜开场前二十分钟，主唱麦架螺丝滑丝。后台手忙脚乱，控台的 小王 朝前排的你招手求救。',
    actionId: 'club',
    sceneSource: 'music',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'dance_hall'},
    eligibility: (run) => (run.socialNetwork['mentor_club']?.level ?? 0) >= 2,
    choices: [
      _r101Choice(
        'campus_livehouse_encore:a',
        '去器材室搬备用麦架并帮忙贴地胶',
        '备用麦架在开场前三分钟立稳。第一声鼓点砸下来时， 小王 从控台后朝你比了个大拇指。',
        stats: const {'social': 3, 'energy': -2},
      ),
      _r101Choice(
        'campus_livehouse_encore:b',
        '趁换线间隙上台拿手麦串三分钟暖场段子',
        '现挂逗乐全场，三个社团来约你主持招新',
        stats: const {'social': 6, 'energy': -2},
        resultEn: 'The room laughs, and three clubs ask you to host their recruitment events.',
        riskStat: 'social',
        riskChance: .48,
        riskSupport: 'mentor_club',
        contactId: 'mentor_club',
        contactDelta: 4,
        nearZh: '冷场五秒被贝斯试音救回',
        nearEn: 'Five seconds of silence pass before a bass sound check saves you.',
        missZh: '忘词干笑脸红',
        missEn: 'You forget the words and laugh awkwardly as your face goes red.',
      ),
      _r101Choice(
        'campus_livehouse_encore:c',
        '帮忙叫值班 Student Worker，自己退回座位听安可',
        '值班同学很快接手。你回到前排时刚好赶上灯光暗下，最后一首安可没有错过。',
        stats: const {'energy': 3},
      ),
    ],
  ),
  _r101Event(
    id: 'dorm_mahjong_after_midterm',
    titleZh: '活动室三缺一',
    lineZh: '考完硬核期中下楼倒垃圾，听见活动室哗啦啦洗牌声。室友探头：“纯娱乐不赌钱，就差一个，打四圈散伙？”',
    actionId: 'life',
    sceneSource: 'dormCoop',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'college_daily_life'},
    choices: [
      _r101Choice(
        'dorm_mahjong_after_midterm:a',
        '打两圈就撤，输家请贩卖机苏打水',
        '两圈结束你小输一瓶苏打水。活动室笑声散得正好，回寝时脑子里那张期中卷终于不再翻页。',
        stats: const {'energy': 2, 'social': 3},
        money: -6,
        counters: const {'gameCount': 1},
      ),
      _r101Choice(
        'dorm_mahjong_after_midterm:b',
        '全程憋大牌做清一色',
        '最后一张自摸全场围观拍照',
        stats: const {'social': 5, 'energy': 4},
        resultEn: 'You draw the winning tile yourself, and everyone crowds around for a photo.',
        riskStat: 'social',
        riskChance: .46,
        riskSupport: 'roommate',
        counters: const {'gameCount': 1},
        nearZh: '蹭了个小平胡保面子',
        nearEn: 'A small winning hand saves some face.',
        missZh: '连点两炮承包全桌饮料',
        missEn: 'You deal into two winning hands and end up buying drinks for the table.',
      ),
      _r101Choice(
        'dorm_mahjong_after_midterm:c',
        '站门口看两把就上楼补觉',
        '你看完两把便挥手上楼。楼下洗牌声隔着门渐渐变轻，这一觉睡得比考前任何一晚都沉。',
        stats: const {'energy': 4},
      ),
    ],
  ),
  _r101Event(
    id: 'course_reg_freeze',
    titleZh: '转圈的选课页面',
    lineZh: '抢课倒计时归零，你按下确认键，浏览器标签页开始无声转圈。室友那边已经弹出“选课成功”，你心仪的核心课只剩最后 2 个名额。',
    actionId: 'class',
    sceneSource: 'lessonOffline',
    pool: CampusEventPool.pressure,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.rollingDeadline,
    anchorRoutes: const {'this_war_of_mine'},
    choices: [
      _r101Choice(
        'course_reg_freeze:a',
        '立刻切到 Plan B 课表提交保学分',
        'Plan B 在最后一分钟提交成功。心仪课没抢到，但课表没有留下会拖到毕业的空洞。',
        stats: const {'academic': 2, 'energy': -1},
      ),
      _r101Choice(
        'course_reg_freeze:b',
        '死等当前标签不刷新，同时手机热点双开刷那 2 个名额',
        '抢到倒数第二个位子，避开所有早八',
        stats: const {'academic': 4, 'energy': -2},
        resultEn: 'You grab the second-to-last spot and avoid all the 8 a.m. classes.',
        riskStat: 'academic',
        riskChance: .50,
        riskSupport: 'study_partner',
        nearZh: '掉进 Waitlist 第一位连刷一周邮件',
        nearEn: 'You are first on the waitlist and spend a week refreshing your email.',
        missZh: '双端超时，Plan B 好时段也没了',
        missEn: 'Both devices time out, and the good slot in your backup plan is gone too.',
      ),
      _r101Choice(
        'course_reg_freeze:c',
        '排上候补名单，给教授写一封礼貌的旁听/加课申请邮件',
        '邮件发出后，候补序号仍是 3。第二天教授回信说先来旁听，退课期再替你留意名额。',
        stats: const {'academic': 1, 'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'lib_security_eleven_pm',
    titleZh: '闭馆保安的手电筒',
    lineZh: '闭馆铃刚落，保安大叔的手电筒光柱扫过书架尽头：“同学，过十一点啦，收拾东西喽。”你手里那道证明刚好卡在最后两步。',
    actionId: 'class',
    sceneSource: 'libraryCheckNotes',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'this_war_of_mine', 'galaxy_railway'},
    choices: [
      _r101Choice(
        'lib_security_eleven_pm:a',
        '立刻合上电脑，拍下草稿纸明早再推',
        '你把最后两步拍进手机，向保安道谢后离开。第二天再打开时，昨晚卡住的地方没有想象中可怕。',
        stats: const {'academic': 1, 'energy': 2},
      ),
      _r101Choice(
        'lib_security_eleven_pm:b',
        '再撑最后两分钟把刚闪过的不等式写完',
        '写完最后一行刚好关灯',
        stats: const {'academic': 4, 'tech': 1, 'energy': -2},
        resultEn: 'You finish the last line just as the lights go out.',
        riskStat: 'academic',
        riskChance: .54,
        nearZh: '草草写完却把水杯忘在桌下',
        nearEn: 'You finish in a rush and leave your water bottle under the desk.',
        missZh: '被保安撞个正着 / 急中算错符号',
        missEn: 'The guard catches you, and in the rush you get a sign wrong.',
        missCounters: const {'wrathCount': 1},
      ),
      _r101Choice(
        'lib_security_eleven_pm:c',
        '和同层最后离开的同学一路走回寝，边走边把卡点口头讲一遍',
        '走到宿舍区路口时，对方随口问的一句让你突然补上缺的条件。你赶紧在手机备忘录里记了下来。',
        stats: const {'social': 2, 'energy': 1, 'academic': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'sem_grid_drop',
    titleZh: '卡住的样品台',
    lineZh: '电镜室机时还剩二十五分钟，样品台夹具突然发涩拧不动，下一组已经抱着样品盒坐在门外长椅上。',
    actionId: 'research',
    sceneSource: 'lab',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'dream_within_dream'},
    eligibility: (run) => (run.socialNetwork['senior']?.level ?? 0) >= 2,
    choices: [
      _r101Choice(
        'sem_grid_drop:a',
        '立刻停手拍照并联系技术员',
        '技术员看过照片后叫你别再硬拧。机时改约了，但夹具和样品都完整保住，没有把小故障变成大事故。',
        stats: const {'tech': 2, 'energy': -1},
      ),
      _r101Choice(
        'sem_grid_drop:b',
        '对照操作手册微调泄压后抢拍最后一组关键图',
        '咔哒归位，三张高倍图锐度极佳',
        stats: const {'tech': 5, 'academic': 2, 'energy': -2},
        resultEn: 'It clicks into place, and all three high-magnification shots come out crisp.',
        riskStat: 'tech',
        riskChance: .48,
        riskSupport: 'senior',
        contactId: 'senior',
        contactDelta: 3,
        nearZh: '拍完一张但交接晚五分钟，买水赔礼',
        nearEn: 'You get one shot and run five minutes over, then buy a drink to apologize.',
        missZh: '样品边缘轻划伤，机时作废重约',
        missEn: 'The edge of the sample gets scratched, and you have to book another session.',
      ),
      _r101Choice(
        'sem_grid_drop:c',
        '提前五分钟让出机时，顺便请教对方怎么固定这类样品',
        '下一组接手后示范了一个更稳的固定角度。你少拍一张图，却多记下了下次不会再卡住的办法。',
        stats: const {'social': 2, 'tech': 1, 'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'senior_group_meeting_invite',
    titleZh: '隔壁组会的旁听位',
    lineZh: '之前合作顺手，学长下午发消息：“隔壁组会缺个旁听凑人气的，导师今天心情不错，要不要我带你进去混个脸熟？”',
    actionId: 'research',
    sceneSource: 'guestLecture',
    pool: CampusEventPool.opportunity,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.waitForThreshold,
    anchorRoutes: const {'dream_within_dream'},
    eligibility: (run) => (run.socialNetwork['senior']?.level ?? 0) >= 4,
    choices: [
      _r101Choice(
        'senior_group_meeting_invite:a',
        '带本子坐后排安静听，散会请学长引荐打招呼',
        '你在后排记满两页。散会后学长把你介绍给报告人，对方把附录数据和下周开放的小任务一起发了过来。',
        stats: const {'tech': 2, 'academic': 2, 'social': 2},
        counters: const {'imitationCount': 1},
      ),
      _r101Choice(
        'senior_group_meeting_invite:b',
        '问答环节举手，针对报告里那张异常曲线提一个刚想到的问题',
        '导师记下你名字，邀你下周试跑小任务',
        stats: const {'tech': 5, 'academic': 3, 'social': 4},
        resultEn: 'The adviser writes down your name and asks you to try a small task next week.',
        riskStat: 'tech',
        riskChance: .52,
        riskSupport: 'senior',
        contactId: 'senior',
        contactDelta: 5,
        successCounters: const {'imitationCount': 1},
        nearCounters: const {'imitationCount': 1},
        nearZh: '附录里答过了，好在角度真诚',
        nearEn: 'The appendix answers the question, but your interest comes across as genuine.',
        missZh: '紧张念反两个指标，学长在桌下轻拍你手背',
        missEn: 'You stumble over two metrics, and your senior taps your hand under the table.',
      ),
      _r101Choice(
        'senior_group_meeting_invite:c',
        '谢过好意，先要来带批注的参考文献 PDF 自己消化',
        '你把带批注的 PDF 收进自己的阅读表。错过一次露脸机会，却没有为了像谁而硬挤进不懂的讨论。',
        stats: const {'academic': 1, 'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'kunshan_parent_tutoring',
    titleZh: '家长群里的试讲单',
    lineZh: '快毕业的学姐把你推给昆山本地高中家长群。一位家长立刻私聊约周末两小时一对一试讲，开价不低，要求现场拆一道竞赛压轴题。',
    actionId: 'class',
    sceneSource: 'projectInterview',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'trade_time_for_world'},
    eligibility: (run) =>
        (run.socialNetwork['senior']?.level ?? 0) >= 4 ||
        (run.socialNetwork['mentor_club']?.level ?? 0) >= 4,
    choices: [
      _r101Choice(
        'kunshan_parent_tutoring:a',
        '实话实说按常规提分方案接单，报价略低但稳妥',
        '试讲没有炫技，你把错题拆成三步讲清。家长按约结账，学生临走前主动要了下一周的练习表。',
        stats: const {'academic': 1, 'energy': -2},
        money: 180,
      ),
      _r101Choice(
        'kunshan_parent_tutoring:b',
        '花一晚备好压轴题讲义，按高阶报价试讲',
        '家长结高价费并把你推给同班另两位家长',
        stats: const {'academic': 2, 'social': 3},
        money: 340,
        resultEn: 'The parent pays your higher rate and refers you to two other families.',
        riskStat: 'academic',
        riskChance: .54,
        riskSupport: 'mentor_club',
        nearZh: '卡壳一分钟靠画图绕回，照结全款',
        nearEn: 'You get stuck for a minute, recover with a sketch, and still get paid in full.',
        missZh: '学生基础太薄没听进去，只拿基础课时费',
        missEn: 'The student cannot follow yet, and you only receive the base rate.',
      ),
      _r101Choice(
        'kunshan_parent_tutoring:c',
        '把单子转推给群里更缺钱的同学攒个人情',
        '同学接单后发来一长串感谢。你没赚到这笔课时费，却在家长群和同学那里都留下了靠谱的名字。',
        stats: const {'social': 3, 'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'offcampus_shoot_referral',
    titleZh: '接到摄影商拍急单',
    lineZh:
        '你在校内做活动摄影攒了口碑，有人发来一单商拍急单：大渔湾边新开的独立咖啡馆周六开业，原定摄影师临时发烧，愿出商拍费，48 小时内交精修。',
    actionId: 'club',
    sceneSource: 'baySunset',
    pool: CampusEventPool.opportunity,
    deadlineWeeks: 2,
    delayStrategy: CampusDelayStrategy.coolingInterest,
    anchorRoutes: const {'trade_time_for_world'},
    eligibility: (run) =>
        (run.socialNetwork['yan']?.level ?? 0) >= 4 ||
        (run.socialNetwork['mentor_club']?.level ?? 0) >= 4,
    choices: [
      _r101Choice(
        'offcampus_shoot_referral:a',
        '接基础开业纪实包，按时交 25 张干净调色成片',
        '二十五张成片在约定时间前交出。店长没有夸张营销，只把尾款和一句“下次还找你”一起发来。',
        stats: const {'tech': 2, 'energy': -3},
        money: 240,
      ),
      _r101Choice(
        'offcampus_shoot_referral:b',
        '连带提案加拍一组短视频，冲全套开业预算',
        '店长置顶成片，把隔壁花店开业单也约给你',
        stats: const {'tech': 4, 'social': 3},
        money: 420,
        resultEn: 'The shop manager pins the finished work and books you for the florist next door.',
        riskStat: 'tech',
        riskChance: .50,
        riskSupport: 'mentor_club',
        nearZh: '全款拿到但周日改四轮色温改到眼酸',
        nearEn: 'You are paid in full, but your eyes ache after four rounds of color correction on Sunday.',
        missZh: '现场太挤视频抖废，按基础图片折算',
        missEn: 'The crowd makes the footage too shaky to use, so you only get the basic photo rate.',
      ),
      _r101Choice(
        'offcampus_shoot_referral:c',
        '周末 DDL 太紧，留给 小陈 团队另一位搭档',
        '另一位搭档顺利接下急单。 小陈 回了句“懂，下次提前约你”，你也按时守住了自己的截止。',
        stats: const {'energy': 3, 'social': 1},
      ),
    ],
  ),
  _r101Event(
    id: 'locker_wrong_meal_code',
    titleZh: '外卖柜里的特辣冒菜',
    lineZh: '晚上七点外卖柜前排长队，你凭尾号拉开格口拎回寝室。撕开封口贴红油扑鼻——你的番茄肥牛不知跟谁换成了特辣冒菜。',
    actionId: 'life',
    sceneSource: 'noodlePickup',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'unresolvable'},
    choices: [
      _r101Choice(
        'locker_wrong_meal_code:a',
        '立刻在外卖群发图换回，先喝热水垫着',
        '十分钟后，对方拎着你的番茄肥牛赶来换回。两个人对着贴反的尾号笑了一场，晚饭总算各归其位。',
        stats: const {'energy': -1, 'social': 1},
      ),
      _r101Choice(
        'locker_wrong_meal_code:b',
        '联系平台处理的同时配冰奶试吃两口',
        '秒退原单且冒菜意外很香',
        stats: const {'energy': 3},
        money: 25,
        resultEn: 'The app refunds the order right away, and the spicy stew turns out to be delicious.',
        riskStat: 'energy',
        riskChance: .45,
        nearZh: '退半价但辣到灌完一整瓶冰水',
        nearEn: 'You get half your money back and drink an entire bottle of cold water.',
        missZh: '第一口就麻了，下楼去全家便利店买面包',
        missEn: 'Your mouth goes numb after one bite, so you go downstairs to FamilyMart for bread.',
      ),
      _r101Choice(
        'locker_wrong_meal_code:c',
        '放回原格发短信告知对方，去食堂吃碗清汤面',
        '对方很快回了谢谢。你在食堂端到一碗清汤面，胃和这场错拿风波都安静了下来。',
        stats: const {'energy': 2},
        money: -15,
      ),
    ],
  ),
  _r101Event(
    id: 'laundry_rain_tumble',
    titleZh: '把衬衫晾起来',
    lineZh: '雨刚停。明早要做展示，衬衫还潮着。你找了个衣架，想把它晾到通风的地方。',
    actionId: 'life',
    sceneSource: 'ac',
    pool: CampusEventPool.pressure,
    anchorRoutes: const {'unresolvable'},
    choices: [
      _r101Choice(
        'laundry_rain_tumble:a',
        '把衬衫晾起来，顺便背一轮展示稿',
        '背完一轮，衬衫不再往下滴水。你把衣架往风口挪了挪，回去接着准备。',
        labelEn: 'Hang up the shirt and run through the presentation',
        resultEn: 'By the end of one run-through, the shirt has stopped dripping. You move it closer to the breeze and get back to preparing.',
        stats: const {'academic': 1, 'tech': 1, 'energy': -2},
        money: -8,
      ),
      _r101Choice(
        'laundry_rain_tumble:b',
        '借室友吹风机土法急救，省下等位时间早睡',
        '领口袖口全吹挺括还省八块',
        stats: const {'energy': 3, 'social': 1},
        resultEn: 'The collar and cuffs dry neatly, and you save eight yuan.',
        riskStat: 'energy',
        riskChance: .52,
        riskSupport: 'roommate',
        contactId: 'roommate',
        contactDelta: 2,
        nearZh: '正面干了后背微潮，明天全程不能转身',
        nearEn: 'The front dries but the back is still damp. Tomorrow you will have to avoid turning around.',
        missZh: '吹了十五分钟还是潮，乖乖下楼排队',
        missEn: 'It is still damp after fifteen minutes, so you go downstairs and join the dryer queue.',
      ),
      _r101Choice(
        'laundry_rain_tumble:c',
        '换一件干爽纯色卫衣上台，大方自嘲天气',
        '你穿着卫衣上台先笑了句梅雨季。台下跟着松下来，之后再没人盯着衣服看。',
        stats: const {'energy': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'roommate_late_lamp',
    titleZh: '两人寝的一盏小台灯',
    lineZh: '凌晨十二点半，你关了顶灯准备睡，室友还在书桌前开着最暗那档暖光台灯敲代码，怕吵到你特意垫了块毛巾在键盘底下。',
    actionId: 'life',
    sceneSource: 'dormCoop',
    pool: CampusEventPool.turnaround,
    anchorRoutes: const {'college_daily_life'},
    choices: [
      _r101Choice(
        'roommate_late_lamp:a',
        '戴上耳塞道晚安，空调调高一度',
        '室友把台灯又压低一档。你戴上耳塞翻身睡去，键盘声被毛巾和空调风一起揉成了很轻的背景。',
        stats: const {'energy': 3, 'social': 1},
      ),
      _r101Choice(
        'roommate_late_lamp:b',
        '泡两杯热可可，坐过去陪看十分钟卡住的 bug',
        '两口没喝完扫出少了个括号，无声击掌一起睡觉',
        stats: const {'tech': 2, 'social': 4, 'energy': 1},
        resultEn: 'You spot the missing bracket before finishing the cocoa, silently high-five, and go to sleep.',
        riskStat: 'tech',
        riskChance: .58,
        riskSupport: 'roommate',
        contactId: 'roommate',
        contactDelta: 4,
        nearZh: 'bug 没解但聊完专业烦恼松了口气',
        nearEn: 'The bug remains, but talking it through makes the pressure easier to bear.',
        missZh: '越改报错越多，两点回滚到初版',
        missEn: 'The errors pile up, and at two in the morning you roll back to the first version.',
      ),
      _r101Choice(
        'roommate_late_lamp:c',
        '把桌角没拆封的蒸汽眼罩丢给对方一片，翻身睡去',
        '眼罩在半空被稳稳接住。第二天醒来，桌上多了一盒牛奶和一张写着“昨晚谢了”的便签。',
        stats: const {'energy': 3, 'social': 2},
      ),
    ],
  ),
  _r101Event(
    id: 'shanghai_weekend_last_train',
    titleZh: '回昆山的末班高铁',
    lineZh: '周六临时去上海看展，逛到天黑发现回昆山南的末班车还有二十四分钟发车。地铁口刚冒头，排了一下午的吐司店刚好出炉最后一盘。',
    actionId: 'life',
    sceneSource: 'shanghaiDay',
    pool: CampusEventPool.opportunity,
    anchorRoutes: const {'wanderer', 'college_daily_life'},
    choices: [
      _r101Choice(
        'shanghai_weekend_last_train:a',
        '忍痛路过直接进站，站台买瓶热奶茶',
        '你在停检前从容进站。热奶茶不如吐司香，却让回昆山的车程一路稳稳暖到手心。',
        stats: const {'energy': 3, 'social': 2},
        money: -35,
      ),
      _r101Choice(
        'shanghai_weekend_last_train:b',
        '冲过去秒付带走热吐司，一路小跑赶检票口',
        '停检前两分钟上车，满车厢黄油香',
        stats: const {'energy': 4, 'social': 4},
        money: -48,
        resultEn: 'You board two minutes before the gate closes. The carriage smells of butter.',
        riskStat: 'energy',
        riskChance: .52,
        counters: const {'wandererCount': 1},
        nearZh: '车赶上，吐司被挤扁一半但照样好吃',
        nearEn: 'You make the train. The toast is half crushed but still tastes good.',
        missZh: '提着热吐司看闸机变红，改签拼车回校',
        missEn: 'The gate turns red with the warm toast still in your hand. You rebook and share a ride back to campus.',
      ),
      _r101Choice(
        'shanghai_weekend_last_train:c',
        '改签下一班慢车，慢慢吃完吐司再回',
        '你坐在店外把热吐司慢慢吃完，再搭慢车晃回昆山。到校已晚，周末却像真的多出了一小段。',
        stats: const {'energy': 4},
        money: -45,
        grantItem: 'saturday_rail_ticket',
        counters: const {'wandererCount': 1},
      ),
    ],
  ),
];
