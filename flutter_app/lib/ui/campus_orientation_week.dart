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
      ("First Day & Campus Hunt", "初到校园与打卡寻宝"),
      (
        "You drop your luggage at the dorm, join your orientation group, and meet your OL. With a clue card, stamp booklet, and campus map in hand, everyone heads from IB past AB to the Library until a teammate spots the first stamp marker by the flowerbed.",
        "八月天还有点闷热，拖着行李箱办完入住，很快就被分进了迎新小组。OL 发了线索卡、集章册和校园地图，带大家从 IB 一路逛到 AB 和图书馆；刚拐过花坛，就有队友眼尖认出第一个打卡点，招呼全组围过来盖章。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:class',
      ("Mock Class in AB", "AB 试上一节课"),
      (
        "The next morning, your OL brings the group into an AB classroom to try a mock class, compare lectures with discussions, and sketch a sample timetable. Right after class, everyone heads over to CCTW for lunch and trades ideas on what to take.",
        "第二天一早，OL 带大家进了 AB 的教室试上一节课，顺便理清大课和讨论课的区别，一起拼了份示例课表。刚下课，大伙就顺路去 CCTW 吃饭，边吃边聊各自想选什么课。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:walk',
      ("Walking Campus Together", "逛遍校园认个门"),
      (
        "In the afternoon, you walk from CCTE back through dorms A–H to see who lives where, then sit by the Water Pavilion to catch the breeze. By dusk, the group chat is up and everyone already has a spot to meet after class.",
        "下午从 CCTE 一路逛回 A–H 栋宿舍，认清谁住哪一栋后，大家干脆在湖心亭边坐成一排吹风。聊到天色暗下来，小组群拉好了，连开课后下课在哪儿碰头也顺嘴约好。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:poster',
      ("Painting the Group Board", "共绘小组主题展板"),
      (
        "Easels line the CCTE atrium as every group paints its own theme board. One teammate sketches the outline, a couple more mix paint on the floor, and someone sneaks all your stamp-hunt icons into the corner.",
        "CCTE 中庭支起一排画架，每个小组都要围着自己的主题画一块展板。有人起稿，有人蹲在地上调颜料，还有人把这几天攒的打卡图案全补进了角落。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:show',
      ("Gym Talent Show", "体育馆 Talent Show"),
      (
        "The Talent Show kicks off at the gym, rows of white-draped chairs filling the hall. You carry your freshly painted board onstage; the music drops, and the front row starts clapping on the first beat.",
        "压轴的 Talent Show 在体育馆开场，场里一排排套着白椅套的椅子很有仪式感。你们抬着刚画完的展板上台，音乐一响，前排立刻跟着节奏拍起手来。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:finale',
      ("Fireworks & New Start", "烟花落幕，准备开课"),
      (
        "After the last bow, everyone heads out to the lawn for fireworks. Your stamp booklet is full and the board is covered in signatures; walking back to the dorms together, campus already feels familiar—time to pick your major and courses.",
        "最后一组谢幕，大家涌去草坪看烟花。集章册盖满了，展板上也签满了名字；一路聊着天往宿舍走回去，校园一下熟悉了不少，接下来就该选专业、选课了。"
      ),
      'life',
      0,
      0),
];

const _orientationBeats = <((String, String), (String, String))>[
  (('Day 1 · Arrival', '第一天 · 初到昆杜'), ('IB', 'IB 打卡')),
  (('Day 2 · Academics', '第二天 · 初探课堂'), ('AB', 'AB 试课')),
  (('Day 3 · New Friends', '第三天 · 认路交友'), ('Pavilion', '湖心亭')),
  (('Day 4 · Teamwork', '第四天 · 团队共创'), ('CCTE', '画展板')),
  (('Day 5 · Spotlight', '第五天 · 压轴之夜'), ('Gym', '体育馆')),
  (('Day 6 · Ready for Term', '第六天 · 迎新落幕'), ('Finale', '烟花')),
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
                              if (_done) ...[
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: surfacePanel,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: borderSubtle),
                                  ),
                                  child: Column(
                                    children: [
                                      for (final line in [
                                        context.choose(
                                          'Campus stamps collected across IB, AB & Library',
                                          'IB、AB 和图书馆集章打卡完成',
                                        ),
                                        context.choose(
                                          'Mock class in AB & first meal at CCTW',
                                          'AB 试上课与 CCTW 吃饭打卡完成',
                                        ),
                                        context.choose(
                                          'Group theme board & gym Talent Show',
                                          '小组主题展板与体育馆 Talent Show 完成',
                                        ),
                                      ])
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Padding(
                                                padding:
                                                    EdgeInsets.only(top: 2),
                                                child: Icon(
                                                  Icons.check_circle_outline,
                                                  size: 16,
                                                  color: seafoam,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  line,
                                                  style: const TextStyle(
                                                    color: softInk,
                                                    fontSize: 13.5,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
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
