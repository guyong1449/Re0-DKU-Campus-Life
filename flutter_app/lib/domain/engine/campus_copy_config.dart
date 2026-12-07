/// Centralized bilingual copy configuration and roster table for DKU Campus Life.
///
/// This file serves two roles:
/// 1. Single source of truth for shared bilingual names (all 200 built-in faculty
///    names with 1-to-1 EN/ZH forms, shared campus roles, and stat display names)
///    so English UI never leaks Chinese characters and Chinese UI never leaks
///    untranslated English names.
/// 2. Central registry index documenting every narrative/event copy catalog:
///    - Regular & weekly approved events: `campus_approved_event_data.dart`
///    - R10.1 frozen story events & endings: `campus_r101_events.dart`, `campus_r101_endings.dart`
///    - Extra events & V3 review overrides: `campus_extra_events.dart`, `campus_extra_event_review_v3.dart`
///    - Anchor expansion & outings: `campus_anchor_expansion.dart`, `campus_local_outings.dart`
///    - Dialogue templates & IF routes: `campus_dialogue_catalog.dart`, `campus_if_catalog.dart`
///    - Items & shop copy: `campus_item_catalog.dart`
class CampusFacultyRoster {
  const CampusFacultyRoster._();

  static const List<String> chineseSurnames = <String>[
    '陈',
    '何',
    '周',
    '林',
    '方',
    '高',
    '张',
    '于',
    '程',
    '齐',
  ];

  static const List<String> chineseGivenNames = <String>[
    '明远',
    '知秋',
    '以安',
    '清和',
    '思源',
    '书宁',
    '景行',
    '晨星',
    '以南',
    '言秋',
  ];

  static const List<String> internationalSurnames = <String>[
    'Bennett',
    'Morgan',
    'Clarke',
    'Patel',
    'Haddad',
    'Ortiz',
    'Brooks',
    'Reed',
    'Costa',
    'Rahman',
  ];

  /// International given names in their original roster order -> isWoman.
  static const Map<String, bool> internationalGivenGender = <String, bool>{
    'Eleanor': true,
    'Daniel': false,
    'Amelia': true,
    'Oliver': false,
    'Priya': true,
    'Leila': true,
    'Sofia': true,
    'Samuel': false,
    'Aisha': true,
    'Mateo': false,
  };

  static const Map<String, String> chineseSurnameToEn = <String, String>{
    '陈': 'Chen',
    '何': 'He',
    '周': 'Zhou',
    '林': 'Lin',
    '方': 'Fang',
    '高': 'Gao',
    '张': 'Zhang',
    '于': 'Yu',
    '程': 'Cheng',
    '齐': 'Qi',
    // Legacy save compatibility
    '严': 'Yan',
  };

  static const Map<String, String> chineseGivenToEn = <String, String>{
    '明远': 'Mingyuan',
    '知秋': 'Zhiqiu',
    '以安': 'Yi’an',
    '清和': 'Qinghe',
    '思源': 'Siyuan',
    '书宁': 'Shuning',
    '景行': 'Jingxing',
    '晨星': 'Chenxing',
    '以南': 'Yinan',
    '言秋': 'Yanqiu',
  };

  static const Map<String, String> internationalGivenToZh = <String, String>{
    'Eleanor': '埃莉诺',
    'Daniel': '丹尼尔',
    'Amelia': '阿米莉亚',
    'Oliver': '奥利弗',
    'Priya': '普丽娅',
    'Leila': '莱拉',
    'Sofia': '索菲亚',
    'Samuel': '塞缪尔',
    'Aisha': '艾莎',
    'Mateo': '马特奥',
  };

  static const Map<String, String> internationalSurnameToZh = <String, String>{
    'Bennett': '贝内特',
    'Morgan': '摩根',
    'Clarke': '克拉克',
    'Patel': '帕特尔',
    'Haddad': '哈达德',
    'Ortiz': '奥尔蒂斯',
    'Brooks': '布鲁克斯',
    'Reed': '里德',
    'Costa': '科斯塔',
    'Rahman': '拉赫曼',
  };

  static final Map<String, String> _enSurnameToZh = <String, String>{
    for (final e in chineseSurnameToEn.entries) e.value.toLowerCase(): e.key,
  };

  static final Map<String, String> _enGivenToZh = <String, String>{
    for (final e in chineseGivenToEn.entries) e.value.toLowerCase(): e.key,
  };

  static final Map<String, String> _zhGivenToEn = <String, String>{
    for (final e in internationalGivenToZh.entries) e.value: e.key,
  };

  static final Map<String, String> _zhSurnameToEn = <String, String>{
    for (final e in internationalSurnameToZh.entries) e.value: e.key,
  };

  /// Returns `(en, zh)` for any built-in faculty name (whether passed in Chinese
  /// form, English form, or with an optional ` (id)` suffix). Non-roster custom
  /// names are returned as `(raw, raw)`.
  static (String, String) bilingualName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (trimmed, trimmed);
    var base = trimmed;
    var suffix = '';
    final suffixMatch = RegExp(r'^(.+?)(\s+\([^)]+\))$').firstMatch(trimmed);
    if (suffixMatch != null) {
      base = suffixMatch.group(1)!.trim();
      suffix = suffixMatch.group(2)!;
    }

    // 1. Chinese roster name: e.g. '陈明远' -> ('Chen Mingyuan', '陈明远')
    if (base.length == 3) {
      final surEn = chineseSurnameToEn[base.substring(0, 1)];
      final givEn = chineseGivenToEn[base.substring(1)];
      if (surEn != null && givEn != null) {
        return ('$surEn $givEn$suffix', '$base$suffix');
      }
    }

    // 2. Romanized Chinese roster name: e.g. 'Chen Mingyuan' -> ('Chen Mingyuan', '陈明远')
    final spaceParts = base.split(RegExp(r'\s+'));
    if (spaceParts.length == 2) {
      final p0 = spaceParts[0];
      final p1 = spaceParts[1];
      final zhSur = _enSurnameToZh[p0.toLowerCase()];
      final zhGiv = _enGivenToZh[p1.toLowerCase()];
      if (zhSur != null && zhGiv != null) {
        return ('$base$suffix', '$zhSur$zhGiv$suffix');
      }
      // 3. International roster name: e.g. 'Eleanor Bennett' -> ('Eleanor Bennett', '埃莉诺·贝内特')
      final givZh = internationalGivenToZh[p0];
      final surZh = internationalSurnameToZh[p1];
      if (givZh != null && surZh != null) {
        return ('$base$suffix', '$givZh·$surZh$suffix');
      }
    }

    // 4. Chinese transliterated international name: e.g. '埃莉诺·贝内特' -> ('Eleanor Bennett', '埃莉诺·贝内特')
    final dotParts = base.split(RegExp(r'[·•・]'));
    if (dotParts.length == 2) {
      final enGiv = _zhGivenToEn[dotParts[0].trim()];
      final enSur = _zhSurnameToEn[dotParts[1].trim()];
      if (enGiv != null && enSur != null) {
        return ('$enGiv $enSur$suffix', '$base$suffix');
      }
    }

    return (trimmed, trimmed);
  }

  /// Resolves gender for any built-in international faculty name in either EN or ZH.
  static bool? isWoman(String name) {
    final (en, _) = bilingualName(name);
    return internationalGivenGender[en.split(' ').first];
  }

  /// Whether two strings refer to the same faculty person across EN/ZH forms.
  static bool samePerson(String a, String b) {
    if (a == b) return true;
    final pa = bilingualName(a);
    final pb = bilingualName(b);
    return pa.$1 == pb.$1 && pa.$2 == pb.$2;
  }
}

/// Shared bilingual role and stat display labels reused across UI & engine.
class CampusSharedCopy {
  const CampusSharedCopy._();

  static const Map<String, (String, String)> statNames =
      <String, (String, String)>{
    'academic': ('Academic', '学业'),
    'tech': ('Skill', '技能'),
    'social': ('Social', '人际'),
    'money': ('Money', '金钱'),
    'energy': ('Energy', '精力'),
    'spark': ('Spark', '火花'),
    'affinity': ('Affinity', '好感'),
  };

  static const Map<String, (String, String)> commonRoles =
      <String, (String, String)>{
    'professor': ('Professor', '教授'),
    'mentor': ('Research mentor', '科研导师'),
    'guest_speaker': ('Guest speaker', '主讲人'),
    'classmate': ('Classmate', '同学'),
    'roommate': ('Roommate', '室友'),
    'friend': ('Friend', '朋友'),
    'senior': ('Senior student', '学长 / 学姐'),
    'study_partner': ('Project partner', '项目搭档'),
    'rival': ('Research buddy · Xiao Sun', '科研搭子 · 小孙'),
    'crush': ('Someone special', '心动对象'),
  };
}

/// Structured copy for every regular/solo/club/office-hours campus dialogue.
///
/// Enforces a clear 3-part narrative beat so no scene jumps abruptly into a
/// choice (e.g. picking a drink) without explaining where the player is and
/// what just happened:
/// 1. [speakerEn] / [speakerZh]: Location & participant framing
/// 2. [setupEn] / [setupZh]: Premise / what just happened
/// 3. [promptEn] / [promptZh]: Natural lead-in to the player's choices
typedef CampusRoutineSceneCopy = ({
  String category,
  String speakerZh,
  String speakerEn,
  String setupZh,
  String setupEn,
  String promptZh,
  String promptEn,
});

/// Single source of truth for all regular/solo/club routine dialogue copy.
class CampusRoutineCopyCatalog {
  const CampusRoutineCopyCatalog._();

  static const Map<String, CampusRoutineSceneCopy> byId =
      <String, CampusRoutineSceneCopy>{
    'gcc': (
      category: 'academic',
      speakerZh: 'AB 教室 · 课后练习',
      speakerEn: 'AB Classroom · After class',
      setupZh: '刚听完这周的核心课，你留在 AB 教室顺手整理笔记，发现作业最后还留着两道有意思的选做题。',
      setupEn:
          'Right after this week’s core class, you stay in the AB classroom to review your notes and spot two optional challenge problems at the end of the sheet.',
      promptZh: '趁思路还热乎，是自己静下心把选做题啃下来，还是拉同桌对一遍步骤？',
      promptEn:
          'While the material is fresh, work through the optional problems solo or compare steps with a classmate?',
    ),
    'lab': (
      category: 'research',
      speakerZh: 'IB 实验室 · 集群终端',
      speakerEn: 'IB Lab · Cluster terminal',
      setupZh: '在 IB 实验室刚 SSH 连上集群，扫了眼队列，前一轮实验总算跑完了，搭档也把配置文件补齐了。',
      setupEn:
          'You SSH into the cluster from the IB lab and see the previous run finally cleared, with your lab partner’s updated config ready.',
      promptZh: '今晚是直接提交消融对照拿去组会，还是先把日志拉回本地归档清楚？',
      promptEn:
          'Submit the ablation jobs for tonight’s group meeting, or pull and archive the logs locally first?',
    ),
    'offlineDemo': (
      category: 'research',
      speakerZh: 'IB 实验室 · 空闲节点',
      speakerEn: 'IB Lab · Idle GPU node',
      setupZh: '吃完晚饭晃回 IB，连上实验室服务器一看，居然正好空着一张闲置 GPU 节点。',
      setupEn:
          'Back in IB after dinner, you check the lab server and spot an idle GPU node sitting open.',
      promptZh: '趁热把消融脚本挂上去跑一轮，还是先把上一轮能复现的日志拉回来归档？',
      promptEn:
          'Queue the ablation script while the node is open, or archive the last reproducible logs first?',
    ),
    'noodlePickup': (
      category: 'life',
      speakerZh: 'CCTW 食堂 · 午饭时间',
      speakerEn: 'CCTW Canteen · Lunch break',
      setupZh: '食堂刚出锅的热菜还冒着香气，你一个人端着餐盘找了个靠窗晒得到太阳的位置坐下，喝了两口热汤总算缓过劲来。',
      setupEn:
          'Fresh dishes just came out at CCTW. You grab a sunny window seat on your own, take a sip of hot soup, and finally unwind.',
      promptZh: '离下节课还有空档，是安心把这顿热饭慢慢吃完，还是饭后顺路去校内奶茶店买一杯？',
      promptEn:
          'With time left before the next class, enjoy the meal unhurriedly or stop by the campus milk tea shop afterward?',
    ),
    'campusBreakfast': (
      category: 'life',
      speakerZh: '食堂早餐档 · 早八前',
      speakerEn: 'Canteen Breakfast · Before 8 a.m.',
      setupZh: '离早八还有二十分钟，你独自快步走到食堂早餐窗口，刚出笼的包子和现磨咖啡香味正往外飘。',
      setupEn:
          'Twenty minutes before your 8 a.m. lecture, you walk solo to the breakfast counter where hot steamed buns and fresh coffee are ready.',
      promptZh: '先坐下来踏实吃完热包子，还是顺手带一杯冰美式去教室提神？',
      promptEn:
          'Sit down for hot buns first, or grab an iced Americano to wake up on the way to class?',
    ),
    'peerMeal': (
      category: 'social',
      speakerZh: 'CCTW 外 · 饭后顺路',
      speakerEn: 'Outside CCTW · After lunch',
      setupZh: '刚和同学在 CCTW 吃完午饭，顺路经过 FamilyMart 准备回教学楼，对方从冷柜多拿了一罐功能饮料递给你：“刚才多买了一罐，下午满课你要不要带着？”',
      setupEn:
          'After grabbing lunch at CCTW, you stop by FamilyMart on the way back to class. Your classmate holds out an extra energy drink: “Picked up an extra one—want it for afternoon classes?”',
      promptZh: '你是道谢收下放进包里，还是把饮料留给对方、顺便在门口多聊一会儿？',
      promptEn:
          'Take the drink with thanks, or let them keep it and stay to chat a bit longer?',
    ),
    'dormCoop': (
      category: 'social',
      speakerZh: '宿舍（A–H 栋）· 晚课后',
      speakerEn: 'Residence Hall · After evening class',
      setupZh: '晚课结束回到宿舍，室友刚拉好一局联机开黑房间，转头冲你喊正好还差最后一个组队位。',
      setupEn:
          'Back in the dorm after evening classes, your roommate has a co-op lobby ready and calls over that one spot is still open.',
      promptZh: '正好放松一下上号并肩打一局，还是靠在椅子上围观歇会儿？',
      promptEn:
          'Jump in for a match together, or lean back and watch while resting?',
    ),
    'travel': (
      category: 'life',
      speakerZh: '校门公交站 · 周末出行',
      speakerEn: 'Campus Bus Stop · Weekend trip',
      setupZh: '难得这周日程留出半天空白，你背上小包走到校门公交站，下一班去校外周边街区的班车还有十分钟发车。',
      setupEn:
          'With a rare half-day open in your schedule, you walk to the campus gate bus stop—the next bus into town leaves in ten minutes.',
      promptZh: '干脆买票坐车出去换换风景，还是先留在校园湖边慢慢散个步？',
      promptEn:
          'Buy a ticket and explore off campus, or stay for a quiet walk by the campus lake?',
    ),
    'dateMeet': (
      category: 'social',
      speakerZh: '湖心亭步道 · 晚饭后',
      speakerEn: 'Water Pavilion · Evening walk',
      setupZh: '和你有好感的同学刚吃完晚饭，两人顺着湖心亭水边步道慢慢散步，晚风吹过水面，气氛比平时安静又自在。',
      setupEn:
          'After dinner with someone you like, you stroll along the Water Pavilion walkway as an evening breeze skims the water.',
      promptZh: '趁着气氛正好，是先自然聊聊这周的日常，还是鼓起勇气约对方下周单独出来？',
      promptEn:
          'Keep things relaxed and catch up on the week, or ask them out one-on-one next week?',
    ),
    'expo': (
      category: 'social',
      speakerZh: 'CCTE 中庭 · 社团活动日',
      speakerEn: 'CCTE Atrium · Club showcase',
      setupZh: '这周 CCTE 中庭摆满了各个社团的招新与体验摊位，吉他试音和桌游讲解声此起彼伏，气氛很热闹。',
      setupEn:
          'Student club tables fill the CCTE atrium this week, buzzing with acoustic rehearsals and hands-on demos.',
      promptZh: '要主动留下来帮摊位招呼新生，还是拿份日程表随性逛逛认识新朋友？',
      promptEn:
          'Volunteer to help run a recruitment table, or grab a schedule and mingle at your own pace?',
    ),
    'fair': (
      category: 'social',
      speakerZh: '校园办公区 · Student Worker 值班',
      speakerEn: 'Campus Office · Student Worker shift',
      setupZh: '这周 DNAS、图书馆、人文研究中心和 Career Services 的 Student Worker 岗都很忙碌，临近下班还有最后一批材料整理与工时登记没收尾。',
      setupEn:
          'Student Worker shifts across DNAS, the Library, Humanities Research Center, and Career Services are busy today, with one last batch of filing left before closing.',
      promptZh: '多留一会儿把收尾做完顺手补登工时，还是按点交接给下一班同学？',
      promptEn:
          'Stay a bit longer to finish and log extra hours, or hand over on time to the next student worker?',
    ),
    'baySunset': (
      category: 'life',
      speakerZh: '大渔湾步道 · 傍晚独行',
      speakerEn: 'Dayu Bay Boardwalk · Solo dusk walk',
      setupZh: '傍晚你一个人溜达到校外的大渔湾木栈道吹风，水面映着晚霞，一只黑猫蹲在栏杆边歪着头打量你的镜头。',
      setupEn:
          'You stroll out to the Dayu Bay boardwalk at dusk by yourself. Sunset colors reflect on the water while a black cat sits by the railing looking at your camera.',
      promptZh: '举起手机给黑猫和晚霞拍几张，还是沿着水边继续多走一圈放空？',
      promptEn:
          'Snap a few photos of the black cat and sunset, or walk another loop in the lakeside breeze?',
    ),
    'lessonOffline': (
      category: 'academic',
      speakerZh: 'AB 自习区 · 断网插曲',
      speakerEn: 'AB Study Area · Wi-Fi hiccup',
      setupZh: '一个人在 AB 自习区看复习录屏，刚放到最关键的推导步骤，校园网突然断线，进度条在原地转了半天圈。',
      setupEn:
          'While reviewing a lecture recording solo in the AB study area, campus Wi-Fi drops right at the key derivation step.',
      promptZh: '干脆对着本地课件自己把推导顺一遍，还是先把卡点记下来回头问同学？',
      promptEn:
          'Work through the local slides yourself, or jot down the question to ask a classmate later?',
    ),
    'rest': (
      category: 'life',
      speakerZh: '宿舍（A–H 栋）· 本周收尾',
      speakerEn: 'Residence Hall · End of the week',
      setupZh: '回到宿舍放下书包，桌上的台灯暖暖地亮着，这一周紧绷的课程与日程总算可以告一段落。',
      setupEn:
          'Back in your dorm, you set your backpack down under the warm desk lamp—another busy week is finally wrapping up.',
      promptZh: '睡前打算怎么给自己收个尾？',
      promptEn: 'How do you want to wind down before turning in?',
    ),
    'hackTeam': (
      category: 'club',
      speakerZh: 'IB 创客空间 · 极客与算法社',
      speakerEn: 'IB Makerspace · Robotics & Coding Club',
      setupZh: '极客与算法社的周例会刚把黑客松原型跑通，白板上画满了架构图，队友们正讨论下一步怎么打磨 Demo。',
      setupEn:
          'The Robotics & Coding Club weekly meetup just got its hackathon prototype running, and teammates are debating how to polish the demo.',
      promptZh: '你是上手帮忙写一段核心模块代码，还是负责把展示脚本和文档理顺？',
      promptEn:
          'Jump in to code a core module, or organize the demo script and pitch deck with the team?',
    ),
    'clubMusical': (
      category: 'club',
      speakerZh: '黑匣子排练厅 · 音乐与戏剧社',
      speakerEn: 'Black-Box Room · Music & Drama Society',
      setupZh: '音乐与戏剧社正在黑匣子排练厅为校园开放麦合练，舞台灯光刚调好，社长招呼大家准备走一遍完整流程。',
      setupEn:
          'The Music & Drama Society is rehearsing for campus open-mic night in the black-box room, and the stage lights are set for a full run-through.',
      promptZh: '直接上台跟着大家合练一段，还是留在后台帮忙调音控光顺便聊聊天？',
      promptEn:
          'Step onstage for a rehearsal run, or help with sound and lighting backstage while chatting?',
    ),
    'photoCrit': (
      category: 'club',
      speakerZh: '湖畔步道 · 摄影与视觉社',
      speakerEn: 'Lakeside Path · Photography & Visual Arts',
      setupZh: '摄影与视觉社刚结束一圈校园扫街拍片，大家坐在湖边长椅上互相翻看今天拍到的构图和光线。',
      setupEn:
          'After a campus photo walk with the Photography & Visual Arts club, everyone gathers by the lake to review lighting and framing.',
      promptZh: '把今天最满意的一张拿出来交流后期思路，还是约大家趁日落前再去补拍几张？',
      promptEn:
          'Share your favorite shot for a lighting critique, or head out for one last golden-hour shoot?',
    ),
    'fridayRun': (
      category: 'club',
      speakerZh: '大渔湾跑道 · 夜跑与运动社',
      speakerEn: 'Dayu Bay Track · Running & Sports Club',
      setupZh: '夜跑与运动社在操场做完热身拉伸，晚风正好，领队问今晚要跟大部队沿大渔湾跑一圈，还是去体育馆打场轻羽毛球。',
      setupEn:
          'After warm-up stretches with the Running & Sports Club, the captain asks who is up for a Dayu Bay jog versus a light badminton session.',
      promptZh: '跟大部队跑完五公里出一身汗，还是去馆里轻松打两局聊天放松？',
      promptEn:
          'Join the 5K jog around Dayu Bay, or play a relaxed badminton match indoors?',
    ),
    'bayBoardGame': (
      category: 'club',
      speakerZh: '学生活动室 · 桌游与辩论社',
      speakerEn: 'Student Lounge · Board Game & Debate Club',
      setupZh: '桌游与辩论社今晚开了两桌：一桌策略桌游刚摆好版图，另一边模拟辩论小组正在热身破冰。',
      setupEn:
          'The Board Game & Debate Club has two tables going tonight—a strategy board game is being set up next to a lively mock debate warm-up.',
      promptZh: '入座来一局烧脑策略桌游，还是加入旁边的模拟辩论过过嘴瘾？',
      promptEn:
          'Pull up a chair for the strategy tabletop game, or join the mock debate table?',
    ),
    'officeMap': (
      category: 'academic',
      speakerZh: 'AB / WDR · 教授办公室答疑',
      speakerEn: 'AB / WDR · Faculty Office Hours',
      setupZh: '你提前发了邮件约好 Office Hours，带着整理好的课程和科研问题敲开教授办公室的门，教授笑着示意你坐下聊。',
      setupEn:
          'After emailing ahead for office hours, you knock on the professor’s office door with your notes ready, and they wave you in to sit down.',
      promptZh: '先请教这周作业里最卡壳的推导，还是顺势聊聊后续科研与延伸阅读方向？',
      promptEn:
          'Walk through this week’s toughest problem first, or ask about research directions and readings?',
    ),
  };
}
