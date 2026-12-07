part of 'campus_catalog.dart';

const _venues = <String, CampusCopy>{
  'computerClass': ("IB computer classroom", "IB 上机教室"),
  'digitalHub': ("IB digital lab", "IB 数字学习区"),
  'cubicles': ("IB project desks", "IB 项目工位"),
  'screeningRoom': ("AB screening room", "AB 放映室"),
  'mediaClass': ("AB editing classroom", "AB 剪辑教室"),
  'hybridForum': ("AB hybrid classroom", "AB 双屏教室"),
  'gallery': ("Library gallery", "Library 展厅"),
  'atrium': ("CCTE atrium", "CCTE 中庭"),
  'posterHall': ("IB poster hall", "IB 海报展廊"),
  'readingSteps': ("Library reading steps", "Library 阶梯阅读区"),
  'teaRoom': ("Library tea room", "Library 茶室"),
  'teamStudy': ("Library group study room", "Library 讨论室"),
  'mediaBooth': ("AB recording booth", "AB 录音间"),
  'seminarRoom': ("AB seminar room", "AB 研讨教室"),
  'clubroom': ("CCTE club room", "CCTE 社团活动室"),
};

// Each workshop chooses only rooms with the equipment its activity uses.
const _workshops = <String,
    ({
  String action,
  String metric,
  List<String> rooms,
  PeerMeeting encounter,
  List<(CampusCopy, CampusCopy)> topics
})>{
  'code': (
    action: 'desk',
    metric: 'academic',
    rooms: ["computerClass", "digitalHub", "cubicles"],
    encounter: (
      people: ["che", "zhou", "he"],
      greeting: ("Could you send me that test case?", "你刚才试的那个例子，能发我一份吗？")
    ),
    topics: [
      (
        ("Follow a loop", "跟着循环算最后一行"),
        (
          "We predicted the last line, then ran the code. Two of us had counted the zero twice.",
          "我们先把答案写在纸上，再跑代码。有两个人把零算了两次"
        )
      ),
      (
        ("Find the missing seat", "给座位表补个空位"),
        (
          "An empty row sent everyone to the wrong seat. We tested it with three names first.",
          "名单中间空了一行，后面的人全坐错了。我们先拿三个名字试了一遍"
        )
      ),
      (
        ("Compare two routes", "比较两条最短路"),
        (
          "Both routes were the same length. Changing the order of the stops changed which one the code returned.",
          "两条路一样长。我们把站点换了个顺序，程序这次选了另一条"
        )
      ),
      (
        ("Test a queue", "让三个进程轮流跑"),
        (
          "We shortened the time slice and watched the last job get its first turn much sooner.",
          "把时间片调短以后，排在最后的进程很快就轮到了"
        )
      ),
    ]
  ),
  'film': (
    action: 'music',
    metric: 'life',
    rooms: ["screeningRoom", "mediaClass", "hybridForum"],
    encounter: (
      people: ["maya", "yan", "che"],
      greeting: ("Want to watch the other cut together?", "我还有另一版，你要一起看看吗？")
    ),
    topics: [
      (
        ("Watch the cut twice", "看剪辑点藏在哪里"),
        (
          "On the second viewing we spotted the cut as the door swung shut.",
          "第二遍才发现，剪辑点就藏在关门那一下"
        )
      ),
      (
        ("Listen to the quiet take", "听一遍没有配乐的片段"),
        (
          "Without the music, we could hear someone leave before the character turned around.",
          "关掉配乐，才听见主角回头之前已经有人走了"
        )
      ),
      (
        ("Choose the opening shot", "给短片挑个开场"),
        (
          "Half the room liked the empty street. The rest wanted to start on the face in the window.",
          "一半的人想从空街开始，另一半想先看见窗边那张脸"
        )
      ),
      (
        ("Read a subtitle aloud", "试着念完一行字幕"),
        (
          "The subtitle disappeared before any of us finished reading it. We cut five words.",
          "谁都没在字幕消失前把它念完。大家一起删了五个词"
        )
      ),
    ]
  ),
  'photo': (
    action: 'friendPhoto',
    metric: 'life',
    rooms: ["gallery", "atrium", "posterHall"],
    encounter: (
      people: ["yan", "he", "maya"],
      greeting: ("Can I send you the original after this?", "等下我把原图发给你，好吗？")
    ),
    topics: [
      (
        ("Compare two exposures", "挑一张逆光人像"),
        (
          "One print kept the evening sky. The other showed the face. We asked the photographer which mattered to her.",
          "一张留下了晚霞，一张看得清人脸。我们问摄影的同学当时最想拍哪一个"
        )
      ),
      (
        ("Read the contact sheet", "从连拍里选一张"),
        (
          "The frame just after the group portrait caught everyone laughing. We marked that one.",
          "合照拍完的下一张，大家都笑出了声。我们给那张画了个圈"
        )
      ),
      (
        ("Try a different crop", "换个裁法看照片"),
        (
          "Covering the left edge brought a cyclist into view for the first time.",
          "拿纸遮住左边，我才注意到照片里还有个骑车的人"
        )
      ),
      (
        ("Sequence three prints", "把三张街景排成一组"),
        (
          "Swapping the last two prints made the same walk look like a trip home.",
          "把后两张调了个顺序，同一段路看起来就像是在回家"
        )
      ),
    ]
  ),
  'reading': (
    action: 'swapNotes',
    metric: 'life',
    rooms: ["readingSteps", "teaRoom", "teamStudy"],
    encounter: (
      people: ["maya", "zhou", "yan"],
      greeting: (
        "Want me to send you the passage we marked?",
        "我们刚画的那段，要我拍给你吗？"
      )
    ),
    topics: [
      (
        ("Read a joke in translation", "给一句双关找个译法"),
        (
          "We read the joke both ways. Only one version got a laugh without an explanation.",
          "我们把两种译法都念了出来，只有一种不用解释就有人笑"
        )
      ),
      (
        ("Read a scene in pairs", "两个人分着读一场戏"),
        (
          "We swapped parts and found we had put the emphasis on completely different words.",
          "换角色再读一遍，才发现我们两个人重读的根本不是同一个词"
        )
      ),
      (
        ("Compare first sentences", "给短篇挑个开头"),
        (
          "One opening named the visitor. The other kept us guessing until the third line.",
          "一个开头直接写了来客的名字，另一个让我们猜到了第三行"
        )
      ),
      (
        ("Read the letter twice", "再读一遍结尾的信"),
        (
          "After the last paragraph we went back to the greeting. It sounded much less friendly the second time.",
          "读完最后一段，再回头看开头那句问候，听着就没那么客气了"
        )
      ),
    ]
  ),
  'research': (
    action: 'compare',
    metric: 'academic',
    rooms: ["computerClass", "teamStudy", "digitalHub"],
    encounter: (
      people: ["che", "he", "zhou"],
      greeting: ("Want to compare notes next week?", "下周要不要再碰一下，把各自的记录对一对？")
    ),
    topics: [
      (
        ("Compare two samples", "把两组样本放在一起看"),
        (
          "The averages matched. When we plotted the individual points, one group split neatly in two.",
          "平均数完全一样。把每个点画出来，才看见其中一组分成了两团"
        )
      ),
      (
        ("Check the axis", "看看坐标轴从哪里开始"),
        (
          "We redrew the graph starting at zero. The sharp jump looked rather small this time.",
          "我们把纵轴从零开始重画，刚才那个特别陡的变化一下就小了"
        )
      ),
      (
        ("Repeat a measurement", "把刚才的测量再做一次"),
        (
          "We measured the same thing twice. The biggest difference turned out to be when we started the timer.",
          "同一件事测了两遍，差别最大的是我们按下计时器的时机"
        )
      ),
      (
        ("Read the outlier", "回头看看那个离群点"),
        (
          "We almost discarded the odd point. Its timestamp showed that it had been taken after a break.",
          "差一点就把那个点删了。看了一眼时间，原来那次是休息回来才测的"
        )
      ),
    ]
  ),
  'interview': (
    action: 'projectInterview',
    metric: 'academic',
    rooms: ["mediaBooth", "seminarRoom", "clubroom"],
    encounter: (
      people: ["zhou", "he", "maya"],
      greeting: (
        "Could we finish that conversation another day?",
        "刚才那个问题还没聊完，改天再接着聊？"
      )
    ),
    topics: [
      (
        ("Try an opening question", "试试访谈的第一句话"),
        (
          "Asking about yesterday rather than a whole year brought out one very specific story.",
          "把「这一年怎么样」换成「昨天做了什么」，对方一下就想起了一件具体的事"
        )
      ),
      (
        ("Leave a short silence", "等对方把话说完"),
        (
          "We left the recorder running a moment longer. That was when our guest remembered the name.",
          "我们多等了一会儿才关录音，对方正好在那时候想起了名字"
        )
      ),
      (
        ("Find the source of a sound", "听出录音里的杂音"),
        (
          "Playing it back, we found the tapping was a pen against the table. We tried the question again.",
          "放回去听，才发现哒哒声是笔碰到了桌面。我们把刚才那句重新录了一遍"
        )
      ),
      (
        ("Ask for an example", "追问一个具体的例子"),
        (
          "Instead of asking what had changed, we asked for the first change our guest remembered seeing.",
          "我们没再问「变化大不大」，而是请对方讲第一件亲眼看到的变化"
        )
      ),
    ]
  ),
};

final campusWorkshopEditions = Map<String, CampusTask>.unmodifiable({
  for (final entry in _workshops.entries)
    for (final room in entry.value.rooms)
      for (final (index, topic) in entry.value.topics.indexed)
        'workshop/${entry.key}/$room/$index': CampusTask(
            'workshop/${entry.key}/$room/$index',
            (
              '${topic.$1.$1} · ${_venues[room]!.$1}',
              '${topic.$1.$2} · ${_venues[room]!.$2}'
            ),
            topic.$2,
            entry.value.metric,
            1,
            2,
            sceneSource: entry.value.action),
});

PeerMeeting? _workshopEncounter(String id) =>
    campusWorkshopEditions.containsKey(id)
        ? _workshops[id.split('/')[1]]?.encounter
        : null;

Iterable<CampusTask> campusWorkshopPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final groups = _workshops.keys.toList();
  final block = week ~/ (groups.length ~/ 2);
  groups.shuffle(Random(run.seed ^ (block * 1741 + 311)));
  final first = (week % (groups.length ~/ 2)) * 2;
  final ids = <String>{};
  for (final group in groups.skip(first).take(2)) {
    final editions = campusWorkshopEditions.keys
        .where((key) => key.startsWith('workshop/$group/'))
        .toList();
    final groupIndex = _workshops.keys.toList().indexOf(group);
    editions.shuffle(Random(
        run.seed ^ (groupIndex * 419 + (block ~/ editions.length) * 1723)));
    ids.add(editions[block % editions.length]);
  }
  if (run.phase == CampusPhase.message) {
    ids.addAll(run.schedule.where(campusWorkshopEditions.containsKey));
  }
  for (final id in ids) {
    yield campusWorkshopEditions[id]!;
  }
}
