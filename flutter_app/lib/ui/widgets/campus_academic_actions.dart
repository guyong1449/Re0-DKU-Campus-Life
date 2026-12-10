part of 'campus_event_scene.dart';

// ── 动作层 · 学术类动作 ──
// 英文：Academic actions.
// 绘制人物：写稿解题、互评批注、跑实验、并排核对结果、调试报错、上台讲解、听讲提问、海报看图等学术动作。
// 动作枚举入口：campus_choreography.dart 的 _Activity 映射；本文件负责对应分支的人物姿势与手部道具。
// QA 重点：手不过长、笔/书/电脑贴桌面、人物不与背景展板融为一体（见方案第 5 节 A1–A7）。

extension _AcademicActions on _EventPainter {
  void _drawAcademicDisplayStand(Canvas c, Rect screen, Color frame) {
    const floor = 146.0;
    for (final x in [screen.left + 7, screen.right - 7]) {
      line(c, x, screen.bottom - 2, x, floor, frame, 2.2);
      oval(c, x, floor, 9, 3, frame);
    }
  }

  /// Draws the freestanding rolling whiteboard used by the teach-back scene.
  /// Call before the two actors so they remain in front of the room backdrop.
  void _drawRollingWhiteboardScene(Canvas c, double t) {
    const frame = Color(0xff596d69);
    const tray = Color(0xff8b795d);
    const chalk = Color(0xff557d70);

    // A narrow aluminum frame around a clean, readable white writing surface.
    _propBox(c, 91, 62, 118, 76, 2, frame);
    box(c, 95, 66, 110, 68, 1, const Color(0xfffafbf5));
    line(c, 102, 82, 157, 82, const Color(0xff77a392), 1.3);
    line(c, 102, 91, 181, 91, const Color(0xff77a392), 1.3);
    line(c, 102, 100, 168, 100, const Color(0xff77a392), 1.3);
    // Simple lesson diagram with a small marker pointer.
    oval(c, 177, 79, 18, 18, const Color(0xffdcebe2));
    line(c, 177, 79, 190, 93, chalk, 1.3);
    line(c, 101, 139, 199, 139, tray, 3);
    box(c, 135, 142, 4, 15, 1, frame);
    box(c, 161, 142, 4, 15, 1, frame);

    // Separate splayed legs terminate in two clearly visible caster wheels.
    line(c, 137, 156, 123, 170, frame, 2.6);
    line(c, 163, 156, 177, 170, frame, 2.6);
    for (final x in [120.0, 180.0]) {
      oval(c, x - 5, 167, 10, 10, frame);
      oval(c, x - 2.4, 169.6, 4.8, 4.8, const Color(0xffd3d8d3));
      line(c, x, 172, x, 174, const Color(0xff78827d), 1);
    }
    // The marker sits on the tray and gives the scene a small animated cue.
    line(c, 183 + math.sin(t * math.pi * 4) * 1.5, 137, 192, 137,
        const Color(0xffb66f58), 2);
  }

  void _drawAcademicAction(
    Canvas c, CampusSceneActivity action, double t, {
    required _SceneTabletop? tabletop,
  }) {
    final freestanding = action == CampusSceneActivity.present ||
        action == CampusSceneActivity.poster;
    if (tabletop == null && !freestanding) return;
    const paper = Color(0xfffff5d8);
    const ink = Color(0xff354840);
    const teal = Color(0xff4b8d7d);
    final pulse = math.sin(t * math.pi * 8);
    final step = (t * 7).floor();
    void sheet(double sx, double sy, double w, double h) {
      _propBox(c, sx, sy, w, h, 1, const Color(0xffd7c9a9));
      box(c, sx + 1, sy - 1, w - 2, h - 2, 0, paper);
    }

    void screen(double sx, double sy, double w, double h) {
      _propBox(c, sx, sy, w, h, 2, ink);
      box(c, sx + 2, sy + 2, w - 4, h - 5, 1, const Color(0xffc5e3d3));
      final bottom = sy + h;
      if (bottom < 127) {
        box(c, sx + w * .45, bottom - 1, w * .10, 127 - bottom + 1, .7, ink);
      }
      box(c, sx + w * .32, 126, w * .36, 1.5, .7, ink);
    }

    void ruledLines(double lx, double ly, int count, double dy, double len,
        {Color color = teal, double width = .7}) {
      for (var i = 0; i < count; i++) {
        line(c, lx, ly + i * dy, lx + len, ly + i * dy, color, width);
      }
    }

    void paintProps(Canvas c) {
      switch (action) {
      case CampusSceneActivity.write:
        sheet(128, 119, 38, 8);
        for (var i = 0; i < 3; i++) {
          line(c, 132, 121 + i * 2.0, 158 - (i % 2) * 4, 121 + i * 2.0, teal,
              .7);
        }
        final pen = 141 + (step % 3) * 2.0;
        line(c, pen - 5, 117 + pulse * .3, pen, 120, ink, 1.3);
      case CampusSceneActivity.peerReview:
        sheet(132, 118, 32, 9);
        // Keep the second book resting on the tabletop; the characters' hand
        // gestures provide the motion for this discussion scene.
        sheet(121, 116, 14, 11);
        ruledLines(136, 120, 3, 2.0, 21);
      case CampusSceneActivity.compute:
        // adventGlowingScreen 的 IDE/Terminal 由背景层自绘，抑制共享通用显示器避免叠第二台。
        final suppressSharedMonitor = const {
          'adventGlowingScreen',
          'ev_ai_neuro_quip',
          'ai_bluff_report',
        }.contains(source ?? id);
        if (!suppressSharedMonitor) {
          screen(127, 106, 45, 22);
          box(c, 122, 128, 54, 2, 1, ink);
          for (var i = 0; i < 3; i++) {
            line(c, 131 + i * 4.0, 114 + (step % 2), 133 + i * 4.0,
                114 + (step % 2), teal, 1);
          }
        }
      case CampusSceneActivity.compare:
        screen(122, 103, 56, 24);
        line(c, 150, 107, 150, 123, const Color(0xff8fa69a), .8);
        for (var side = 0; side < 2; side++) {
          final ox = side == 0 ? 126.0 : 153.0;
          for (var i = 0; i < 5; i++) {
            final yy = 122 - i * 3.0 + math.sin((i + t * 4) * 1.2) * 3;
            dot(c, ox + i * 4.0, yy, 1,
                side == 0 ? teal : const Color(0xffc17c58));
            if (i > 0) {
              final py =
                  122 - (i - 1) * 3.0 + math.sin((i - 1 + t * 4) * 1.2) * 3;
              line(c, ox + (i - 1) * 4.0, py, ox + i * 4.0, yy,
                  side == 0 ? teal : const Color(0xffc17c58), 1);
            }
          }
        }
      case CampusSceneActivity.debug:
        screen(127, 106, 45, 22);
        final bad = t < .48;
        box(c, 132, 113, bad ? 23 : 18, 2, 1,
            bad ? const Color(0xffc16d59) : teal);
        box(c, 132, 118, 26, 2, 1, teal);
        if (!bad) glyph(c, Icons.check_rounded, 163, 116, 10, teal);
      case CampusSceneActivity.present:
        _drawAcademicDisplayStand(c, const Rect.fromLTWH(121, 91, 58, 34), ink);
        _propBox(c, 121, 91, 58, 34, 2, ink);
        box(c, 124, 94, 52, 28, 1, const Color(0xfff7f8f4));
        box(c, 124, 94, 52, 5, 0, _campusBlue);
        final reveal = (t * 5).floor().clamp(0, 4);
        for (var i = 0; i < reveal; i++) {
          box(c, 130, 102 + i * 3.6, 14 + i * 5.0, 1.5, .5, teal);
        }
        box(c, 156, 102, 13, 9, 1, const Color(0xffdce9db));
        line(c, 150, 106.5, 156, 106.5, const Color(0xff8a9785), 1);
      case CampusSceneActivity.listen:
        sheet(122, 117, 30, 10);
        ruledLines(126, 119.5, 3, 2.1, 20);
        glyph(c, Icons.volume_up_rounded, 191, 92, 12, const Color(0xff748c7c));
      case CampusSceneActivity.ask:
        sheet(145, 119, 28, 8);
        ruledLines(149, 121, 2, 2.0, 16);
      case CampusSceneActivity.poster:
        _drawAcademicDisplayStand(c, const Rect.fromLTWH(109, 83, 83, 43), ink);
        _propBox(c, 109, 83, 83, 43, 1, ink);
        box(c, 112, 86, 77, 37, 0, paper);
        for (var i = 0; i < 3; i++) {
          box(c, 118 + i * 21.0, 92, 16, 13, 1,
              [teal, const Color(0xffd5a75f), const Color(0xffb97563)][i]);
          line(c, 118 + i * 21.0, 111, 132 + i * 21.0, 111,
              const Color(0xff8a9785), 1);
        }
      case CampusSceneActivity.submit:
        screen(126, 106, 43, 22);
        box(c, 132, 112, 16, 2, 1, teal);
        box(c, 132, 117, 27, 2, 1, teal);
        box(c, 154, 121, 12, 5, 1, const Color(0xff6ca184));
        if (t > .62) {
          glyph(c, Icons.check_circle_rounded, 158, 115, 10, teal);
        }
      case CampusSceneActivity.revision:
        sheet(128, 110, 43, 17);
        for (var i = 0; i < 3; i++) {
          box(c, 132, 113 + i * 4.0, 3, 3, .5, const Color(0xffb4c6b0));
          if ((step + i) % 4 != 0 || t > .76) {
            glyph(c, Icons.check_rounded, 134, 114 + i * 4.0, 6, teal);
          }
          line(c, 139, 114 + i * 4.0, 164, 114 + i * 4.0,
              const Color(0xff89958a), .7);
        }
      case CampusSceneActivity.accept:
        sheet(130, 111, 39, 16);
        if (t > .3) {
          const envelope = Rect.fromLTWH(139, 113, 22, 12);
          _propBox(c, envelope.left, envelope.top, envelope.width,
              envelope.height, 1.1, const Color(0xffe6d3aa));
          glyph(c, Icons.mark_email_read_rounded, 150, 119, 9, teal);
        }
      case CampusSceneActivity.mentor:
        screen(129, 106, 43, 22);
        for (var i = 0; i < 3; i++) {
          line(c, 134, 112 + i * 4.0, 150 + i * 3.0, 112 + i * 4.0, teal, 1);
        }
      case CampusSceneActivity.contest:
        sheet(124, 116, 17, 11);
        ruledLines(127, 118, 3, 2.2, 10);
        screen(143, 107, 33, 19);
        ruledLines(152, 114, 3, 4.0, 18, width: .8);
        box(c, 163, 117, 12, 10, 1.5, const Color(0xfffff1c9));
        glyph(c, Icons.timer_rounded, 169, 122, 8, const Color(0xffbd7958));
      case CampusSceneActivity.model:
        sheet(123, 116, 25, 11);
        ruledLines(127, 118, 3, 2.5, 15);
        screen(150, 106, 28, 20);
        for (var i = 0; i < 3; i++) {
          box(c, 155, 112 + i * 4.0, 7 + ((step + i) % 3) * 3.0, 1.5, .5, teal);
        }
      case CampusSceneActivity.interview:
        box(c, 132, 115, 19, 12, 1, const Color(0xffb6a27f));
        sheet(134, 116, 15, 9);
        ruledLines(137, 118, 3, 2.0, 8, width: .6);
        box(c, 169, 125, 9, 2, .8, ink);
        line(c, 173, 125, 173, 117, ink, 1.3);
        oval(c, 173, 115, 6, 7, const Color(0xff77928a));
      case CampusSceneActivity.meet:
        sheet(137, 118, 27, 8);
        if (t > .55) {
          glyph(c, Icons.person_add_alt_1_rounded, 201, 105, 10, teal);
        }
      case CampusSceneActivity.prototype:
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
      default:
        break;
      }
    }

    if (freestanding) {
      paintProps(c);
    } else {
      tabletop!.place(c, paintProps, artContact: const Offset(150, 127));
    }
  }
}
