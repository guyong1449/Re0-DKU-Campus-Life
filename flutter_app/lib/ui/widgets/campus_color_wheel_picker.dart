import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';

const campusSpriteHairColorHexes = <int>[
  0xff393438,
  0xff5a4636,
  0xff765343,
  0xff965445,
  0xff483953,
  0xff646675,
  0xffa07a5a,
  0xffefc161,
  0xffed9fa7,
  0xff414856,
];

const campusSpriteSkinColorHexes = <int>[
  0xfffff2e4,
  0xfff8e1cc,
  0xfff4d4b8,
  0xffe9c2a2,
  0xffd7a882,
  0xffbc8a66,
];

const campusSpriteIrisColorHexes = <int>[
  0xff4a3c38,
  0xff8f6239,
  0xff3b6b58,
  0xff4a6f91,
  0xff525a66,
  0xff6c4b75,
  0xff9a4852,
  0xff2d2f36,
];

const campusSpriteShirtColorHexes = <int>[
  0xff2f5d4a,
  0xff4f6d5a,
  0xff3e6385,
  0xff56738c,
  0xff243b55,
  0xff2e4765,
  0xff7a2e3a,
  0xff8c3b3b,
  0xff9e7452,
  0xffcfc5b4,
  0xff454b52,
  0xff2c5b63,
  0xff26436e,
  0xff9a6e42,
  0xff614a60,
];

const campusSpriteCollarColorHexes = <int>[
  0xfff3ede0,
  0xffe9e2d0,
  0xffcbd6e2,
  0xfff2e3ce,
  0xffcfe0d6,
  0xfff0d9dc,
  0xff454b52,
  0xff263b54,
];

const campusEditorialThemeColorHexes = <int>[
  0xffe06db8,
  0xff9b72e8,
  0xffd97062,
  0xfff2a65a,
  0xff429dff,
  0xff2ec4b6,
  0xff38c985,
  0xff36b9d8,
  0xff6f68ff,
  0xffffa62b,
  0xffff755c,
  0xffffd166,
];

const campusSpriteBagColorHexes = <int>[
  0xff64736b,
  0xff7a6a5e,
  0xff5b6e80,
  0xff8c7a6b,
  0xff82718e,
  0xff996856,
  0xff77534c,
  0xffb19a69,
  0xffbb9c83,
  0xffad655f,
  0xff536882,
  0xff879b7c,
  0xff9c745c,
  0xff695975,
];

const campusSpriteClothesOptions = <(String, String, String)>[
  ('casualShirt', 'Shirt', '休闲衬衫'),
  ('knit', 'Knit', '针织毛衣'),
  ('cardigan', 'Cardigan', '开衫外套'),
  ('hoodie', 'Hoodie', '连帽卫衣'),
  ('parka', 'Parka', '冲锋外套'),
  ('blazer', 'Blazer', '学院西装'),
  ('standCollar', 'Stand-Collar Jacket', '立领外套'),
  ('tailoredSuit', 'Tailored Suit', '正装西服'),
  ('dress', 'Dress', '连衣裙'),
  ('hoodieDress', 'Hoodie Dress', '卫衣裙'),
  ('sailor', 'Sailor', '学院水手领'),
  ('scarf', 'Scarf Knit', '围巾毛衣'),
  ('rugby', 'Rugby', '条纹球衫'),
  ('varsity', 'Varsity', '棒球夹克'),
  ('track', 'Track', '运动外套'),
  ('argyle', 'Argyle', '菱格背心'),
  ('overalls', 'Overalls', '背带裤'),
  ('daisyDress', 'Daisy', '雏菊裙'),
  ('trench', 'Trench', '双排风衣'),
  ('labCoat', 'Lab coat', '实验服'),
];

const campusSpriteBagOptions = <(String, String, String)>[
  ('none', 'No Bag', '无包'),
  ('backpack', 'Backpack', '双肩包'),
  ('tote', 'Tote', '帆布托特'),
  ('sling', 'Sling', '斜挎包'),
  ('satchel', 'Satchel', '邮差包'),
];

enum CampusSpriteColorRegion {
  hair('Hair', '发色'),
  skin('Skin', '肤色'),
  iris('Eyes', '眼睛'),
  shirt('Top', '上衣'),
  collar('Collar', '领口'),
  bag('Bag', '书包');

  const CampusSpriteColorRegion(this.english, this.chinese);
  final String english;
  final String chinese;

  List<int> get presets => switch (this) {
        hair => campusSpriteHairColorHexes,
        skin => campusSpriteSkinColorHexes,
        iris => campusSpriteIrisColorHexes,
        shirt => campusSpriteShirtColorHexes,
        collar => campusSpriteCollarColorHexes,
        bag => campusSpriteBagColorHexes,
      };
}

/// Shared animated underline tab bar used by player & contact studios.
class CampusStudioNav extends StatelessWidget {
  const CampusStudioNav({
    super.key,
    required this.labels,
    required this.activeIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int activeIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / labels.length;
          return DecoratedBox(
            decoration: const BoxDecoration(
              color: panelInk,
              border: Border(bottom: BorderSide(color: cardLine)),
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      Expanded(
                        child: Semantics(
                          selected: i == activeIndex,
                          child: TextButton(
                            onPressed: () => onSelected(i),
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  i == activeIndex ? seafoam : softInk,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              minimumSize: const Size(0, 42),
                              shape: const RoundedRectangleBorder(),
                            ),
                            child: Text(
                              labels[i],
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: campusHeading.copyWith(
                                fontSize: labels.length >= 5 ? 13 : 14,
                                fontWeight: i == activeIndex
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: activeIndex * width + width * .14,
                  bottom: 0,
                  width: width * .72,
                  height: 3,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: seafoam,
                        borderRadius: BorderRadius.all(Radius.circular(3)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// Warm-paper collapsible section card used across character customization UIs
/// so color wheels, swatches, and style grids never crowd the live preview.
class CampusCollapsibleSection extends StatefulWidget {
  const CampusCollapsibleSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.initiallyExpanded = true,
    this.padding = const EdgeInsets.fromLTRB(12, 10, 12, 12),
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool initiallyExpanded;
  final EdgeInsetsGeometry padding;

  @override
  State<CampusCollapsibleSection> createState() =>
      _CampusCollapsibleSectionState();
}

class _CampusCollapsibleSectionState extends State<CampusCollapsibleSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(12),
              bottom: Radius.circular(_expanded ? 0 : 12),
            ),
            onTap: () {
              CampusAudio.playSoftTap();
              setState(() => _expanded = !_expanded);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: gameInk,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.trailing != null) ...[
                    widget.trailing!,
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 18,
                    color: softInk,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: widget.padding,
                    child: widget.child,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Circular color swatches with zero text labels.
class CampusCircularColorSwatches extends StatelessWidget {
  const CampusCircularColorSwatches({
    super.key,
    required this.colors,
    required this.selectedHex,
    required this.onSelected,
    this.dotSize = 28,
  });

  final List<int> colors;
  final int selectedHex;
  final ValueChanged<int>? onSelected;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final hex in colors)
          _CircularSwatchDot(
            color: Color(hex),
            selected: (selectedHex & 0xffffff) == (hex & 0xffffff),
            size: dotSize,
            onTap: onSelected == null
                ? null
                : () {
                    CampusAudio.playSoftTap();
                    onSelected!(hex);
                  },
          ),
      ],
    );
  }
}

class _CircularSwatchDot extends StatelessWidget {
  const _CircularSwatchDot({
    required this.color,
    required this.selected,
    required this.size,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: size,
        height: size,
        padding: EdgeInsets.all(selected ? 2.5 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: selected
              ? Border.all(color: seafoam, width: 2)
              : Border.all(
                  color: gameInk.withValues(alpha: 0.18),
                  width: 1,
                ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(
                    color: gameInk.withValues(alpha: 0.22),
                    width: 0.8,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

enum _WheelDragMode { hue, sv }

/// Photoshop-style color wheel: outer 360-degree Hue ring + inner SV square.
class CampusPsColorWheel extends StatefulWidget {
  const CampusPsColorWheel({
    super.key,
    required this.color,
    required this.onChanged,
    this.onReset,
    this.wheelSize = 176,
  });

  final Color color;
  final ValueChanged<Color>? onChanged;
  final VoidCallback? onReset;
  final double wheelSize;

  @override
  State<CampusPsColorWheel> createState() => _CampusPsColorWheelState();
}

class _CampusPsColorWheelState extends State<CampusPsColorWheel> {
  late HSVColor _hsv = HSVColor.fromColor(widget.color);
  _WheelDragMode? _dragMode;

  @override
  void didUpdateWidget(covariant CampusPsColorWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color.toARGB32() != oldWidget.color.toARGB32() &&
        widget.color.toARGB32() != _hsv.toColor().toARGB32()) {
      final incoming = HSVColor.fromColor(widget.color);
      // Preserve existing hue when saturation/value collapses to neutral.
      _hsv = incoming.saturation < 0.01
          ? incoming.withHue(_hsv.hue)
          : incoming;
    }
  }

  static const double _ringWidth = 20;

  double get _outerR => widget.wheelSize / 2;
  double get _innerR => _outerR - _ringWidth;
  double get _halfSide => (_innerR - 7) / math.sqrt2;

  void _handlePointer(Offset local, {required bool start}) {
    if (widget.onChanged == null) return;
    final center = Offset(_outerR, _outerR);
    final delta = local - center;
    if (start) {
      _dragMode = delta.distance >= _innerR - 4
          ? _WheelDragMode.hue
          : _WheelDragMode.sv;
    }
    final mode = _dragMode;
    if (mode == null) return;

    HSVColor next;
    if (mode == _WheelDragMode.hue) {
      var deg = math.atan2(delta.dy, delta.dx) * 180 / math.pi;
      if (deg < 0) deg += 360;
      next = _hsv.withHue(deg % 360);
    } else {
      final half = _halfSide;
      final side = half * 2;
      final sx = ((delta.dx + half) / side).clamp(0.0, 1.0);
      final sy = ((delta.dy + half) / side).clamp(0.0, 1.0);
      next = _hsv.withSaturation(sx).withValue(1.0 - sy);
    }
    setState(() => _hsv = next);
    widget.onChanged!(next.toColor());
  }

  String _hexText(Color c) {
    final v = c.toARGB32() & 0xffffff;
    return '#${v.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _hsv.toColor();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: currentColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: gameInk.withValues(alpha: 0.22),
                  width: 1,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _hexText(currentColor),
              style: const TextStyle(
                color: softInk,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (widget.onReset != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: softInk,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 26),
                ),
                onPressed: () {
                  CampusAudio.playSoftTap();
                  widget.onReset!();
                },
                child: Text(
                  context.choose('Reset', '还原'),
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: widget.wheelSize,
            height: widget.wheelSize,
            child: GestureDetector(
              onPanDown: (d) => _handlePointer(d.localPosition, start: true),
              onPanUpdate: (d) =>
                  _handlePointer(d.localPosition, start: false),
              onPanEnd: (_) => _dragMode = null,
              onPanCancel: () => _dragMode = null,
              child: CustomPaint(
                size: Size.square(widget.wheelSize),
                painter: _PsColorWheelPainter(
                  hsv: _hsv,
                  ringWidth: _ringWidth,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PsColorWheelPainter extends CustomPainter {
  const _PsColorWheelPainter({
    required this.hsv,
    required this.ringWidth,
  });

  final HSVColor hsv;
  final double ringWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2;
    final innerR = outerR - ringWidth;
    final midR = (outerR + innerR) / 2;

    // 1. Outer 360-degree Hue ring
    const hueColors = <Color>[
      Color(0xffff0000),
      Color(0xffffff00),
      Color(0xff00ff00),
      Color(0xff00ffff),
      Color(0xff0000ff),
      Color(0xffff00ff),
      Color(0xffff0000),
    ];
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..shader = const SweepGradient(colors: hueColors).createShader(
        Rect.fromCircle(center: center, radius: midR),
      );
    canvas.drawCircle(center, midR, ringPaint);

    // Subtle ring borders
    final ringBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = gameInk.withValues(alpha: 0.16);
    canvas.drawCircle(center, outerR - 0.5, ringBorder);
    canvas.drawCircle(center, innerR + 0.5, ringBorder);

    // 2. Inner Saturation/Value square
    final halfSide = (innerR - 7) / math.sqrt2;
    final svRect = Rect.fromCenter(
      center: center,
      width: halfSide * 2,
      height: halfSide * 2,
    );
    final pureHueColor = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();
    final satPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.white, pureHueColor],
      ).createShader(svRect);
    canvas.drawRect(svRect, satPaint);

    final valPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black],
      ).createShader(svRect);
    canvas.drawRect(svRect, valPaint);

    canvas.drawRect(
      svRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = gameInk.withValues(alpha: 0.2),
    );

    // 3. Hue indicator on outer ring
    final hueRad = hsv.hue * math.pi / 180;
    final huePos = Offset(
      center.dx + midR * math.cos(hueRad),
      center.dy + midR * math.sin(hueRad),
    );
    _drawThumb(canvas, huePos, pureHueColor, radius: 6.5);

    // 4. SV indicator inside square
    final svPos = Offset(
      svRect.left + hsv.saturation * svRect.width,
      svRect.top + (1.0 - hsv.value) * svRect.height,
    );
    _drawThumb(canvas, svPos, hsv.toColor(), radius: 6.5);
  }

  void _drawThumb(
    Canvas canvas,
    Offset pos,
    Color fill, {
    required double radius,
  }) {
    canvas.drawCircle(
      pos,
      radius + 1.2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.black.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      pos,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white,
    );
    canvas.drawCircle(
      pos,
      radius - 1.2,
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(covariant _PsColorWheelPainter oldDelegate) =>
      oldDelegate.hsv != hsv || oldDelegate.ringWidth != ringWidth;
}

/// Unified 6-region color editor shared by player, contact, and profile studios.
class CampusSpriteRegionColorEditor extends StatefulWidget {
  const CampusSpriteRegionColorEditor({
    super.key,
    required this.colorForRegion,
    required this.onColorChanged,
    this.onColorReset,
    this.regions = CampusSpriteColorRegion.values,
    this.swatchesInitiallyExpanded = true,
    this.wheelInitiallyExpanded = true,
    this.enabled = true,
  });

  final int Function(CampusSpriteColorRegion region) colorForRegion;
  final void Function(CampusSpriteColorRegion region, int hex) onColorChanged;
  final void Function(CampusSpriteColorRegion region)? onColorReset;
  final List<CampusSpriteColorRegion> regions;
  final bool swatchesInitiallyExpanded;
  final bool wheelInitiallyExpanded;
  final bool enabled;

  @override
  State<CampusSpriteRegionColorEditor> createState() =>
      _CampusSpriteRegionColorEditorState();
}

class _CampusSpriteRegionColorEditorState
    extends State<CampusSpriteRegionColorEditor> {
  late CampusSpriteColorRegion _active = widget.regions.first;

  @override
  void didUpdateWidget(covariant CampusSpriteRegionColorEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.regions.contains(_active)) {
      _active = widget.regions.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final currentHex = widget.colorForRegion(_active);
    final currentColor = Color(currentHex);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          key: const ValueKey('sprite-region-color-tabs'),
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final region in widget.regions)
              CampusColorRegionPill(
                key: ValueKey('sprite-region-${region.name}'),
                label: isZh ? region.chinese : region.english,
                color: Color(widget.colorForRegion(region)),
                selected: _active == region,
                onTap: () {
                  CampusAudio.playSoftTap();
                  setState(() => _active = region);
                },
              ),
          ],
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Swatches', '预设色板'),
          initiallyExpanded: widget.swatchesInitiallyExpanded,
          trailing: CampusColorDot(color: currentColor),
          child: CampusCircularColorSwatches(
            colors: _active.presets,
            selectedHex: currentHex,
            onSelected: widget.enabled
                ? (hex) => widget.onColorChanged(_active, hex)
                : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Color Wheel', '调色盘'),
          initiallyExpanded: widget.wheelInitiallyExpanded,
          trailing: CampusColorDot(color: currentColor),
          child: CampusPsColorWheel(
            color: currentColor,
            onChanged: widget.enabled
                ? (color) =>
                    widget.onColorChanged(_active, color.toARGB32())
                : null,
            onReset: !widget.enabled || widget.onColorReset == null
                ? null
                : () => widget.onColorReset!(_active),
          ),
        ),
      ],
    );
  }
}

class CampusColorDot extends StatelessWidget {
  const CampusColorDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: gameInk.withValues(alpha: 0.22),
          width: 0.8,
        ),
      ),
    );
  }
}

class CampusColorRegionPill extends StatelessWidget {
  const CampusColorRegionPill({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? Color.lerp(surfaceCard, seafoam, 0.16)!
          : surfaceCard,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? seafoam.withValues(alpha: 0.56)
                  : borderSubtle,
              width: selected ? 1.2 : 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CampusColorDot(color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Color.lerp(seafoam, gameInk, 0.25)
                      : softInk,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared 3-slot editorial theme palette editor (Primary / Accent / Glow).
class CampusThemePaletteColorEditor extends StatefulWidget {
  const CampusThemePaletteColorEditor({
    super.key,
    required this.paletteColors,
    required this.onColorChanged,
    this.onReset,
    this.swatchesInitiallyExpanded = false,
    this.wheelInitiallyExpanded = false,
    this.enabled = true,
  });

  final List<int> paletteColors;
  final void Function(int index, int hex) onColorChanged;
  final VoidCallback? onReset;
  final bool swatchesInitiallyExpanded;
  final bool wheelInitiallyExpanded;
  final bool enabled;

  @override
  State<CampusThemePaletteColorEditor> createState() =>
      _CampusThemePaletteColorEditorState();
}

class _CampusThemePaletteColorEditorState
    extends State<CampusThemePaletteColorEditor> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final slots = [
      (0, 'Primary', '主色'),
      (1, 'Accent', '辅色'),
      (2, 'Glow', '高光'),
    ];
    final safeIndex = _activeIndex.clamp(0, 2);
    final currentHex = safeIndex < widget.paletteColors.length
        ? widget.paletteColors[safeIndex]
        : campusEditorialThemeColorHexes[safeIndex];
    final currentColor = Color(currentHex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          key: const ValueKey('theme-palette-slot-tabs'),
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (idx, en, zh) in slots)
              CampusColorRegionPill(
                key: ValueKey('theme-palette-slot-$idx'),
                label: context.choose(en, zh),
                color: Color(
                  idx < widget.paletteColors.length
                      ? widget.paletteColors[idx]
                      : campusEditorialThemeColorHexes[idx],
                ),
                selected: safeIndex == idx,
                onTap: () {
                  CampusAudio.playSoftTap();
                  setState(() => _activeIndex = idx);
                },
              ),
          ],
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Swatches', '预设色板'),
          initiallyExpanded: widget.swatchesInitiallyExpanded,
          trailing: CampusColorDot(color: currentColor),
          child: CampusCircularColorSwatches(
            colors: campusEditorialThemeColorHexes,
            selectedHex: currentHex,
            onSelected: widget.enabled
                ? (hex) => widget.onColorChanged(safeIndex, hex)
                : null,
          ),
        ),
        const SizedBox(height: 10),
        CampusCollapsibleSection(
          title: context.choose('Color Wheel', '调色盘'),
          initiallyExpanded: widget.wheelInitiallyExpanded,
          trailing: CampusColorDot(color: currentColor),
          child: CampusPsColorWheel(
            color: currentColor,
            onChanged: widget.enabled
                ? (color) =>
                    widget.onColorChanged(safeIndex, color.toARGB32())
                : null,
            onReset: widget.enabled ? widget.onReset : null,
          ),
        ),
      ],
    );
  }
}
