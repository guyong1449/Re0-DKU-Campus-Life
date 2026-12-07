part of 'campus_catalog.dart';

// Each turn represents a stretch of the academic year, starting in September.
const _calendarMonths = [9, 10, 11, 12, 2, 3, 4, 5];
int campusCalendarMonth(CampusRun run, {int? round}) =>
    _calendarMonths[((round ?? run.round) - 1) % 8];
int campusCalendarYear(CampusRun run, {int? round}) {
  final year = round == null ? run.year : (round - 1) ~/ 8 + 1;
  return 2025 + year + (campusCalendarMonth(run, round: round) < 9 ? 1 : 0);
}

CampusCopy campusMonthLabel(CampusRun run, {int? round}) {
  final m = campusCalendarMonth(run, round: round);
  final y = campusCalendarYear(run, round: round);
  const months = {
    9: 'Sep',
    10: 'Oct',
    11: 'Nov',
    12: 'Dec',
    2: 'Jan–Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'May'
  };
  return ('${months[m]} $y', m == 2 ? '$y年1–2月' : '$y年$m月');
}

const campusVisits = <String, CampusTask>{
  "algoRelay": CampusTask(
      "algoRelay",
      ("Team algorithm contest", "和队友打算法赛"),
      (
        "A teammate asked me, \"What if the input's empty?\" So I add that test case, and they move on to the next problem.",
        "队友丢过来一句“输入是空的呢？”，我赶紧把这条测试补上，让他先去看下一题。"
      ),
      "academic",
      2,
      5,
      sceneSource: "hackTeam"),
  "mathModel": CampusTask(
      "mathModel",
      ("Join a modeling team", "救一救我的数学建模"),
      (
        "We put the two results side by side and the difference is huge. My teammate insists we keep that comparison word for word in the report.",
        "我们把两种处理方式的图并排一放，差得也太明显了。队友说这个对比得原样写进报告。"
      ),
      "academic",
      3,
      6,
      sceneSource: "hackTeam"),
  "fridayRun": CampusTask(
      "fridayRun",
      ("Run with a club friend on Friday", "周五跟跑团朋友慢跑"),
      (
        "A friend from the running club says they want a slow lap after class and don't care about pace. I tell them I'm in.",
        "跑团的朋友下课后凑过来，说想慢慢跑一圈，不用管配速，问我去不去。"
      ),
      "life",
      1,
      3,
      sceneSource: "track"),
  "parkRun": CampusTask(
      "parkRun",
      ("Help at a campus 5K", "去校园五公里做志愿者"),
      (
        "We put out the markers at the corner, wait for the last runner, and clap all the way to the finish with him.",
        "我们把路标摆在拐弯的地方，等最后一位跑者跑过来，跟着他一路拍手到终点。"
      ),
      "life",
      1,
      3,
      sceneSource: "track"),
  "bayNightRun": CampusTask(
      "bayNightRun",
      ("A night loop around Dayu Bay", "大渔湾环湖夜跑"),
      (
        "After dinner I head out along the lakeside path. The lamps are on over the water, and I keep an easy pace, looping back toward campus once the path opens up.",
        "晚饭后沿湖边步道慢跑。水面上的灯都亮了，我保持慢慢的配速，跑到开阔处再折返回学校。"
      ),
      "life",
      1,
      3,
      sceneSource: "bayRide"),
  "visitorDay": CampusTask(
      "visitorDay",
      ("Show a visiting friend around DKU", "带外校朋友逛 DKU"),
      (
        "My friend kept seeing my lake photos, so this time I'm the guide. Under that tree we shoot the same angle as last time.",
        "朋友老刷到我拍的湖，这次要我带路。到了那棵树下，我们照着上次的角度又拍了一张。"
      ),
      "life",
      2,
      4,
      sceneSource: "gardenClub"),
  "nyuChallenge": CampusTask(
      "nyuChallenge",
      ("Join a DKU–NYU Shanghai challenge", "和上纽同学做创新挑战"),
      (
        "Our NYU Shanghai teammates are waiting in the Qiantan courtyard, and with ten minutes to go we run through the prototype one more time.",
        "上纽的队友在前滩校园的庭院等着，演示还有十分钟，我们正好把原型再跑一遍。"
      ),
      "academic",
      2,
      5,
      sceneSource: "nyuQiantan"),
  "xjtluCup": CampusTask(
      "xjtluCup",
      ("Cheer at an intercollegiate match", "去西浦看校际比赛"),
      (
        "My friend and I meet in front of the Central Building for the match, and at halftime he hands me the scoreboard.",
        "我和朋友约在中心楼前碰头，一起去看比赛。中场休息的时候，他把记分板塞给了我。"
      ),
      "life",
      2,
      4,
      sceneSource: "xjtluCentral"),
  "shanghaiDay": CampusTask(
      "shanghaiDay",
      ("Spend Saturday in Shanghai", "周六约朋友逛上海"),
      (
        "We only bought round-trip tickets to Shanghai. After lunch at that little shop, nobody's in a hurry, so we wander along the river.",
        "我们就买了去上海的往返票。中午从小店里出来，谁都不赶时间，就沿着江边一路晃过去。"
      ),
      "life",
      2,
      4,
      sceneSource: "shanghai"),
  "hangzhouDay": CampusTask(
      "hangzhouDay",
      ("Take a weekend trip to Hangzhou", "周末约朋友去杭州"),
      (
        "We walk along West Lake until our feet ache and duck into a noodle shop. My friend scrolls through photos: \"That bridge back there was really pretty.\"",
        "西湖边走了一路，脚都快磨破了，我们拐进路边一家面馆坐下。朋友翻着手机相册说：“刚才那座桥真好看。”"
      ),
      "life",
      3,
      5,
      sceneSource: "hangzhou"),
  "wuhanVisit": CampusTask(
      "wuhanVisit",
      ("Visit Wuhan University in spring", "春天去武大交流"),
      (
        "A Wuhan University student shows us Cherry Blossom Avenue. Right at the stone arches of the Old Dormitories the wind picks up, so we stop for a photo.",
        "武大的同学带我们逛樱花大道，走到老斋舍的拱门前刚好起风，我们赶紧停下来拍了一张。"
      ),
      "life",
      3,
      5,
      sceneSource: "wuhanCherryLane"),
  "courseShowcase": CampusTask(
      "courseShowcase",
      ("Present the last course project", "在结课展示上讲自己的项目"),
      (
        "Before going up I ran the demo one last time. Even after I finished, a few classmates stayed by the table, wanting to see how we pulled off that effect.",
        "上台之前，我把演示又完整跑了一遍。讲完以后还有同学站在桌边没走，想看看那个效果到底是怎么弄出来的。"
      ),
      "academic",
      1,
      3,
      sceneSource: "guestLecture"),
  "gradPhoto": CampusTask(
      "gradPhoto",
      ("Take a graduation photo with a senior", "陪学长学姐拍毕业照"),
      (
        "The senior shoves the flowers into my arms and uses her freed hands to straighten her cap. Before the shutter clicks, she pulls me into the frame too.",
        "学姐把花往我怀里一塞，腾出手把帽子扶正。快门还没按，她又一把把我拉进了镜头。"
      ),
      "life",
      1,
      3,
      sceneSource: "gradPhoto"),
};

const festivalTasks = <String, CampusTask>{
  "countdown": CampusTask(
      "countdown",
      ("Count down to the new year", "和朋友一起跨年"),
      (
        "We hold up our phones arguing over whose clock is right, until the room next door starts “three, two, one,” and we hurry to join in.",
        "大家举着手机吵到底谁的钟最准，隔壁已经喊起“三、二、一”，我们赶紧跟着喊。"
      ),
      "life",
      1,
      3,
      sceneSource: "winterBreak"),
  "pumpkinCarve": CampusTask(
      "pumpkinCarve",
      ("Carve a Halloween pumpkin", "万圣节一起刻南瓜灯"),
      (
        "I carved the pumpkin's mouth crooked, and my friend said leave it. Once the candle was lit, this lopsided grin turned out to be everyone's favorite.",
        "南瓜的嘴被我刻歪了，朋友说先别动。灯一亮，这个歪着嘴笑的反倒成了最受欢迎的那个。"
      ),
      "life",
      1,
      3,
      sceneSource: "halloween"),
  "couplets": CampusTask(
      "couplets",
      ("Write Spring Festival couplets", "春节给宿舍写春联"),
      (
        "My roommate holds the red paper down for me. Halfway through the last character I realize there's no room left, so we laugh and squeeze what remains into a smaller size.",
        "室友帮我压住红纸。最后一个字写到一半才发现地方不够，我们笑着把剩下的字挤小了一圈。"
      ),
      "life",
      1,
      3,
      sceneSource: "winterBreak"),
  "moonCake": CampusTask(
      "moonCake",
      ("Share mooncakes after the lantern riddles", "猜完灯谜分月饼"),
      (
        "My friend cuts every mooncake into four small pieces. “Don't tell me which one is five-kernel yet, I want to guess for myself.”",
        "朋友把每个月饼都切成四小块：“先别说哪个是五仁，我想自己猜。”"
      ),
      "life",
      1,
      3,
      sceneSource: "friendsgiving"),
  "thanksKitchen": CampusTask(
      "thanksKitchen",
      ("Cook for Friendsgiving", "感恩节和朋友备菜"),
      (
        "The cold dish is ready but we're short on bowls. I went next door and borrowed two, and by the time I got back everyone had already pushed the tables together.",
        "凉菜拌好了，碗却不够用。我去隔壁借了两个，回来一看，大家已经把桌子拼好了。"
      ),
      "life",
      1,
      3,
      sceneSource: "friendsgiving"),
  'midAutumn': CampusTask(
      'midAutumn',
      ('Mid-Autumn lantern riddles', '去中秋游园会猜灯谜'),
      (
        "My friend pulls me over to a red lantern in the hall and reads the riddle slip hanging there: “Sometimes a sickle, sometimes a plate. What is it?”",
        "朋友拉着我走到厅里的红灯笼底下，指着挂着的谜面念：“有时像镰刀，有时像圆盘。猜猜是什么？”"
      ),
      'life',
      1,
      3),
  'nationalDay': CampusTask(
      'nationalDay',
      ('Take a National Day walk at Dayu Bay', '国庆去大渔湾走走'),
      (
        "After lunch we'll meet by the lake and find a spot to sit before it gets dark.",
        "午饭后大家在湖边碰头，趁天还亮着找个地方坐坐。"
      ),
      'life',
      1,
      3),
  'halloween': CampusTask(
      'halloween',
      ('Try the Halloween haunted house', '万圣夜一起逛鬼屋'),
      (
        "We hear a scream from inside. After we make it out, my classmate hands me a lollipop.",
        "鬼屋里传来一阵尖叫。好不容易走出来，同学递给我一根棒棒糖。"
      ),
      'life',
      1,
      3),
  'friendsgiving': CampusTask(
      'friendsgiving',
      ('Bring a dish to Friendsgiving', '去朋友的感恩节聚餐'),
      (
        "We each said we'd bring a dish. I promised to come early and help set the table.",
        "说好一人带一道菜，我答应早点过去帮忙摆桌子。"
      ),
      'life',
      1,
      3),
  'winterBreak': CampusTask(
      'winterBreak',
      ('Swap winter holiday cards', '放假前交换贺卡'),
      (
        "My roommate leaves this week, so we agreed to write each other a card before they go.",
        "室友这周就要走了，我们说好走之前互相写张贺卡。"
      ),
      'life',
      1,
      3),
  'newYearTable': CampusTask(
      'newYearTable',
      ('Make dumplings for Lunar New Year', '春节一起包饺子'),
      (
        "The wrappers and two bowls of filling are all set out, and there's still an empty chair at the table.",
        "饺子皮和两盆馅都摆好了，桌边还空着一把椅子。"
      ),
      'life',
      1,
      3),
  'earthDay': CampusTask(
      'earthDay',
      ('Walk the lakeside on Earth Day', '地球日沿湖做观察记录'),
      (
        "We agreed to bring a notebook to the lake and see what the spot we photographed in winter looks like now.",
        "约好带上本子去湖边，看看冬天拍过的那个地方现在变成什么样了。"
      ),
      'life',
      1,
      3),
  'mayDay': CampusTask(
      'mayDay',
      ('Take a May Day bike ride', '五一去湖边骑车'),
      (
        "We meet up outside the school gate with our bikes and ride along the lake, stopping for a break whenever we get tired.",
        "大家在校门口碰头，带上车沿湖边骑，骑累了就停下来歇会儿。"
      ),
      'life',
      1,
      3),
  'dragonBoat': CampusTask(
      'dragonBoat',
      ('Share zongzi for Dragon Boat Festival', '端午一起吃粽子'),
      (
        "I've got a few extra on me. Mind if I trade my sweet ones for one of your salted-yolk ones?",
        "我又拿了几样过来，想拿甜的跟你换一个咸蛋黄的，行不行？"
      ),
      'life',
      1,
      3),
  'springPicnic': CampusTask(
      'springPicnic',
      ('Spring picnic on the lawn', '春日草坪野餐'),
      (
        "The grass by the lake has dried out after the rain. We spread a blanket, pass around the snacks, and sit in the sun until the breeze picks up.",
        "湖边草坪雨后已经干了。我们铺开餐布，分着带上的点心，坐在太阳底下，直到起风才收拾。"
      ),
      'life',
      1,
      3,
      sceneSource: 'gardenClub'),
};
// Lunar-to-Gregorian dates for the years covered by the playable career.
const _midAutumn = {2026: (9, 25), 2027: (9, 15), 2028: (10, 3)};
const _springFestival = {2027: (2, 6), 2028: (1, 26)};
const summerDragonBoat = {2027: (6, 9), 2028: (5, 28)};
Iterable<(String, DateTime)> campusFestivals(CampusRun run,
    {int? round}) sync* {
  if (run.demo) return;
  final y = campusCalendarYear(run, round: round);
  final m = campusCalendarMonth(run, round: round);
  final autumn = _midAutumn[y];
  if (autumn != null && autumn.$1 == m) {
    yield ('midAutumn', DateTime(y, m, autumn.$2));
    yield ('moonCake', DateTime(y, m, autumn.$2));
  }
  switch (m) {
    case 10:
      yield ('nationalDay', DateTime(y, 10, 1));
      yield ('halloween', DateTime(y, 10, 31));
      yield ('pumpkinCarve', DateTime(y, 10, 31));
    case 11:
      final first = DateTime(y, 11, 1);
      final dinner =
          DateTime(y, 11, 1 + (DateTime.thursday - first.weekday + 7) % 7 + 21);
      yield ('friendsgiving', dinner);
      yield ('thanksKitchen', dinner);
    case 12:
      yield ('winterBreak', DateTime(y, 12, 25));
      yield ('countdown', DateTime(y, 12, 31));
    case 2:
      final date = _springFestival[y];
      if (date == null) break;
      yield ('newYearTable', DateTime(y, date.$1, date.$2));
      yield ('couplets', DateTime(y, date.$1, date.$2));
    case 3:
      yield ('springPicnic', DateTime(y, 3, 21));
    case 4:
      yield ('earthDay', DateTime(y, 4, 22));
    case 5:
      yield ('mayDay', DateTime(y, 5, 1));
      final d = summerDragonBoat[y];
      if (d != null && d.$1 == 5) yield ('dragonBoat', DateTime(y, 5, d.$2));
  }
}

Iterable<CampusTask> campusSeasonPlans(CampusRun run) sync* {
  for (final (id, date) in campusFestivals(run)) {
    final t = festivalTasks[id]!;
    final label = '${date.month}/${date.day}';
    yield CampusTask(
        t.id,
        t.title,
        (
          '$label · ${t.detail.$1}',
          '${date.month}月${date.day}日 · ${t.detail.$2}'
        ),
        t.metric,
        t.ap,
        t.points,
        sceneSource: t.sceneSource);
  }
}

const _interSchoolVisitIds = {
  'visitorDay',
  'nyuChallenge',
  'xjtluCup',
  'wuhanVisit',
};

const _offCampusPersonalVisitIds = {
  'shanghaiDay',
  'hangzhouDay',
};

Iterable<CampusTask> campusVisitPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.totalWeekPlayed;
  final interSchoolWeek = run.campaignWeeks <= 7 ? 3 : 4;
  const fullRotation = [
    'algoRelay',
    'mathModel',
    'fridayRun',
    'parkRun',
    'bayNightRun',
    'visitorDay',
    'nyuChallenge',
    'xjtluCup',
    'shanghaiDay',
    'hangzhouDay'
  ];
  final rotation = fullRotation.where((id) {
    if (week < interSchoolWeek && _interSchoolVisitIds.contains(id)) {
      return false;
    }
    if (week == 1 && _offCampusPersonalVisitIds.contains(id)) return false;
    return true;
  }).toList();
  final month = campusCalendarMonth(run);
  final ids = {
    if (rotation.isNotEmpty)
      rotation[(run.seed + run.round - 1) % rotation.length],
    if (month == 3 && week >= interSchoolWeek) 'wuhanVisit',
    if (month == 5) 'gradPhoto',
    if (run.week == 1 && run.courses.isNotEmpty) 'courseShowcase',
    if (run.phase == CampusPhase.message)
      ...run.schedule.where(campusVisits.containsKey),
  };
  for (final id in ids) {
    yield campusVisits[id]!;
  }
}
