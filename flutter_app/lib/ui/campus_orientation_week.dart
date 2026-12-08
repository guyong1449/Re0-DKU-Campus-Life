import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/models/campus_appearance.dart';
import 'campus_audio.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_event_scene.dart';
import 'widgets/campus_step_progress.dart';

const campusOrientationScenes = <CampusTask>[
  CampusTask(
      'orientation:key',
      ("Move-In & Campus Hunt", "报到认路"),
      (
        "August in Kunshan is sweltering, right as the early term kicks off. After a day or two in the dorm, a few faces look familiar from the hallway and group chat, yet names still refuse to stick, much like telling DKU's buildings apart.\n\nIt isn't until the stamp hunt behind the flowerbed, crowding around the first booth for a stamp, that this place slowly starts feeling familiar.",
        "八月的昆山热得厉害，偏偏又赶上早早开学。住进宿舍一两天了，和几个同学在走廊和群里混了个脸熟，名字却基本还对不上号，就跟认 DKU 的各栋楼一样。\n\n直到集章活动时在花坛后面找到第一个盖章点，大家凑一块抢着盖章，才慢慢有了点对这里熟悉起来的实感。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:class',
      ("Course Planning in IB", "在 IB 听课程安排"),
      (
        "The next morning in IB, your OL walks everyone through four-year course planning, how to pick classes, and the CR process, filling pages of notes.\n\nStill buzzing after the session, the group keeps chatting all the way to lunch at CCTW, asking around the table about next week's classes and what the professors are like.",
        "第二天上午在 IB 教室听 OL 讲四年课程安排、怎么选课还有 CR 流程，记了好多页笔记。\n\n散会后，一桌人还意犹未尽，继续聊着去 CCTW 吃饭，饭桌上还在互相打听下周都准备上哪门课，教授怎么样。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:walk',
      ("Learning the Dorms", "把校园和宿舍摸熟"),
      (
        "In the afternoon you walk from CCTE through dorms A–H, figuring out who lives where and which shortcuts actually save time.\n\nTired out, everyone ends up sitting by the Water Pavilion catching the evening breeze until dark. By then the group chat is set up, and study and dinner buddies are sorted.",
        "下午从 CCTE 一路走到 A–H 栋，算是把谁住哪栋、抄哪条近路回宿舍全摸清了。\n\n走累了就坐在湖心亭边吹风聊天，聊到天黑，微信群也建好了，以后约饭约自习都不愁找不到人。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:poster',
      ("Making the Group Board", "在教室画小组展板"),
      (
        "Each group gets its own classroom to make a board. Desks are pushed together, with one person sketching in pencil and two more mixing paint on the floor.\n\nBy the time the board is done, everyone has paint specks all over their hands and sleeves.",
        "每个小组分到一间单独的教室画展板。课桌拼一块，有人拿铅笔起稿，有人蹲地上调颜料。\n\n画到最后，手上和袖口全是颜料点。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:show',
      ("Gym Talent Show", "体育馆 Talent Show"),
      (
        "As everyone files into the seats in the gym, the Talent Show kicks off right on time, packed with singing, dancing, and skits everyone put together.\n\nWhen your group walks onstage and the music starts, friends in the front rows cheer and clap, melting away half the nerves.",
        "伴随着大家陆陆续续落座体育场，Talent Show 准点开场，全是大家自己排的唱歌、跳舞和整活节目。\n\n轮到你们上台，前奏一响，台下同组和刚认识的朋友就开始起哄鼓掌，紧张劲儿一下消散了好多。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:finale',
      ("Ready for Term", "迎新收尾，准备开学"),
      (
        "After the last act wraps, everyone takes group photos outside the gym and signs the group board.\n\nStepping outside into the evening breeze, you walk back toward the dorms talking about next week's 8 a.m. classes and first lectures. Orientation has wrapped up, and college truly begins.",
        "最后一个节目演完，大家在体育馆外拍完合照，又把展板签上了名字。\n\n出体育馆的时候，晚风扑面，大家聊着下周的早八和第一堂课，慢慢走向宿舍。迎新周已经落幕，属于你的大学正式开场。"
      ),
      'life',
      0,
      0),
];

const _orientationBeats = <((String, String), (String, String))>[
  (('Day 1 · Move-In', 'Day 1 · 报到'), ('IB', 'IB')),
  (('Day 2 · Courses', 'Day 2 · 课表'), ('IB', 'IB')),
  (('Day 3 · Around Campus', 'Day 3 · 逛校园'), ('Pavilion', '湖心亭')),
  (('Day 4 · Group Board', 'Day 4 · 画展板'), ('Room', '教室')),
  (('Day 5 · Talent Show', 'Day 5 · 晚会'), ('Gym', '体育馆')),
  (('Day 6 · Wrap-Up', 'Day 6 · 收尾'), ('Term', '开学')),
];

class CampusOrientationWeek extends StatefulWidget {
  const CampusOrientationWeek({
    super.key,
    required this.appearance,
    required this.onComplete,
    required this.onBack,
  });
  final CampusAppearance appearance;
  final VoidCallback onComplete, onBack;

  @override
  State<CampusOrientationWeek> createState() => _CampusOrientationWeekState();
}

class _CampusOrientationWeekState extends State<CampusOrientationWeek> {
  int _clip = 0;
  bool get _done => _clip == campusOrientationScenes.length - 1;

  void _previous() {
    CampusAudio.playSoftTap();
    if (_clip == 0) {
      widget.onBack();
    } else {
      setState(() => _clip--);
    }
  }

  void _next() {
    CampusAudio.playSoftTap();
    if (_done) {
      widget.onComplete();
    } else {
      setState(() => _clip++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = campusOrientationScenes[_clip];
    final beat = _orientationBeats[_clip];
    final title = context.choose(task.title.$1, task.title.$2);
    final detail = context.choose(task.detail.$1, task.detail.$2);
    final dayLabel = context.choose(beat.$1.$1, beat.$1.$2);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack();
      },
      child: Scaffold(
        backgroundColor: pageInk,
        appBar: AppBar(
          title: Text(
            context.choose('Orientation Week', '迎新周'),
            style: campusHeading,
          ),
          leading: BackButton(
            key: const ValueKey('orientation-back-to-character'),
            onPressed: widget.onBack,
          ),
          actions: [
            if (!_done)
              TextButton(
                key: const ValueKey('orientation-skip'),
                onPressed: widget.onComplete,
                child: Text(context.choose('Skip', '跳过')),
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CampusStepProgress(
                      key: const ValueKey('orientation-progress'),
                      steps: campusOrientationScenes.length,
                      current: _clip,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        key: ValueKey('orientation-scroll:$_clip'),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: surfaceCard,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color.lerp(
                                          surfacePanel, seafoam, .12),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      dayLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: seafoam,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_clip + 1} / ${campusOrientationScenes.length}',
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ]),
                              const SizedBox(height: 10),
                              Text(
                                title,
                                style: campusHeading.copyWith(
                                  fontSize: 20,
                                  color: gameInk,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: surfacePanel,
                                    border: Border.all(color: borderSubtle),
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 300 / 128,
                                    child: CampusEventScene(
                                      key: ValueKey(task.id),
                                      task: task,
                                      title: title,
                                      reward: '',
                                      appearance: widget.appearance,
                                      npc: campusPersonStyle(
                                          null, 'peer:orientation-leader'),
                                      requirePairedCast: true,
                                      live: true,
                                      index: _clip,
                                      total: campusOrientationScenes.length,
                                      reduced: MediaQuery.disableAnimationsOf(
                                          context),
                                      orientationTravel: 0,
                                      onEnd: () {},
                                      onSkip: () {},
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _OrientationRouteStrip(currentIndex: _clip),
                              const SizedBox(height: 14),
                              Text(
                                detail,
                                style: const TextStyle(
                                  color: gameInk,
                                  fontSize: 15,
                                  height: 1.62,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      spacing: 8,
                      children: [
                        IconButton.outlined(
                          key: const ValueKey('orientation-previous'),
                          tooltip: _clip == 0
                              ? context.choose('Back to character', '回选角')
                              : context.choose('Previous stop', '上一段'),
                          onPressed: _previous,
                          style: IconButton.styleFrom(
                            minimumSize: const Size(50, 50),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('orientation-next'),
                            onPressed: _next,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrientationRouteStrip extends StatelessWidget {
  const _OrientationRouteStrip({required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _orientationBeats.length; i++) ...[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i <= currentIndex ? seafoam : borderDefault,
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == currentIndex ? 10 : 7,
                      height: i == currentIndex ? 10 : 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= currentIndex ? seafoam : surfacePanel,
                        border: Border.all(
                          color: i <= currentIndex ? seafoam : borderDefault,
                          width: 1.5,
                        ),
                      ),
                    ),
                    if (i < _orientationBeats.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i < currentIndex ? seafoam : borderDefault,
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  context.choose(
                    _orientationBeats[i].$2.$1,
                    _orientationBeats[i].$2.$2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        i == currentIndex ? FontWeight.w800 : FontWeight.w500,
                    color: i == currentIndex ? seafoam : softInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
