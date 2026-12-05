part of 'campus_event_scene.dart';

// ── 动作层 · 学术类动作 ──
// 英文：Academic actions.
// 绘制人物：写稿解题、互评批注、跑实验、并排核对结果、调试报错、上台讲解、听讲提问、海报看图等学术动作。
// 动作枚举入口：campus_choreography.dart 的 _Activity 映射；本文件负责对应分支的人物姿势与手部道具。
// QA 重点：手不过长、笔/书/电脑贴桌面、人物不与背景展板融为一体（见方案第 5 节 A1–A7）。

extension _AcademicActions on _EventPainter {
  void _drawAcademicAction(Canvas c, String action, double t) {
    const paper = Color(0xfffff5d8);
    const ink = Color(0xff354840);
    const teal = Color(0xff4b8d7d);
    final pulse = math.sin(t * math.pi * 8);
    final step = (t * 7).floor();
    void sheet(double sx, double sy, double w, double h) {
      box(c, sx, sy, w, h, 1, const Color(0xffd7c9a9));
      box(c, sx + 1, sy - 1, w - 2, h - 2, 0, paper);
    }

    void screen(double sx, double sy, double w, double h) {
      box(c, sx, sy, w, h, 2, ink);
      box(c, sx + 2, sy + 2, w - 4, h - 5, 1, const Color(0xffc5e3d3));
      box(c, sx + w * .35, sy + h - 3, w * .3, 2, 1, ink);
    }

    switch (action) {
      case 'write':
        sheet(128, 119, 38, 8);
        for (var i = 0; i < 3; i++) {
          line(c, 132, 121 + i * 2.0, 158 - (i % 2) * 4, 121 + i * 2.0, teal,
              .7);
        }
        final pen = 141 + (step % 3) * 2.0;
        line(c, pen - 5, 117 + pulse * .3, pen, 120, ink, 1.3);
      case 'peerReview':
        sheet(132, 118, 32, 9);
        final shift = math.sin(t * math.pi * 2) * 12;
        sheet(106 + shift, 116, 20, 8);
        for (var i = 0; i < 3; i++) {
          line(c, 136, 120 + i * 2.0, 157, 120 + i * 2.0, teal, .7);
        }
      case 'compute':
        screen(127, 106, 45, 22);
        box(c, 122, 128, 54, 2, 1, ink);
        for (var i = 0; i < 3; i++) {
          line(c, 131 + i * 4.0, 114 + (step % 2), 133 + i * 4.0,
              114 + (step % 2), teal, 1);
        }
      case 'compare':
        screen(116, 104, 69, 28);
        line(c, 150, 107, 150, 128, const Color(0xff8fa69a), .8);
        for (var side = 0; side < 2; side++) {
          final ox = side == 0 ? 122.0 : 156.0;
          for (var i = 0; i < 5; i++) {
            final yy = 122 - i * 3.0 + math.sin((i + t * 4) * 1.2) * 3;
            dot(c, ox + i * 5.0, yy, 1,
                side == 0 ? teal : const Color(0xffc17c58));
            if (i > 0) {
              final py =
                  122 - (i - 1) * 3.0 + math.sin((i - 1 + t * 4) * 1.2) * 3;
              line(c, ox + (i - 1) * 5.0, py, ox + i * 5.0, yy,
                  side == 0 ? teal : const Color(0xffc17c58), 1);
            }
          }
        }
      case 'debug':
        screen(127, 106, 45, 22);
        final bad = t < .48;
        box(c, 132, 113, bad ? 23 : 18, 2, 1,
            bad ? const Color(0xffc16d59) : teal);
        box(c, 132, 118, 26, 2, 1, teal);
        if (!bad) glyph(c, Icons.check_rounded, 163, 116, 10, teal);
      case 'present':
        box(c, 121, 91, 58, 34, 2, ink);
        box(c, 124, 94, 52, 28, 1, const Color(0xfff7f8f4));
        box(c, 124, 94, 52, 5, 0, _campusBlue);
        final reveal = (t * 5).floor().clamp(0, 4);
        for (var i = 0; i < reveal; i++) {
          box(c, 130, 102 + i * 3.6, 14 + i * 5.0, 1.5, .5, teal);
        }
        box(c, 156, 102, 13, 9, 1, const Color(0xffdce9db));
        line(c, 150, 106.5, 156, 106.5, const Color(0xff8a9785), 1);
      case 'listen':
        sheet(122, 117, 30, 10);
        for (var i = 0; i < 3; i++) {
          line(c, 126, 119.5 + i * 2.1, 146, 119.5 + i * 2.1, teal, .7);
        }
        glyph(c, Icons.volume_up_rounded, 191, 92, 12, const Color(0xff748c7c));
      case 'ask':
        sheet(145, 119, 28, 8);
        for (var i = 0; i < 2; i++) {
          line(c, 149, 121 + i * 2.0, 165, 121 + i * 2.0, teal, .7);
        }
      case 'poster':
        box(c, 109, 83, 83, 43, 1, ink);
        box(c, 112, 86, 77, 37, 0, paper);
        for (var i = 0; i < 3; i++) {
          box(c, 118 + i * 21.0, 92, 16, 13, 1,
              [teal, const Color(0xffd5a75f), const Color(0xffb97563)][i]);
          line(c, 118 + i * 21.0, 111, 132 + i * 21.0, 111,
              const Color(0xff8a9785), 1);
        }
      case 'submit':
        screen(126, 106, 43, 22);
        box(c, 132, 112, 16, 2, 1, teal);
        box(c, 132, 117, 27, 2, 1, teal);
        box(c, 154, 121, 12, 5, 1, const Color(0xff6ca184));
        if (t > .62) {
          box(c, 139, 91, 43, 23, 2, const Color(0xffd8c9a7));
          box(c, 141, 92, 39, 19, 1, paper);
          glyph(c, Icons.check_circle_rounded, 160, 101, 11, teal);
          line(c, 151, 107, 169, 107, teal, 1);
        }
      case 'revision':
        sheet(128, 110, 43, 17);
        for (var i = 0; i < 3; i++) {
          box(c, 132, 113 + i * 4.0, 3, 3, .5, const Color(0xffb4c6b0));
          if ((step + i) % 4 != 0 || t > .76) {
            glyph(c, Icons.check_rounded, 134, 114 + i * 4.0, 6, teal);
          }
          line(c, 139, 114 + i * 4.0, 164, 114 + i * 4.0,
              const Color(0xff89958a), .7);
        }
      case 'accept':
        sheet(130, 111, 39, 16);
        box(c, 128, 108, 43, 3, 1, const Color(0xffd6ba7a));
        if (t > .3) {
          box(c, 136, 86, 37, 24, 2, const Color(0xffd7c9a8));
          box(c, 138, 87, 33, 20, 1, paper);
          glyph(c, Icons.mark_email_read_rounded, 154, 96, 11, teal);
          if (t > .76) {
            glyph(c, Icons.star_rounded, 127 + pulse.abs(), 89, 8,
                const Color(0xffe1b95d));
          }
        }
      case 'mentor':
        screen(129, 106, 43, 22);
        for (var i = 0; i < 3; i++) {
          line(c, 134, 112 + i * 4.0, 150 + i * 3.0, 112 + i * 4.0, teal, 1);
        }
      case 'contest':
        sheet(105, 113, 24, 12);
        for (var i = 0; i < 3; i++) {
          line(c, 108, 116 + i * 3.0, 124, 116 + i * 3.0, teal, .7);
        }
        screen(147, 108, 34, 20);
        for (var i = 0; i < 3; i++) {
          line(c, 152, 114 + i * 4.0, 170, 114 + i * 4.0, teal, .8);
        }
        box(c, 179, 98, 18, 10, 2, const Color(0xfffff1c9));
        glyph(c, Icons.timer_rounded, 188, 103, 8, const Color(0xffbd7958));
      case 'model':
        sheet(111, 115, 29, 10);
        for (var i = 0; i < 3; i++) {
          line(c, 115, 118 + i * 2.5, 134, 118 + i * 2.5, teal, .7);
        }
        screen(150, 106, 36, 22);
        for (var i = 0; i < 3; i++) {
          box(c, 155, 112 + i * 4.0, 7 + ((step + i) % 3) * 3.0, 1.5, .5, teal);
        }
      case 'interview':
        box(c, 132, 115, 19, 12, 1, const Color(0xffb6a27f));
        sheet(134, 116, 15, 9);
        for (var i = 0; i < 3; i++) {
          line(c, 137, 118 + i * 2.0, 145, 118 + i * 2.0, teal, .6);
        }
        glyph(c, Icons.mic_rounded, 177, 115, 11, const Color(0xff77928a));
      case 'meet':
        sheet(137, 118, 27, 8);
        if (t > .55) {
          glyph(c, Icons.person_add_alt_1_rounded, 201, 105, 10, teal);
        }
      case 'prototype':
        box(c, 126, 122, 48, 4, 1, const Color(0xffc6b38e));
        for (var i = 0; i < 4; i++) {
          final px = 132 + i * 10.0;
          final assembled = t > i * .2;
          box(
              c,
              px,
              assembled ? 111 + (i % 2) * 4.0 : 118,
              8,
              assembled ? 10 : 5,
              1,
              [
                teal,
                const Color(0xffd29b5f),
                const Color(0xff839d99),
                const Color(0xffbd795e)
              ][i]);
          if (assembled) dot(c, px + 4, 111 + (i % 2) * 4.0, 1, paper);
        }
    }
  }
}
