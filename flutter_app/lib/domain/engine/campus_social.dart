part of 'campus_catalog.dart';

const campusNetworkTaskIds = <String, Set<String>>{
  'roommate': {'dormCoop', 'studyRoomCoop', 'noodlePickup'},
  'study_partner': {'gcc', 'peer', 'libraryCheckNotes', 'swapNotes'},
  'crush': {'dateMeet', 'peerMeal', 'peerInvite', 'outing'},
  'senior': {'majorMixer', 'gradPhoto', 'baseline'},
  'rival': {'courseShowcase', 'srsPoster', 'algoRelay', 'lab', 'offlineDemo'},
  'mentor_club': {
    'help',
    'officeMap',
    'expo',
    'fair',
    'baySunset',
    'hackTeam',
    'clubMusical',
    'photoCrit',
    'fridayRun',
    'bayBoardGame',
  },
};

const _boostedNetworkNodes = <String>{'senior', 'rival', 'mentor_club'};

String? campusNetworkNodeForAction(String actionId) {
  for (final entry in campusNetworkTaskIds.entries) {
    if (entry.value.contains(actionId)) return entry.key;
  }
  return null;
}

CampusNetworkNode? recordCampusNetworkInteraction(
  CampusRun run,
  String actionId, {
  String? contactId,
  int points = CampusNetworkBalance.defaultInteractionPoints,
}) {
  final nodeId = campusNetworkNodeForAction(actionId);
  if (nodeId == null) return null;
  final effectivePoints =
      points == CampusNetworkBalance.defaultInteractionPoints &&
              _boostedNetworkNodes.contains(nodeId)
          ? CampusNetworkBalance.boostedInteractionPoints
          : points;
  final previousLevel = run.socialNetwork[nodeId]?.level ?? 0;
  final node = recordCampusContactInteraction(
    run.socialNetwork, nodeId, actionId, effectivePoints,
  );
  scheduleCampusNetworkReferral(run, nodeId, previousLevel, node.level);
  if (nodeId == 'crush') {
    var targetId = contactId ?? CampusClassmateRoster.primaryCrushSlot;
    if (targetId == 'crush') targetId = CampusClassmateRoster.primaryCrushSlot;
    if (!run.crushTargets.containsKey(targetId) &&
        run.crushTargets.length >= CampusNetworkBalance.maxCrushTargets) {
      targetId = run.crushTargets.keys.first;
    }
    recordCampusContactInteraction(
      run.crushTargets, targetId, actionId, effectivePoints,
    );
  }
  return node;
}

CampusNetworkNode recordCampusContactInteraction(
  Map<String, CampusNetworkNode> contacts,
  String nodeId,
  String actionId,
  int points,
) {
  final node = contacts.putIfAbsent(nodeId, CampusNetworkNode.new);
  final previousLevel = node.level;
  node.addInteraction(actionId, points: points);
  if (CampusMilestoneCopyCatalog.roleForNode(nodeId) != null) {
    for (final level in CampusNetworkBalance.milestoneLevels) {
      if (previousLevel < level &&
          node.level >= level &&
          !node.pendingMilestoneLevels.contains(level)) {
        node.pendingMilestoneLevels.add(level);
      }
    }
  }
  return node;
}

void scheduleCampusNetworkReferral(
  CampusRun run,
  String nodeId,
  int previousLevel,
  int level,
) {
  if (previousLevel >= CampusNetworkBalance.referralTriggerLevel ||
      level < CampusNetworkBalance.referralTriggerLevel) {
    return;
  }
  final nextWeek = run.totalWeekPlayed + 1;
  if (nextWeek > run.campaignWeeks) return;
  run.roguelikeCounters['networkReferralDueWeek:$nodeId'] = nextWeek;
}

String? campusNetworkReferralNodeForWeek(CampusRun run, int week) {
  for (final nodeId in campusNetworkTaskIds.keys) {
    final dueWeek = run.roguelikeCounters['networkReferralDueWeek:$nodeId'];
    if (dueWeek != null &&
        dueWeek <= week &&
        !run.memories.contains('mem:network_referral:$nodeId')) {
      return nodeId;
    }
  }
  return null;
}

({String nodeId, int level})? takeCampusNetworkMilestone(CampusRun run) {
  final hasCrushTargets = run.crushTargets.keys.any(
    CampusClassmateRoster.crushSlots.contains,
  );
  for (final entry in run.socialNetwork.entries) {
    final role = CampusMilestoneCopyCatalog.roleForNode(entry.key);
    if (role == null || (role == 'crush' && hasCrushTargets)) continue;
    final level = entry.value.consumePendingMilestone();
    if (level != null) return (nodeId: entry.key, level: level);
  }
  for (final entry in run.crushTargets.entries) {
    if (!CampusClassmateRoster.crushSlots.contains(entry.key)) continue;
    final level = entry.value.consumePendingMilestone();
    if (level != null) return (nodeId: entry.key, level: level);
  }
  return null;
}

typedef CampusPeer = ({
  CampusCopy name,
  CampusCopy interest,
  CampusCopy question
});
const campusPeers = <String, CampusPeer>{
  'che': (
    name: ('Xiao Lin', '小林'),
    interest: ('compare two prototypes', '一起测原型'),
    question: (
      "I made two changes at the same time, so I don't know which one actually helped. Can we test them separately and work it out?",
      "我试的时候一下改了两处，也不知道哪处起了作用。咱俩分开测一测，能陪我弄吗？"
    )
  ),
  'maya': (
    name: ('Xiao Wang', '小王'),
    interest: ('read through a script', '一起琢磨台词'),
    question: (
      "Once I translated this line, the punchline just vanished. Can you listen to both versions and tell me which one actually gets a laugh?",
      "这句一翻成英文，笑点就没了。你听我念两版，哪个更能让人笑出来？"
    )
  ),
  'he': (
    name: ('Xiao Li', '小李'),
    interest: ('compare field notes', '一起看观察记录'),
    question: (
      "Only that one small patch of seedlings wilted, and I'm stumped too. When are you free? Let's compare our watering notes for this week.",
      "就那一小块苗蔫了，我也有点懵。你哪天有空，咱俩把这周的浇水记录对一下？"
    )
  ),
  'yan': (
    name: ('Xiao Chen', '小陈'),
    interest: ('look through a contact sheet', '一起挑照片'),
    question: (
      "I took two shots of the same spot with different exposures. Which one can you actually still make out the shadows in?",
      "同一个位置我拍了两张，曝光不一样。你帮我看看哪张暗部还能看清？"
    )
  ),
  'zhou': (
    name: ('Xiao Zhou', '小周'),
    interest: ('compare project ideas', '一起聊选题'),
    question: (
      "I've come up with two directions for the assignment, but only have time for one. Can I talk them through with you?",
      "作业我琢磨出两个方向，但时间只够做一个。能听我讲讲吗？"
    )
  ),
};

const campusRecurringContacts = <String, CampusCopy>{
  'roommate': ('Xiao Zhao', '小赵'),
  'study_partner': ('Xiao Wu', '小吴'),
  'rival': ('Xiao Sun', '小孙'),
  'senior': ('Xiao Xu', '小徐'),
  'mentor_club': ('Xiao Song', '小宋'),
};

typedef CampusClassmateProfile = ({CampusCopy major, CampusCopy club});

const campusClassmateProfiles = <String, CampusClassmateProfile>{
  'che': (major: ('CS & Engineering', '计算机'), club: ('Robotics Club', '机器人社')),
  'maya': (major: ('Media & Arts', '媒体艺术'), club: ('Drama Club', '戏剧社')),
  'he': (major: ('Environmental Sci', '环境科学'), club: ('Botany Club', '植物观察社')),
  'yan': (major: ('Visual Arts', '视觉艺术'), club: ('Photography Club', '摄影社')),
  'zhou': (major: ('Economics', '经济学'), club: ('Board Game Club', '桌游社')),
  'roommate': (major: ('Data Science', '数据科学'), club: ('Esports Club', '电竞社')),
  'study_partner': (major: ('Applied Math', '应用数学'), club: ('Study Guild', '学习互助社')),
  'rival': (major: ('Computer Science', '计算机'), club: ('AI Research Club', 'AI 研学社')),
  'senior': (major: ('Global Health', '全球健康'), club: ('Debate Society', '辩论社')),
  'mentor_club': (major: ('Public Policy', '公共政策'), club: ('Volunteer Corps', '公益社')),
  'crush': (major: ('Interdisciplinary', '跨学科'), club: ('Film & Music Club', '影乐社')),
};

CampusClassmateProfile? campusClassmateProfileFor(String id) =>
    campusClassmateProfiles[id];

CampusCopy campusPeerName(CampusRun run, String id) => run.classmateName(id);

CampusCopy campusRecurringContactName(CampusRun run, String id) =>
    run.classmateName(id);

typedef PeerMeeting = ({List<String> people, CampusCopy greeting});
const _meetings = <String, PeerMeeting>{
  'homeMatch': (
    people: ['che', 'zhou'],
    greeting: ('Coming to the next match?', '下周那场你也来吗？到时候给你留个位子')
  ),
  'tieredShorts': (
    people: ['maya', 'yan'],
    greeting: ('Did you catch the last shot?', '最后那个镜头你看清了吗？我还想再看一遍')
  ),
  'bayBoardGame': (
    people: ['zhou', 'he'],
    greeting: ('Same table next time?', '下次还来这桌吗？我把开局的时间发你')
  ),
  'studyRoomCoop': (
    people: ['che', 'maya'],
    greeting: ('Shall I send you the room code next time?', '下次我们联机，我也把房间号发你？')
  ),
  'photoCrit': (
    people: ['yan', 'he'],
    greeting: ('Can I see the other crop?', '刚才另一版照片能发我看看吗？')
  ),
  'openRehearsal': (
    people: ['maya', 'zhou'],
    greeting: ('Which line got lost in the chorus?', '合唱进来的时候，你也没听清那句吗？')
  ),
  'posterWalk': (
    people: ['che', 'he'],
    greeting: ('Did you get a picture of that chart?', '你拍到刚才那张图了吗？我还想再看看')
  ),
  'bookTranslation': (
    people: ['maya', 'yan'],
    greeting: ('Which translation would you keep?', '刚才那两版译文，你更想留下哪版？')
  ),
  'boardgameTeach': (
    people: ['zhou', 'che'],
    greeting: ('Want to join our next game?', '下次我们再开一局，你要一起来吗？')
  ),
  'fieldNotebook': (
    people: ['he', 'yan'],
    greeting: ('Want to compare field notes?', '我好奇你记下了什么，能一起看看吗？')
  ),
  'audioEdit': (
    people: ['maya', 'che'],
    greeting: ('Let me hear your edit?', '你刚才那段脚步声接好了？我想听听')
  ),
  'mapStories': (
    people: ['zhou', 'he'],
    greeting: ('Where did you mark the old ferry?', '你把老渡口标在哪了？我也去过那附近')
  ),
  "algoRelay": (
    people: ["che", "zhou"],
    greeting: (
      "How did you get through the last problem? I keep getting stuck on that set of edge cases.",
      "你最后那题是怎么过的？我一直卡在那组边界上。"
    )
  ),
  "mathModel": (
    people: ["he", "zhou"],
    greeting: (
      "I want another close look at the plot you made. Could you send me a copy?",
      "你之前画的那张图我想再细看下，能发我一份吗？"
    )
  ),
  "fridayRun": (
    people: ["he", "che"],
    greeting: (
      "Still running next week? I know a route with way more tree shade.",
      "下周还跑吗？我知道一条树荫更多的路线。"
    )
  ),
  "parkRun": (
    people: ["yan", "che"],
    greeting: (
      "I got a shot of that finish line, and it came out nice. Want me to send you a copy?",
      "刚才冲线那下我拍到了，挺好看的。要我发你一份吗？"
    )
  ),
  "visitorDay": (
    people: ["yan", "he"],
    greeting: (
      "You brought a friend along! Want me to take a photo of you two together?",
      "你还带了朋友来呀！要不要我给你们拍张合照？"
    )
  ),
  "nyuChallenge": (
    people: ["che", "zhou"],
    greeting: (
      "Next time you come to Shanghai, remember to bring the final version so I can take a look.",
      "下次你们来上海，记得把最后那版带上，我想瞧瞧。"
    )
  ),
  "xjtluCup": (
    people: ["yan", "zhou"],
    greeting: (
      "I caught that last goal on camera. Want to watch the replay together?",
      "最后那个进球我拍到了，要不要一起看下回放？"
    )
  ),
  "shanghaiDay": (
    people: ["yan", "maya"],
    greeting: (
      "Coming again next weekend? I've got a few little spots saved near the station, and I can show you around.",
      "下个周末还来吗？我存了几家车站附近的小店，到时候带你去。"
    )
  ),
  "hangzhouDay": (
    people: ["he", "yan"],
    greeting: (
      "Let's have my friend pass the photos around later — I really like that shot of the bridge reflection.",
      "待会儿把照片分给大家吧，刚才那张桥的倒影我挺喜欢。"
    )
  ),
  "wuhanVisit": (
    people: ["zhou", "he"],
    greeting: (
      "I'll send you the intro for the course we just talked about?",
      "刚聊到的那门课，我把介绍发你？"
    )
  ),
  "courseShowcase": (
    people: ["che", "zhou"],
    greeting: (
      "You mentioned an idea you didn't get to try—what was it?",
      "你刚说有个点子没机会试，是哪个来着？"
    )
  ),
  "gradPhoto": (
    people: ["yan", "maya"],
    greeting: (
      "You're in this one too. Add me on WeChat and I'll send you the original.",
      "这张里边也有你，加个微信呗，我把原图发你"
    )
  ),
  "countdown": (
    people: ["maya", "zhou"],
    greeting: (
      "Happy New Year! Did you manage to film us counting down just now?",
      "新年快乐！刚才一起倒数那段你拍下来了吗？"
    )
  ),
  "pumpkinCarve": (
    people: ["maya", "yan"],
    greeting: (
      "Want to put both lanterns side by side and take a photo?",
      "要不把两盏灯摆一块儿拍一张？"
    )
  ),
  "couplets": (
    people: ["he", "zhou"],
    greeting: (
      "Can I have that last sheet of red paper? I want to write another 福.",
      "剩下那张红纸能给我吗？我想再写个福字"
    )
  ),
  "moonCake": (
    people: ["yan", "he"],
    greeting: (
      "Did you catch that? I think this one's osmanthus filling.",
      "你把出来了吗？我吃着像桂花馅"
    )
  ),
  "thanksKitchen": (
    people: ["zhou", "maya"],
    greeting: (
      "Did you mix this sauce yourself? I want to try making it next time.",
      "这酱你自己调的吗？下次我也照着试试"
    )
  ),
  'boothShift': (
    people: ['che', 'zhou'],
    greeting: (
      "The student from the stall next door saved me a sticker and asked when I'm on shift again.",
      "隔壁摊的同学给我留了张贴纸，还问我哪天再去值班"
    )
  ),
  'soundCheck': (
    people: ['maya', 'zhou'],
    greeting: (
      "The singer on stage ran over and asked, \"Could you still hear my last line once the band kicked in?\"",
      "台上那位同学跑下来问我：“乐队一进来，我最后那句你还能听清吗？”"
    )
  ),
  'speakerQuestion': (
    people: ['zhou', 'he'],
    greeting: (
      "The person next to me flipped their notes to the same page: \"I've got a question about this too—wanna go up together?\"",
      "旁边的同学把笔记翻到同一页：“这家我也想问问，一起去？”"
    )
  ),
  'hangPrints': (
    people: ['yan', 'maya'],
    greeting: (
      "The student holding the frame waved me over: \"Step back a bit—does the right side still look off?\"",
      "扶着画框的同学冲我招手：“你往后站两步看看，右边是不是还歪着？”"
    )
  ),
  'demoRehearsal': (
    people: ['che', 'zhou'],
    greeting: (
      "My teammate handed me the clicker: \"You go first next round; I'll sit in front and time you.\"",
      "队友把翻页笔塞到我手里：“下回你先上，我坐底下给你掐表”"
    )
  ),
  'swapNotes': (
    people: ['he', 'zhou'],
    greeting: (
      "The person next to me slid their notebook over: \"I wrote down that line—can I take a photo of your diagram?\"",
      "旁边的同学把本子推过来：“这句我记下了，你那张图能拍给我吗？”"
    )
  ),
  'projectInterview': (
    people: ['che', 'he'],
    greeting: (
      "The student trying our project figured out a different way to use it and asked us to ping him when the next version is ready.",
      "来试用的同学自己摸索出另一种用法，还问我们下一版好了能不能喊他"
    )
  ),
  'shareTable': (
    people: ['yan', 'he'],
    greeting: (
      "The student across from me looked at my skewers: \"Where'd you get those? I walked around the whole time and couldn't find the stall.\"",
      "对面的同学看着我手里的烤串：“这哪儿买的？我转了一圈都没找着”"
    )
  ),
  'hackTeam': (
    people: ['che', 'zhou'],
    greeting: (
      "My teammate swings the laptop around. \"You were standing way back during the demo. Come sit, I'll run it once more and show you how it works.\"",
      "队友把电脑转过来：“你刚才站那么远，过来坐，我再跑一遍给你看，看它怎么跑通的。”"
    )
  ),
  'clubMusical': (
    people: ['maya', 'yan'],
    greeting: (
      "People started heading out and the student next to me is still humming. \"Which one did you like best? I can't stop singing the opener.\"",
      "散场了大家往门口走，旁边同学还哼着调子：“你最喜欢哪首？开场那段我到现在都没停下来。”"
    )
  ),
  'guestLecture': (
    people: ['zhou', 'he'],
    greeting: (
      "The student next to me circled the same page and leans over. \"Did you catch the book name? I want to write it down.\"",
      "旁边的同学跟我圈了同一页，凑过来：“老师刚说的那本书，你听清书名没？我想记下来。”"
    )
  ),
  'friendPhoto': (
    people: ['yan', 'maya'],
    greeting: (
      "We stand in front of the same photo for a while. \"Have you ever seen the lake that red before?\" the student next to me asks.",
      "我们俩在那张照片前停了好一会儿，旁边的同学问：“湖边你见过这么红的晚霞没？”"
    )
  ),
  'gardenClub': (
    people: ['he', 'yan'],
    greeting: (
      "The last name tag goes in, and the student next to me holds up their phone. \"Look, a week ago these seedlings were this tiny.\"",
      "最后一块名牌刚插稳，旁边的同学就把手机递过来：“你看，上个星期这棵苗才这么点。”"
    )
  ),
  'theatreNight': (
    people: ['maya', 'zhou'],
    greeting: (
      "Someone backstage hands me a script. \"Could you hear that last line from the seats? From the doorway it sounded a bit thin.\"",
      "后台有人把剧本塞给我：“刚才最后那句，你坐台下能听清吗？我站门口觉得有点飘。”"
    )
  ),
  'majorMixer': (
    people: ['zhou', 'che'],
    greeting: (
      "Neither of us left after the panel. Turns out we both wanted to ask the senior about the same elective, so we said we'd go over together.",
      "散场后我们都没急着走，一聊发现俩人都想问那位学长同一门选修课，干脆约好一起过去。"
    )
  ),
  'greenTrail': (
    people: ['he', 'che'],
    greeting: (
      "At the last stop my teammate unfolds the map and runs a finger along it. \"I think we looped around in a big circle at the start.\"",
      "最后一站出来，队友把那张地图摊给我看，手指在上面划着：“咱俩开头好像绕了好大一圈。”"
    )
  ),
  'morningSeat': (
    people: ['zhou', 'he'],
    greeting: (
      "I got here early and left a seat next to me. Did you find somewhere to sit?",
      "我到得早，旁边空了一个位子。你找到座位了吗？"
    )
  ),
  'canteenNight': (
    people: ['yan', 'he'],
    greeting: (
      "The lunch window just opened. Want to grab a tray together and find a table?",
      "午饭窗口刚开，要不要一起去端餐盘，再拼个桌？"
    )
  ),
  'bayNightRun': (
    people: ['he', 'che'],
    greeting: (
      "Still up for the night loop? I'll meet you by the lakeside path after dinner.",
      "今晚还跑不跑？晚饭后我在湖边步道等你。"
    )
  ),
  'libraryClose': (
    people: ['maya', 'zhou'],
    greeting: (
      "Closing already? I packed up too, let's walk out of the reading room together.",
      "要闭馆了？我也收拾好了，一块儿走出自习区吧。"
    )
  ),
  'laundryFold': (
    people: ['he', 'che'],
    greeting: (
      "Your dryer's done too? Let's carry the baskets downstairs and fold our clothes together.",
      "你烘干机也好了？一块儿把篮子端下楼，叠完衣服再上去。"
    )
  ),
  'clubRehearsal': (
    people: ['maya', 'yan'],
    greeting: (
      "The practice room is free this afternoon. Want to run through the verse once more before the chorus?",
      "下午排练室空着，副歌进来之前，主歌要不要再合一遍？"
    )
  ),
  'midAutumn': (
    people: ['yan', 'he'],
    greeting: (
      "The student beside me holds up a riddle card. \"Did you get this one? I've been stuck on it forever.\"",
      "旁边的同学把一张灯谜举到我眼前：“这张你猜出来没？我都卡好久了。”"
    )
  ),
  'halloween': (
    people: ['maya', 'che'],
    greeting: (
      "Once we're out of the haunted house I realize the person with the cat face who kept walking ahead of me is in my class.",
      "出鬼屋才看清，那个一直走在我前面、画着猫脸的人，居然跟我上同一门课。"
    )
  ),
  'friendsgiving': (
    people: ['zhou', 'maya'],
    greeting: (
      "The student at the next table brings over a plate. \"I made it the way my family does. Want to try? It might need more salt.\"",
      "隔壁桌的同学端着个盘子过来：“按家里做法做的，你尝尝？咸淡可能得调调。”"
    )
  ),
  'newYearTable': (
    people: ['he', 'zhou'],
    greeting: (
      "My dumpling bursts open again, and the student at the next table walks over. \"Here, let me show you another way to seal it.\"",
      "我捏的饺子又漏馅了，隔壁桌的同学看见了，笑着走过来：“来，我教你换个收口法。”"
    )
  ),
  'earthDay': (
    people: ['he', 'yan'],
    greeting: (
      "The teammate who's been tallying litter grabs my arm. \"Hold on, look at that bird in the tree.\"",
      "记了一路垃圾数量的同学忽然拉住我：“先别走，你抬头看树上那只鸟。”"
    )
  ),
};
const extraClubs = <String, CampusTask>{
  'boothShift': CampusTask(
      'boothShift',
      ("Help run the club booth", "去社团招新摊值班"),
      (
        "The line at the table keeps growing. My friend shoves a stack of cards at me. \"Could you take the first two in line through a round? I'll handle the rest.\"",
        "摊位前排的队越来越长，朋友把一叠卡塞给我：“你带排头这两位先玩一轮成吗？我在后面接。”"
      ),
      'life',
      1,
      3,
      sceneSource: 'cultureBooth'),
  'soundCheck': CampusTask(
      'soundCheck',
      ("Help with the musical sound check", "去剧场帮忙试麦"),
      (
        "The audio crew is looking for a volunteer. \"Could you sit in the back row for us? We want to know if the lead singer carries during the chorus.\"",
        "音响台那边在找人：“能帮我们坐到最后一排吗？想听听合唱时主唱的声音够不够清。”"
      ),
      'life',
      1,
      3,
      sceneSource: 'theatre'),
  'speakerQuestion': CampusTask(
      'speakerQuestion',
      ("Stay for a question after the talk", "讲座散场后去问个问题"),
      (
        "That question mark in the margin has bugged me all evening. The speaker is still packing up, so I'm going to ask.",
        "笔记边上的问号我圈了一晚上，主讲人还在收电脑，我打算过去问一句。"
      ),
      'academic',
      1,
      3,
      sceneSource: 'guestLecture'),
  'hangPrints': CampusTask(
      'hangPrints',
      ("Help hang the photo prints", "去帮朋友布摄影展"),
      (
        "One empty spot left on the wall. A friend held up two photos and called out, “Stand back and tell me which one looks better.”",
        "墙上就剩一个空位了，朋友把两张备选照片举起来喊我：“你站远点，帮我看看哪张更顺眼。”"
      ),
      'life',
      1,
      3,
      sceneSource: 'friendPhoto'),
  'demoRehearsal': CampusTask(
      'demoRehearsal',
      ("Rehearse the hackathon demo", "和黑客松队友彩排演示"),
      (
        "Our practice run took four minutes, and we only have three on stage. So we cut a slide and now open with the step that actually runs.",
        "我们试讲了一遍，花了四分钟，可台上只给三分钟。于是删掉一页，开场直接从真能跑起来的那一步讲。"
      ),
      'academic',
      1,
      3,
      sceneSource: 'hackTeam'),
  'swapNotes': CampusTask(
      'swapNotes',
      ("Compare class notes", "下课和同学对笔记"),
      (
        "I copied the whole diagram, but the teacher added one more condition just before wiping the board, and I didn’t manage to jot it down.",
        "图我照着一笔一笔画全了，可老师擦黑板前补的那条条件我没来得及抄下来。"
      ),
      'academic',
      1,
      3,
      sceneSource: 'studyBuddy'),
  'projectInterview': CampusTask(
      'projectInterview',
      ("Interview someone for the innovation project", "创新项目第一次访谈"),
      (
        "We came up with three questions, then asked a classmate to try the design we’d just sketched.",
        "我们仨先凑出三个问题，又请一个同学照刚画的方案试了一遍。"
      ),
      'research',
      1,
      3,
      sceneSource: 'pitch'),
  'shareTable': CampusTask(
      'shareTable',
      ("Share a table at Dayu Bay", "去大渔湾和同学拼桌"),
      (
        "Only one table by the lake had room left. I walked over with my snacks and asked, “Is anyone sitting here?”",
        "湖边就剩一张桌上还有空位，我端着刚买的小吃走过去问：“同学，这儿有人吗？”"
      ),
      'life',
      1,
      3,
      sceneSource: 'stalls'),
  'gardenClub': CampusTask(
      'gardenClub',
      ('Join the campus garden workshop', '去校园花园帮忙'),
      (
        "A fresh batch of seedlings just went in. We split up to figure out the varieties, write the name tags, and put together the watering schedule.",
        "花圃里刚种下一批苗，大家分头忙：认品种、写名牌、排浇水的班。"
      ),
      'life',
      1,
      3),
  'theatreNight': CampusTask(
      'theatreNight',
      ('Help backstage at Chinese Theater Night', '去中文戏剧之夜帮后台'),
      (
        "My friend said there’s a short play tonight and asked me to hang out backstage and keep track of the props’ cue order.",
        "朋友说今晚要演短剧，让我去后台帮忙盯道具，按顺序跟一跟什么时候该上场。"
      ),
      'life',
      2,
      6),
  'majorMixer': CampusTask(
      'majorMixer',
      ('Go to a student major panel', '去听学长学姐聊选课'),
      (
        "A few upperclassmen came with their course schedules, and someone’s taken the exact class I wanted to ask about.",
        "几位学长学姐带着自己的课表来了，我想问的那门课刚好有人上过。"
      ),
      'academic',
      1,
      3),
  'greenTrail': CampusTask(
      'greenTrail',
      ('Try the Sustainability Day trail', '环保日校园寻宝'),
      (
        "Our team got a map and some clues. Next up, we’re hunting for a few corners of campus we’d never normally notice.",
        "我们队拿到一张地图和几条线索，接下来要在校园里找出几个平时根本不会注意的角落。"
      ),
      'life',
      1,
      3),
  'morningSeat': CampusTask(
      'morningSeat',
      ('Grab a seat in the 8 a.m. lecture', '早八课堂找座位'),
      (
        "The lecture hall is already half full when I walk in. I pick a seat a few rows back, set my bag down, and open the notes before the instructor starts.",
        "走进阶梯教室时已经坐了一半人。我挑了靠后几排的位置放下包，趁老师还没开始把讲义摊开。"
      ),
      'academic',
      1,
      3,
      from: 0,
      sceneSource: 'guestLecture'),
  'canteenNight': CampusTask(
      'canteenNight',
      ('A bite at the canteen window', '食堂窗口取份简餐'),
      (
        "The light-meal counter just opened its lunch window. I grab a tray, pick something warm, and find a table before the crowd arrives.",
        "轻食窗口刚开午饭档。我端上餐盘挑了份热乎的，赶在人多之前找好位置。"
      ),
      'life',
      1,
      3,
      from: 2,
      until: 4,
      sceneSource: 'shareTable'),
  'libraryClose': CampusTask(
      'libraryClose',
      ('Leave when the library closes', '闭馆铃响后离开图书馆'),
      (
        "The closing bell rings. I pack the notebook and laptop into my bag, slide the chair back, and walk out past the quiet carrels before the lights go off.",
        "闭馆铃响了。我把本子和电脑收进包里，椅子推回桌下，趁灯还没熄，安安静静走出自习区。"
      ),
      'life',
      1,
      3,
      from: 5,
      sceneSource: 'libraryCheckNotes'),
  'laundryFold': CampusTask(
      'laundryFold',
      ('Fold the laundry in the laundry room', '洗衣房收叠衣服'),
      (
        "The dryer buzzes. I carry the basket back to the lounge, fold each piece while it's still warm, and pair the socks before heading upstairs.",
        "烘干机响了。我端着篮子回到休息厅，趁衣服还暖和一件件叠好，袜子成对归拢，再端上楼。"
      ),
      'life',
      1,
      3,
      from: 5,
      sceneSource: 'washer'),
  'clubRehearsal': CampusTask(
      'clubRehearsal',
      ('Rehearse in the club practice room', '社团教室乐器排练'),
      (
        "The practice room is free this afternoon. We tune the instruments, run through the verse once, and stop to fix the transition before the next chorus.",
        "下午排练室空着。我们调好乐器，把主歌过一遍，副歌进来之前停下来把衔接处再理顺。"
      ),
      'life',
      1,
      3,
      from: 3,
      sceneSource: 'club'),
};

const _dinnerPlaces = {
  'mammamia': (
    ('Mammamia!', 'Mammamia!'),
    (
      "We put a slice on each plate and carried them over to the table. By the time we looked down, we'd been talking for ages.",
      "我们各装了一块披萨，端到桌边坐下。一聊起来，半天才想起低头吃。"
    )
  ),
  'goobne': (
    ('Goobne', 'Goobne'),
    (
      "We carried our plates of fried chicken to the table. Even after both plates were empty, we stayed and talked for a while.",
      "我们各端着炸鸡坐到桌边。两盘都吃空了还没散，又坐着聊了一会儿。"
    )
  ),
  'stalls': (
    ('the waterfront stalls', '湖边的小摊'),
    (
      "We each picked something from the stalls, carried our plates to a table by the lake, and traded bites.",
      "我们在湖边的小摊各挑了一样，各自端到桌边，再换着互相尝。"
    )
  ),
};

typedef StudentEncounter = ({
  String id,
  String person,
  CampusCopy title,
  CampusCopy greeting
});
String? campusActivityPeer(CampusRun run, String source) {
  final meeting = _meetings[source] ?? _workshopEncounter(source);
  if (meeting == null) return null;
  final familiar = meeting.people
      .where((id) => run.studentHistory[id]?.isNotEmpty ?? false)
      .toList(growable: false);
  final pool = familiar.isEmpty ? meeting.people : familiar;
  if (campusWorkshopEditions.containsKey(source)) {
    final editionSeed = source.codeUnits
        .fold<int>(run.seed, (hash, c) => (hash * 31 + c) & 0x7fffffff);
    return pool[Random(editionSeed ^ run.round).nextInt(pool.length)];
  }
  return pool[(run.seed + run.round ~/ 8) % pool.length];
}

Iterable<StudentEncounter> campusStudentEncounters(CampusRun run) sync* {
  if (run.demo ||
      run.phase != CampusPhase.receipt ||
      !run.relationships.enabled.contains(CampusBond.club)) {
    return;
  }
  for (final (source, _, gain) in run.ledger) {
    if (gain <= 0) continue;
    final meeting = _meetings[source] ?? _workshopEncounter(source);
    if (meeting != null) {
      final who = campusActivityPeer(run, source)!;
      yield (
        id: 'meet:${run.round}:$source',
        person: who,
        title: campusRouteTasks[source]!.title,
        greeting: meeting.greeting
      );
    } else if (source.startsWith('peerStudy:')) {
      final parts = source.split(':');
      if (parts.last != 'research') continue;
      final host = parts[2];
      final group = campusPeers.keys.toList();
      final who = group[(group.indexOf(host) + 1) % group.length];
      final name = campusPeerName(run, host);
      yield (
        id: 'meet:${run.round}:$source',
        person: who,
        title: ('Introduced by ${name.$1}', ' ${name.$2} 介绍认识的朋友'),
        greeting: (
          '${name.$1} waves me over. “This is the classmate I mentioned. Are you two stuck on the same part?”',
          ' ${name.$2} 朝我招手：“这是我上次提到的那位。你们俩是不是卡在同一个地方？”'
        )
      );
    }
  }
}

enum PeerRelationship { undecided, friends, dating }

PeerRelationship campusPeerRelationship(CampusRun run, String who) {
  final history = run.studentHistory[who] ?? const [];
  if (history.any((e) => e.id == 'relationship:$who:dating')) {
    return PeerRelationship.dating;
  }
  if (history.any((e) => e.id == 'relationship:$who:friends')) {
    return PeerRelationship.friends;
  }
  return PeerRelationship.undecided;
}

bool campusCanChooseRelationship(CampusRun run, String who) =>
    (run.phase == CampusPhase.receipt || run.phase == CampusPhase.plan) &&
    run.relationships.enabled.contains(CampusBond.romance) &&
    campusPeerRelationship(run, who) == PeerRelationship.undecided &&
    (run.studentHistory[who]?.any((e) => e.id.startsWith('peerInvite:')) ??
        false);

void choosePeerRelationship(CampusRun run, String who, String choice) {
  if (!campusPeers.containsKey(who) ||
      !const {'dating', 'friends'}.contains(choice)) {
    throw const FormatException('请选择你和这位同学的关系');
  }
  final id = 'relationship:$who:$choice';
  final history = run.studentHistory[who];
  if (history != null && history.any((e) => e.id == id)) return;
  if (history == null || !campusCanChooseRelationship(run, who)) {
    throw const FormatException('等彼此再熟一点吧');
  }
  final dating = choice == 'dating';
  final title = dating
      ? ('We started dating', '我们在一起了')
      : ('We decided to stay friends', '我们约好继续当朋友');
  final before = run.romanceScore;
  history.add(CampusRelationshipEpisode(
      id: id,
      bond: dating ? CampusBond.romance : CampusBond.friendship,
      contact: campusPeerName(run, who),
      title: title,
      message: title,
      action: title,
      success: dating
          ? (
              "I told them I liked them too. We held hands all the way back.",
              "我跟他说我也喜欢他。回宿舍的路上，我们一路都牵着手。"
            )
          : (
              "I said I’d like to stay friends. They nodded: “Deal. We still have to go back to that place from last time.”",
              "我说还是想继续做朋友。对方点点头：“行，那说定了，上次那家店还得再去一次。”"
            ),
      affinity: dating ? 2 : 0));
  if (run.phase == CampusPhase.receipt && dating) {
    final delta = run.romanceScore - before;
    run.ledger.add((id, 'romance', delta));
    run.lastMetricChange
        ?.update('romance', (n) => n + delta, ifAbsent: () => delta);
  }
}

const _peerHangouts = [
  (
    'shanghai',
    ('a day in Shanghai', '周末去上海'),
    (
      "Want to take an early train to Shanghai on Saturday and walk along the river?",
      "周六要不要坐早班车去上海，沿着江边走一走？"
    )
  ),
  (
    'hangzhou',
    ('a day by West Lake', '周末去杭州'),
    (
      "How about Hangzhou and West Lake on Sunday? I’ll look up the trains back.",
      "周日去杭州逛西湖怎么样？回程的车我来查。"
    )
  ),
  (
    'lake',
    ('a walk at Dayu Bay', '去大渔湾散步'),
    (
      "Want to loop around the lake after class? You left that story half told over dinner last time, and I still want to hear the rest.",
      "下课要不要绕着湖走两圈？上次吃饭你讲到一半那件事，我还等着听后半段呢。"
    )
  ),
  (
    'theatre',
    ('the student musical', '去看音乐剧'),
    (
      "I've got two seats for Friday's show. Want to sit next to me?",
      "周五那场我订到了两个座位，你要坐我旁边吗？"
    )
  ),
  (
    'stalls',
    ('the waterfront stalls', '去大渔湾逛小摊'),
    (
      "That stall we passed last time is set up again. Want to go grab something and split it?",
      "上次路过的那家摊子又支起来啦，一起去买点分着吃？"
    )
  ),
];

bool isCampusPeerPlan(String id) =>
    id.startsWith('peerMeal:') ||
    id.startsWith('peerStudy:') ||
    id.startsWith('peerInvite:');

Iterable<CampusTask> campusPeerPlans(CampusRun run) sync* {
  if (run.demo || run.studentHistory.isEmpty) return;
  bool available(String id) =>
      run.relationships.enabled.contains(CampusBond.club) ||
      run.phase == CampusPhase.message && run.schedule.contains(id);
  final known = run.studentHistory.keys.where(campusPeers.containsKey).toList();
  for (final who in known) {
    final name = campusPeerName(run, who);
    for (final entry in _dinnerPlaces.entries) {
      final id = 'peerMeal:${run.round}:$who:${entry.key}';
      if (!available(id)) continue;
      final place = entry.value.$1;
      yield CampusTask(
          id,
          (
            'Dinner with ${name.$1} at ${place.$1}',
            '约 ${name.$2} 去${place.$2}吃饭'
          ),
          ('Meet at Dayu Bay after class · ♡ +1', '下课在大渔湾碰头 · ♡ +1'),
          'life',
          1,
          1);
    }
  }
  final familiar = known
      .where((who) => run.studentHistory[who]!.any((e) =>
          e.id.startsWith('peerMeal:') &&
          !e.id.startsWith('peerMeal:${run.round}:')))
      .toList();
  if (familiar.isNotEmpty) {
    final who = familiar[(run.seed + run.round) % familiar.length];
    final rotation = _peerHangouts[
        (run.seed + run.round + campusPeers.keys.toList().indexOf(who)) %
            _peerHangouts.length];
    final prefix = 'peerInvite:${run.round}:$who:';
    final booked = run.phase == CampusPhase.message
        ? run.schedule.where((id) => id.startsWith(prefix)).firstOrNull
        : null;
    final (venue, activity, line) = booked == null
        ? rotation
        : _peerHangouts
                .where((item) => '$prefix${item.$1}' == booked)
                .firstOrNull ??
            rotation;
    final id = '$prefix$venue';
    if (available(id)) {
      final name = campusPeerName(run, who);
      yield CampusTask(
          id,
          (
            '${name.$1} invites me for ${activity.$1}',
            ' ${name.$2} 约我${activity.$2}'
          ),
          line,
          'life',
          venue == 'hangzhou' || venue == 'shanghai' ? 2 : 1,
          2,
          sceneSource: venue);
    }
  }
  if (known.isEmpty) return;
  final who = known[(run.seed + run.round) % known.length];
  final person = campusPeers[who]!;
  final name = campusPeerName(run, who);
  final hasMeal = run.studentHistory[who]!.any((e) =>
      e.id.startsWith('peerMeal:') &&
      !e.id.startsWith('peerMeal:${run.round}:'));
  final kind = hasMeal ? 'research' : 'academic';
  final id = 'peerStudy:${run.round}:$who:$kind';
  if (!available(id)) return;
  final topic = run.researchTopic;
  yield CampusTask(
      id,
      hasMeal
          ? ('Try an idea with ${name.$1}', ' ${name.$2} 约我一起试个想法')
          : (
              '${name.$1} wants to ${person.interest.$1}',
              ' ${name.$2} 约我${person.interest.$2}'
            ),
      hasMeal
          ? (topic == null
              ? (
                  "I've come up with a way to tackle the question we talked about over dinner. Want to grab a discussion room and try it out?",
                  "上次吃饭聊的那个问题，我想出个法子，要不要找间讨论室试一下？"
                )
              : (
                  'Remember “$topic” from dinner? I found an example we could try. Free after class?',
                  '还记得吃饭时聊的「$topic」吗？我找到了个例子。下课一起试试？'
                ))
          : person.question,
      kind,
      hasMeal ? 2 : 1,
      hasMeal ? 4 : 3);
}

CampusCopy campusDinnerMemory(String venue, int count, CampusCopy name) {
  final usual = _dinnerPlaces[venue]!.$2;
  if (count.isEven) return usual;
  return switch (venue) {
    'mammamia' => (
        "We went back to Mammamia! and sat at the same window table as last time. This time we finally ordered the pizza we had spent ages deciding on, and my friend said we should have ordered it sooner.",
        "我们又去了 Mammamia!，坐的还是上次靠窗那桌。这回终于把那块犹豫了半天的披萨点了，对面那位吃完说早知道该早点点。"
      ),
    'goobne' => (
        'Back at Goobne, ${name.$1} picked the fried chicken. We picked up our conversation over the first few bites.',
        '又坐回 Goobne 那张桌子。这回${name.$2}点炸鸡。吃了两口，我们就接上了上次的话题。'
      ),
    _ => (
        "That little stall was still in the same spot, so after buying some food we walked over to the lake and sat there for a while.",
        "那家小摊还在老地方，我们买好东西就顺路去湖边坐了一会儿。"
      ),
  };
}

void recordPeerPlan(CampusRun run, CampusTask task) {
  final parts = task.id.split(':');
  final who = parts[2];
  final history = run.studentHistory[who];
  if (history == null || history.any((e) => e.id == task.id)) return;
  final dinner = parts.first == 'peerMeal';
  final invite = parts.first == 'peerInvite';
  final dating = (dinner || invite) &&
      campusPeerRelationship(run, who) == PeerRelationship.dating;
  final success = invite
      ? switch (parts.last) {
          'shanghai' => (
              "We walked along the Huangpu River until dark and were still talking on the ride back, with the conversation going right up until we got off.",
              "我们沿着黄浦江一路走到天黑，回来在车上还在聊，话头都没聊完就到站了。"
            ),
          'hangzhou' => (
              "After walking around West Lake we found a place for two bowls of noodles, and went through today's photos between bites, cracking up.",
              "从西湖绕出来，我们找家店点两碗面，一边吸溜一边翻今天的照片，笑个不停。"
            ),
          'lake' => (
              "We walked the whole way around the lake, then sat on a bench talking until every light along the shore was on, and we still hadn't left.",
              "沿湖走完一整圈，我们就坐在长椅上聊，聊到岸边的灯全亮起来还没走。"
            ),
          'theatre' => (
              "my friend grabbed me and clapped hard through the curtain call, and once we got outside we found out we both had the exact same favorite song.",
              "谢幕那会儿朋友拉着我使劲鼓掌，出来一聊才发现，我俩最喜欢的居然是同一首歌。"
            ),
          _ => (
              "We picked two skewers fresh off the grill, found a spot by the water, and split them bite by bite.",
              "刚烤好的串儿我们挑了俩，走到水边找块地方坐下，一口一口分着吃。"
            )
        }
      : dinner
          ? campusDinnerMemory(
              parts.last,
              history
                  .where((e) =>
                      e.id.startsWith('peerMeal:') &&
                      e.id.endsWith(':${parts.last}'))
                  .length,
              campusPeerName(run, who))
          : parts.last == 'research'
              ? (
                  "We laid out the approaches we'd each tried side by side, and it was clear which worked and which didn't. We agreed to keep going next time.",
                  "我们把各自试过的法子摆在一块儿对比，哪些行哪些不行一目了然，也约好了下次接着试。"
                )
              : (
                  "We met after class, spread out our notes, and talked it through line by line until the question finally made sense.",
                  "下课后我们碰了面，笔记一摊开，你一句我一句，总算把那个问题捋清楚了。"
                );
  history.add(CampusRelationshipEpisode(
      id: task.id,
      bond: dating ? CampusBond.romance : CampusBond.club,
      contact: campusPeerName(run, who),
      title: task.title,
      message: task.detail,
      action: task.title,
      success: success,
      affinity: 1));
}
