import 'dart:math' show Random;
import '../models/campus_run.dart';
import '../models/campus_relationship.dart';
import '../models/game.dart';
import 'campus_requirements.dart';
import 'amcs_courses.dart';

part 'campus_social.dart';
part 'campus_seasons.dart';
part 'campus_coursework.dart';
part 'campus_programmes.dart';
part 'campus_workshops.dart';
part 'campus_local_outings.dart';

typedef CampusCopy = (String, String);
typedef CampusOffer = ({
  List<String> choices,
  Map<String, List<String>> plans,
  List<String> locked,
  List<String> reserved
});

const campusCore = <String, (String, CampusCopy, int)>{
  'MATH101': ('MATH 101', ('Introductory Calculus', '微积分导论'), 4),
  'CS208': ('COMPSCI 208', ('Computer Graphics', '计算机图形学'), 4),
  'MATH407': ('MATH 407', ('General Relativity', '广义相对论'), 4),
  'MATH411': ('MATH 411', ('Stochastic Process for Finance', '金融随机过程'), 4),
  'MATH413': ('MATH 413', ('Scientific Computing', '科学计算'), 4),
  'MATH414': ('MATH 414', ('Optimization and Control', '优化与控制'), 4),
  'WOC211': ('WOC 211', ('Developing a Research Proposal', '撰写研究计划'), 2),
  'WOC201': ('WOC 201', ('Academic Writing 1', '学术写作一'), 2),
  'WOC202': ('WOC 202', ('Academic Writing 2', '学术写作二'), 2),
  'EAP101A': ('EAP 101A', ('Writing about Language Learning A', '语言学习写作 A'), 2),
  'EAP101B': ('EAP 101B', ('Writing about Language Learning B', '语言学习写作 B'), 2),
  'EAP102A': ('EAP 102A', ('Writing about Cultural Learning A', '文化学习写作 A'), 2),
  'EAP102B': ('EAP 102B', ('Writing about Cultural Learning B', '文化学习写作 B'), 2),
  'WRIT': ('Writing', ('First-year writing seminar', '大一写作课'), 2),
  'WOC': ('WOC', ('Academic communication elective', '学术交流选修'), 2),
  'CCORE101': ('CC1 · CCORE 101', ('China in the World', '世界中的中国'), 4),
  'CCORE201': (
    'CC2 · CCORE 201',
    ('Global Challenges in Science, Technology, and Health', '科学、技术与健康的全球挑战'),
    4
  ),
  'CCORE202': (
    'CC3 · CCORE 202',
    ('Ethics, Citizenship & the Examined Life', '伦理、公民身份与反思的人生'),
    4
  ),
  'PROJECT': ('Project', ('AMCS project studio', 'AMCS 项目工作坊'), 4),
  'MATH105': ('MATH 105', ('Calculus', '微积分'), 4),
  'STAT102': ('STATS 102', ('Introduction to Data Science', '数据科学导论'), 4),
  'STAT101': ('STATS 101', ('Applied Statistical Methods', '应用统计方法'), 4),
  'CHEM110': ('CHEM 110', ('Integrated Science · Chemistry', '综合科学 · 化学'), 4),
  'BIOL110': ('BIOL 110', ('Integrated Science · Biology', '综合科学 · 生物'), 4),
  'ARHU101': (
    'ARHU 101',
    ('Art of Interpretation · Written Texts', '阐释艺术 · 文本'),
    4
  ),
  'ARHU102': (
    'ARHU 102',
    ('Art of Interpretation · Images and Sound', '阐释艺术 · 图像与声音'),
    4
  ),
  'ECON101': ('ECON 101', ('Principles of Economics', '经济学原理'), 4),
  'SOSC101': (
    'SOSC 101',
    ('Foundational Questions in Social Science', '社会科学基础问题'),
    4
  ),
  'ELECTIVE': ('Seminar', ('Open elective seminar', '开放选修研讨课'), 4),
};

String campusCode(GameCatalog catalog, String id) =>
    campusCore[id]?.$1 ??
    catalog.courses[id]?.code ??
    id.replaceFirstMapped(RegExp(r'^([A-Z]+)(?=\d)'), (m) => '${m[1]} ');
int campusCredits(GameCatalog catalog, String id) =>
    amcsCourses[id]?.credits ??
    campusCore[id]?.$3 ??
    catalog.courses[id]!.credits;

int campusSessionLimit(CampusRun run) => run.session == 0 ? 8 : 10;

int campusLoad(GameCatalog catalog, Iterable<String> courses) => courses
    .where((id) => id != 'PE')
    .fold(0, (sum, id) => sum + campusCredits(catalog, id));

CampusOffer campusOffer(CampusRun run) {
  final math = run.track == 'math';
  final (preferred, candidates) = switch (run.session) {
    0 => (const <String>[], ['CS101', 'MATH105', 'STAT102', 'PHYS121']),
    1 => (['CCORE101'], ['MATH105', 'CS101', 'STAT102', 'PHYS121']),
    2 => (['MATH202'], ['MATH201', 'CS201', 'MATH105', 'PHYS121']),
    3 => (['IS205', 'PHYS121'], ['CS201', 'MATH201', 'PHYS121', 'MATH105']),
    4 => (
        ['MATH206'],
        math
            ? ['MATH203', 'MATH303', 'MATH201']
            : ['CS205', 'CS203', 'CS201', 'CS101']
      ),
    5 => (
        ['CCORE201'],
        math
            ? ['MATH303', 'MATH203', 'MATH201']
            : ['CS203', 'CS205', 'CS201', 'CS101']
      ),
    6 => (
        ['MATH302'],
        math
            ? ['MATH307', 'MATH308', 'MATH301']
            : ['CS306', 'CS310', 'CS311', 'CS205', 'CS201']
      ),
    7 => (
        [math ? 'MATH308' : 'CS308'],
        math
            ? ['MATH307', 'MATH401', 'STAT301']
            : ['CS308', 'CS205', 'CS203', 'CS204', 'CS201']
      ),
    8 => (
        ['CCORE202'],
        math
            ? ['MATH401', 'MATH409', 'MATH306']
            : ['CS320', 'CS309', 'CS306', 'MATH301']
      ),
    _ => (
        ['PROJECT'],
        math
            ? ['MATH403', 'MATH405', 'MATH406']
            : ['CS403', 'CS404', 'CS310', 'CS406']
      ),
  };
  const eap = ['EAP101A', 'EAP101B', 'EAP102A', 'EAP102B'];
  final language = eap.where((id) => !campusPassed(run, id)).firstOrNull;
  final core = run.session >= 8
      ? 'CCORE202'
      : run.session >= 4
          ? 'CCORE201'
          : run.session >= 1
              ? 'CCORE101'
              : null;
  const coreOrder = ['CCORE101', 'CCORE201', 'CCORE202'];
  final requiredCore = core == null
      ? null
      : coreOrder
          .take(coreOrder.indexOf(core) + 1)
          .where((id) => !campusPassed(run, id) && campusGates(run, id).isEmpty)
          .firstOrNull;
  final writing = language ??
      ['WOC211', 'WOC201', 'WOC202']
          .where((id) => !campusPassed(run, id))
          .firstOrNull ??
      'WOC';
  final reserved = [
    if (requiredCore != null) requiredCore,
    writing,
    if (run.session == 0) 'WRIT',
  ];
  final fallback = {
    ...preferred,
    ...candidates,
    if (run.year == 2 && campusPassed(run, 'CCORE201')) 'CCORE202',
    'MATH105',
    'CS201',
    'MATH202',
    'MATH201',
    'MATH206',
    'PHYS121',
    'IS205',
    'CS205',
    'CS203',
    'MATH203',
    'CS101',
    'STAT102',
    'STAT301',
    'MATH301',
    'MATH306',
    'CHEM110',
    'BIOL110',
    'STAT101',
    'ARHU101',
    'ARHU102',
    'ECON101',
    'SOSC101',
    'ELECTIVE',
    ...amcsCourses.keys,
  };
  final pool = run.session == 0
      ? {...candidates, 'CHEM110', 'BIOL110', 'ARHU101', ...amcsCourses.keys}
      : {...candidates, ...fallback};
  final options = pool
      .where((id) =>
          !reserved.contains(id) &&
          (!campusPassed(run, id) || id == 'ELECTIVE'))
      .toList();
  final plans = <String, List<String>>{};
  for (final main in options) {
    final roster = [main, ...reserved];
    final open = run.session != 0 && requiredCore == null;
    if (!open) {
      if (campusGates(run, main, reserved).isEmpty) plans[main] = roster;
      continue;
    }
    // A co-requisite can use the second four-credit slot, displacing the
    // suggested companion rather than exceeding the session credit limit.
    for (final companion in fallback) {
      if (companion == main ||
          reserved.contains(companion) ||
          (campusPassed(run, companion) && companion != 'ELECTIVE')) {
        continue;
      }
      final paired = [...roster, companion];
      if (campusGates(run, main, [companion, ...reserved]).isEmpty &&
          campusGates(run, companion, roster).isEmpty) {
        plans[main] = paired;
        break;
      }
    }
  }

  // Session 1 has just one four-credit seat. Other sessions can use a
  // second 4-credit course, with one optional 2-credit section.
  return (
    choices: plans.keys.toList(),
    plans: plans,
    locked: pool
        .where((id) => !campusPassed(run, id) && !plans.containsKey(id))
        .toList(),
    reserved: reserved,
  );
}

const campusSeatSeconds = 9;

bool campusSeatOpen(int index, int beat, {required bool crowded}) {
  if (beat < 0 || beat >= campusSeatSeconds) return false;
  // Popular sections release returned seats twice during the round.
  if (crowded) return beat == 3 || beat == 4 || beat == 7 || beat == 8;
  return (beat + index) % 4 < 3;
}

List<String>? campusSeatPlan(CampusRun run, CampusOffer offer, String main,
    {String? companion}) {
  final base = offer.plans[main];
  if (base == null) return null;
  // Core, writing, language and required co-requisites come with the main
  // section. An optional second four-credit seat has to be won separately.
  final hasPairSlot = base.length == offer.reserved.length + 2;
  if (!hasPairSlot) return companion == null ? base : null;
  final reserved = [main, ...offer.reserved];
  if (companion == null) {
    // The open seminar guarantees a full timetable. Linked co-requisites
    // stay together even when only the main section was requested.
    if (main == 'ELECTIVE' ||
        campusGates(run, main, offer.reserved).isNotEmpty) {
      return base;
    }
    return [...reserved, 'ELECTIVE'];
  }
  if (!offer.choices.contains(companion)) return null;
  final plan = [...reserved, companion];
  if (plan.toSet().length != plan.length ||
      campusGates(run, main, plan.where((id) => id != main).toList())
          .isNotEmpty ||
      campusGates(run, companion, plan.where((id) => id != companion).toList())
          .isNotEmpty) {
    return null;
  }
  return plan;
}

class CampusTask {
  const CampusTask(
      this.id, this.title, this.detail, this.metric, this.ap, this.points,
      {this.from = 0,
      this.until = 8,
      this.course,
      this.contiguous = false,
      this.contactBond,
      this.sceneSource});
  final String id;
  final CampusCopy title;
  final CampusCopy detail;
  final String metric;
  final int ap;
  final int points;
  final int from;
  final int until;
  final String? course;
  final bool contiguous;
  final CampusBond? contactBond;
  final String? sceneSource;
}

class CampusMessage {
  const CampusMessage(this.id, this.title, this.message, this.task,
      {this.relationship});
  final String id;
  final CampusCopy title;
  final CampusCopy message;
  final CampusTask task;
  final CampusRelationshipEpisode? relationship;
}

class CampusPunchline {
  const CampusPunchline(
      this.take, this.pass, this.success, this.decline, this.keepsake,
      {this.slots = 2, this.points = 8});

  final CampusCopy take;
  final CampusCopy pass;
  final CampusCopy success;
  final CampusCopy decline;
  final CampusCopy keepsake;
  final int slots;
  final int points;
}

const campusPunchlines = <String, CampusPunchline>{
  'makeupReview': CampusPunchline(
    ('Use the makeup slot', '去补交作业'),
    ('Keep the current plan', '先忙这周的事'),
    ("The teacher said they got it. The submission I missed last time is finally in.", "老师说收到了，上次漏交的那份总算交上去了。"),
    ("I'm keeping this week on my original schedule. That one assignment from last time is still sitting there unsubmitted.", "这周我还是按原来的安排走，上次那份作业还欠着没交。"),
    ('A submission recovered', '补交回执'),
    slots: 2,
    points: 5,
  ),
  'lessonOffline': CampusPunchline(
    ('Open the cached notes', '打开存好的讲义'),
    ('Start the written part first', '先写不用看视频的题'),
    ("That diagram was in the notes after all. I worked through the exercise from it and saved a copy of that page.", "我要找的那张图，讲义里本来就有。我照着它把题做完了，还把这页单独存了一份。"),
    ("I did the questions I could handle first. The video kept buffering, so I'll watch it once it loads.", "我先把会做的几题写了，视频一直在缓冲，等能看了再接着看。"),
    ('Offline tutorial notes', '离线讲义'),
    slots: 1,
    points: 5,
  ),
  'cloudHold': CampusPunchline(
    ('Run the small test locally', '在自己电脑上跑一次'),
    ('Document the blocker and move on', '记下报错，先忙别的'),
    ("I ran it on my own laptop and caught a column of data being read wrong. No need to burn another cloud slot.", "在自己电脑上跑了一遍，马上发现有一列数据读错了，这下不用再多烧一个云端名额。"),
    ("I screenshotted the error into my notes. I'll keep digging once I can log in.", "我把报错截了图存进笔记，等能登录了再接着查。"),
    ('Local fallback benchmark', '本地测试记录'),
    points: 8,
  ),
  'cultureAfterparty': CampusPunchline(
    ('Join the language café', '过去一起坐会儿'),
    ('Keep tonight free', '今晚先回宿舍'),
    ("The stall crew was still there, and they really did save me snacks. We taught each other tongue-twisters, and I still got mine wrong three times.", "那几个摊位的人还在，零食真给我留了。大家互相教了句绕口令，我念了三遍还是没念对。"),
    ("I replied “next time for sure” and tucked the invitation into my diary before heading back to the dorm to rest.", "我回了句“下回一定”，把请帖夹进日记本里，就先回宿舍歇着了。"),
    ('A seat at the culture table', '咖啡桌上的合照'),
    slots: 1,
    points: 7,
  ),
  'hackSprint': CampusPunchline(
    ('Cut features and ship a real demo', '先演示能用的部分'),
    ('Keep the week for coursework', '回去赶作业'),
    ("The broken page got skipped, and we demoed the rest. One button still actually worked live, and afterward someone asked where our code was.", "那个页面坏了，我们就跳过去，把剩下的功能演示完了。最后就剩一个按钮真能点，下台还有人问代码放哪儿。"),
    ("I snapped a photo of the whiteboard and kept the idea. I'll pick it back up after I turn in my assignment.", "我把白板拍了照，点子先留着，等作业交了再接着做。"),
    ('A prototype that ran live', '现场演示的原型'),
    points: 9,
  ),
  'group': CampusPunchline(
    ('Agree on owners and deadlines', '在群里把分工定下来'),
    ('Finish my own assignment first', '先把自己的作业交了'),
    ("We finally split the work in the group chat. I'm checking the chart, and the other two are each drafting a part, with owners and deadlines decided.", "群里总算分好工了：我负责核对图表，另外两个人分头写初稿，几号交、谁写哪块都定下来了。"),
    ("I hit my own deadline first. When I opened the shared doc, it was still just a heading, so the group still needs to decide who writes the rest.", "我先把自己的作业交了。再打开共享文档，还是只有一个标题，剩下谁来写，得群里再定。"),
    ('A group task checklist', '小组分工表'),
    slots: 1,
    points: 5,
  ),
  'teammate': CampusPunchline(
    ('Review their changes and finish my part', '看看队友改了什么'),
    ('Leave the review until tomorrow', '明天再看'),
    ("I filled in my section using my teammate's comments. This time I didn't have to redo the whole draft.", "我照着队友的批注把自己那段补齐了，这次不用把整份稿子推倒重来。"),
    ("I replied “got it.” I'll finish turning in what I'm on and look at their draft afterward.", "我回了句“收到”，先把手头这份交了，再看他们的稿子。"),
    ('A useful review from a teammate', '队友的批注'),
    slots: 1,
    points: 6,
  ),
  'expo': CampusPunchline(
    ('I help run the club table', '去摊位教一局'),
    ('I keep my afternoon free', '下午先忙自己的事'),
    ("I taught the newcomers their first game. As we packed up, they pulled me into the group chat and said they want another table before break.", "第一局是我教新人的。散场时他们把我拉进群，说放假前还想再约一桌。"),
    ("I told my friends I still can't get away this afternoon and asked them to find someone else to host.", "我跟朋友说下午我还是走不开，请他们再问问别人来主持。"),
    ('Club expo host', '桌游摊合照'),
  ),
  'farewell': CampusPunchline(
    ('I play one last round', '去打最后一局'),
    ('I let the club fill my seat', '让别人先玩'),
    ("I made it to the final round. When it wrapped up, everyone signed the scorecard and I tucked it into my diary.", "我赶上了最后一轮。散场时大家在计分纸上签了名，我把那张纸夹进了日记里。"),
    ("I didn't make it to the last round, but the group chat went wild and someone even posted the final score.", "最后一轮我没赶过去，不过群里热闹得很，连终局比分都有人发出来了。"),
    ('Final game-night scorecard', '最后一局的计分纸'),
  ),
  'shuttle': CampusPunchline(
    ('I catch the last shuttle', '赶末班车去看展览'),
    ('I stay on campus', '留在学校'),
    ("I caught the last shuttle. Back at the dorm I found the ticket stub in my pocket, its edges curled up from my grip.", "赶上了末班车。回宿舍一掏兜，票根已经被我攥得卷了边。"),
    ("I stayed on campus. That evening my friend sent me a photo of the exhibition and pointed out the print we had wanted to see.", "我留在学校。晚上朋友发来一张展厅的照片，还特意标出了我们原本想看的版画。"),
    ('Art exhibition ticket', '美术展票根'),
  ),
  'exhibit': CampusPunchline(
    ('I stop by the student exhibition', '去看朋友的照片'),
    ('I keep my plans', '改天再去'),
    ("My friend pulled up a night shot to show me, saying she shot for several nights straight, waiting for that one window to light up.", "朋友翻出那张夜景给我看。她说连拍了好几晚，就在等窗边那盏灯亮起来。"),
    ("I asked how long the exhibit runs, thinking we'd go together once we're both free.", "我问清楚了展览开到什么时候，想着等我们俩都有空再一块儿去。"),
    ('Student exhibition postcard', '摄影展明信片'),
  ),
  'baseline': CampusPunchline(
    ('I run the baseline before closing', '趁机位空着跑基线'),
    ('I leave the machine for later', '下次再跑'),
    ("It finished. I saved the config and the plot together, so when I change my method later I can compare against this run.", "跑出来了。我把配置和图一起存好，以后改了方法，就拿这份结果当基准对比。"),
    ("I said in the group chat that I wouldn't need the slot today, so the next student in line used it, and I stuck to my original plan.", "我在群里说了今天不用。后面排队的同学接着跑上了，我照原计划走。"),
    ('Baseline plot', '基线结果图'),
  ),
  'seminar': CampusPunchline(
    ('I rehearse my SRS presentation', '参加暑期科研汇报彩排'),
    ('I keep this slot for other work', '这次先不去'),
    ("My teammate raised a hand by page three. Looks like that curve needs one more sentence, so I tidied my slides and kept them for the showcase.", "我讲到第三页，队友就举手了。看来那条曲线我还得再解释一句，我把讲稿收好留着展示用。"),
    ("I skipped rehearsal this time and kept my notes, planning to practice the next time we can find a slot.", "这次排练我没去，讲稿先存好了，等下次约上时间再练。"),
    ('SRS presentation slides', '改过的汇报讲稿'),
  ),
  'diceThesis': CampusPunchline(
    ('I join the emergency game', '去桌游社凑一桌'),
    ('I protect my own deadline', '回去赶作业'),
    ("I rolled a one on the last turn. We checked the scores twice: my teammate had won by a point.", "最后一轮我只掷出一点。我们把计分表又算了一遍，同桌刚好赢我一分。"),
    ("I posted a photo of my half-finished homework, and they replied with a whole row of \"go finish it.\" Later the club even named a house rule after my absence.", "我把还没写完的作业拍了张照发群里，他们回了一整排“快去写”。后来社团还拿我没去的事给一条规则起了名。"),
    ('Emergency board game', '那晚的计分纸'),
  ),
  'posterBlank': CampusPunchline(
    ('I reprint an honest poster', '检查文件，再印一张'),
    ('I finish today’s homework', '先把空白海报撤下来'),
    ("I changed the export settings and finally printed the full chart. Not long after I put the poster up, three students stopped to ask how I made it.", "我调了下导出设置，图总算印全了。贴出去没一会儿，有三个同学停下来，问我这图是怎么做的。"),
    ("I went to take down the poster that printed blank, and found that someone had already come by asking about my artist statement.", "我去把那张空白海报撤下来，结果发现已经有人来问过我的作品说明。"),
    ('One honest chart', '重印的海报'),
    points: 10,
  ),
  'washerUnion': CampusPunchline(
    ('I ping the dorm chat for the owner', '在宿舍群里问一声'),
    ('I switch to another washer', '换台洗衣机'),
    ("I posted the machine number, and before long the owner came down for their laundry and thanked me. The dorm chat finally stopped analysing that sock photo.", "我报了机器编号，没一会儿就有人下来取衣服，还跟我道了谢。群里终于不再研究那张袜子照片了。"),
    ("I switched to the washer next door. Just as my clothes got going, someone in the group chat replied, \"I think those socks are mine.\"", "我换到旁边那台洗衣机。衣服刚洗上，群里才有人说：“那双袜子好像是我的。”"),
    ('Laundry dispute mediator', '洗衣房的群消息'),
    slots: 1,
    points: 5,
  ),
  'gpuAuction': CampusPunchline(
    ('I run one clean benchmark', '排到我就跑这组实验'),
    ('I give up my queue slot', '把位置让给下一位'),
    ("Everything was set up by the time my turn came, and once it finished I passed the GPU to the person behind me.", "轮到我时环境都配好了，跑完一出来我就把卡让给了后面的人"),
    ("I wiped my name off the whiteboard and told the next person my run was done and they could start.", "我把白板上自己的名字擦掉，跟后面的人说我这边跑完了，可以开始了"),
    ('A GPU slot, well spent', '这次实验的日志'),
    points: 10,
  ),
  'dumplingAlibi': CampusPunchline(
    ('I ask the counter for a fresh plate', '拿到窗口换一份'),
    ('I grab hot noodles instead', '换碗热面吃'),
    ("They made me a fresh one at the counter and this time it was properly cooked. I sent my roommate a steaming photo saying we could eat now.", "窗口又给我煮了一份，这回真熟了。我拍了张冒热气的照片发给室友，说可以吃了"),
    ("I just switched to a bowl of noodles. By the time I finished, my roommate was still asking what happened to that plate of dumplings.", "我干脆换了一碗面。吃完回来，室友还在追问那盘饺子后来到底怎么样了"),
    ('Hot lunch at last', '热乎的午饭'),
    slots: 1,
    points: 4,
  ),
  'demoLab': CampusPunchline(
    ('Stay and run the full lab', '留下来跑完实验'),
    ('Go to the exhibition first', '先去美术展'),
    ("I waited for the run to finish and saved the baseline plot. When I picked up my phone, my friend's exhibition photo was already in the chat.", "我等到跑完，把基线图存了下来。再抬头拿手机，朋友的展厅照片已经在聊天框里了"),
    ("I made it to check-in on time. The experiment I didn't run is on my plan for tomorrow.", "检票我赶上了。那组没跑的实验，我写进了明天的安排"),
    ('The last GPU', '基线结果图'),
  ),
};

const campusEventResults = <String, CampusCopy>{
  'peer': ("We read the opening together and marked the sentence that needed an example. My classmate said he was stuck there too and would try explaining it with a different example.", "开头我们一起读完了，有一句没看懂，我圈了出来。同学说他也卡在那儿，打算换个例子讲讲看"),
  'source': ("We talked through lunch for half an hour, and I came back with a full page of notes.", "午饭边吃边聊了半个小时，回来看笔记写满了整整一页"),
  'help': ("I reproduced the error for the TA. We checked from the first line and found the cause in no time.", "我把报错当着助教的面重现了一遍。两人从第一行开始查，没几下就找到了原因"),
  'club': ("Half an hour was just enough, and this time we played the whole song from the first note to the last.", "半小时正好够，这次我们从第一个音到最后一个音完整合了一遍"),
  'data': ("I went through the column names against the spec one by one and found one was actually missing. Good thing I didn't start running it.", "我把列名和说明一条条对过去，发现真的少了一列，还好没急着开跑"),
  'family': ("I sent a photo of my dinner and got one back from home. Turns out we both had tomato and egg stir-fry.", "我把晚饭拍照发过去，家里也回了一张，一看居然都是番茄炒蛋"),
  'fair': ("After hearing about my project, the alum pointed to one slide and said, “Next time, lead with this.”", "校友听完我讲的项目，指着其中一页说：“下次可以先讲这个”"),
  'gcc': ("After the vote in the group chat, we settled on a topic and split the first round of interviews.", "群里投票结束后我们把题目定了，顺便分工，看第一轮谁去问谁"),
  'rain': ("We sat down with tea at a table by the window. Once the rain stopped, neither of us wanted to leave.", "我们找了张靠窗的桌子坐下来喝茶，雨停了以后反而谁都不想走"),
  'lab': ("Before logging off the machine, I copied back the plots and the run configuration.", "退出机位之前，我把生成的图和运行配置都拷了回来"),
  'travel': ("I caught that train, spent the whole afternoon wandering around Kunshan, and still got back in time for dinner.", "我赶上了那班车，在昆山逛了一下午，晚饭前就回来了，没耽误吃。"),
  'mock': ("The first time, time ran out before I got to the results. On the second go, I cut a couple of background lines and finished right at one minute.", "第一次讲的时候，还没说到结果，时间就到了。第二次我少讲了两句背景，一分钟刚好讲完。"),
  'archive': ("I ran it again with the same settings and the two curves matched this time. I wrote the steps down too.", "我按原来的设置又跑了一遍，两条曲线这下对上了，步骤也顺手记了下来。"),
  'cc3': ("Once I argued the other side, I saw that the same example could be told a different way, so I went back and reread the evidence.", "换到另一边去论证，我才发现同一个例子还能那样讲，回头又把证据读了一遍。"),
  'band': ("I had just sat down when the first song started, and my friend spotted me from the stage and waved.", "我刚坐下第一首歌就开始了，朋友在台上看见我，朝我挥了挥手。"),
  'poster': ("I switched the legend to the method names, and the student from the next group could tell the curves apart right away.", "我把图例改成方法名，隔壁组那同学这次一眼就分清了哪条是哪条。"),
  'volunteer': ("In the first round I was still explaining the rules one by one; by the second, the new players were reminding each other whose turn it was.", "第一局我还得挨个给他们讲规则，到第二局，新来的已经会互相提醒该谁动了。"),
  'swim': ("I got a few laps in while the pool was quiet, and I was hungry soon after I got out.", "我趁泳池人少游了几个来回，上来没一会儿就饿了。"),
  'mentor': ("I ran it the way my advisor suggested and sent back the result along with the question I couldn't figure out.", "我照老师说的跑了一次，把结果连同没想通的问题一起发了回去。"),
  'cat': ("The care team said to just let it keep sleeping, so I dragged a chair over and sat down.", "照护组说让它接着睡就好，我就从旁边拖了把椅子过来坐下。"),
  'work': ("Yesterday's backup was still there, so I copied the files back and opened each one: thankfully they all work.", "昨天那份备份还在，我把文件拷回来挨个打开看了一眼，还好都能用。"),
  'music': ("My friend saved me a seat, and the singing started just as I sat down.", "朋友给我留了座，我刚坐下台上就开唱了。"),
  'canteen': ("The counter took one look and made me a fresh serving, so I could finally sit down and eat without worrying.", "窗口那边看了一眼就重新给我做了一份，这回我总算能坐下来安心吃了。"),
  'ac': ("The resident assistant helped me readjust it, and after I sat in my room a bit, the air coming out was finally warm.", "宿管帮我重新调了一下，我回屋坐了会儿，出来的风总算热了。"),
  'innovation': ("My teammate and I read the abstract through from the top, fixed one awkward sentence, and got it in before the deadline.", "我和队友把摘要从头念了一遍，顺手改掉一句拗口的，赶在截止前交了上去。"),
  'boardLost': ("My sticker was still on the bottom of the board at Lost and Found, so it really is mine.", "失物招领板子底下贴着我那张贴纸，这板子确实是我的。"),
  'takeout': ("I sent the restaurant a photo of the empty locker first, and once they said they were on it, I went to the cafeteria for a hot bowl.", "我先拍了张空柜格的照片发给店家，他们回了个“马上处理”，我就去食堂吃了碗热乎的。"),
  'washer': ("I asked in the floor chat who had left their clothes in the washer, and the person upstairs came down and took them out.", "我在楼层群里喊了一句“谁的衣服还在洗衣机里”，楼上同学很快下来把衣服收走了。"),
  'dryer': ("I hung the wet hoodie on the back of a chair, pulled on a dry one and headed to the cafeteria just in time for dinner.", "我拎起卫衣挂到椅背上，换了件干的就往食堂走，正好赶上饭点。"),
  'dinner': ("I shut my laptop. We picked up our usual dishes and carried them over to the table together.", "我把电脑一合，和同学各端了一盘常点的菜，一起走到桌边坐下。"),
  'online': ("We didn't finish another round; we logged out after our last match and told each other we'd play again sometime.", "我们没打完新的一把，做完最后一场操作就退了，互相说“下次再约”。"),
  'desk': ("Today the experiment finally started running, so I saved the log first and then shut down my computer.", "今天那组实验总算跑起来了，我先把日志存好，然后才关电脑。"),
};

const _messageSeeds = <(String, CampusCopy, CampusCopy, String)>[
  (
    'makeupReview',
    ('A makeup slot opened', '补交上周的课程作业'),
    ("The instructor reopened the submission page, so I can still turn in the assignment I missed last time.", "老师把提交入口重新打开了，上次没交上的作业现在还能补。"),
    'academic'
  ),
  (
    'lessonOffline',
    ('The tutorial froze at 99%', '课程教程下载中断'),
    ("The first few chapters load fine, but the one my assignment needs keeps spinning.", "前面几节都好好的，就卡在作业要用的那一节，一直在转圈。"),
    'academic'
  ),
  (
    'cloudHold',
    ('The cloud lab wants another sign-in', '云实验室要重新登录'),
    ("My job finally got to the front of the queue, and then the screen popped up asking me to verify my login.", "我的任务好不容易排到了第一个，结果屏幕上突然跳出要登录验证。"),
    'research'
  ),
  (
    'cultureAfterparty',
    ('The culture stall saved me a seat', '文化展收摊后的聚餐'),
    ("A classmate from the stall messaged: \"We're at the language café table now and saved you some food, want to come?\"", "一起摆摊的同学发消息问我：“我们收拾完来语言咖啡桌了，给你留了点吃的，过来不？”"),
    'life'
  ),
  (
    'hackSprint',
    ('The prototype broke before the pitch', 'HackDKU 项目演示前的故障'),
    ("One more team and it's our turn, but one page just won't open. My teammate asked, \"Want to demo the other two features first?\"", "再过一组就到我们，可有个页面怎么也打不开。队友说：“先把另外两个功能演示了吧？”"),
    'research'
  ),
  (
    'peer',
    ('EAP peer review moved up', '学术英语写作课的同伴互评提前了'),
    ("My classmate sent over their draft and asked, \"Do you have time tonight to look at my opening?\"", "同学把草稿发了过来，还问我：“你今晚有空帮我看下开头吗？”"),
    'life'
  ),
  (
    'expo',
    ('One last club table', '桌游社招募摊位志愿者'),
    ("A friend from the board game club asked if I could come lead a game, since a table full of beginners had just sat down.", "桌游社的朋友来问我，第一桌坐了几个新手，能不能过去带一局。"),
    'life'
  ),
  (
    'source',
    ('GChina interview window', '午饭后的校园访谈'),
    ("My GChina interview is scheduled for after lunch, and they're asking if I'll be there so they can save the slot.", "GChina 的访谈排在午饭后，对方来问我到底去不去，好把时间留出来。"),
    'research'
  ),
  (
    'shuttle',
    ('Last shuttle to the art exhibition', '去美术馆的末班车'),
    ("A classmate is waiting at the shuttle stop. The last bus that gets us to the exhibition before closing leaves in five minutes.", "朋友在校门口等我。要在展览闭馆前赶到，只能坐五分钟后这班车。"),
    'life'
  ),
  (
    'help',
    ('TA office hours still open', '助教还在办公室'),
    ("I couldn't figure out the error after staring at it for ages. The TA said he's still in the lab and told me to bring my laptop and the shortest code that reproduces the bug.", "那个报错我盯了半天没有头绪。助教说他还待在实验室，叫我带上电脑和那段能复现问题的最短代码去找他。"),
    'research'
  ),
  (
    'club',
    ('Rehearsal room opened up', '排练室有人退订了'),
    ("The booking notice says the rehearsal room is free for half an hour. Could we run through that song one more time?", "预约系统刚提示排练室空出半小时，够我们把那首歌再合一遍吗？"),
    'life'
  ),
  (
    'data',
    ('My dataset finally arrived', '研究数据下载完毕'),
    ("It finally finished downloading after a whole afternoon. Let me open it and check each column against the guide.", "等了一下午总算下完了，我先打开看看，每一列跟说明里写的是不是一样。"),
    'research'
  ),
  (
    'family',
    ('Dinner check-in from home', '家里问我吃饭了没'),
    ("My family chat asked, “What’s for dinner tonight? Send us a picture.”", "家里群里问：“今晚吃啥呀？拍张照片给我们瞧瞧。”"),
    'life'
  ),
  (
    'fair',
    ('Career fair slot opened', '去招聘会见见校友'),
    ("I’ve got my own project ready, and an alum will be at the career fair after lunch. I want to bring it over and ask for his thoughts.", "我自己的项目正好做完了，午饭后有个校友在招聘会，我想拿过去请他看看。"),
    'life'
  ),
  (
    'baseline',
    ('A lab machine just freed up', '实验室有空机位了'),
    ("Someone in the group said a machine is free. If I start now, I should get baseline results before closing.", "群里说机器空出来了，现在开跑，赶在关门前应该能拿到基线结果。"),
    'research'
  ),
  (
    'gcc',
    ('GCC group topic vote', '小组讨论本次报告的选题'),
    ("Half the group wants to work on campus energy, the other half on food waste, and everyone’s waiting on my vote to settle on a direction.", "组里一半人想做校园能耗，一半人想做食物浪费，大家都在等我把票投出来定方向。"),
    'research'
  ),
  (
    'rain',
    ('Rain changed my afternoon', '下雨了，飞盘打不成了'),
    ("Everything’s wet out there, so no frisbee today. Someone said, “We’re all here anyway, how about tea inside?”", "地上全是水，飞盘是打不成了。有人喊：“都出来了，要不进去喝杯茶？”"),
    'life'
  ),
  (
    'lab',
    ('My lab script finished', '实验跑完了'),
    ("The script finished. Before my slot gets taken back, I need to save both the plot and the log.", "脚本跑完了，趁机位还没收，我得把图和日志一起存下来。"),
    'research'
  ),
  (
    'travel',
    ('Kunshan afternoon train', '下午去昆山逛逛'),
    ("The next bus isn’t here yet. If I head out now, I can walk around town and still be back before dinner.", "下一班车还得等会儿，现在出门逛一圈，晚饭前能回来。"),
    'life'
  ),
  (
    'mock',
    ('Pop-up mock interview', '参加模拟面试'),
    ("A senior said there’s still a spot open. I want to give it a try and pitch my project in one minute.", "学长说还空着一个位置，让我试着用一分钟讲讲自己做的东西。"),
    'life'
  ),
  (
    'archive',
    ('Reproduce my own plot', '核对上次实验的结果'),
    ("Going through my notes, I realized I forgot how I generated this figure. Good thing the original config is still there.", "整理笔记才发现图是怎么跑出来的我给忘了，好在原来的配置还留着。"),
    'research'
  ),
  (
    'cc3',
    ('CC3 debate side swap', '伦理与公民身份课的换位辩论'),
    ("The instructor had the two groups swap sides. The piece we used to counter them now needs to be argued from the other angle.", "老师让两组换边，刚才我们拿来反驳的那段内容，现在得换个角度讲。"),
    'research'
  ),
  (
    'band',
    ('Friends on stage tonight', '朋友的校园演出'),
    ("A friend sent me the seat number: “I held the aisle seat for you, just come before it starts.”", "朋友发来座位号：“过道边那个我替你留着，开场前来就行。”"),
    'life'
  ),
  (
    'poster',
    ('One-page poster fix', '海报上的图看不明白'),
    ("A student from the next group stared at it for ages, pointed at the two lines and asked, “Which one’s yours?” I need to redo the legend so anyone can read it.", "隔壁组的同学盯了半天，指着两条线问：“哪条是你的？”图例得改到外行也能看懂。"),
    'research'
  ),
  (
    'farewell',
    ('Last board game night', '放假前的最后一场桌游'),
    ("Someone in the board game chat asked, “Can we squeeze in one more round before the break? We’re one short.”", "桌游群里有人问：“放假前还能再开一局吗？就差一个人。”"),
    'life'
  ),
  (
    'volunteer',
    ('Expo volunteer ping', '在社团招新会上教新生玩桌游'),
    ("The club fair needs someone to teach the rules this afternoon, and a friend asked if I can cover the first table.", "社团展下午缺个教规则的人，朋友问我能不能去带第一桌。"),
    'life'
  ),
  (
    'swim',
    ('Pool lane wide open', '晚饭前去游泳'),
    ("Pool's pretty empty right now. My swimsuit's in the dorm, so dinner first and a quick swim after still seems doable.", "泳池这会儿人不多，我泳衣在宿舍，先吃个饭再去好像也来得及"),
    'life'
  ),
  (
    'seminar',
    ('SRS research rehearsal', '暑期科研项目汇报彩排'),
    ("A teammate I met at Summer SRS asked me to rehearse together and throw each other some questions the audience might ask.", "暑期科研项目里认识的队友喊我一起彩排，说还可以互相模拟几个台下可能问的问题"),
    'research'
  ),
  (
    'mentor',
    ('Mentor feedback arrived', '导师回邮件了'),
    ("My mentor left a note on my outline: “Why not run one small test in that direction first?”", "邮箱里导师在提纲旁边写了：“这个方向可以先跑个小实验看看？”"),
    'research'
  ),
  (
    'cat',
    ('Campus cat diplomacy', '我的椅子上睡了只猫'),
    ("Came back to find a cat asleep on my chair. The care team’s note taped nearby says not to feed it myself.", "回宿舍发现猫已经趴在我椅子上睡了，旁边贴着照护组的提醒：别自己喂它"),
    'life'
  ),
  (
    'work',
    ('My /work directory looks empty', '核对实验室工作目录里的文件'),
    ("Logged into the mock cluster and yesterday's files are gone from /work. Do I check the backup first, or just finish my homework?", "登上模拟集群，/work 里昨天的文件全没了。我先去看看备份，还是先把作业写完？"),
    'research'
  ),
  (
    'music',
    ('Music Night + starts in 10', 'Music Night + 快开场了'),
    ("A friend says she’s holding me a seat near the front, and the show starts in ten minutes.", "朋友说前排帮我留了个座，离演出开场就剩十分钟了"),
    'life'
  ),
  (
    'canteen',
    ('Lunch, interrupted', '这份午饭好像没熟'),
    ("That bite tasted undercooked, so I'm taking the plate back to the counter to ask if I can swap it.", "咬了一口感觉没熟，我端着盘子想回窗口问问能不能换一份"),
    'life'
  ),
  (
    'ac',
    ('The thermostat disagrees with winter', '宿舍空调怎么在制冷？'),
    ("It's freezing outside and the AC is still blowing cold air. I checked the remote again—yep, it's on the snowflake.", "外面冷得要命，出风口还在放冷风，我又看了眼遥控器，上面真是雪花标志"),
    'life'
  ),
  (
    'exhibit',
    ('A friend’s photography show', '去看朋友的摄影展'),
    ("My friend has photos up in the Academic Building. She says she'll be there this afternoon and wants to show me her favorite one in person.", "朋友的照片挂进了学术楼展厅，她说下午会在那儿，想当面给我看她最喜欢的那张"),
    'life'
  ),
  (
    'innovation',
    ('Innovation proposal due tonight', '学生创新项目今晚截止申报'),
    ("Topic's settled, abstract's still half a page short. My teammate texts: “Want to finish it tonight and submit?”", "题目定了，摘要还差半页。队友发消息：“今晚一起把它写完交了？”"),
    'research'
  ),
  (
    'teammate',
    ('Someone actually read the doc', '队友把图改好了'),
    ("Opened the shared doc and someone left a note saying the chart that didn’t match yesterday is fixed, with the calculation written beside it.", "打开共享文档，有编辑备注说昨天对不上的图表已经修好了，旁边还写了怎么算的"),
    'academic'
  ),
  (
    'group',
    ('The 2 a.m. group doc ping', '凌晨两点的小组消息'),
    ("Teammate says “almost done.” I opened the doc and yesterday's heading is bold now.", "队友说“快写完了”，我点开共享文档，发现昨天那行标题今天加粗了"),
    'academic'
  ),
  (
    'boardLost',
    ('My skateboard went missing', '门口的滑板不见了'),
    ("I left my board on the rack by the door and it's gone after class. Should I swing by Lost & Found first?", "我把滑板停在门口架子上，上完课回来没见了，要先去失物招领问问吗？"),
    'life'
  ),
  (
    'takeout',
    ('My locker was empty', '外卖柜开了，面呢'),
    ("I entered the pickup code. The locker door opened, but the compartment was empty.", "我输完取餐码，柜门开了。里面空空的，我又低头对了一遍柜号"),
    'life'
  ),
  (
    'washer',
    ('Laundry queue drama', '洗衣机里还有衣服'),
    ("Only after paying did I notice the machine still has someone else's wet clothes inside.", "扫完码才发现筒里还有别人没拿走的湿衣服，钱已经扣了"),
    'life'
  ),
  (
    'dryer',
    ('My hoodie is still damp', '卫衣还是湿的'),
    ("Two dry cycles later the sleeve still squeezes out water, and my friend's already asking when we're heading out to eat.", "烘了两轮，袖子一捏还是湿的。朋友已经在问几点去吃饭了"),
    'life'
  ),
  (
    'dinner',
    ('Dinner table for four', '晚饭给我留了位'),
    ("Someone posted a photo of a table in the group chat: 'Saved you a seat. Where are you?'", "群里甩来一张桌子照片：‘我给你占了个座，人到哪儿了？’"),
    'life'
  ),
  (
    'online',
    ('One quick online round', '室友约我一起玩一局游戏'),
    ("A friend sent a party invite and says we disband after one game. I checked the time. Starting now, I can make it", "朋友甩来组队邀请，说打完这把就解散。我瞄了眼手表，现在开还赶得上"),
    'life'
  ),
  (
    'desk',
    ('Run the next experiment', '坐下来跑一组实验'),
    ("The discussion next to me finally wrapped up. I have no class after this, so I'd like to finish today's batch of experiments", "旁边那桌的讨论终于散了。正好下一节没课，我想把今天那组实验跑完"),
    'research'
  ),
  (
    'diceThesis',
    ('The board game club needs one more player', '桌游社临时招募一名玩家'),
    ("The guy who said he'd run the campaign went off to revise his thesis, and the group chat went quiet. I checked my homework: one page to go", "约好来跑团的哥们说要去改论文了，群里喊半天没人应。我翻了翻自己的作业，还剩最后一页"),
    'life'
  ),
  (
    'posterBlank',
    ('Only the QR code printed', '海报只印出了二维码'),
    ("The printer spat out a poster-sized sheet with one QR code in the middle. I scanned it and got today's cafeteria menu", "打印机轰地吐出好大一张纸，上头就中间一个码。我拿手机一扫，跳出来的是今天的食堂菜单"),
    'research'
  ),
  (
    'washerUnion',
    ('The washer took my money again', '钱扣了，洗衣机没动'),
    ("I stood in front of the washer for ages. It took my money, the door won't open, the drum won't spin, and somebody's wet socks are still inside", "我在洗衣机前杵了半天。钱扣了，门死活不开，滚筒一动不动，里头还塞着谁的一双湿袜子"),
    'life'
  ),
  (
    'gpuAuction',
    ('The last working GPU has a waitlist', '排队等实验室的显卡'),
    ("The person ahead of me is saving their logs. I check my configuration so everything is ready for my turn.", "前一个人还在收日志。我先把这次要用的配置核对一遍，等他退出就能跑"),
    'research'
  ),
  (
    'dumplingAlibi',
    ('My dumplings are still raw', '这盘饺子好像没熟'),
    ("I picked up a dumpling, broke it open, and the middle was still raw. I didn't say anything, just sent a photo to my roommate. The reply: 'Take it back to the window and ask'", "我夹起一个饺子，掰开一看里面还是生的。我没说话，直接把照片发给了室友。室友说：‘先端回窗口问问吧’"),
    'life'
  ),
];

const _demoMessage = CampusMessage(
    'demoLab',
    ('Lab time or the art exhibition', '实验室机位和展览开放时间撞了'),
    (
      'My last CS 306 test is running. The lab has a GPU free, and my friend at the exhibition just texted a photo of the ticket queue.',
      'CS 306 还剩最后一个测试。实验室说显卡空了。朋友也从美术展门口发来了检票队伍的照片。'
    ),
    CampusTask('demoLab', ('Lab', '跑实验'),
        ('Save a baseline plot.', '留下一张 baseline 图'), 'research', 2, 10,
        from: 3, until: 6));

// A run keeps its encounter so a reload or the diary shows the same scene.
const _firstMeetingScenes = [
  'guestLecture',
  'teachBack',
  'fair',
  'hackTeam',
  'social',
  'cultureBooth',
  'studyBuddy',
  'majorMixer'
];
const _firstMeetings = <(CampusCopy, CampusCopy, CampusCopy)>[
  (
    ('After class', '下课以后'),
    ("{name} stopped me in the hallway, flipped to the last page of their notes: 'How did the professor get this step? I'm stuck here'", "走廊里{name}拦住我，把笔记翻到最后一页：‘老师这一步到底怎么推出来的？我卡这儿了’"),
    ('Compare notes', '一起看看笔记')
  ),
  (
    ('At the whiteboard', '教室后面的白板'),
    ("The room had mostly emptied out, but {name} was still at the whiteboard drawing. When I walked over, they handed me the marker: 'That counterexample you mentioned, can you draw it?'", "人都走得差不多了，{name}还杵在白板前画图。看我进来，把笔往我手里一塞：‘你刚说那个反例，画出来给我看看？’"),
    ('Finish the diagram', '接过笔画给对方看')
  ),
  (
    ('At the project fair', '学生创新项目招募摊位'),
    ("At the project table, {name} slid a sketch over to me: 'If you joined, which part would you want to build first?'", "项目展示那边，{name}把草图推到我面前：‘要是你来做，最想先动手搭哪块？’"),
    ('Sketch an idea', '坐下聊聊想法')
  ),
  (
    ('The makerspace demo', '学生创新项目演示前'),
    ("Time for my demo, and a sensor dropped and the wire came loose. {name} held the board down: 'You reconnect it, I've got it'", "轮到我演示，传感器往下一掉，线松了。{name}一把按住板子：‘你来接，我托着’"),
    ('Fix the demo together', '一起把线接好')
  ),
  (
    ('Club night', '社团桌游夜'),
    ("One chair was left open at the tabletop table. {name} scooted theirs over: 'Sit here. First time? I'll explain the dice as we go'", "跑团桌边剩一个空座，{name}挪了挪椅子：‘坐这儿吧。第一次来？我边玩边跟你说怎么扔骰子’"),
    ('Pull up a chair', '坐下来玩一局')
  ),
  (
    ('Packing up the club booth', '社团收摊时'),
    ("A gust flipped up the banner. {name} grabbed one end and shouted: 'My end's about to fly off, come hold it!'", "一阵风把横幅掀了起来，{name}死死拽住一头，喊我：‘那头快掉了，过来帮我摁一下！’"),
    ('Pack up together', '过去搭把手')
  ),
  (
    ('The group assignment', '图书馆的小组讨论'),
    ("In the library study room, {name} frowned at two slides: 'These numbers don't match. Let's pull up the original data'", "在图书馆研讨室里，{name}盯着两页幻灯片皱眉：‘这俩数对不上啊。走，把原始表调出来看看’"),
    ('Check the figures', '一起核对数字')
  ),
  (
    ('One last rehearsal', '小组汇报彩排'),
    ("Every time we swapped speakers in rehearsal, we stumbled. After it ended, {name} caught me: 'Before you go, want to run that handoff a few more times together?'", "我们排练时每次交接都会卡壳。散场后{name}拉住我：‘先别走，咱俩把那一句话的连接再练几遍？’"),
    ('Practise the handoff', '留下来再练一遍')
  ),
];

const _relationshipStories = <String,
    (CampusBond, CampusCopy, CampusCopy, CampusCopy, CampusCopy, bool)>{
  'friendTea': (
    CampusBond.friendship,
    ('Tea after class', '下课去喝茶'),
    ("{name} is waiting outside the classroom and asks: “Do you have another class? If not, want to grab tea?”", "{name}站在教室门口，看到我就问：“下节还上不上？有空的话，一起去喝杯茶？”"),
    ('Get tea and catch up', '一起去喝茶'),
    ("It was supposed to be one cup, but we went from course selection to changing majors, and by the time I checked my phone it was almost dinner.", "本来就说喝一杯，结果从选课聊到转专业，等我看手机时，天都快黑了，晚饭时间也到了"),
    false
  ),
  'profCoffee': (
    CampusBond.mentor,
    ('Office hours over coffee', '和教授喝杯咖啡'),
    ("Over coffee I mentioned I lost the lab's USB drive. {name} drew two paths on a napkin and asked: “Go around on the left, or head right?”", "喝咖啡时，我随口说实验室的 U 盘找不着了。{name}抽了张餐巾纸，画了两条岔路：“你从左边绕，还是从右边走？”"),
    ('Try the napkin maze', '拿着图去找 U 盘'),
    ("The drive was right where the picture led. Afterwards my friend pointed at the crumpled napkin and said: “This is that thing from class, checking one point after another.” We stayed on to talk graph search.", "U 盘就在画的那条路上。回来以后，朋友指着褶皱的餐巾纸说：“你看，这就像我们课上讲的那个，一格一格地搜。”我们顺势又聊了会儿图搜索"),
    false
  ),
  'lakePicnic': (
    CampusBond.friendship,
    ('Picnic by the lake', '去湖边野餐'),
    ("{name} spread out the picnic blanket, then smacked their forehead: “The snacks! Did I leave them on that bench across the garden?”", "{name}把野餐毯一铺，拍了下脑门：“糟了，零食！刚才是不是搁在花园那头长椅上了？”"),
    ('Go find the picnic snacks', '一起回去拿零食'),
    ("We carried the snacks back, sat by the lake eating and talking, and only looked up when it got dark.", "两个人拎着零食跑回来，坐湖边边吃边聊，抬头才发现天已经暗了"),
    false
  ),
  'arcadeDate': (
    CampusBond.romance,
    ('An arcade date', '一起打街机'),
    ("{name} opened their hand to show one last arcade token: “We're so close to the record. Want to take a turn?”", "{name}摊开手，掌心里躺着最后一枚游戏币：“就差一点破纪录，你要不要试试？”"),
    ('Share the last token', '一起再打一局'),
    ("We actually made it onto the board, with both our initials on the screen.", "真上榜了！我们俩的名字缩写一起留在了屏幕上"),
    true
  ),
  'profLunch': (
    CampusBond.mentor,
    ('Lunch with the professor', '和教授拼桌吃饭'),
    ("{name} sat down across from me with a tray: “Hey, if you had the whole afternoon free today, which idea would you try first?”", "{name}端着餐盘在我对面坐下：“对了，要是今天下午整个都空着，你最想先试哪个想法？”"),
    ('Draw an experiment on a napkin', '边吃边聊实验'),
    ("We talked until both trays were empty, then flipped the napkin over, wrote down the first experiment we wanted to run, and set a time to meet again.", "聊到餐盘都空了，我们翻过餐巾纸，在背面写下第一组想跑的实验，也约好下次什么时候碰头"),
    true
  ),
  'friendProject': (
    CampusBond.friendship,
    ('A weekend side project', '周末一起做个小项目'),
    ("{name} messaged: “Want to try that project together this weekend? Let's build the feature you want most first.”", "{name}发来消息：“周末一起试试那个项目？先把最想要的那个功能做出来”"),
    ('Make a first draft together', '一起做第一版'),
    ("The first version finally opened. We tested it, jotted down issues, and picked the two things we most wanted to fix.", "第一版终于能点开了。我们一边试一边记问题，最后挑出两处最想改的地方"),
    true
  ),
  'clubWelcome': (
    CampusBond.club,
    ('Try a club session', '去社团玩一晚'),
    ("{name} asked: “Are you free tonight? Our club has an event, come over and I'll introduce you to a few people.”", "{name}问我：“今晚有空吗？我们社团有活动，你过来吧，我给你介绍几个人”"),
    ('Go to the welcome session', '去参加迎新'),
    ("When I came in I only knew the person who opened the door for me; by the time we were stacking chairs, I was trading jokes with everyone.", "刚进门时我只认识帮我开门的那个人，等到收椅子的时候，已经能跟他们互相吐槽了"),
    false
  ),
  'clubShowcase': (
    CampusBond.club,
    ('Help with the showcase', '帮忙准备社团展示'),
    ("{name} sent me the showcase schedule: “I'd like you to lead one part in the middle. You explained it clearly to the newcomers last time. Sound good?”", "{name}把展示流程发给我：“中间有一段想让你来主讲，你上次给新人讲得挺清楚的，行吗？”"),
    ('Take a showcase shift', '接下这段展示'),
    ("I was shaking a bit at first, but when someone in the audience responded, I relaxed and the rest went smoothly. Afterwards my friend and I put the chairs and tables away.", "上台时我还有点发抖，后来台下有人接了句我的话，我一下就放松了，越讲越顺。散场后和朋友一起把桌椅收好"),
    true
  ),
  'dateInvite': (
    CampusBond.romance,
    ('Coffee for two', '单独去喝杯咖啡'),
    ("{name} texts: “Coffee after class Friday? Just us two.”", "{name}发来消息：“周五下课喝杯咖啡吗？就我们俩”"),
    ('Accept the coffee invitation', '约好下课见'),
    ("Neither of us wanted to leave after finishing our coffee. On the way back, we were already talking about where to go next time.", "喝完谁也没急着走。回去的路上，我们已经在商量下次去哪儿了"),
    false
  ),
  'dateMeet': (
    CampusBond.romance,
    ('How we met', '第一次碰面'),
    ("I ran into my friend on campus.", "我们在学校碰见了"),
    ('Say hello', '打个招呼'),
    ("Before we left, we added each other on WeChat and said we'd talk when we both had time.", "走之前我们加了微信，约好有空再聊"),
    false
  ),
  'dateTogether': (
    CampusBond.romance,
    ('Shall we make it official?', '我们要不要在一起？'),
    ("Just before we reached the dorm, {name} stopped: “I really like you. How about you?”", "快走到宿舍时，{name}停了下来：“我挺喜欢你的。你呢？”"),
    ('I would like that too', '说我也喜欢你'),
    ("I told my friend I feel the same. I'd barely walked away from the building when a text came in: “Dinner this weekend, then?”", "我说我也喜欢。到楼下刚分开，手机上就来了句：“那周末一起吃饭？”"),
    true
  ),
  'dateWalk': (
    CampusBond.romance,
    ('A second outing', '周末再见一面'),
    ("{name} asked: “Want to go for a walk this weekend? I'd like to hear more about what you told me last time.”", "{name}问我：“周末要出去走走吗？上次你说的那件事我还想听”"),
    ('Make time for the walk', '一起去散步'),
    ("We did a lap around the lake, and I finished the story I hadn't gotten through last time. my friend actually remembered everyone's name in it.", "我们沿湖走了一圈。我把上次没讲完的事讲完，对方居然还记得里面每个人的名字"),
    true
  ),
};

CampusRelationshipEpisode? _relationshipEpisode(CampusRun run, String id,
    {RelationshipCopy? savedContact}) {
  if (run.pendingRelationship?.id == id) return run.pendingRelationship;
  if (run.facultyRequest?.id == id) return run.facultyRequest;
  final story = _relationshipStories[id];
  final custom = id == 'facultyCustom:${run.relationships.facultyRevision}'
      ? run.relationships.facultyCustom
      : id == 'relationCustom:${run.relationships.customRevision}'
          ? run.relationships.custom
          : null;
  if (story == null && custom != null) {
    return CampusRelationshipEpisode(
        id: id,
        bond: custom.bond,
        contact: custom.bond == CampusBond.mentor ? run.visitingProfessor : run.contact(custom.bond),
        title: (custom.title, custom.title),
        message: (custom.message, custom.message),
        action: (custom.action, custom.action),
        success: ('I followed through on “${custom.title}”.', '我们按约定见了面'),
        affinity: custom.affinity);
  }
  if (story == null) return null;
  final (bond, defaultTitle, defaultMessage, defaultAction, success, _) = story;
  final (title, message, action) = id == 'dateMeet'
      ? _firstMeetings[run.seed % _firstMeetings.length]
      : switch ((id, (run.seed ~/ 8) % 2)) {
          ('dateInvite', 1) => (
              ('Coffee by the library', '图书馆外的咖啡车'),
              ("By the coffee cart outside the library, {name} waved me over: “Just got to the front — what are you having?”", "{name}从图书馆门口的咖啡车旁招手：“我刚排到，你喝什么？”"),
              defaultAction
            ),
          ('dateWalk', 1) => (
              ('The long way by the lake', '沿湖绕一圈'),
              ("Once our coffee was gone, {name} said: “The sunset's really pretty today. Want to take the lakeside path back?”", "喝完咖啡，{name}问：“今天晚霞挺好看的，要不沿湖走回去？”"),
              defaultAction
            ),
          ('dateTogether', 1) => (
              ('Before we go upstairs', '宿舍楼下的那句话'),
              ("Near the dorm entrance, {name} stopped and asked: “So when I introduce you from now on, can I call you my partner?”", "快到宿舍门口，{name}停下来问：“那以后介绍你的时候，我可以说你是我对象吗？”"),
              defaultAction
            ),
          _ => (defaultTitle, defaultMessage, defaultAction),
        };
  final contact = savedContact ?? (bond == CampusBond.mentor ? run.visitingProfessor : run.contact(bond));
  return CampusRelationshipEpisode(
      id: id,
      bond: bond,
      contact: contact,
      title: title,
      message: (
        message.$1.replaceAll('{name}', contact.$1),
        message.$2.replaceAll('{name}', contact.$2)
      ),
      action: action,
      success: success,
      affinity: 2);
}

Iterable<CampusRelationshipEpisode> campusSharedEpisodes(
    CampusRun run, CampusBond bond) sync* {
  for (final memory in run.memories.reversed) {
    if (!memory.startsWith('met:')) continue;
    final id = memory.substring(4);
    if (id == 'studyBuddy' && bond == CampusBond.friendship) {
      final task = campusRouteTasks[id]!;
      yield CampusRelationshipEpisode(
          id: id,
          bond: bond,
          contact: run.contact(bond),
          title: task.title,
          action: task.title,
          message: task.detail,
          success: task.detail,
          affinity: 0);
      continue;
    }
    final episode = run.completedCustomInvites[id] ??
        _relationshipEpisode(run, id,
            savedContact: run.professorEncounters['legacy/$id']);
    if (episode != null && episode.bond == bond) yield episode;
  }
}

const campusDateSteps = <String, CampusCopy>{
  'dateMeet': ('Meet on campus', '在校园里认识对方'),
  'dateInvite': ('Have coffee together', '第一次单独喝咖啡'),
  'dateWalk': ('Go for a second date', '再约一次校园散步'),
  'dateTogether': ('Agree to be a couple', '告诉对方，我也愿意交往'),
};

String? _nextDate(CampusRun run) {
  if (run.round < 3 ||
      run.round.isEven ||
      !run.relationships.enabled.contains(CampusBond.romance)) {
    return null;
  }
  for (final id in campusDateSteps.keys) {
    if (run.memories.contains('met:$id')) continue;
    final recent = run.memories.any((m) =>
        m.startsWith('inviteLater:$id:') &&
        run.round - (int.tryParse(m.split(':').last) ?? run.round) < 4);
    return recent ? null : id;
  }
  return null;
}

Iterable<CampusRelationshipEpisode> campusFacultyVisits(CampusRun run) sync* {
  if (run.demo || !run.relationships.enabled.contains(CampusBond.mentor)) {
    return;
  }
  final options = [
    'profCoffee',
    if (run.professorEncounters.isNotEmpty || run.courses.isNotEmpty)
      'profLunch',
    if (run.relationships.facultyCustom != null)
      'facultyCustom:${run.relationships.facultyRevision}'
  ];
  for (final id in options) {
    if (!run.memories.contains('met:$id')) yield _relationshipEpisode(run, id)!;
  }
}

String? _upcomingRelationship(CampusRun run) {
  if (run.round < 3 || run.round.isEven) return null;
  final facultyId = 'facultyCustom:${run.relationships.facultyRevision}';
  if (run.relationships.enabled.contains(CampusBond.mentor) &&
      run.relationships.facultyCustom != null &&
      !run.memories.contains('event:$facultyId')) {
    return facultyId;
  }
  final custom = run.relationships.custom;
  final customId = 'relationCustom:${run.relationships.customRevision}';
  if (custom != null &&
      run.relationships.enabled.contains(custom.bond) &&
      !run.memories.contains('event:$customId')) {
    return customId;
  }
  if (run.round == 5 &&
      run.relationships.enabled.contains(CampusBond.friendship) &&
      run.relationships.points(CampusBond.friendship) >= 2 &&
      !run.memories.contains('event:friendProject')) {
    return 'friendProject';
  }
  final entries = _relationshipStories.entries.toList();
  final offset =
      run.round == 3 ? 0 : (run.seed + run.round * 3) % entries.length;
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[(offset + i) % entries.length];
    final (bond, _, _, _, _, followUp) = entry.value;
    if (campusDateSteps.containsKey(entry.key) && entry.key != _nextDate(run)) {
      continue;
    }
    if (!run.relationships.enabled.contains(bond) ||
        (run.memories.contains('event:${entry.key}') &&
            !run.memories.any((m) =>
                m.startsWith('inviteLater:${entry.key}:') &&
                run.round - (int.tryParse(m.split(':').last) ?? run.round) >=
                    4)) ||
        run.memories.contains('met:${entry.key}') ||
        (bond == CampusBond.romance && run.round < 7) ||
        (followUp && run.relationships.points(bond) < 2)) {
      continue;
    }
    return entry.key;
  }
  return null;
}

bool campusRelationshipFollowUp(String id) =>
    _relationshipStories[id]?.$6 ?? false;

final campusEventTitles = Map<String, CampusCopy>.unmodifiable({
  _demoMessage.id: _demoMessage.title,
  for (final (id, title, _, _) in _messageSeeds) id: title,
  for (final entry in _relationshipStories.entries) entry.key: entry.value.$2,
});

CampusCopy campusEventTitle(String id) => campusEventTitles[id]!;

String? _lastEventMetric(CampusRun run) {
  for (var i = run.memories.length - 1; i >= 0; i--) {
    final memory = run.memories[i];
    if (memory.startsWith('event:')) {
      final id = memory.substring(6);
      if (_relationshipStories.containsKey(id) ||
          id.startsWith('relationCustom:')) {
        return 'life';
      }
      final match = _messageSeeds.where((seed) => seed.$1 == id).firstOrNull;
      if (match != null) return match.$4;
    }
  }
  return null;
}

CampusMessage campusMessage(CampusRun run) {
  if (run.demo) return _demoMessage;
  final srsFollowup = run.memories.contains('summerSrs') &&
      run.session >= 4 &&
      !run.memories.contains('event:seminar');
  final clubFollowup = run.memories.contains('keepsake:expo') &&
      !run.memories.contains('event:farewell');
  final lowStudy = run.study < 55 && !run.memories.contains('event:peer');
  final lowSanity =
      run.sanity <= run.lowSanity && !run.memories.contains('event:family');
  final researchOpportunity =
      run.research >= 8 && !run.memories.contains('event:baseline');
  final lifeOpportunity =
      run.life >= 16 && !run.memories.contains('event:expo');
  final cultureFollowUp = run.memories.contains('keepsake:cultureBooth') &&
      !run.memories.contains('event:cultureAfterparty');
  final tutorial = run.round >= 6 &&
      !run.memories.contains('event:lessonOffline') &&
      run.schedule.any((slot) => slot.startsWith('course:CS'));
  final cloud = run.round >= 7 &&
      !run.memories.contains('event:cloudHold') &&
      run.schedule.contains(plannedLabTask.id);
  final hackathon = run.round >= 13 &&
      !run.memories.contains('event:hackSprint') &&
      (run.memories.contains('labEvidence') ||
          run.memories.contains('keepsake:group'));
  const milestones = {
    'seminar',
    'farewell',
    'lessonOffline',
    'cloudHold',
    'cultureAfterparty',
    'hackSprint',
    'teammate',
    'makeupReview',
  };
  final pool =
      _messageSeeds.where((seed) => !milestones.contains(seed.$1)).toList();
  final key = (run.seed + run.round * 7) % pool.length;
  final seasonal = switch (run.session) { 1 => 2, 5 => 10, 8 => 16, _ => key };
  final previousMetric = _lastEventMetric(run);
  final preferMetric = previousMetric == 'life'
      ? 'research'
      : previousMetric == 'research'
          ? 'life'
          : null;
  final order = [
    if (run.week == 0) pool[seasonal],
    for (var i = 0; i < pool.length; i++) pool[(key + i) % pool.length],
  ];
  final unseen =
      order.where((seed) => !run.memories.contains('event:${seed.$1}'));
  final rotated = unseen.where((seed) => seed.$4 == preferMetric);
  final relationshipId = _upcomingRelationship(run);
  final nextDate = _nextDate(run);
  final date = run.goal == 'romance' ||
          (run.goal != 'open' &&
              nextDate == 'dateMeet' &&
              run.round % 4 == 3 &&
              run.round >= 7)
      ? nextDate
      : null;
  final chosen = run.messageId ??
      run.facultyRequest?.id ??
      date ??
      switch (run.round) {
        1 => ['shuttle', 'washerUnion', 'dumplingAlibi'][run.seed % 3],
        2 when run.goal == 'research' => 'gpuAuction',
        2 when run.goal == 'life' => 'expo',
        2 when run.goal == 'open' => ['expo', 'club', 'group'][run.seed % 3],
        2 => 'group',
        _ when run.round % 4 == 1 && relationshipId != null => relationshipId,
        _ when srsFollowup => 'seminar',
        _ when lowSanity => 'family',
        _ when lowStudy => 'peer',
        _ when cultureFollowUp => 'cultureAfterparty',
        _ when clubFollowup && preferMetric != 'research' => 'farewell',
        _
            when run.memories.contains('keepsake:group') &&
                !run.memories.contains('event:teammate') =>
          'teammate',
        _ when cloud => 'cloudHold',
        _ when hackathon => 'hackSprint',
        _ when tutorial => 'lessonOffline',
        _ when researchOpportunity && preferMetric != 'life' => 'baseline',
        _ when lifeOpportunity && preferMetric != 'research' => 'expo',
        _ => relationshipId ??
            (rotated.firstOrNull ?? unseen.firstOrNull ?? order.first).$1,
      };

  final relationship = _relationshipEpisode(run, chosen);
  if (relationship != null) {
    return CampusMessage(
        chosen,
        relationship.title,
        relationship.message,
        CampusTask(chosen, relationship.action, relationship.message, 'life',
            run.messageAp ?? 2, 6,
            from: 2,
            until: 7,
            contactBond: relationship.bond,
            sceneSource: chosen == 'dateMeet'
                ? _firstMeetingScenes[run.seed % _firstMeetings.length]
                : null),
        relationship: relationship);
  }

  final (id, title, originalMessage, metric) = _messageSeeds.firstWhere(
      (seed) => seed.$1 == chosen,
      orElse: () => rotated.firstOrNull ?? unseen.firstOrNull ?? order.first);
  final message = id == 'farewell' && run.memories.contains('keepsake:expo')
      ? ("I helped at the expo last time. Today there’s a chair waiting for me at the last board game table.", "上次在社团展教人玩桌游。这回到场一看，最后一桌专门给我空了把椅子。")
      : originalMessage;
  final punchline = campusPunchlines[id];
  final baseSlots = punchline?.slots ?? 2;
  return CampusMessage(
      id,
      title,
      message,
      CampusTask(id, title, message, metric, run.messageAp ?? baseSlots,
          punchline?.points ?? 8,
          from: 2, until: 7));
}

bool campusHasMidterm(String course) => !course.startsWith('EAP');

bool campusExamWeek(CampusRun run) =>
    !run.demo && run.week == 1 && run.session.isOdd;
bool campusStackedTerm(CampusRun run) =>
    run.session.isOdd &&
    run.courses
            .where(
                (id) => amcsCourses.containsKey(id) || campusCore[id]?.$3 == 4)
            .length >=
        2 &&
    run.courses.any((id) => campusWorkload(id) >= 2);
bool campusLabMember(CampusRun run) => run.memories.contains('lab:joined');
bool campusPeak(CampusRun run) =>
    campusExamWeek(run) && campusStackedTerm(run) && campusLabMember(run);

final campusRouteTasks = Map<String, CampusTask>.unmodifiable({
  ...campusWorkshopEditions,
  ...campusLocalOutings,
  ..._fixedRouteTasks,
});

const _fixedRouteTasks = <String, CampusTask>{
  ...campusProgrammes,
  ...extraClubs,
  ...campusVisits,
  ...festivalTasks,
  'trackLaps': CampusTask('trackLaps', ('A few laps before dinner', '晚饭前去操场跑两圈'),
      ('Take the outside lane at an easy pace.', '沿着外圈慢慢跑，跑完正好去吃饭'), 'life', 1, 1),
  'campusCatPlay': CampusTask(
      'campusCatPlay', ('Sit with the campus cat', '去树荫下逗猫'),
      ('A tabby is watching a fallen leaf on the path.', '小路边的猫正盯着一片落叶，我蹲下来陪它玩一会儿'),
      'life', 1, 1),
  'clubMusical': CampusTask(
      'clubMusical',
      ('See the student musical', '去看音乐剧'),
      ("A friend sent me my seat number. I've heard them rehearse that opening song for weeks, and tonight I finally get to see the whole show.", "朋友把座位号发给我了。开场那首歌我听他们排了好几周，今晚终于能看整场了"),
      'life',
      2,
      6),
  'guestLecture': CampusTask(
      'guestLecture',
      ('Catch a talk at the library', '去图书馆听讲座'),
      ("Today the library is hosting a Kunshan traditional crafts artisan who's bringing some pieces along. I want to hear how he learned when he first started out.", "今天图书馆请了位做昆山传统手艺的师傅，还带了作品来。我想听听他刚入行时是怎么学的"),
      'life',
      1,
      3),
  'friendPhoto': CampusTask(
      'friendPhoto',
      ('See a friend’s photography show', '去看朋友的摄影展'),
      ("A friend sent a photo of the exhibition setup. I recognized that corner by the lake right away and want to see the full-size print.", "朋友发来一张布展的照片。我一眼就认出了湖边那个拐角，想去看看洗出来的大图"),
      'life',
      1,
      3),
  'hackTeam': CampusTask(
      'hackTeam',
      ('Join a HackDKU team', '和同学组队参加 HackDKU'),
      ("A classmate was calling for teammates in the group chat. We booked a discussion room and want to get the feature we most want to demo working first.", "同学在群里喊人组队。我们约了间讨论室，想先把最想演示的那个功能做出来"),
      'life',
      2,
      6),
  'labUpdate': CampusTask(
      'labUpdate',
      ('Deliver this week’s lab update', '准备周五的组会'),
      ("It's my turn to present at Friday's meeting. I need to turn this week's results into one plot that classmates can read at a glance before then.", "周五组会轮到我讲，这周的数据得赶在那之前做成一张图，旁边同学扫一眼就能看懂"),
      'research',
      2,
      5),
  'contact': CampusTask(
      'contact',
      ('Ask a professor after class', '课后向老师咨询科研机会'),
      ("We didn't finish that class question, so I'm heading to office hours to follow up, and I'll ask whether I can sit in on a lab meeting too.", "课上那个问题没聊完，我准备去办公室坐一会儿接着问，顺便问问能不能去旁听组会"),
      'research',
      1,
      2),
  'referral': CampusTask(
      'referral',
      ('Ask a senior for an introduction', '请学长介绍实验室的研究方向'),
      ("A senior in the club says outsiders can sit in on their lab meetings. He asked if I want to go with him next time, and I'm still thinking about it.", "社团里的学长说他们组会可以旁听，问我要不要下次跟他一块儿去，我还在想"),
      'research',
      1,
      2),
  'pitch': CampusTask(
      'pitch',
      ('Pitch a student project', '和同学一起写创新项目申请书'),
      ("We've squeezed our idea onto one page and plan to take it to a mentor, asking where it makes sense to start.", "我们把想做的事压在一页纸上，准备拿去给老师看看，顺便问问从哪一步开始比较靠谱"),
      'research',
      1,
      2),
  'visit': CampusTask(
      'visit',
      ('Visit the lab meeting', '第一次去听组会'),
      ("The instructor messaged back and told me to sit in on this week's discussion. Once it wraps up, we'll talk about where I could start.", "老师回我了，让我这周先去听听讨论，散会后再聊我能从哪儿做起"),
      'research',
      1,
      3),
  'pilot': CampusTask(
      'pilot',
      ('Benchmark the baseline', '先把基线跑一遍'),
      ("First I'll run it with the original settings and jot down the numbers, so later on I can tell whether a change actually did anything.", "先用原来的设置跑一遍，把数都记下来。以后一动东西，才知道到底有没有起作用"),
      'research',
      2,
      5),
  'compare': CampusTask(
      'compare',
      ('Test one change', '跑一组对照实验'),
      ("This round I only tweak one thing and leave every other parameter alone, then compare the gap against the baseline from before.", "这轮只动一个地方，别的参数一个不碰，看看差多少，回头跟刚才的基线对一下"),
      'research',
      2,
      7),
  'share': CampusTask(
      'share',
      ('Show the lab a first result', '组会上讲讲实验结果'),
      ("Both sets of numbers are in, so I'll overlay them on one plot and ask people how they read it. Even if the change made things slower, I'll say so straight.", "两组数都出来了，我把它们叠在一张图上，想听听大家怎么解读，就算这次改完更慢，我也照实讲"),
      'research',
      2,
      7),
  'topicExperiment': CampusTask(
      'topicExperiment',
      ('Investigate my question', '试试我的研究想法'),
      ("The idea I scribbled down earlier is finally testable. I want to set up a comparison first and see whether the results actually back my guess.", "之前随手记下的想法终于能试了，我想先设一组对照，看结果会不会真的印证我的猜测"),
      'research',
      2,
      5),
  'paperDraft': CampusTask(
      'paperDraft',
      ('Write the paper', '开始写论文'),
      ("All the plots are in. I'll put the question I want to answer right at the top, and give the result that didn't go as expected a slide of its own.", "图都齐了，我先把要回答的问题写在最上面，那组没照预期走的结果，也单独留一页讲讲"),
      'research',
      3,
      6),
  'paperSubmit': CampusTask(
      'paperSubmit',
      ('Submit before the deadline', '把论文投出去'),
      ("Before the deadline we went through it again, fixed the plot with the broken layout, hit submit, and now we're waiting for the confirmation email.", "截稿前我们又从头过了一遍，把排版错位的那张图改好，点了提交，现在就等确认邮件"),
      'research',
      1,
      3),
  'paperReply': CampusTask(
      'paperReply',
      ('Answer the reviewers', '回复审稿意见'),
      ("A reviewer is questioning that odd result. I'm going to rerun it under the same settings and spell out the reasons in my response.", "有位审稿人对那组反常结果有疑问，我准备按原来的设置再跑一遍，写答复时把理由讲透"),
      'research',
      2,
      5),
  'paperDecision': CampusTask(
      'paperDecision',
      ('The acceptance email', '论文中了'),
      ("The email opened with “Congratulations!” I screenshotted it straight to my coauthors, and next we still need to check the author list on the final version together.", "邮件第一行写着 Congratulations！我立刻截图发给合作者，接下来我们还得一起核对终稿的作者名单"),
      'research',
      1,
      3),
  'conference': CampusTask(
      'conference',
      ('Present the paper at the conference', '去会上讲论文'),
      ("Someone in the audience pressed on the unexpected data. Lucky I brought backup slides, so I can pull up the comparison we ran and throw it on the screen.", "台下有人追问那组反常数据，还好我带了备用页，把当时的对照结果翻出来投到屏幕上"),
      'research',
      3,
      6),
  'mentorJunior': CampusTask(
      'mentorJunior',
      ('Coach a first-time researcher', '带社团新人跑实验'),
      ("This junior tried the paper a few times and just couldn't reproduce the figure. We sat down and compared configs line by line, then left the rerun to them.", "有个学弟照着论文试了几次，图就是复现不出来。我们坐下来把配置逐行对了一遍，剩下让他自己再跑一次"),
      'research',
      2,
      4),
  'studyBuddy': CampusTask(
      'studyBuddy',
      ('Meet a study partner', '约同学一起做两道题'),
      ("After class I'm still stuck on one problem, so I'll check my solution with a classmate next to me and, if we hit it off, add them on WeChat.", "下课还有一道题我没绕明白，打算找旁边同学对对解法，聊得来就加个微信"),
      'academic',
      1,
      3),
  'teachBack': CampusTask(
      'teachBack',
      ('Host a whiteboard session', '给同学讲一道题'),
      ("My study partner from last time showed up with two classmates and pointed at the whiteboard: \"Can you draw that example from yesterday again?\" So I picked up a marker and went through it.", "上次一起做题的同学今天带了两个人来，指着白板说：“你把昨天那个例子再画一遍呗？”我就拿笔从头画了一遍。"),
      'academic',
      1,
      5),
  'labWrapup': CampusTask(
      'labWrapup',
      ('Tidy up the lab bench at term\'s end', '结课周整理实验台面'),
      ("This is the last session before the break. I rinse the glassware, wipe the bench, log the remaining readings in my notebook, and put the equipment back where it belongs.", "这是放假前最后一次进实验室。我洗净器皿、擦干台面，把剩下的读数记进本子，器材一件件归回原位。"),
      'life',
      1,
      3,
      from: 3,
      sceneSource: 'labUpdate'),
};

List<String> campusMentorCourses(CampusRun run) => {
      if (run.mentorCourse != null) run.mentorCourse!,
      ...run.courses,
      ...run.transcript.keys,
    }.toList();

const campusPaperStages = [
  'paperDraft',
  'paperSubmit',
  'paperReply',
  'paperDecision',
  'conference',
  'mentorJunior'
];

Iterable<CampusTask> _paperTasks(CampusRun run) sync* {
  final topic = run.researchTopic;
  if (topic == null) return;
  for (final id in ['topicExperiment', ...campusPaperStages]) {
    if (run.memories.contains('work:$id')) continue;
    final stage = campusRouteTasks[id]!;
    yield CampusTask(
        id,
        ('${stage.title.$1} · $topic', '${stage.title.$2} · $topic'),
        stage.detail,
        stage.metric,
        stage.ap,
        stage.points);
    return;
  }
}

List<CampusTask> campusStoryTasks(CampusRun run) {
  if (run.demo) return const [];
  const clubActivities = [
    'clubMusical',
    'guestLecture',
    'friendPhoto',
    'hackTeam'
  ];
  final m = run.memories;
  final research = m.contains('lab:shared')
      ? null
      : m.contains('lab:compared')
          ? 'share'
          : m.contains('lab:baseline') && campusLabMember(run)
              ? 'compare'
              : m.contains('lab:joined')
                  ? 'pilot'
                  : m.contains('lab:contact')
                      ? 'visit'
                      : (run.round % 3 == 0 &&
                              (run.life > 0 || m.contains('roommate')))
                          ? 'referral'
                          : run.round.isEven
                              ? 'pitch'
                              : 'contact';
  return [
    if (run.round % 3 == 2)
      campusRouteTasks[
          clubActivities[(run.seed + run.round ~/ 3) % clubActivities.length]]!,
    if ((run.seed + run.round) % 3 == 0) campusRouteTasks['campusCatPlay']!,
    if ((run.seed + run.round) % 3 == 1) campusRouteTasks['trackLaps']!,
    for (final id in {
      if (run.round >= 3)
        extraClubs.keys
            .elementAt((run.seed + run.round - 3) % extraClubs.length),
      if (run.phase == CampusPhase.message)
        ...run.schedule.where(extraClubs.containsKey),
    })
      extraClubs[id]!,
    ...campusVisitPlans(run),
    ...campusSeasonPlans(run),
    ...campusProgrammePlans(run),
    ...campusWorkshopPlans(run),
    ...campusLocalPlans(run),
    if (research != null &&
        (run.goal != 'open' || run.round >= 3 || m.contains('lab:contact')))
      campusRouteTasks[research]!
    else if (campusPeak(run))
      campusRouteTasks['labUpdate']!,
    if (run.week == 1 && campusLabMember(run))
      campusRouteTasks['labWrapup']!,
    if (m.contains('lab:shared')) ..._paperTasks(run),
    if (!m.contains('study:hosted') &&
        (run.round % 3 == 0 || m.contains('study:partner')))
      campusRouteTasks[
          m.contains('study:partner') ? 'teachBack' : 'studyBuddy']!
  ];
}

// Short and long invitations alternate across weeks, while each save keeps its plans.
const _outingScenes = <(CampusCopy, CampusCopy, int)>[
  (
    ('get bubble tea', '买奶茶'),
    ("We were so deep in talking about our week that the staff had to call our order number twice before we noticed, then we grabbed our usual drinks.", "排队的时候我们聊这周的事聊得太起劲，店员喊了两遍取餐号，我们才回过神来，拿上常点的那两杯。"),
    1
  ),
  (
    ('get dinner at Dayu Bay', '去大渔湾吃饭'),
    ("We got to Dayu Bay, found a place to sit and each ordered a dish we wanted, then swapped bites once the food came.", "到了大渔湾，我们找了家店坐下，一人点了一道想吃的，菜上来就互相换着尝。"),
    1
  ),
  (
    ('ride to Dayu Bay', '骑车去大渔湾兜风'),
    ("We rode a stretch along the waterfront, stopped when we saw the evening glow and sat talking until it was almost dark.", "我们沿着水边骑了一段，看见晚霞就停下来坐在那儿聊，天快黑了才起身。"),
    2
  ),
  (
    ('browse the stalls at Dayu Bay', '去大渔湾逛小摊'),
    ("We wandered past all the stalls at Dayu Bay, then circled back to the entrance and bought skewers from the stand that smelled so good on our way in.", "我们在大渔湾把摊位逛了一圈，最后还是绕回入口，买了刚进来时就闻着特别香的那家烤串。"),
    3
  ),
  (
    ('see the student musical', '去看音乐剧'),
    ("On the walk back we were still humming the opening song, then both blanked on the lyrics at the same line, froze for a second and cracked up.", "回去的路上我们还在哼开场曲，哼到同一句突然一起忘词了，愣了两秒就笑出来。"),
    2
  ),
  (
    ('see a friend’s photo show', '去看朋友的摄影展'),
    ("Our friend first showed us the one hanging on the wall, then pulled up the dozen shots in his phone that came before it. Turns out he'd waited there a long time for that one.", "朋友先给我们看墙上挂着的那张，又翻出手机里之前拍的十几张，原来他在那儿等了好久才等到那一张。"),
    3
  ),
];

Iterable<CampusTask> campusOutings(CampusRun run) sync* {
  if (run.demo || run.round < 2) return;
  for (final bond in [CampusBond.friendship, CampusBond.romance]) {
    final enabled = run.relationships.enabled.contains(bond);
    final met = run.memories.contains('bond:${bond.name}') ||
        run.relationships.points(bond) > 0;
    if (bond == CampusBond.romance && !met) continue;
    final index = run.seed + run.round + bond.index;
    final contact = run.contact(bond);
    for (final scene in [index % 2, if (met) 2 + index % 4]) {
      final (activity, _, slots) = _outingScenes[scene];
      final place = scene == 1
          ? _dinnerPlaces.values
              .elementAt((run.seed + run.round ~/ 2 + bond.index) %
                  _dinnerPlaces.length)
              .$1
          : null;
      final id = 'outing:${run.round}:${bond.name}:$scene';
      if (!enabled &&
          !(run.phase == CampusPhase.message && run.schedule.contains(id))) {
        continue;
      }
      yield CampusTask(
          id,
          (
            'Ask ${contact.$1} to ${activity.$1}',
            '约${contact.$2}一起${activity.$2}'
          ),
          (
            place == null
                ? 'Plan: $slots slots together · ♡ +1 per slot.'
                : 'Dayu Bay · ${place.$1} · ♡ +1',
            place == null ? '相处 $slots 格 · 每格 ♡ +1' : '大渔湾 · ${place.$2} · ♡ +1'
          ),
          'life',
          slots,
          slots,
          contactBond: bond,
          sceneSource: scene == 1
              ? _dinnerPlaces.keys.elementAt(
                  (run.seed + run.round ~/ 2 + bond.index) %
                      _dinnerPlaces.length)
              : null);
    }
  }
}

CampusRelationshipEpisode campusOutingMemory(
    CampusRun run, CampusTask task, int spent, int gained) {
  final bond = task.contactBond!;
  final scene = _outingScenes[int.parse(task.id.split(':').last)];
  final dinner = task.id.endsWith(':1')
      ? _dinnerPlaces.values.elementAt(
          (run.seed + run.round ~/ 2 + bond.index) % _dinnerPlaces.length)
      : null;
  final detail = spent == task.ap
      ? dinner?.$2 ?? scene.$2
      : ("I had something else to do afterward, so we only hung out for a little while.", "后来我还有点事，我们就只一起待了一小会儿。");
  return CampusRelationshipEpisode(
      id: task.id,
      bond: bond,
      contact: run.contact(bond),
      title: task.title,
      action: task.title,
      message: task.detail,
      success: (
        '${detail.$1} $spent slots together · ♡ +$gained.',
        '${detail.$2}\n相处 $spent 格 · ♡ +$gained'
      ),
      affinity: gained);
}

const campusDiningTasks = [
  CampusTask('dining:salad',('Salad bowl','沙拉'),("Pick veggies and toppings at the salad bar.", "在沙拉窗口挑蔬菜和配料。"),'life',1,3),
  CampusTask('dining:noodles',('Noodle soup','汤面'),("Grab a bowl of hot soup noodles from the noodle counter.", "去面档端一碗热汤面。"),'life',1,3),
  CampusTask('dining:sandwich',('Sandwich','三明治'),("Pick up a toasted sandwich from the light-meal counter.", "去轻食档拿一份烤三明治。"),'life',1,3),
  CampusTask('dining:steak',('Steak','西餐牛排'),("Order steak with seasonal veggies at the Western counter.", "去西餐窗口点一份牛排配时蔬。"),'life',1,3),
  CampusTask('dining:pasta',('Pasta','意面'),("Order a plate of pasta with tomato sauce from the pasta counter.", "去意面档点一盘番茄意面。"),'life',1,3),
];
const restTask = CampusTask(
    'rest', ('Rest', '补觉'), ('Recover 1 energy.', '恢复 1 点精力'), 'energy', 1, 1);
const socialTask = CampusTask('social', ('Board game night', '桌游夜'),
    ("There are still open chairs in the club room, so I can head over for a couple of games.", "社团活动室还有空位，可以过去打两局。"), 'life', 2, 8,
    from: 5, contiguous: true);
const plannedLabTask = CampusTask(
    'plannedLab',
    ('Lab notebook check', '去实验室跑一组实验'),
    ("Once this batch of experiments is done, I'll log the results and the setup together in my notebook.", "这组实验跑完，把结果和当时的配置一起记进本子。"),
    'research',
    2,
    8,
    from: 3);
const conTask = CampusTask('social', ('Art exhibition', '美术展'),
    ("My check-in is in slots 6–7.", "我的检票时间是第 6–7 格。"), 'life', 2, 8,
    from: 5, until: 7, contiguous: true);

const sortTask = CampusTask(
    'sortRush',
    ('Staff the lost-property booth', '去社团失物招领摊帮忙'),
    ("I check the description with my classmate and hand the found item back to its owner.", "我对着同学的描述一条条核对，把捡到的东西交还给失主。"),
    'life',
    1,
    4,
    from: 3);
const cultureTask = CampusTask(
    'cultureBooth',
    ('World Culture Expo', '世界文化展'),
    ("My friend is running a stall at the culture fair and asked for a hand, so I grabbed a stool and headed over.", "朋友在文化展上支了个摊，喊我过去搭把手，我拎着凳子就过去了。"),
    'life',
    2,
    7,
    from: 3,
    contiguous: true);
const musicTask = CampusTask(
    'micEncore',
    ('Music Night', '开放麦音乐夜'),
    ("Before the show I plug in the band's mic up by the stage, say a few words into it, and set the level so it won't blow out.", "演出前我在台边上帮乐队插好话筒，又试了两句，把音量拧到不炸的那个档。"),
    'life',
    1,
    5,
    from: 3);

CampusTask campusWeeklyActivity(CampusRun run) {
  if (run.demo) return conTask;
  return switch (run.round) {
    2 || 8 || 14 => const CampusTask(
        'commonsMaze',
        ('Lost in the Commons', '朋友的钥匙掉在花园了'),
        ("My friend can't find her key, so I put my stuff down and we search the bike shed and under the benches together.", "朋友说钥匙不见了，我放下手上的事，跟她把车棚和长椅底下翻了一遍。"),
        'life',
        1,
        5),
    5 || 10 || 19 => const CampusTask(
        'arcadeSnake',
        ('Help at the tray return', '在食堂帮忙收餐盘'),
        ("After lunch I scrape the leftovers into the bin and stack up the used trays.", "吃完午饭，我把剩菜倒进桶里，顺手把用过的餐盘摞成一叠。"),
        'life',
        1,
        5),
    4 || 16 => sortTask,
    7 => cultureTask,
    11 || 17 => musicTask,
    final round
        when round % 3 == 0 && (campusLabMember(run) || run.deferredLab) =>
      plannedLabTask,
    _ => socialTask,
  };
}

class CampusMiniGame {

  const CampusMiniGame(this.id, this.title, {this.snake = false});

  final String id;

  final CampusCopy title;

  final bool snake;



  // Directions are up, right, down and left. The UI and settlement replay

  // the same moves, including wall collisions and snake growth.

  ArcadeBoard play(List<int> moves, int variant) {

    if (moves.length > 160 || moves.any((d) => d < 0 || d > 3)) {

      throw const FormatException('无效的移动记录');

    }

    int mirror(int cell) =>

        variant.isEven ? cell : cell ~/ 5 * 5 + 4 - cell % 5;

    final walls = snake ? <int>{} : {1, 6, 8, 11, 13, 16}.map(mirror).toSet();

    final goals = (snake ? [13, 18, 17] : [10, 22, 4]).map(mirror).toList();

    final body = [mirror(snake ? 12 : 0)];

    var points = 0;

    var over = false;

    for (final move in moves) {

      if (over || points == goals.length) break;

      final x = body.first % 5 + const [0, 1, 0, -1][move];

      final y = body.first ~/ 5 + const [-1, 0, 1, 0][move];

      final next = y * 5 + x;

      final eating = next == goals[points];

      if (x < 0 ||

          y < 0 ||

          x >= 5 ||

          y >= 5 ||

          walls.contains(next) ||

          snake &&

              body

                  .take(eating ? body.length : body.length - 1)

                  .contains(next)) {

        if (snake) over = true;

        continue;

      }

      body.insert(0, next);

      if (!snake || !eating) body.removeLast();

      if (eating) points++;

    }

    return (

      body: body,

      walls: walls,

      target: points < 3 ? goals[points] : null,

      points: points,

      over: over || points == 3 || moves.length == 160

    );

  }

}



typedef ArcadeBoard = ({

  List<int> body,

  Set<int> walls,

  int? target,

  int points,

  bool over

});



const campusMiniGames = {

  'sortRush': CampusMiniGame('sortRush', ('Find the lost items', '花园迷宫寻物')),

  'micEncore':

      CampusMiniGame('micEncore', ('Backstage snake', '后台街机：贪吃蛇'), snake: true),

  'commonsMaze':

      CampusMiniGame('commonsMaze', ('Find the garden keys', '在花园里找钥匙')),

  'arcadeSnake':

      CampusMiniGame('arcadeSnake', ('Arcade snake', '街机贪吃蛇'), snake: true),

};



CampusMiniGame? campusMiniGameFor(CampusRun run) {

  for (final (id, _, points) in run.ledger) {

    if (points <= 0) continue;

    final game = switch (id) {

      'arcadeDate' => 'arcadeSnake',

      _ => id,

    };

    if (campusMiniGames.containsKey(game)) return campusMiniGames[game];

  }

  return null;

}



// List event types once; a different classmate or week uses the same artwork.
Iterable<(CampusCopy, CampusTask)> campusActivityIndex() sync* {
  const offers = ('Campus invitations', '校园邀约'),
      plans = ('Weekly activities', '每周行动'),
      relationships = ('People and outings', '相识与出游'),
      seasons = ('Festivals', '节日');
  CampusTask entry(String id, CampusCopy title,
          {String metric = 'life', String? source}) =>
      CampusTask(id, title, ('', ''), metric, 1, 0, sceneSource: source);
  for (final (id, title, _, metric) in _messageSeeds) {
    yield (offers, entry(id, title, metric: metric));
  }
  yield (offers, _demoMessage.task);
  for (final e in _relationshipStories.entries) {
    yield (relationships, entry(e.key, e.value.$2));
  }
  for (final t in _fixedRouteTasks.values) {
    yield (campusProgrammes.containsKey(t.id) ? ('Campus programmes', '校园活动与讲座') : festivalTasks.containsKey(t.id) ? seasons : plans, t);
  }
  for (final course in campusCoursework.keys) {
    yield (('Class sessions','课程课堂'), campusClassTask(course));
  }
  final weekly = <String, CampusTask>{};
  for (var i = 0; i < 20; i++) {
    final r = CampusRun(0)
      ..session = i ~/ 2
      ..week = i % 2;
    final t = campusWeeklyActivity(r);
    weekly[t.id] = t;
  }
  for (final t in [restTask, ...weekly.values, plannedLabTask, conTask]) {
    yield (plans, t);
  }
  for (final (i, (activity, _, _)) in _outingScenes.indexed) {
    yield (relationships, entry('outing:1:friendship:$i', activity));
  }
  for (final (place, info)
      in _dinnerPlaces.entries.map((e) => (e.key, e.value))) {
    yield (
      relationships,
      entry('peerMeal:1:zhou:$place',
          ('Dinner at ${info.$1.$1}', '约人去${info.$1.$2}吃饭'))
    );
  }
  for (final (place, activity, _) in _peerHangouts) {
    yield (
      relationships,
      entry('peerInvite:1:zhou:$place',
          ('A friend invites me for ${activity.$1}', '同学约我${activity.$2}'),
          source: place)
    );
  }
  for (final (i, (title, _, _)) in _firstMeetings.indexed) {
    yield (
      relationships,
      entry('dateMeet', title, source: _firstMeetingScenes[i])
    );
  }
  for (final (id, title, metric) in const [
    ('peerChat', ('Exchange contacts', '聊两句，加个微信'), 'life'),
    (
      'peerStudy:1:zhou:academic',
      ('Study with a friend', '和朋友讨论功课'),
      'academic'
    ),
    (
      'peerStudy:1:zhou:research',
      ('Try a research idea together', '和朋友一起试个想法'),
      'research'
    ),
    ('relationCustom:1', ('Custom invitation', '自定义同学邀约'), 'life'),
    ('facultyCustom:1', ('Custom faculty meeting', '自定义教授邀约'), 'life'),
    ('relationship:zhou:dating', ('Start dating', '我们在一起了'), 'romance'),
    ('relationship:zhou:friends', ('Stay friends', '我们约好继续当朋友'), 'life'),
    ('course:example', ('After-class practice', '课后加练'), 'academic'),
    ('course:midterm', ('Midterm review', '期中备考'), 'academic'),
    ('makeup:1', ('Makeup submission', '补交作业'), 'academic')
  ]) {
    yield (
      id.startsWith('course:') || id.startsWith('makeup:')
          ? plans
          : relationships,
      entry(id, title, metric: metric)
    );
  }
  for (final (id, title) in const [
    ('srs', ('Summer research', '暑期科研项目')),
    ('intern', ('Summer internship', '暑期实习')),
    ('personal', ('A summer of my own', '自主暑假'))
  ]) {
    yield (plans, entry(id, title));
  }
  for (final g in campusMiniGames.values) {
    yield (('Minigames','小游戏'),entry(g.id,g.title));
  }
  yield (('Registration','选课'),entry('registration:seats',('Registration queue','抢课排队')));
  for (final t in campusDiningTasks) {
    yield (('Dining hall','食堂吃饭'),t);
  }
  for (final t in campusWorkshopEditions.values) {
    yield (('Campus workshops', '随机工作坊'), t);
  }
  for (final t in campusLocalOutings.values) { yield (('Around campus', '校园内外'),t); }
}
