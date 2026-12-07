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
      ("Find the Welcome Key", "迎新寻钥匙"),
      (
        "Your orientation leader hands out a map. Follow the first clue to the lockers and spot a key tag beside the blue chairs.",
        "带队的 OL 发来一张校园地图。第一条线索指向学习区的储物柜，有人在蓝椅旁发现了一枚钥匙牌。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:class',
      ("Your First Class", "试上一节课"),
      (
        "In a white-walled classroom, your OL shows you how to choose classes and tells lectures from discussion sections. Your group makes a sample timetable.",
        "OL 把大家带进一间白墙教室，带着大家分清大课和讨论课。小组先拼了一份示例课表。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:walk',
      ("Get to Know Your Group", "跟小组去转转"),
      (
        "The group picks a spot by the water. You start a group chat and pick a place to meet after class.",
        "大家在湖边找了个地方坐下来。聊到最后，群建好了，下次下课在哪儿碰头也定了。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:poster',
      ("Make a Poster Together", "一起画一块海报"),
      (
        "Each group gets a blank standing board. One person sketches, two add color, and someone draws your key in the corner.",
        "每组领到一块空白立式展板。有人起稿，有人涂色，还有人把刚才找到的钥匙画在角落。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:show',
      ("Talent Show", "小组才艺秀"),
      (
        "The groups take turns onstage. You carry out your handmade poster; the music starts, and the first row claps along.",
        "各组轮流上台。你们把手画的海报抬上去，音乐一响，第一排就跟着拍起了手。"
      ),
      'life',
      0,
      0),
  CampusTask(
      'orientation:finale',
      ("The End of Orientation Week", "迎新周收尾"),
      (
        "After the last performance, everyone heads outside for fireworks. The key and poster are back with your group, and now you know who to ask when classes start.",
        "最后一组谢幕，大家跑到外面看烟花。钥匙找到了，海报画完了。等正式开课，遇到问题也知道找谁问。"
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
      _timer = Timer(const Duration(seconds: 7), _next);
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
                  context.choose('Campus route explored', '认路打卡完成'),
                  context.choose('Course planning practiced', '练习过选课与上课'),
                  context.choose('Poster and group show finished', '小组海报与演出完成'),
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
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('orientation-next'),
              onPressed: _next,
              child: Text(_done
                  ? context.choose('Continue to setup', '继续开局设置')
                  : context.choose('Next scene', '下一幕')),
            ),
          ]),
        ),
      ),
    );
  }
}
