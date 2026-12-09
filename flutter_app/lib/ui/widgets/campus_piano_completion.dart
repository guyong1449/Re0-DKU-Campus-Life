part of 'campus_event_scene.dart';

extension _PianoRoom on _EventPainter {
  void _pianoRoom(Canvas c, double t) {
    c.save();
    c.clipRect(const Rect.fromLTRB(0, 34, 300, 162));

    // Compact practice booth: close side walls lead into a curtained back wall.
    box(c, 0, 34, 300, 128, 0, const Color(0xffd6c6b4));
    fill(
        c,
        Path()
          ..moveTo(0, 34)
          ..lineTo(38, 42)
          ..lineTo(38, 118)
          ..lineTo(0, 132)
          ..close(),
        const Color(0xffb39b84));
    fill(
        c,
        Path()
          ..moveTo(300, 34)
          ..lineTo(262, 42)
          ..lineTo(262, 118)
          ..lineTo(300, 132)
          ..close(),
        const Color(0xffb39b84));
    // Small acoustic panels and inset door/window details on the side walls.
    fill(
        c,
        Path()
          ..moveTo(5, 58)
          ..lineTo(31, 53)
          ..lineTo(31, 99)
          ..lineTo(5, 107)
          ..close(),
        const Color(0xff927c69));
    fill(
        c,
        Path()
          ..moveTo(8, 61)
          ..lineTo(28, 57)
          ..lineTo(28, 96)
          ..lineTo(8, 102)
          ..close(),
        const Color(0xffa99580));
    line(c, 18, 59, 18, 99, const Color(0xffc0ad98), 1);
    fill(
        c,
        Path()
          ..moveTo(269, 55)
          ..lineTo(294, 61)
          ..lineTo(294, 105)
          ..lineTo(269, 98)
          ..close(),
        const Color(0xff927c69));
    fill(
        c,
        Path()
          ..moveTo(272, 59)
          ..lineTo(291, 64)
          ..lineTo(291, 101)
          ..lineTo(272, 96)
          ..close(),
        const Color(0xffa99580));
    for (var i = 0; i < 4; i++) {
      line(c, 10 + i * 5.0, 112 - i * 1.3, 10 + i * 5.0, 119 - i * 1.3,
          const Color(0xffd3c2ae), .8);
      line(c, 274 + i * 5.0, 119 - i * 1.3, 274 + i * 5.0, 112 - i * 1.3,
          const Color(0xffd3c2ae), .8);
    }

    // Floor and converging seams emphasize the narrow room depth.
    fill(
        c,
        Path()
          ..moveTo(0, 132)
          ..lineTo(38, 118)
          ..lineTo(262, 118)
          ..lineTo(300, 132)
          ..lineTo(300, 162)
          ..lineTo(0, 162)
          ..close(),
        const Color(0xffa77e5e));
    for (var i = 0; i < 8; i++) {
      final x = i * 43.0;
      line(c, x, 132 + (x < 150 ? -x * .37 : -(300 - x) * .37), x + 8, 162,
          const Color(0xffc49a78), 1);
    }

    // A nearly full-width floor-length curtain hides all but a slim window slit.
    box(c, 37, 40, 226, 78, 1, const Color(0xff756250));
    box(c, 43, 43, 214, 74, 1, const Color(0xff607e78));
    box(c, 142, 45, 16, 70, 0, const Color(0xffc5d5ce));
    box(c, 147, 45, 6, 70, 0, const Color(0xffe5e1d3));
    line(c, 36, 39, 264, 39, const Color(0xff594a3e), 2.2);
    for (var i = 0; i < 13; i++) {
      final x = 44.0 + i * 17.0;
      final sway = math.sin(t * 3 + i * .55) * .55;
      final shade =
          i.isEven ? const Color(0xff6f9188) : const Color(0xff789990);
      fill(
          c,
          Path()
            ..moveTo(x - 5, 42)
            ..quadraticBezierTo(x + 1, 69, x - 3 + sway, 89)
            ..quadraticBezierTo(x - 1, 104, x - 4, 117)
            ..lineTo(x + 10, 117)
            ..quadraticBezierTo(x + 7 + sway, 96, x + 8, 82)
            ..quadraticBezierTo(x + 5, 60, x + 10, 42)
            ..close(),
          shade);
      line(c, x - 3, 43, x - 4 + sway, 115, const Color(0xff54766e), .9);
      line(c, x + 7, 43, x + 8 + sway, 115, const Color(0xff91aaa0), .8);
    }
    line(c, 40, 117, 260, 117, const Color(0xff506d66), 1.6);

    // Upright piano body, keyboard, music stand, and open score.
    box(c, 143, 66, 91, 55, 4, const Color(0xff523b32));
    box(c, 148, 72, 81, 43, 2, const Color(0xff76523e));
    box(c, 150, 104, 77, 12, 1, const Color(0xfff4e8cf));
    for (var i = 0; i < 14; i++) {
      final x = 151.0 + i * 5.35;
      line(c, x, 104, x, 116, const Color(0xff8d7968), .55);
      if (i % 7 != 2 && i % 7 != 6) {
        box(c, x - 1.3, 104, 2.6, 7, .5, const Color(0xff292b2c));
      }
    }
    // Music rest supports two open pages, with visible staff marks.
    fill(
        c,
        Path()
          ..moveTo(162, 69)
          ..lineTo(170, 51)
          ..lineTo(216, 51)
          ..lineTo(223, 69)
          ..close(),
        const Color(0xff4b3932));
    fill(
        c,
        Path()
          ..moveTo(169, 64)
          ..lineTo(174, 53)
          ..lineTo(194, 55)
          ..lineTo(193, 67)
          ..close(),
        const Color(0xfffff4dc));
    fill(
        c,
        Path()
          ..moveTo(195, 55)
          ..lineTo(214, 53)
          ..lineTo(219, 64)
          ..lineTo(195, 67)
          ..close(),
        const Color(0xfffff4dc));
    for (var i = 0; i < 3; i++) {
      line(c, 174, 57 + i * 3.0, 192, 59 + i * 3.0, const Color(0xffa8957e),
          .55);
      line(c, 197, 59 + i * 2.5, 214, 57 + i * 2.5, const Color(0xffa8957e),
          .55);
    }
    box(c, 148, 117, 5, 13, 1, const Color(0xff493a34));
    box(c, 222, 117, 5, 13, 1, const Color(0xff493a34));

    // Piano bench sits to the left, with clear room for the seated player.
    box(c, 124, 127, 31, 6, 2, const Color(0xff6b4938));
    box(c, 128, 133, 3, 11, 1, const Color(0xff493a34));
    box(c, 149, 133, 3, 11, 1, const Color(0xff493a34));
    c.restore();
  }
}

class _CompletionFlourish extends StatelessWidget {
  const _CompletionFlourish(
      {required this.setting,
      required this.act,
      required this.accent,
      required this.progress,
      required this.reduced});

  final CampusSetting setting;
  final EventAct act;
  final Color accent;
  final double progress;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final travel =
        reduced ? 1.0 : Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final icon = switch (setting) {
      CampusSetting.garden ||
      CampusSetting.wuhanCherryLane => Icons.eco_rounded,
      CampusSetting.theatre ||
      CampusSetting.pianoRoom =>
        Icons.music_note_rounded,
      CampusSetting.kitchen ||
      CampusSetting.workshop ||
      CampusSetting.lanterns ||
      CampusSetting.dining ||
      CampusSetting.haunted =>
        Icons.celebration_rounded,
      CampusSetting.lecture || CampusSetting.tieredHall || CampusSetting.seminarRoom ||
      CampusSetting.hybridForum => Icons.slideshow_outlined,
      CampusSetting.mediaClass || CampusSetting.screeningRoom => Icons.movie_outlined,
      CampusSetting.computerClass || CampusSetting.cubicles || CampusSetting.digitalHub => Icons.save_outlined,
      CampusSetting.lab ||
      CampusSetting.hackathon =>
        Icons.lightbulb_outline_rounded,
      CampusSetting.lake || CampusSetting.pool => Icons.auto_awesome,
      _ when act == EventAct.music => Icons.music_note_rounded,
      _ => Icons.auto_awesome,
    };
    return IgnorePointer(
      child: Transform.translate(
        offset: reduced
            ? Offset.zero
            : Offset(14 * (1 - travel), 14 * (1 - travel) - 6 * travel),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: 5,
              top: 7,
              child: Icon(icon,
                  key: const ValueKey('completion-star'),
                  size: 15,
                  color: accent)),
          Positioned(
              left: 24,
              top: 3,
              child: Icon(Icons.auto_awesome,
                  size: 8, color: Color.lerp(accent, Colors.white, .3))),
          Positioned(
              left: 17,
              top: 21,
              child: Icon(
                  icon == Icons.music_note_rounded
                      ? Icons.music_note_rounded
                      : Icons.grain_rounded,
                  size: 9,
                  color: Color.lerp(accent, Colors.white, .18))),
        ]),
      ),
    );
  }
}
