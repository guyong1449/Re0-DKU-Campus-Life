part of 'campus_event_scene.dart';

extension _StoryScreenKeyframes on _EventPainter {
  void _computerWindow(Canvas c, Rect at, Color title, String label) {
    box(c, at.left, at.top, at.width, at.height, 1.1, const Color(0xffdee0d4));
    box(c, at.left, at.top, at.width, 7.6, 1.1, title);
    _featuredLabel(c, label, Offset(at.center.dx, at.top + 3.9), 5.5,
        const Color(0xfff4efdf));
  }

  void _archiveScreen(Canvas c, double p, {required bool withNotes}) {
    _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
        const Color(0xff729591), chinese ? '学长的旧档案' : 'Senior’s archive');
    box(c, 129, 87, 20, 28, 0, const Color(0xffb8c5bf));
    final selected = withNotes ? (p * 3).floor().clamp(0, 2) : 0;
    for (var i = 0; i < 3; i++) {
      final y = 90.0 + i * 8;
      if (i == selected) {
        box(c, 130, y - 1, 17, 7, .6, const Color(0xffe2d0a5));
      }
      box(c, 132, y + .8, 4, 3, .4, const Color(0xffc1926f));
      _featuredLabel(
          c, '0${i + 1}', Offset(142, y + 2.3), 4.4, const Color(0xff606c6a));
      line(c, 152, y + 2, 174 + (i % 2) * 18, y + 2, const Color(0xff829497),
          .85);
      if (withNotes) {
        line(c, 177 - i * 3.0, y + 4, 194, y + 4, const Color(0xffbd8072), .65);
      }
    }
    if (withNotes) {
      box(c, 190, 90.0 + 8 * selected, 10, 6, .6, const Color(0xffeddaac));
    }
  }

  void _enrollmentScreen(Canvas c, double selection) {
    _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
        const Color(0xff7c8eb0), chinese ? '下个 Session 选课' : 'Next session');
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 5; col++) {
        box(c, 132 + 13.2 * col, 89 + 7.8 * row, 12.1, 6.7, .5,
            const Color(0xffc7ced0));
        box(c, 132.6 + 13.2 * col, 89.6 + 7.8 * row, 10.9, 5.5, .3,
            const Color(0xffefefe4));
      }
    }
    if (selection != 0) {
      final personal = selection < 0;
      box(
          c,
          personal ? 159 : 146,
          personal ? 104.6 : 96.8,
          11.7,
          6.5,
          .5,
          (personal ? const Color(0xff9ba8c1) : const Color(0xff90ad99))
              .withValues(alpha: selection.abs().clamp(0.0, 1.0)));
    }
  }

  void _tryoutAlerts(Canvas c, double p) {
    const alerts = [
      (81.0, Color(0xff8f779b), ('Trial invite', '战队试训')),
      (97.0, Color(0xff698d91), ('Enrollment', '下学期选课')),
    ];
    for (final (y, color, text) in alerts) {
      box(c, 130, y, 70, 13.8, 1.3, const Color(0xffdbe1dc));
      box(c, 132, y + 2.2, 13, 9.4, 1, color);
      _featuredLabel(c, chinese ? text.$2 : text.$1, Offset(169, y + 4.3), 5.8,
          const Color(0xff454b58));
      line(c, 149, y + 10, 185, y + 10, const Color(0xff8d9a9a), .75);
      dot(c, 195, y + 4, 1.15, color.withValues(alpha: .68 + .31 * p));
    }
  }

  void _oldUsb(Canvas c, Offset at) {
    box(c, at.dx - 4, at.dy - 2.6, 10.2, 5.2, .7, const Color(0xff56737b));
    box(c, at.dx + 5, at.dy - 1.8, 4.4, 3.5, .45, const Color(0xffb8c3b8));
    dot(c, at.dx - 2.2, at.dy - .1, .65, const Color(0xffd2c49e));
  }

  void _storyComputer(Canvas c, double p) {
    final trial = id == 'if_esports_stage3';
    final advent = id == 'if_advent_stage3';
    final inserting = id == 'if_gluttony_stage1';
    final notes = id == 'if_gluttony_stage2';
    final archive = id.startsWith('if_gluttony_');
    final connected = inserting ? _cue(_highlightProgress(.81), .17, .66) : 1.0;
    final pull = _resultCue('if_stage3_decline:gluttony', from: .06, to: .77);
    final takeSeat = _resultCue('if_stage3_enter:advent');
    final close = _resultCue('if_stage3_decline:advent', from: .12);
    final tryout = _resultCue('if_stage3_enter:esports');
    final player = Offset(104 + 7 * takeSeat + 14 * tryout, 151);
    final driveAt = Offset(
        117 + 21 * connected - 26 * pull, 130 - 2 * connected + 18 * pull);
    final cardAt = Offset(119 + 36 * tryout, 113 + 17 * tryout);
    final rub = notes ? math.sin(p * 2 * math.pi).clamp(0.0, 1.0) : 0.0;

    final desk = _storyWorktop(c, 105, 131, 127, const Color(0xff9a8278));
    if (pull > 0) {
      box(c, 109, 139, 38, 14, 1, const Color(0xff6b5960));
      box(c, 111, 145, 34, 7.3, .8, const Color(0xffa68675));
    }
    const frame = Color(0xff4b5369);
    if (advent) {
      oval(c, 140, 108, 153, 89,
          const Color(0xff93a8d6).withValues(alpha: .15 * (1 - close)));
    }
    final top = 72.0 + 52 * close;
    final screenHeight = 54 * (1 - close) + 3;
    final mount = desk.contact(across: .47, depth: .25);
    box(c, mount.dx - 5, top + screenHeight - 1, 10,
        mount.dy - (top + screenHeight) + 1, .8, frame);
    box(c, mount.dx - 13, mount.dy - 2, 26, 2.5, .75, frame);
    _propBox(c, 122, top, 87, screenHeight, 2.2, frame);
    if (close < .97) {
      c.save();
      c.clipRect(Rect.fromLTRB(126, top + 3, 205, 123));
      box(c, 125, 76, 81, 44, 1, const Color(0xffaabfc3));
      if (trial) {
        _tryoutAlerts(c, p);
      } else if (advent) {
        box(c, 128, 80, 74, 30, 1.2, const Color(0xffe8edeb));
        if (takeSeat > .32) {
          line(c, 133, 91, 138 + 39 * takeSeat, 91, const Color(0xff607986),
              .85);
        }
        if (sceneAmbientPhase == null ||
            (timelineMilliseconds / 420).floor().isEven) {
          final x = takeSeat > .32 ? 139 + 39 * takeSeat : 133.0;
          line(c, x, 87, x, 94, const Color(0xff526a82), 1.2);
        }
      } else if (id == 'if_gluttony_stage3') {
        _enrollmentScreen(c, _resultCue('if_stage3_enter:gluttony') - pull);
      } else if (archive && connected >= .72) {
        _archiveScreen(c, p, withNotes: notes);
      } else if (!archive) {
        _ordinaryStoryScreen(c, p);
      }
      c.restore();
    }
    if (archive) _oldUsb(c, driveAt);
    if (trial) {
      final lean = _cue(_highlightProgress(.73), .05, .63);
      final mate = Offset(239 - 19 * lean, 149);
      runner(c, mate, true, false, 0, false, _partner,
          blocking: CampusActorBlocking.fixedMark,
          scale: .90,
          bagOverride: _SpriteBag.none,
          expression: CampusSpriteExpression.surprise,
          headTilt: .18 + .12 * lean,
          frontHand: CampusHandPose.desk);
    }
    runner(c, player, false, true, 0, false, character,
        scale: .90,
        seated: true,
        blocking: CampusActorBlocking.fixedMark,
        expression:
            notes ? CampusSpriteExpression.tired : CampusSpriteExpression.calm,
        headTilt: .12 + .13 * rub,
        frontHand: CampusHandPose.hold);
    if (trial && storyChoice?.id == 'if_stage3_enter:esports') {
      box(c, cardAt.dx - 7, cardAt.dy - 4, 14.8, 8.2, 1,
          const Color(0xffead8b8));
      box(c, cardAt.dx - 5.8, cardAt.dy - 2.8, 3, 5.3, .5,
          const Color(0xffa58686));
      line(c, cardAt.dx, cardAt.dy + 1.6, cardAt.dx + 5.5, cardAt.dy + 1.6,
          const Color(0xff9d9d89), .55);
    }
    desk.place(c, (canvas) {
      _propBox(canvas, -33, -5, 66, 5.1, 1, frame);
      for (var i = 0; i < 12; i++) {
        line(canvas, -30.0 + 5 * i, -3, -28.4 + 5 * i, -3,
            const Color(0xff9298a6), .6);
      }
    }, across: .52, depth: .71);
  }

  void _ordinaryStoryScreen(Canvas c, double p) {
    switch (id) {
      case 'wifi_ddl':
        _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
            const Color(0xff847b8c), chinese ? '上传中断' : 'Upload interrupted');
        box(c, 132, 92, 56, 4.6, .6, const Color(0xffaaa5a9));
        box(c, 132, 92, 55.4, 4.6, .6, const Color(0xffb0827f));
        _featuredLabel(
            c, '99%', const Offset(193, 94), 5.9, const Color(0xff685566));
        final dino = Path()
          ..moveTo(161, 104)
          ..lineTo(164, 108)
          ..lineTo(166, 108)
          ..lineTo(166, 102)
          ..lineTo(173, 102)
          ..lineTo(173, 106)
          ..lineTo(171, 106)
          ..lineTo(171, 110)
          ..lineTo(168, 110)
          ..lineTo(168, 113)
          ..lineTo(166, 113)
          ..lineTo(166, 111)
          ..lineTo(163, 111)
          ..close();
        fill(c, dino, const Color(0xff717788));
        dot(c, 171, 103.4, .45, const Color(0xffeee9d8));
      case 'lab_gpu_queue':
        _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
            const Color(0xff627488), chinese ? '实验室共享队列' : 'Lab GPU queue');
        for (var i = 0; i < 5; i++) {
          final y = 89.0 + i * 4.8;
          line(c, 132, y, 144 + 2.6 * (i % 3), y, const Color(0xff748b91), .95);
          box(c, 157, y - 1.35, 38, 2.8, .5,
              i == 4 ? const Color(0xffb48a7b) : const Color(0xffa5b0ae));
        }
        _featuredLabel(c, chinese ? '等待中' : 'Pending', const Offset(177, 111),
            4.7, const Color(0xff664c55));
      case 'local_model_todo':
        _computerWindow(c, const Rect.fromLTWH(128, 78, 75, 38),
            const Color(0xff788889), chinese ? '待办列表' : 'To-do list');
        box(c, 131, 89, 69, 9, 1, const Color(0xffe4cd9b));
        _featuredLabel(c, chinese ? '自动同步 · 草稿' : 'Auto-synced draft',
            const Offset(157, 93), 4.8, const Color(0xff6a5964));
        dot(c, 194, 93, 2, const Color(0xffa97c7a));
        for (var i = 0; i < 2; i++) {
          final y = 102.0 + i * 6;
          box(c, 133, y - 1.1, 2.6, 2.6, .35, const Color(0xff8b9b94));
          line(c, 140, y, 178, y, const Color(0xff92a29a), .75);
        }
    }
    if (p > .57) dot(c, 199, 81, .85, const Color(0xffe6cc9e));
  }
}
