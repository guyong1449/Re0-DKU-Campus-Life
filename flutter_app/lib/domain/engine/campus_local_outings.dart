part of 'campus_catalog.dart';

// These short outings rotate separately from talks and from bookable workshops.
const campusLocalOutings = <String, CampusTask>{
  'parcelKit': CampusTask(
      'parcelKit',
      ('Pick up supplies for the club', '去快递站领社团物资'),
      (
        'One corner had split. We checked the contents and taped the carton shut before carrying it back.',
        '纸箱角上破了一块。我们先数清里面的东西，再借了胶带把箱口封好，两个人一起抬回去'
      ),
      'life',
      1,
      2,
      sceneSource: 'boothShift'),
  'dormCoop': CampusTask(
      'dormCoop',
      ("Finish a co-op level", "和室友打通双人关卡"),
      (
        "One of us held the switch while the other crossed. Next time we swapped controllers.",
        "我一直按着开关，让室友先过桥。下一关我们换了手柄"
      ),
      'life',
      1,
      2,
      sceneSource: 'online'),
  'studyRoomCoop': CampusTask(
      'studyRoomCoop',
      ("A LAN game after the study session", "自习结束，留下来联一局"),
      (
        "Once everyone in our booked room had finished, we put on headphones and opened a local game.",
        "预约的讨论间里大家都写完了。我们戴上耳机，开了个局域网房间"
      ),
      'life',
      1,
      2,
      sceneSource: 'online'),
  'dormReplay': CampusTask(
      'dormReplay',
      ("Go over a problem downstairs", "到宿舍楼下和室友对答案"),
      (
        "We took our notebooks down to the lounge. We had the same number, but our reasoning was quite different.",
        "我们把本子带到 A–H 栋宿舍楼下的休息厅。两个人算出的数一样，翻回去一看，思路完全不同"
      ),
      'academic',
      1,
      2,
      sceneSource: 'peer'),
  'homeMatch': CampusTask(
      'homeMatch',
      ("Watch the match by the Sports Complex", "去体育馆旁足球场看球赛"),
      (
        "From the stands we could see the winger get free before the pass came through.",
        "坐在看台上才发现，球还没传出去，边路的同学已经跑出空位了"
      ),
      'life',
      1,
      2,
      sceneSource: 'xjtluCup'),
  'noodlePickup': CampusTask(
      'noodlePickup',
      ('CCTW Canteen meal', 'CCTW 食堂简餐'),
      (
        'The CCTW canteen has just served a hot meal. On the way back to AB or IB, the milk tea shop in CCTE takes orders at the counter.',
        'CCTW 食堂窗口刚出锅的热餐还冒着热气。吃完回 AB 或 IB 上课会经过 CCTE 奶茶店，想喝可以去柜台排队点单。'
      ),
      'life',
      1,
      2,
      sceneSource: 'noodlePickup'),
  'tieredShorts': CampusTask(
      'tieredShorts',
      ("Short films in the AB lecture hall", "晚饭后去 AB 阶梯教室看短片"),
      (
        "The aisle lights stayed on. We waited for the credits before whispering about the final shot.",
        "过道的小灯还亮着。等片尾字幕出来，我们才凑过去聊最后那个镜头"
      ),
      'life',
      1,
      2,
      sceneSource: 'music'),
  'libraryCheckNotes': CampusTask(
      'libraryCheckNotes',
      ("Check the argument in a Library carrel", "去 Library 隔板座做题"),
      (
        "At the desk by the partition I spread out the two pages and spotted the step I had skipped.",
        "我找了个有隔板的座位，把两张草稿摊开，这才看出哪一步漏了"
      ),
      'academic',
      1,
      2,
      sceneSource: 'paperDraft'),
  'filmScoreRoom': CampusTask(
      'filmScoreRoom',
      ("Listen to two versions of a soundtrack", "在影音欣赏室听两版配乐"),
      (
        "The second mix left the footsteps in. This time we knew who was coming before the door opened.",
        "第二版留了脚步声。这次门还没开，我们就猜到了来的人是谁"
      ),
      'life',
      1,
      2,
      sceneSource: 'music'),
  'officeMap': CampusTask(
      'officeMap',
      ("Take a map to AB office hours", "带着地图去 AB 教授办公室"),
      (
        "I put a transparent sheet over the map. The professor circled the street where I should check the old boundary.",
        "我把描图纸铺在地图上。老师圈出了一条街，让我先去那里核对旧街界"
      ),
      'academic',
      1,
      2,
      sceneSource: 'help'),
  'baySunset': CampusTask(
      'baySunset',
      ("Take a photo from the lakeside balcony", "去大渔湾阳台拍晚霞"),
      (
        "We waited for the last boat to clear the frame. By then the reflection had turned pink.",
        "我们等最后一条船驶出画面，一回头，水里的倒影已经变成粉色了"
      ),
      'life',
      1,
      2,
      sceneSource: 'hangzhouDay'),
  'bayBoardGame': CampusTask(
      'bayBoardGame',
      ("Join a game at Dayu Bay", "去大渔湾找朋友玩桌游"),
      (
        "Someone slid a chair over by the big windows and dealt me into the next round.",
        "朋友把窗边的椅子拉过来。等这局打完，我也分到了一手牌"
      ),
      'life',
      1,
      2,
      sceneSource: 'diceThesis'),
  'bayRide': CampusTask(
      'bayRide',
      ("Cycle along the waterfront", "沿大渔湾滨水道骑一段"),
      (
        "We coasted along the path and stopped at the bend to let a family of walkers pass.",
        "我们沿着水边慢慢骑，到了弯道就停一下，让散步的一家人先过"
      ),
      'life',
      1,
      2,
      sceneSource: 'outing:1:friendship:2'),
  'demoProjection': CampusTask(
      'demoProjection',
      ("Show a prototype on the IB big screen", "在 IB 教室和投影缠斗"),
      (
        "My teammate tried the controls from the lectern. From the back row I could finally see which buttons were too small.",
        "队友在讲台上操作，我坐到最后一排才发现，原来有两个按钮根本看不清"
      ),
      'academic',
      1,
      2,
      sceneSource: 'demoRehearsal'),
};

Iterable<CampusTask> campusLocalPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final ids = campusLocalOutings.keys.toList();
  ids.shuffle(Random(run.seed ^ (week ~/ ids.length * 1307 + 293)));
  for (final id in {
    ids[week % ids.length],
    if (run.phase == CampusPhase.message)
      ...run.schedule.where(campusLocalOutings.containsKey)
  }) {
    yield campusLocalOutings[id]!;
  }
}

// Real DKU trip destinations; all scenes and outcomes are fictional.
const _fieldTripOutings = <String, CampusTask>{
  // DKU Undergraduate Studies, Field Trip Stories: ECON/COMPSCI 206.
  'fieldTripWanxiang': CampusTask(
    'fieldTripWanxiang',
    ('Field trip: Two receipts in Shanghai', '校外实践：上海的两张收据'),
    (
      'At Wanxiang Blockchain in Shanghai, the demo ends with two printouts for the same order. One says it arrived; the other still says “Waiting to ship.” You and your seatmate each trust a different one.',
      '在上海万向区块链参访，演示到最后，同一笔订单却打出了两张收据：一张说货到了，另一张还停在「待发货」。你跟同桌各信一张。'
    ),
    'tech',
    1,
    1,
  ),
  // DKU Language and Culture Center: Level 2 and 3 joint Chinese field trip.
  'fieldTripFilmArchive': CampusTask(
    'fieldTripFilmArchive',
    ('Field trip: The missing joke', '校外实践：字幕里没写的笑点'),
    (
      'At the China Film Archive’s Jiangnan Center, the room laughs during Princess Iron Fan. Your seatmate reads the subtitles twice and still can’t work out what was funny.',
      '在中国电影资料馆江南分馆看《铁扇公主》，有一段全场都笑了。旁边的同学把字幕来回念了两遍，还是没听出来笑点在哪。'
    ),
    'social',
    1,
    1,
  ),
  'fieldTripYipuGarden': CampusTask(
    'fieldTripYipuGarden',
    ('Field trip: A garden in two frames', '校外实践：艺圃的两扇窗'),
    (
      'Your group takes turns photographing the pond at Yipu Garden in Suzhou. Two windows face almost the same way, but only one seems to have a tree in the middle of the water.',
      '在苏州艺圃，你们轮流给池塘拍照。两扇窗朝向差不多，可只有一张照片里，水中央凭空多出了一棵树。'
    ),
    'life',
    1,
    1,
  ),
  // DKU Field Trip Database: Museum of Wu, MEDIART 101.
  'fieldTripMuseumOfWu': CampusTask(
    'fieldTripMuseumOfWu',
    ('Field trip: Write the museum label', '校外实践：吴中博物馆的一句话'),
    (
      'At the Museum of Wu, your group has to choose one object and write a one-sentence label for it. You pick a vessel, and the first three drafts all start with “this ancient vessel.”',
      '吴中博物馆的展柜前，你们要挑件东西，用一句话写展签。你挑了个器皿，大家连写三稿，开头都是「这是一个古代器皿」。'
    ),
    'academic',
    1,
    1,
  ),
};

/// Metadata for one deliberate participation choice. The regular campus-life
/// action still supplies the base energy cost and ordinary activity reward.
typedef CampusOutingChoice = ({
  CampusCopy label,
  CampusCopy result,
  Map<String, int> stats,
  int cost,
});

const _weeklyOutingChoices = <String, CampusOutingChoice>{
  'exhibit': (
    label: ('Ask how the lake photo was made', '问问湖边那张是怎么拍的'),
    result: (
      'Your friend shows you the little mark on the print where the boat was about to enter the frame.',
      '朋友指给你看照片边缘那点水花。再晚按一下快门，船就进画面了。'
    ),
    stats: {'energy': -1, 'social': 2},
    cost: 0,
  ),
  'campusCatPlay': (
    label: ('Sit quietly beside the cat', '蹲在旁边等猫过来'),
    result: (
      'The cat lets the leaf blow away and settles against your shoe instead.',
      '猫看着叶子被吹走，转头挨着你的鞋坐下了。'
    ),
    stats: {'energy': 3},
    cost: 0,
  ),
  'tieredShorts': (
    label: ('Stay for the last short', '留下来看完最后一部'),
    result: (
      'You and the person across the aisle read the final shot completely differently.',
      '散场时你和过道对面的同学聊起最后那个镜头，才发现你们看出了完全不一样的意思。'
    ),
    stats: {'energy': -1, 'social': 2},
    cost: 0,
  ),
  'filmScoreRoom': (
    label: ('Compare the two mixes', '再听一遍，对比两版配乐'),
    result: (
      'You mark the spot where the footsteps take over from the score.',
      '你记下了脚步声接过配乐的那一秒。同一个画面，气氛一下就变了。'
    ),
    stats: {'energy': -2, 'academic': 2},
    cost: 0,
  ),
  'bayBoardGame': (
    label: ('Split the table fee and join', '平摊桌费，加入下一局'),
    result: (
      'You lose by one card. Someone writes your name down for the rematch.',
      '你就差一张牌。朋友把你的名字记进下次的牌局。'
    ),
    stats: {'energy': -2, 'social': 3},
    cost: 18,
  ),
  'homeMatch': (
    label: ('Cheer with the stands', '跟着看台一起加油'),
    result: (
      'The shot hits the post, and the whole row groans at exactly the same time.',
      '一脚射门打在门柱上，整排人同时叹了口气，自己也忍不住笑了。'
    ),
    stats: {'energy': -1, 'social': 2},
    cost: 0,
  ),
  'band': (
    label: ('Listen through the encore', '留下来听完安可'),
    result: (
      'During the encore, the drummer points your friend to the empty seat next to you.',
      '安可时鼓手朝台下一指，朋友这才看到你旁边还留着座。'
    ),
    stats: {'energy': -1, 'social': 2},
    cost: 0,
  ),
  'clubMusical': (
    label: ('Wait by the aisle after the show', '散场后在过道等朋友'),
    result: (
      'Your friend is still wearing stage makeup when they come out to ask whether the opening worked.',
      '朋友带着舞台妆就跑出来了，第一句是问你开场那段听不听得清。'
    ),
    stats: {'energy': -2, 'social': 3},
    cost: 0,
  ),
  'bayRide': (
    label: ('Rent a bike for the waterfront loop', '租辆车，沿水边骑一圈'),
    result: (
      'You make it to the footbridge and coast back with the wind at your back.',
      '你骑到了步行桥，回程风在背后，最后一段几乎不用踩。'
    ),
    stats: {'energy': -2, 'social': 2},
    cost: 8,
  ),
  'alumniCoffee': (
    label: ('Get a coffee and ask about the first week', '买杯咖啡，问问校友入职的第一周'),
    result: (
      'The alum circles a meeting on the old calendar and tells you which question finally got things moving.',
      '校友在旧日历上圈出一场会，告诉你当时问了哪个问题，事情才终于有了进展。'
    ),
    stats: {'academic': 2, 'social': 1},
    cost: 15,
  ),
  'fieldTripWanxiang': (
    label: ('Ask for the original timestamps', '请讲解员把两条原始时间戳调出来'),
    result: (
      'The parcel arrived before lunch. The public tracker showed the old status until the depot uploaded the new scan. You draw two clocks in your notes. Your seatmate crosses out “wrong receipt.”',
      '包裹午饭前就到了。站点没把扫码记录上传之前，查询页还停在昨天。你在本子上画了两块表，同桌划掉了刚写下的「假收据」。'
    ),
    stats: {'energy': -2, 'tech': 4, 'academic': 1},
    cost: 0,
  ),
  'fieldTripFilmArchive': (
    label: ('Try a subtitle that lands the joke', '给那句台词换个能听懂的字幕'),
    result: (
      'You both keep the punch line off the screen until the fan opens. On the bus back, your seatmate does the pause so well that the row behind you laughs, too.',
      '你们把最后半句留到扇子打开才打出来。回程车上，同学学演员憋了那个停顿，后排没看过你们改的字幕也笑了。'
    ),
    stats: {'energy': -1, 'social': 4, 'academic': 1},
    cost: 0,
  ),
  'fieldTripYipuGarden': (
    label: ('Trade windows and find the tree', '换扇窗，看看树到底长在哪儿'),
    result: (
      'A classmate shifts half a step and the trunk lines up with one on the far bank. You bring back the two pictures side by side and let the group spot the difference.',
      '同学横挪半步，水里的树干就跟对岸那棵接上了。你把两张照片并排发出去，让没去的人也试试找不同。'
    ),
    stats: {'energy': 2, 'academic': 2},
    cost: 0,
  ),
  'fieldTripMuseumOfWu': (
    label: ('Sketch the chipped rim and start there', '画一下缺掉的那块口沿，从那里写起'),
    result: (
      'You start the label with the little chip and how much it changes the outline. A classmate who already walked past comes back to compare your sketch with the real thing.',
      '你改从那块小缺口写起：少这么一点，器皿的轮廓看着就不一样了。已经走过去的同学又折回来，拿你的草图跟实物比了比。'
    ),
    stats: {'energy': -1, 'academic': 4, 'social': 1},
    cost: 0,
  ),
  'couplets': (
    label: ('Write a pair to take home', '自己写一副带回去'),
    result: (
      'You carry the two red strips back carefully, leaving room for the ink to dry.',
      '你托着两条红纸慢慢走回去，生怕还没干的墨蹭到袖口。'
    ),
    stats: {'energy': -1, 'social': 2},
    cost: 0,
  ),
  'dragonBoat': (
    label: ('Trade zongzi and stay to help', '换个粽子，再一起收拾桌子'),
    result: (
      'You stack the bowls while your friend makes the case for salted egg yolk.',
      '你把碗摞起来，朋友还在旁边认真论证咸蛋黄为什么更好吃。'
    ),
    stats: {'energy': 2, 'social': 2},
    cost: 0,
  ),
};

const _seasonalOutingIds = {'couplets', 'dragonBoat'};

const _offCampusWeeklyOutingIds = {
  'bayBoardGame',
  'bayRide',
  'alumniCoffee',
  'fieldTripWanxiang',
  'fieldTripFilmArchive',
  'fieldTripYipuGarden',
  'fieldTripMuseumOfWu',
};

const _interSchoolWeeklyOutingIds = {
  'homeMatch',
};

CampusOutingChoice? campusOutingChoice(String id) => _weeklyOutingChoices[id];

CampusTask? campusRotatingOuting(String id) {
  if (!_weeklyOutingChoices.containsKey(id)) return null;
  if (_fieldTripOutings[id] case final trip?) return trip;
  if (campusRouteTasks[id] case final task?) return task;
  final seed = _messageSeeds.where((seed) => seed.$1 == id).firstOrNull;
  return seed == null ? null : CampusTask(id, seed.$2, seed.$3, seed.$4, 1, 1);
}

List<String> _weeklyRegularOutingIds(
  CampusRun run,
  int currentWeek,
  int interSchoolWeek,
) {
  final allRegular = _weeklyOutingChoices.keys
      .where((id) => !_seasonalOutingIds.contains(id))
      .toList();
  if (allRegular.isEmpty) return const [];
  final cycle = (currentWeek - 1) ~/ 7;
  final weekInCycle = (currentWeek - 1) % 7;
  final rng = Random(run.seed ^ (cycle * 7919 + 101));
  final List<String> schedule;
  if (cycle == 0) {
    final onCampus = allRegular
        .where((id) =>
            !_offCampusWeeklyOutingIds.contains(id) &&
            !_interSchoolWeeklyOutingIds.contains(id))
        .toList()
      ..shuffle(rng);
    final offCampus = allRegular
        .where(_offCampusWeeklyOutingIds.contains)
        .toList()
      ..shuffle(rng);
    final interSchool = allRegular
        .where(_interSchoolWeeklyOutingIds.contains)
        .toList()
      ..shuffle(rng);
    final week1 = onCampus.take(2).toList();
    final preInterPool = <String>[...onCampus.skip(2), ...offCampus]
      ..shuffle(rng);
    final preInterSlots = (interSchoolWeek - 2).clamp(0, 6) * 2;
    final preInter = preInterPool.take(preInterSlots).toList();
    final postInter = <String>[
      ...preInterPool.skip(preInterSlots),
      ...interSchool,
    ]..shuffle(rng);
    schedule = <String>[...week1, ...preInter, ...postInter];
  } else {
    schedule = List<String>.of(allRegular)..shuffle(rng);
  }
  final start = (weekInCycle * 2) % schedule.length;
  final count = schedule.length < 2 ? schedule.length : 2;
  return [
    for (var i = 0; i < count; i++) schedule[(start + i) % schedule.length],
  ];
}

Iterable<CampusTask> campusWeeklyOutings(CampusRun run) sync* {
  final currentWeek = run.totalWeekPlayed;
  final interSchoolWeek = run.campaignWeeks <= 7 ? 3 : 4;
  final regular = _weeklyOutingChoices.keys.where((id) {
    if (_seasonalOutingIds.contains(id)) return false;
    if (currentWeek < interSchoolWeek &&
        _interSchoolWeeklyOutingIds.contains(id)) {
      return false;
    }
    if (currentWeek == 1 && _offCampusWeeklyOutingIds.contains(id)) {
      return false;
    }
    return true;
  }).toList();
  if (regular.isNotEmpty) {
    final picked = _weeklyRegularOutingIds(run, currentWeek, interSchoolWeek)
        .where(regular.contains)
        .toList();
    final source = picked.isNotEmpty ? picked : regular;
    const offset = 0;
    final count = regular.length < 2 ? regular.length : 2;
    for (var i = 0; i < count; i++) {
      yield campusRotatingOuting(source[(offset + i) % source.length])!;
    }
  }

  final seasonal = campusSeasonalOutingId(run);
  if (seasonal != null) yield campusRotatingOuting(seasonal)!;
}

String? campusSeasonalOutingId(CampusRun run) {
  // The long campaign shows both festivals in each spring term, never in
  // the closing fall. The sprint compresses both into its seven-week run.
  final currentWeek = run.totalWeekPlayed;
  final String? seasonal;
  if (run.campaignWeeks == 7) {
    seasonal = switch (currentWeek) {
      5 => 'couplets',
      7 => 'dragonBoat',
      _ => null,
    };
  } else {
    final term = CampusRun.termForCampaignWeek(currentWeek);
    final (firstWeek, lastWeek) = CampusRun.campaignTermWeeks(term);
    seasonal = switch (currentWeek) {
      _ when term.isEven => null,
      _ when currentWeek == firstWeek => 'couplets',
      _ when currentWeek == lastWeek => 'dragonBoat',
      _ => null,
    };
  }
  return seasonal;
}
