import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_sprite_hair_picker.dart';
import 'scene/campus_glasses_outline.dart';

class CampusGlassesShapePicker extends StatelessWidget {
  const CampusGlassesShapePicker({
    super.key,
    required this.shape,
    required this.onChanged,
    this.previewBuilder,
  });

  final CampusGlassesShape? shape;
  final ValueChanged<CampusGlassesShape?>? onChanged;
  final Widget Function(CampusGlassesShape? shape)? previewBuilder;

  @override
  Widget build(BuildContext context) {
    const labels = [
      (null, 'None', '无眼镜', 'No glasses', '不戴眼镜'),
      (CampusGlassesShape.round, 'Round', '圆框', 'Round', '圆框'),
      (CampusGlassesShape.square, 'Half-rim', '上半框', 'Upper half-frame', '上半框'),
      (CampusGlassesShape.oval, 'Oval', '椭圆框', 'Oval', '椭圆框'),
      (CampusGlassesShape.dShape, 'Flat-top', '平顶圆', 'Flat-top rounded', '平顶圆底'),
      (CampusGlassesShape.softSquare, 'Soft sq.', '圆角方', 'Rounded square', '圆角方框'),
      (CampusGlassesShape.rectangular, 'Rect', '长方框', 'Rectangle', '长方框'),
      (CampusGlassesShape.tintedRectangle, 'Tinted', '浅透框', 'Tinted rectangle', '浅透矩形'),
    ];
    final selectedShape =
        shape == CampusGlassesShape.lowerRim ? CampusGlassesShape.square : shape;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (option, shortEn, shortZh, fullEn, fullZh) in labels)
          if (previewBuilder != null)
            CampusSpriteOptionTile(
              key: ValueKey('campus-glasses-shape-${option?.name ?? "none"}'),
              label: context.choose(shortEn, shortZh),
              tooltip: context.choose(fullEn, fullZh),
              selected: option == selectedShape,
              width: 64,
              previewHeight: 46,
              onTap: onChanged == null
                  ? null
                  : () {
                      CampusAudio.playSoftTap();
                      onChanged!(option);
                    },
              child: previewBuilder!(option),
            )
          else
            IconButton(
              key: ValueKey('campus-glasses-shape-${option?.name ?? "none"}'),
              tooltip: context.choose(fullEn, fullZh),
              isSelected: option == selectedShape,
              style: campusPaperToolStyle(selected: option == selectedShape),
              icon: option == null
                  ? const Icon(Icons.block_outlined, size: 20)
                  : CustomPaint(
                      size: const Size(29, 17), painter: _FrameGlyph(option)),
              onPressed: onChanged == null
                  ? null
                  : () {
                      CampusAudio.playSoftTap();
                      onChanged!(option);
                    },
            ),
      ],
    );
  }
}

class _FrameGlyph extends CustomPainter {
  const _FrameGlyph(this.shape);

  final CampusGlassesShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final (width, height) = switch (shape) {
      CampusGlassesShape.round => (10.0, 9.0),
      CampusGlassesShape.square || CampusGlassesShape.lowerRim => (9.7, 9.0),
      CampusGlassesShape.oval => (11.1, 6.6),
      CampusGlassesShape.rectangular => (11.0, 6.6),
      CampusGlassesShape.tintedRectangle => (10.5, 7.5),
      CampusGlassesShape.dShape => (10.5, 8.5),
      CampusGlassesShape.softSquare => (9.8, 8.8),
    };
    final center = size.height / 2;
    final paint = Paint()
      ..color = shape == CampusGlassesShape.tintedRectangle
          ? Color.lerp(gameInk, const Color(0xff728e8b), .42)!
          : gameInk
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;
    final left = Rect.fromCenter(
        center: Offset(size.width / 4, center), width: width, height: height);
    final right = left.shift(Offset(size.width / 2, 0));
    canvas.drawPath(campusUpperRimGlassesOutline(left, right, shape), paint);
  }

  @override
  bool shouldRepaint(covariant _FrameGlyph oldDelegate) =>
      oldDelegate.shape != shape;
}
