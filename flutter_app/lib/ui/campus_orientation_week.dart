import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/models/campus_appearance.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_event_scene.dart';

const campusOrientationScenes = <CampusTask>[
  CampusTask(
      'orientation:key',
      ("Orientation Checkpoint Hunt", "迎新打卡寻宝"),
      (
        "Your OL gives the group a clue card, a stamp booklet, and a map. You follow the prompts between IB, AB, and the Library. A teammate matches the next symbol beside the flowerbed, and the group checks in.",
        "OL 发下线索卡、集章册和校园地图。大家从 IB 一路走到 AB 和图书馆，有个队友在花坛旁认出卡片上的图案，招呼全组过来打卡。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:class',
      ("Mock Class in AB", "AB 试上一节课"),
      (
        "Your OL leads the group into a white-walled Academic Building (AB) classroom to tell lectures from discussion sections and draft a sample timetable. Afterward, everyone heads over to CCTW for lunch.",
        "OL 带大家走进 AB（Academic Building）的白墙教室，手把手分清大课和讨论课，还一起拼了份示例课表。下课后，大伙顺路去 CCTW 食堂吃了顿热饭。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:walk',
      ("Walk Around Campus", "逛遍校园认个门"),
      (
        "After walking through CCTE and figuring out which of Residence Halls A through H everyone lives in, your group settles by the Water Pavilion, starts a group chat, and picks a spot to meet after class.",
        "从 CCTE 逛到各自所在的 A–H 栋宿舍，认清谁住哪一栋后，大家在湖心亭水边坐了下来。聊到最后，小组群建好了，下次下课在哪儿碰头也定了。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:poster',
      ("Paint Your Group Theme", "共绘小组主题展板"),
      (
        "In the CCTE atrium, every orientation group paints a standing board around its own theme. One teammate sketches, two add color, and someone paints the checkpoint symbols and stamp trail in the corner.",
        "在 CCTE 中庭，每组都要围绕自己的迎新主题画一块立式展板。有人起稿，有人涂色，还有人把一路集章和找到的打卡图案画在了角落。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:show',
      ("Sports Complex Talent Show", "体育馆 Talent Show"),
      (
        "Orientation Week closes with the Talent Show at the Sports Complex, where rows of white satin-draped wedding-style chairs fill the gym. You carry your handmade theme board onstage; the music hits, and the front row claps along.",
        "迎新周压轴的 Talent Show 在体育馆开场，场里摆满一排排套着白色婚礼质感丝绸椅套的椅子。你们抬着小组主题展板登台，音乐一响，前排就跟着拍起了手。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:finale',
      ("The End of Orientation Week", "迎新周收尾"),
      (
        "After the last bow at the Sports Complex, everyone heads outside for fireworks. Your stamp booklet is full, the theme board is signed, and walking back toward Residence Halls A–H, you know who to ask when classes start.",
        "体育馆里最后一组谢幕，大家涌到外面看烟花。集章册盖满了，主题展板画完了；结伴往 A–H 栋宿舍走回去时，等正式开课遇到问题也知道该找谁问。"
      ),
      'life',
      0,
      0),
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
  Timer? _timer;
  bool? _reduced;
  bool get _done => _clip == campusOrientationScenes.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced != reduced) {
      _reduced = reduced;
      _schedule();
    }
  }

  void _schedule() {
    _timer?.cancel();
    if (_reduced == false && !_done) {
      _timer = null; // Manual playback only.
    }
  }

  void _next() {
    if (_done) {
      _timer?.cancel();
      widget.onComplete();
      return;
    }
    setState(() => _clip++);
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = campusOrientationScenes[_clip];
    final title = context.choose(task.title.$1, task.title.$2);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack();
      },
      child: Scaffold(
        backgroundColor: pageInk,
        appBar: AppBar(
          title: Text(context.choose('Orientation Week', '迎新周')),
          leading: BackButton(onPressed: widget.onBack),
        ),
        body: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Column(children: [
            Expanded(
                child: ListView(key: ValueKey(task.id), children: [
              Text('${_clip + 1} / ${campusOrientationScenes.length}'),
              const SizedBox(height: 8),
              Text(title, style: campusHeading),
              const SizedBox(height: 12),
              CampusEventScene(
                key: ValueKey(task.id),
                task: task,
                title: title,
                reward: '',
                appearance: widget.appearance,
                npc: campusPersonStyle(null, 'peer:orientation-leader'),
                requirePairedCast: true,
                live: true,
                index: _clip,
                total: campusOrientationScenes.length,
                reduced: _reduced ?? true,
                onEnd: () {},
                onSkip: () {},
              ),
              const SizedBox(height: 12),
              Text(context.choose(task.detail.$1, task.detail.$2)),
              if (_done) ...[
                const SizedBox(height: 16),
                for (final line in [
                  context.choose('Campus stamps collected across IB, AB & Library', 'IB、AB 与 Library 集章打卡完成'),
                  context.choose('Mock class in AB & first meal at CCTW', 'AB 试上课与 CCTW 食堂打卡完成'),
                  context.choose('Group theme board & Sports Complex Talent Show', '小组主题展板与体育馆 Talent Show 完成'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      const Icon(Icons.check_circle_outline, size: 18),
                      const SizedBox(width: 6),
                      Expanded(child: Text(line)),
                    ]),
                  ),
              ],
            ])),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const ValueKey('orientation-next'),
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(context.choose('Continue', '继续')),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
