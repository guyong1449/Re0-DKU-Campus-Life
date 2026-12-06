part of 'campus_event_scene.dart';

extension _EndingBackdrops on _EventPainter {
  bool _drawEndingBackdrop(Canvas c) {
    if (id == 'ending:campus_tycoon') {
      // Last light and illuminated glass under the campus building's long eave.
      box(c, 0, 34, 300, 128, 0, const Color(0xff718caa));
      box(c, 0, 100, 300, 62, 0, const Color(0xff8c9b91));
      oval(c, 257, 62, 22, 22, const Color(0xffebd4a5));
      box(c, 22, 71, 185, 65, 0, const Color(0xff465e68));
      for (var i = 0; i < 10; i++) {
        final x = 27.0 + i * 17.8;
        box(c, x, 76, 16, 37, 0,
            i.isEven ? const Color(0xffd4cf9f) : const Color(0xff9bb9b0));
        line(c, x + 8, 76, x + 8, 113, const Color(0xff718987), 1);
      }
      box(c, 14, 68, 208, 7, 1, const Color(0xffe9dfca));
      box(c, 19, 118, 191, 4, 0, const Color(0xffced0b5));
      line(c, 233, 105, 233, 147, const Color(0xff485957), 2);
      dot(c, 233, 105, 4, const Color(0xfff0d7a3));
      runner(c, const Offset(205, 147), false, true, 0, false, character,
          expression: CampusSpriteExpression.smile);
      for (final x in [218.0, 223.0]) {
        box(c, x, 126, 4, 9, 1, const Color(0xffd4dbac));
        box(c, x + 1, 124, 2, 3, 1, const Color(0xff708d79));
      }
      return true;
    }
    if (id == 'ending:broke_survivor') {
      box(c, 0, 34, 300, 128, 0, const Color(0xffe6dfc6));
      box(c, 0, 48, 300, 27, 0, const Color(0xff708b85));
      box(c, 19, 80, 86, 40, 2, const Color(0xffb9d0c5));
      box(c, 108, 80, 82, 40, 2, const Color(0xffaec6c4));
      box(c, 200, 80, 80, 40, 2, const Color(0xffb9d0c5));
      for (final x in [42.0, 68.0, 129.0, 157.0, 224.0, 251.0]) {
        line(c, x, 81, x, 118, const Color(0xff789892), 1);
      }
      box(c, 0, 122, 300, 40, 0, const Color(0xffd8cbb1));
      box(c, 62, 107, 74, 12, 2, const Color(0xff967258));
      box(c, 70, 118, 3, 30, 1, const Color(0xff866851));
      box(c, 124, 118, 3, 30, 1, const Color(0xff866851));
      oval(c, 99, 108, 24, 5, const Color(0xfff0e4c7));
      oval(c, 99, 104, 16, 5, const Color(0xffc6996f));
      runner(c, const Offset(165, 148), false, false, 0, false, character,
          expression: CampusSpriteExpression.smile);
      runner(c, const Offset(229, 143), true, false, 0, false,
          companion ?? character,
          expression: CampusSpriteExpression.talk);
      return true;
    }
    return false;
  }
}
