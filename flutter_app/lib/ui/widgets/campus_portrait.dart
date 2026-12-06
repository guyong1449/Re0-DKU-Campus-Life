import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../theme.dart';

class CampusPortrait extends StatelessWidget {
  const CampusPortrait({
    super.key,
    required this.size,
    required this.appearance,
    this.expression,
    this.frame,
    this.resultFraming = false,
    this.resultHeight,
  });

  final double size;
  final CampusAppearance appearance;
  final CampusExpression? expression;
  final CampusPortraitFrame? frame;
  final bool resultFraming;
  final double? resultHeight;

  @override
  Widget build(BuildContext context) {
    final look = appearance.look;
    final frame = this.frame ?? appearance.frameFor(expression);
    if (resultFraming) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final height = math.min(resultHeight ?? size, constraints.maxHeight);
          final paintWidth = size * 1.60;
          return SizedBox(
            width: size,
            height: height,
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              minWidth: paintWidth,
              maxWidth: paintWidth,
              minHeight: height,
              maxHeight: height,
              child: Image.asset(
                look.resultAsset(frame),
                key: ValueKey('wata-result:${look.name}:${frame.name}'),
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => Center(
                  child: CampusPortrait(
                    size: size,
                    appearance: appearance,
                    frame: frame,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
    final (faceX, faceY) = look.faceCenter;
    final (targetFaceX, targetFaceY) = switch (look) {
      CampusPortraitLook.f03 => (.44, .54),
      CampusPortraitLook.f07 || CampusPortraitLook.m01 => (.55, .54),
      CampusPortraitLook.m05 => (.445, .60),
      _ => (.50, .54),
    };
    final sourceSide = math.max(260.0, (faceY + 7) / targetFaceY);
    final pixelsToDisplay = size / sourceSide;
    const sourceMiddle = CampusPortraitLook.sourceSide / 2;
    final image = Image.asset(
      look.asset(frame),
      key: ValueKey('wata-face:${look.name}:${frame.name}'),
      width: size,
      height: size,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    return ClipRect(
      child: Transform.translate(
        offset: Offset(
          (sourceMiddle - faceX) * pixelsToDisplay + (targetFaceX - .5) * size,
          (sourceMiddle - faceY) * pixelsToDisplay + (targetFaceY - .5) * size,
        ),
        child: Transform.scale(
          scale: CampusPortraitLook.sourceSide / sourceSide,
          child: image,
        ),
      ),
    );
  }
}

Future<CampusAppearance?> chooseCampusAppearance(
  BuildContext context,
  CampusAppearance current, {
  required bool starting,
}) =>
    Navigator.of(context).push<CampusAppearance>(
      MaterialPageRoute<CampusAppearance>(
        fullscreenDialog: true,
        builder: (_) => _CampusWardrobe(initial: current, starting: starting),
      ),
    );

const campusReservedPortraitLooks = {
    CampusPortraitLook.f04,
    CampusPortraitLook.m14,
    CampusPortraitLook.m15,
    CampusPortraitLook.m16,
};

class _CampusWardrobe extends StatefulWidget {
  const _CampusWardrobe({required this.initial, required this.starting});

  final CampusAppearance initial;
  final bool starting;

  @override
  State<_CampusWardrobe> createState() => _CampusWardrobeState();
}

class _CampusWardrobeState extends State<_CampusWardrobe> {
  late CampusAppearance _appearance = widget.starting &&
          campusReservedPortraitLooks.contains(widget.initial.look)
      ? widget.initial.withPortrait(widget.initial.look.isWoman
          ? CampusPortraitLook.f01
          : CampusPortraitLook.m03)
      : widget.initial;
  late final _looks = [
    for (final isWoman in [_appearance.look.isWoman, !_appearance.look.isWoman])
      ...CampusPortraitLook.values.where((look) =>
          look.isWoman == isWoman &&
          (!campusReservedPortraitLooks.contains(look) || (!widget.starting && look == widget.initial.look))),
  ];
  bool _confirmed = false;
  CampusPortraitLook? _smilingLook;
  Timer? _smileTimer;

  @override
  void dispose() {
    _smileTimer?.cancel();
    super.dispose();
  }

  void _select(CampusPortraitLook look) {
    _smileTimer?.cancel();
    setState(() {
      _appearance = _appearance.withPortrait(look);
      _smilingLook = look;
    });
    _smileTimer = Timer(const Duration(milliseconds: 420), () {
      if (mounted && _smilingLook == look) {
        setState(() => _smilingLook = null);
      }
    });
  }

  Future<void> _confirm() async {
    final appearance =
        _appearance.withPortrait(_appearance.look, _appearance.frameFor());
    setState(() => _confirmed = true);
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context, appearance);
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = _appearance.look;
    return Scaffold(
      key: const ValueKey('wardrobe-page'),
      backgroundColor: pageInk,
      appBar: AppBar(title: Text(context.choose('Choose a character', '选角色'))),
      body: _confirmed
          ? Center(
              child: CampusPortrait(
                key: const ValueKey('wardrobe-greeting'),
                appearance: _appearance,
                expression: CampusExpression.smile,
                size: 220,
              ),
            )
          : SafeArea(
              bottom: false,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 124,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _looks.length,
                itemBuilder: (context, index) {
                  final candidate = _looks[index];
                  final selected = look == candidate;
                  return _PortraitChoice(
                    key: ValueKey('wardrobe-look:${candidate.name}'),
                    look: candidate,
                    frame: candidate.frameFor(
                      _smilingLook == candidate
                          ? CampusExpression.smile
                          : CampusExpression.neutral,
                    ),
                    selected: selected,
                    onTap: () => _select(candidate),
                  );
                },
              ),
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: FilledButton(
          onPressed: _confirmed ? null : _confirm,
          child: Text(widget.starting
              ? context.choose('Start campus life', '开始校园生活')
              : context.choose('Save my look', '保存造型')),
        ),
      ),
    );
  }
}

class _PortraitChoice extends StatelessWidget {
  const _PortraitChoice({
    super.key,
    required this.look,
    required this.frame,
    required this.selected,
    required this.onTap,
  });

  final CampusPortraitLook look;
  final CampusPortraitFrame frame;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: context.choose(look.english, look.chinese),
      selected: selected,
      child: Material(
        color: panelLift,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2.5 : 1,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, bounds) => CampusPortrait(
              appearance:
                  CampusAppearance(portraitLook: look, portraitFrame: frame),
              size: bounds.maxHeight,
            ),
          ),
        ),
      ),
    );
  }
}
