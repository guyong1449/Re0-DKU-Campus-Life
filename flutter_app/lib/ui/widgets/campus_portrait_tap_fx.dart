part of 'campus_portrait.dart';

class _PortraitTapFxPainter extends CustomPainter {
  _PortraitTapFxPainter({
    required this.clock,
  }) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value.clamp(0.0, 1.0);
    if (t <= 0 || t >= 1 || size.isEmpty) return;
    final easeIn = Curves.easeOutCubic.transform((t / 0.22).clamp(0.0, 1.0));
    final easeOut = 1.0 -
        Curves.easeInOutCubic.transform(((t - 0.28) / 0.72).clamp(0.0, 1.0));
    final fade = (easeIn * easeOut).clamp(0.0, 1.0);
    final bloom = Curves.easeOutCubic.transform(t);

    final markCenter = Offset(size.width * .78, size.height * .20 - t * 6);
    final pulse = 1.0 + math.sin(t * math.pi * 3) * 0.12;
    final markPaint = Paint()
      ..color = const Color(0xffd09388).withValues(alpha: fade * 0.96)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.save();
    canvas.translate(markCenter.dx, markCenter.dy);
    canvas.scale(pulse);
    const r = 6.2;
    for (var q = 0; q < 4; q++) {
      canvas.save();
      canvas.rotate(q * math.pi / 2 + math.pi / 4);
      final path = Path()
        ..moveTo(2.0, -r)
        ..quadraticBezierTo(2.0, -2.0, r, -2.0);
      canvas.drawPath(path, markPaint);
      canvas.restore();
    }
    canvas.restore();
    for (var i = 0; i < 2; i++) {
      final puffPos = Offset(
        size.width * (0.20 + i * 0.08) - t * (6 + i * 4),
        size.height * (0.24 - i * 0.06) - t * (14 + i * 5),
      );
      canvas.drawCircle(
        puffPos,
        (4.4 + i * 1.4) * (0.72 + 0.40 * bloom),
        Paint()
          ..color = const Color(0xfffff5f3).withValues(alpha: fade * 0.95),
      );
      canvas.drawCircle(
        puffPos,
        (4.4 + i * 1.4) * (0.72 + 0.40 * bloom),
        Paint()
          ..color = const Color(0xffdeafa4).withValues(alpha: fade * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PortraitTapFxPainter old) =>
      old.clock != clock;
}
