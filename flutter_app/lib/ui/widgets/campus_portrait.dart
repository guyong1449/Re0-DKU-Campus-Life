import 'dart:async';
import 'dart:io';
import 'campus_custom_portrait_cropper.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_character_fx_palette.dart';
import 'campus_ending_export.dart';

part 'campus_portrait_idle.dart';
part 'campus_portrait_idle_painters.dart';
part 'campus_portrait_tap_fx.dart';


const _portraitIdleBeatMs = 3300;
const campusPortraitIdleCycleMs = 4 * _portraitIdleBeatMs;
const _portraitIdleFirstBeatMs = 1950;
const _portraitIdleBlinkBeatsMs = [
  _portraitIdleFirstBeatMs,
  _portraitIdleFirstBeatMs + _portraitIdleBeatMs,
  _portraitIdleFirstBeatMs + 2 * _portraitIdleBeatMs,
];
const _portraitIdleExpressionStartMs =
    _portraitIdleFirstBeatMs + 3 * _portraitIdleBeatMs;
const _portraitIdleExpressionHoldMs = 1350;
const _noBlinkExpressionIntervalMs = 4400;
const _noBlinkExpressionHoldMs = 2600;

// These looks alternate among existing closed-mouth expressions instead of blinking.
const _idleLooksWithoutBlink = {
  CampusPortraitLook.m03: [
    CampusPortraitFrame.a,
    CampusPortraitFrame.f,
    CampusPortraitFrame.g,
  ],
  CampusPortraitLook.f04: [
    CampusPortraitFrame.d,
    CampusPortraitFrame.e,
    CampusPortraitFrame.g,
  ],
};

({int beat, int start, int end})? _portraitExpressionWindow(
    CampusPortraitLook look, int elapsed) {
  final noBlink = _idleLooksWithoutBlink.containsKey(look);
  final interval =
      noBlink ? _noBlinkExpressionIntervalMs : campusPortraitIdleCycleMs;
  final beat = elapsed ~/ interval;
  if (noBlink && beat == 0) return null;
  final start =
      beat * interval + (noBlink ? 0 : _portraitIdleExpressionStartMs);
  final end = start +
      (noBlink ? _noBlinkExpressionHoldMs : _portraitIdleExpressionHoldMs);
  return elapsed >= start && elapsed < end
      ? (beat: beat, start: start, end: end)
      : null;
}

enum CampusPortraitAssetPose { original, blink, openHappy }

class CampusPortraitIdleCycle {
  final _random = math.Random();
  int? _beat;
  CampusPortraitFrame? _variation;

  void reset() {
    _beat = null;
    _variation = null;
  }

  (CampusPortraitFrame, CampusPortraitAssetPose) pose(
      CampusPortraitLook look, CampusPortraitFrame normal, int elapsed,
      {List<CampusPortraitFrame>? variants, bool cheerful = true}) {
    final time = elapsed % campusPortraitIdleCycleMs;
    if (_portraitIdleBlinkBeatsMs
            .any((start) => time >= start && time < start + 120) &&
        look.hasPreparedBlink(normal)) {
      return (normal, CampusPortraitAssetPose.blink);
    }
    final window = _portraitExpressionWindow(look, elapsed);
    if (window == null) return (normal, CampusPortraitAssetPose.original);
    final beat = window.beat;
    if (_beat != beat) {
      final closedMouth = _idleLooksWithoutBlink[look];
      bool differs(CampusPortraitFrame face) => face != normal;
      final candidates = variants != null && !cheerful
          ? variants.where(differs).toList()
          : closedMouth != null
              ? closedMouth.where(differs).toList()
              : (variants ?? look.happyPortraitFrames.toList())
                  .where(differs)
                  .toList();
      if (candidates.length > 1) candidates.remove(_variation);
      _variation = candidates.isEmpty
          ? null
          : candidates[_random.nextInt(candidates.length)];
      _beat = beat;
    }
    final variation = _variation;
    return (
      variation ?? normal,
      variation != null && cheerful && look.hasPreparedOpenEyes(variation)
          ? CampusPortraitAssetPose.openHappy
          : CampusPortraitAssetPose.original,
    );
  }
}

String _portraitAssetPath(
  CampusPortraitLook look,
  CampusPortraitFrame frame,
  CampusPortraitAssetPose pose, {
  bool fullBody = false,
  bool resultFraming = false,
}) {
  final hasFull = fullBody && look.hasFullPortrait(frame);
  final result = !hasFull && (fullBody || resultFraming);
  return switch (pose) {
    CampusPortraitAssetPose.blink => look.preparedEyeAsset(frame,
        closed: true, fullBody: hasFull, resultFraming: result),
    CampusPortraitAssetPose.openHappy => look.preparedEyeAsset(frame,
        closed: false, fullBody: hasFull, resultFraming: result),
    CampusPortraitAssetPose.original => hasFull
        ? look.fullAsset(frame)
        : (result ? look.resultAsset(frame) : look.asset(frame)),
  };
}

class CampusPortrait extends StatelessWidget {
  const CampusPortrait({
    super.key,
    required this.size,
    required this.appearance,
    this.expression,
    this.frame,
    this.assetPose = CampusPortraitAssetPose.original,
    this.resultFraming = false,
    this.resultHeight,
    this.fullBody = false,
  });

  final double size;
  final CampusAppearance appearance;
  final CampusExpression? expression;
  final CampusPortraitFrame? frame;
  final CampusPortraitAssetPose assetPose;
  final bool resultFraming;
  final double? resultHeight;
  final bool fullBody;

  @override
  Widget build(BuildContext context) {
    final look = appearance.look;
    final frame = this.frame ?? appearance.frameFor(expression);
    final assetPath = _portraitAssetPath(look, frame, assetPose,
        fullBody: fullBody, resultFraming: resultFraming);

    Widget buildBuiltIn() {
      if (fullBody && look.hasFullPortrait(frame)) {
        return SizedBox(
          height: resultHeight ?? size,
          child: Image.asset(
            assetPath,
            key: ValueKey('wata-full:${look.name}:${frame.name}'),
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        );
      }
      if (resultFraming || fullBody) {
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
                  assetPath,
                  key: ValueKey('wata-result:${look.name}'),
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              ),
            );
          },
        );
      }
      return ClipRect(
        child: Image.asset(
          assetPath,
          key: ValueKey('wata-face:${look.name}'),
          width: size,
          height: size,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
      );
    }

    final custom = appearance.customPortrait;
    if (custom != null && custom.isValid) {
      final customPath = fullBody
          ? (custom.sourcePath.isNotEmpty && File(custom.sourcePath).existsSync()
              ? custom.sourcePath
              : custom.bustPath)
          : (resultFraming ? custom.bustPath : custom.avatarPath);
      if (customPath.isNotEmpty && File(customPath).existsSync()) {
        final file = File(customPath);
        if (fullBody) {
          return SizedBox(
            height: resultHeight ?? size,
            child: Image.file(
              file,
              key: ValueKey('custom-full:$customPath'),
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => buildBuiltIn(),
            ),
          );
        }
        if (resultFraming) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final height =
                  math.min(resultHeight ?? size, constraints.maxHeight);
              return SizedBox(
                width: size,
                height: height,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    file,
                    key: ValueKey('custom-bust:$customPath'),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => buildBuiltIn(),
                  ),
                ),
              );
            },
          );
        }
        return ClipRect(
          child: Image.file(
            file,
            key: ValueKey('custom-face:$customPath'),
            width: size,
            height: size,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (_, __, ___) => buildBuiltIn(),
          ),
        );
      }
    }

    return buildBuiltIn();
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
          (!campusReservedPortraitLooks.contains(look) ||
              (!widget.starting && look == widget.initial.look))),
  ];
  CampusPortraitLook? _smilingLook;
  Timer? _smileTimer;
  bool _confirmed = false;

  @override
  void dispose() {
    _smileTimer?.cancel();
    super.dispose();
  }

  void _select(CampusPortraitLook look) {
    _smileTimer?.cancel();
    setState(() {
      _appearance = _appearance
          .withPortrait(look, null, true)
          .withIdleFace(look.welcomeSmileFrame);
      _smilingLook = look;
    });
    _smileTimer = Timer(const Duration(milliseconds: 420), () {
      if (mounted && _smilingLook == look) {
        setState(() => _smilingLook = null);
      }
    });
  }

  void _confirm() {
    if (_confirmed) return;
    _confirmed = true;
    final appearance = _appearance.withPortrait(
      _appearance.look,
      _appearance.idleFaceFrame ?? _appearance.look.welcomeSmileFrame,
    );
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: CampusCustomPortraitActionBar(
                appearance: _appearance,
                onChanged: (updated) => setState(() => _appearance = updated),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 124,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _looks.length,
                itemBuilder: (context, index) {
                  final candidate = _looks[index];
                  final selected =
                      !_appearance.hasCustomPortrait && look == candidate;
                  return _PortraitChoice(
                    key: ValueKey('wardrobe-look:${candidate.name}'),
                    look: candidate,
                    frame: _smilingLook == candidate
                        ? candidate.openSmileFrame
                        : candidate.welcomeSmileFrame,
                    selected: selected,
                    onTap: () => _select(candidate),
                  );
                },
              ),
            ),
          ],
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
              appearance: CampusAppearance(portraitLook: look),
              frame: frame,
              size: bounds.maxHeight,
            ),
          ),
        ),
      ),
    );
  }
}
