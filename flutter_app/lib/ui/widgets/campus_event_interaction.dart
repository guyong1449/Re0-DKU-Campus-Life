part of 'campus_event_scene.dart';

typedef _EventStep = (
  CampusCopy clue,
  CampusCopy left,
  CampusCopy right,
  int correct
);

const campusInteractionSteps = <String, List<_EventStep>>{
  'commonsMaze': [
    (
      ('My friend last sat by the flowers.', '朋友最后坐在花坛边。去哪里找？'),
      ('Gate', '校门'),
      ('Flower bed', '花坛'),
      1
    ),
    (
      ('The key has a blue ring.', '朋友说钥匙圈是蓝色的。'),
      ('Blue key ring', '蓝色钥匙圈'),
      ('Red ribbon', '红丝带'),
      0
    ),
  ],
  'sortRush': [
    (
      ('“I lost a bottle with a cat sticker.”', '“我丢了贴着猫咪的水杯。”'),
      ('Cat bottle', '猫咪水杯'),
      ('Striped bottle', '条纹水杯'),
      0
    ),
    (
      ('The owner confirms the sticker.', '同学认出了贴纸，该怎么登记？'),
      ('Still missing', '仍在寻找'),
      ('Returned', '已领回'),
      1
    ),
  ],
  'micEncore': [
    (
      ('The singer’s microphone is unplugged.', '歌手的话筒还没连上调音台。'),
      ('Stage light', '舞台灯'),
      ('Mic input', '话筒输入'),
      1
    ),
    (
      ('The level meter is red.', '试音时电平表冲到了红区。'),
      ('Lower gain', '调低增益'),
      ('Raise gain', '调高增益'),
      0
    ),
  ],
  // Older saves use arcadeSnake for this weekly slot.
  'arcadeSnake': [
    (
      ('There is rice left on the tray.', '餐盘上还剩一些米饭。'),
      ('Food bin', '倒入厨余桶'),
      ('Tray stack', '放到餐盘架'),
      0
    ),
    (
      ('The tray is empty. Where does it go?', '剩菜倒完了，空盘放在哪里？'),
      ('Cutlery tub', '餐具筒'),
      ('Tray rack', '餐盘架'),
      1
    ),
  ],
  'demoLab': [
    (
      ('The lab needs a comparable baseline.', '要复现上次的基线，先选实验配置。'),
      ('Same config', '沿用配置'),
      ('New config', '更换配置'),
      0
    ),
    (
      ('The run finished. Keep the evidence.', '实验跑完了，留下这次的结果。'),
      ('Clear output', '清空输出'),
      ('Save plot', '保存曲线'),
      1
    ),
  ],
};

class _EventPlayback extends StatefulWidget {
  const _EventPlayback(
      {super.key, required this.steps,
      required this.reduced,
      required this.occurrence,
      required this.onEnd,
      required this.builder});
  final List<_EventStep> steps;
  final bool reduced;
  final int occurrence;
  final VoidCallback onEnd;
  final Widget Function(
      double progress, bool pending, String? clue, Widget? controls) builder;

  @override
  State<_EventPlayback> createState() => _EventPlaybackState();
}

class _EventPlaybackState extends State<_EventPlayback> {
  int step = 0;
  int? tried;
  bool arrived = false;

  void choose(int option) {
    setState(() {
      if (option == widget.steps[step].$4) {
        step++;
        tried = null;
      } else {
        tried = option;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pending = step < widget.steps.length;
    final current = arrived && pending ? widget.steps[step] : null;
    final length = widget.reduced ? 550 : 4400;
    final portion = widget.steps.isEmpty
        ? 1.0
        : pending
            ? .45
            : .55;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: pending ? .45 : 1),
      duration: widget.steps.isEmpty
          ? campusEventTotalDuration(length,
              occurrence: widget.occurrence, reduced: widget.reduced)
          : campusEventDuration((length * portion).round(),
              occurrence: widget.occurrence),
      onEnd: pending ? () => setState(() => arrived = true) : widget.onEnd,
      builder: (context, rawValue, _) {
        final value = widget.steps.isEmpty && !widget.reduced
            ? campusEventProgress(rawValue, occurrence: widget.occurrence)
            : rawValue;
        final controls = current == null
            ? null
            : Align(
                alignment: Alignment.bottomCenter,
                child: ColoredBox(
                  color: const Color(0xfffaf8ef),
                  child: Row(children: [
                    for (final (i, option) in [current.$2, current.$3].indexed)
                      Expanded(
                          child: TextButton(
                        key: ValueKey('event-option-$i'),
                        onPressed: tried == i ? null : () => choose(i),
                        child: Text(context.choose(option.$1, option.$2),
                            textAlign: TextAlign.center),
                      )),
                  ]),
                ),
              );
        return widget.builder(
            value,
            pending,
            current == null
                ? null
                : context.choose(current.$1.$1, current.$1.$2),
            controls);
      },
    );
  }
}
