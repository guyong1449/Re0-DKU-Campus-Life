part of 'campus_event_scene.dart';

extension _EventSearchScenes on _EventPainter {
  void _drawGardenSearch(Canvas c, double t) {
    const leaves = Color(0xff78986a);
    const shade = Color(0xff5e7b57);
    const keyColor = Color(0xffc79b5d);
    final find = Curves.easeInOut.transform((t / .72).clamp(0.0, 1.0));
    for (final (x, y, width) in [
      (71.0, 132.0, 66.0),
      (225.0, 133.0, 71.0),
    ]) {
      box(c, x - width / 2, y - 12, width, 15, 6, shade);
      for (var i = 0; i < 4; i++) {
        oval(c, x - width / 2 + 11 + i * 15, y - 11, 20, 12, leaves);
      }
    }
    final left = Offset(96 + find * 64, 151 - 7 * math.sin(find * math.pi));
    final right = Offset(181 + find * 25, 147 - find * 3);
    final stride = t < .70 ? .7 * math.sin(t * math.pi * 17) : 0.0;
    runner(c, left, false, true, stride, false, character,
        expression: t >= .72 ? finishFace(false) : CampusSpriteExpression.calm);
    runner(c, right, true, t < .72, stride, false, companion ?? character,
        expression: t >= .72 ? finishFace(true) : CampusSpriteExpression.calm,
        frontHand: t >= .72 ? const Offset(10, -22) : null);
    if (t >= .72) {
      glyph(c, Icons.vpn_key_rounded, right.dx - 12, right.dy - 22,
          10, keyColor);
    }
  }

  void _drawKeyboardCat(Canvas c, double t) {
    const surface = Color(0xff788d85);
    const keyboard = Color(0xff596d68);
    const fur = Color(0xffba8769);
    const stripe = Color(0xff79574a);
    box(c, 102, 125, 100, 5, 1, surface);
    for (final x in [106.0, 196.0]) {
      line(c, x, 130, x, 147, surface, 1.9);
    }
    box(c, 127, 120, 48, 5, 1, keyboard);
    for (var i = 0; i < 9; i++) {
      line(c, 131 + i * 4.9, 122, 132 + i * 4.9, 122,
          const Color(0xffc4d3c9), .65);
    }
    final breath = math.sin(t * math.pi * 4) * .55;
    final cx = 154.0, cy = 113.0 + breath;
    oval(c, cx, cy, 26, 13, fur);
    oval(c, cx - 12, cy - 4, 14, 11, fur);
    for (final x in [cx - 17, cx - 8]) {
      fill(c, Path()..moveTo(x - 2, cy - 7)..lineTo(x, cy - 14)
        ..lineTo(x + 3, cy - 7)..close(), fur);
      line(c, x - 1, cy - 4, x + 1, cy - 4, stripe, .75);
    }
    outline(c, Path()..moveTo(cx + 10, cy + 2)
      ..quadraticBezierTo(cx + 22, cy + 6, cx + 24, cy - 2 - breath),
      stripe, 2.3);
    runner(c, const Offset(112, 149), false, true, 0, false, character,
        expression: t < .4 ? CampusSpriteExpression.surprise : spriteExpression(false));
    runner(c, const Offset(208, 147), true, false, 0, false,
        companion ?? character);
  }
}

// ── 动作层 · 日常类动作 ──
// 英文：Daily life actions.
// 绘制人物：看手机通话、晾洗衣物、取外卖、调空调、操作摇杆、补觉躺卧、看猫、低头找物、倒计时、骑车、散步等日常动作。
// 动作枚举入口：campus_choreography.dart 的 _Activity 映射；本文件负责对应分支的人物姿势与手部道具。
// QA 重点：脚部落地面、物体不悬空、肢体比例正常（见方案第 5 节 A1–A7）。

extension _DailyActions on _EventPainter {
  void _drawDailyAction(
      Canvas c, String action, double t, double x, double fx) {
    const wood = Color(0xff9b7050);
    const cream = Color(0xfffff3d8);
    const green = Color(0xff54866c);
    const blue = Color(0xff6a9ba5);
    const orange = Color(0xffd68b50);
    final pulse = math.sin(t * math.pi * 8);
    final phase = t;
    final hair = switch (character) {
      CampusCharacter.blond => const Color(0xffefc161),
      CampusCharacter.bubblegum => const Color(0xffed9fa7),
      CampusCharacter.black || CampusCharacter.tan => const Color(0xff393438),
      _ => const Color(0xff765343),
    };
    final skin = switch (character.skinTone) {
      CampusSkinTone.light => const Color(0xffffd9b6),
      CampusSkinTone.tan => const Color(0xffd69e78),
      CampusSkinTone.deep => const Color(0xffaa7157),
    };

    switch (action) {
      case 'sleep':
        // Bed is a self-contained vignette; the painter's two walkers are hidden by its caller.
        oval(c, 150, 145, 164, 9, const Color(0x33776248));
        box(c, 76, 111, 149, 31, 5, wood);
        box(c, 81, 107, 140, 30, 5, cream);
        line(c, 86, 137, 84, 147, wood, 3);
        line(c, 215, 137, 218, 147, wood, 3);
        box(c, 92, 115, 47, 18, 8, const Color(0xffdbe7dc));
        // Head peeks above the quilt without drawing an extra full character.
        oval(c, 148, 121, 31, 26, hair);
        oval(c, 150, 124, 24, 19, skin);
        oval(c, 143, 114, 31, 13, hair);
        line(c, 146, 124, 151, 125, _ink, 1.2);
        final breathing = math.sin((sceneAmbientPhase ?? t) * 2 * math.pi) * 2.1;
        box(c, 126, 128 - breathing, 90, 17 + breathing, 7,
            const Color(0xff83a99a));
        box(c, 125, 126 - breathing, 86, 5, 3, const Color(0xffa8c6ad));
        for (var i = 0; i < 3; i++) {
          glyph(c, Icons.nightlight_round, 174 + i * 11.0,
              93 - i * 7.0 - pulse.abs(), 9, const Color(0xffd5a957));
        }
      case 'remote':
        box(c, 237, 56, 40, 43, 3, const Color(0xffeee8d7));
        box(c, 242, 61, 30, 32, 2, const Color(0xffd5e5df));
        line(c, 248, 69, 266, 69, blue, 1.5);
        line(c, 248, 76, 262, 76, blue, 1.5);
        dot(c, 266, 84, 2, const Color(0xff69a16d));
        line(c, x + 10, 111, 228, 78, orange, 1.5);
        box(c, x + 7, 103, 8, 18, 3, const Color(0xff495665));
        dot(c, x + 11, 107, 1.5, const Color(0xfff2d58b));
        for (var i = 0; i < 3; i++) {
          line(c, 217, 72 + i * 5.0, 224, 68 + i * 5.0, blue, 1);
        }
      case 'pickup':
        // The retrieval panel and opening compartment are one physical unit.
        const ax = 134.0, ay = 103.0;
        box(c, ax-5, 94, 58, 48, 2, blue);
        box(c, ax-2,ay-2,33,26,1,_ink);
        final open=Curves.easeOut.transform(((t-.33)/.27).clamp(0.0,1.0));
        final carried=Curves.easeInOut.transform(((t-.63)/.30).clamp(0.0,1.0));
        if (id=='noodlePickup' && open>.1) {
          final bx=ax+8-17*carried, by=ay+9+5*carried;
          box(c,bx,by,13,13,1.2,wood);
          outline(c,Path()..moveTo(bx+3,by)..quadraticBezierTo(bx+6,by-9,bx+10,by),cream,1.3);
          box(c,bx+4,by+3,4,5,.5,cream);
        }
        final door=Path()..moveTo(ax,ay)..lineTo(ax+29*(1-open),ay-5*open)..lineTo(ax+29*(1-open),ay+22-5*open)..lineTo(ax,ay+22)..close();
        fill(c,door,cream);outline(c,door,_ink,1);
        box(c,ax+33,100,12,15,1,_ink);box(c,ax+35,102,8,9,1,open>.5?green:cream);
        for(var i=0;i<6;i++){dot(c,ax+35+(i%3)*3,119+(i~/3)*3,1,cream);}
        box(c,ax-4,132,56,9,1,blue);
      case 'phone':
        final side = x < 150 ? 1.0 : -1.0;
        final px = x + side * 9;
        // 这四条画面只留桌面平放机（背景层绘制）；演员侧直立/手持手机、聊天线、
        // 来电气球与持机动效线全部不画。autumn 本就无手机道具，一并抑制。
        final suppressUprightPhone = const {
          'midnightCallScreen',
          'crisis_midnight_call',
          'phoneStorageAlbum',
          'ev_album_full',
          'lateNightMicStream',
          'ev_sleepless_friday',
          'autumnCrossroad',
          'crisis_autumn_crossroad',
        }.contains(source ?? id);
        if (!suppressUprightPhone) {
          box(c, px, 104, 12, 21, 3, const Color(0xff3c4954));
          box(c, px + 2, 107, 8, 14, 1, const Color(0xffb9d7d5));
          // Chat lines on the screen instead of a blank panel.
          for (var i = 0; i < 2; i++) {
            box(c, px + 3, 110 + i * 4, 6 - i * 2, 1.4, 1, blue);
          }
          dot(c, px + 6, 122, 1.1, cream);
          balloon(
              c, 150, 77, Icons.call_outlined, const Color(0xff5b8fb8));
          for (var i = 0; i < 3; i++) {
            final xx = x + side * (25 + i * 5);
            line(c, xx, 100 - i * 3.0, xx + side * 3, 96 - i * 3.0, blue,
                1.2);
          }
        }
      case 'wash':
        // The machine in the foreground is the background machine the walker
        // reaches: its drum turns, then stops once the cycle is over.
        final stopped = t > .34;
        box(c, 204, 87, 66, 58, 4, const Color(0xff81999a));
        box(c, 209, 92, 56, 48, 3, const Color(0xffdcebe4));
        oval(c, 238, 117, 38, 37, blue);
        oval(c, 238, 117, 29, 28, const Color(0xffd5eee6));
        c.save();
        c.translate(238, 117);
        c.rotate(stopped ? 1.2 : t * 11);
        oval(c, 0, 5, 18, 7, const Color(0xffeef7ea));
        oval(c, 0, -3, 9, 4, const Color(0xffcfe6da));
        c.restore();
        if (stopped) dot(c, 238, 117, 3, const Color(0xffeef7ea));
        line(c, 223, 94, 253, 94, _ink, 1.3);
        line(c, 244, 104, 229, 119, orange, 3);
        line(c, 229, 119, 244, 128, orange, 3);
        // The door stays shut while the drum turns, then swings aside.
        final open = Curves.easeInOut.transform(((t - .46) / .22).clamp(0.0, 1.0));
        if (open > .02) {
          final door = Path()
            ..moveTo(238, 99)
            ..lineTo(238 + 9 * open, 99 + 18 * open)
            ..lineTo(238 + 9 * open, 135 - 18 * open)
            ..lineTo(238, 135)
            ..close();
          fill(c, door, const Color(0xffc9dcd6));
          outline(c, door, _ink, 1.2);
        }
        // Once it is open, the owner lifts the clothes out of the drum.
        if (open > .55) {
          final take = Curves.easeOut.transform(((t - .62) / .30).clamp(0.0, 1.0));
          final bundleX = 228 - 22 * take, bundleY = 122 - 8 * take;
          box(c, bundleX, bundleY, 16, 9, 3, const Color(0xffd9e6dd));
          box(c, bundleX + 2, bundleY + 1, 12, 3, 1, const Color(0xffb9d2c6));
          box(c, bundleX + 1, bundleY + 9, 14, 6, 3, green);
        }
        box(c, x + 10, 104, 23, 18, 3, const Color(0xff83a99a));
      case 'dry':
        box(c, 211, 92, 64, 52, 4, const Color(0xff81999a));
        oval(c, 241, 119, 37, 36, const Color(0xffdcebe4));
        oval(c, 241, 119, 27, 26, blue);
        line(c, x + 7, 111, x + 22, 117, green, 3);
        line(c, x + 22, 117, x + 31, 110, green, 3);
        for (var i = 0; i < 3; i++) {
          line(c, x + 25 + i * 4.0, 121, x + 27 + i * 4.0, 126, blue, 1.2);
        }
        glyph(c, Icons.refresh_rounded, 195, 99 - pulse.abs() * 2, 14, orange);
      case 'payment':
        box(c, 208, 91, 62, 52, 4, const Color(0xff81999a));
        oval(c, 239, 119, 36, 34, const Color(0xffe2eee6));
        oval(c, 239, 119, 27, 25, const Color(0xff829da0));
        box(c, x + 8, 99, 23, 29, 3, const Color(0xff4d5c68));
        box(c, x + 10, 102, 19, 22, 1, const Color(0xffdceade));
        line(c, x + 13, 107, x + 25, 107, green, 1.2);
        line(c, x + 13, 112, x + 25, 112, green, 1.2);
        glyph(c, Icons.check_circle_rounded, x + 19, 119, 8, orange);
      case 'water':
        // A single planter beside the path. Feet remain on either side.
        oval(c, 160, 139, 32, 4, const Color(0x33776248));
        box(c, 145, 129, 30, 10, 2, const Color(0xff987351));
        oval(c, 160, 129, 30, 5, const Color(0xff715b44));
        for (final px in [150.0, 158.0, 168.0]) {
          line(c, px, 128, px + 1, 119, green, 1.5);
          oval(c, px, 120, 8, 4, green);
          dot(c, px + 2, 117, 2.5, const Color(0xffd58a95));
        }
        // Watering can held at the actor's side: body, lid, handle and spout.
        box(c, x + 8, 108, 19, 15, 5, blue);
        oval(c, x + 17, 107, 10, 3, blue);
        outline(c, Path()..addOval(Rect.fromLTWH(x + 3, 111, 12, 9)), blue, 2);
        line(c, x + 26, 111, x + 38, 105, blue, 2);
        oval(c, x + 39, 104, 4, 3, blue);
        for (var i = 0; i < 5; i++) {
          line(c, x + 36 + i * 3.0, 107 + (i % 2) * 2.0, x + 48 + i * 2.0,
              123 + i * 2.0, const Color(0xff66aeb2), 1.4);
        }
      case 'record':
        box(c, x + 9, 108, 20, 25, 2, cream);
        box(c, x + 9, 108, 4, 25, 1, const Color(0xff6b8d76));
        for (var i = 0; i < 3; i++) {
          line(c, x + 16, 115 + i * 5.0, x + 25, 115 + i * 5.0, wood, 1);
        }
        line(c, x + 2, 105, 128, 99, const Color(0xff5a7580), 1.2);
        dot(c, 130, 98, 3, const Color(0xffd9a353));
      case 'volunteerRun':
        box(c, 194, 112, 78, 30, 3, wood);
        line(c, 201, 140, 201, 147, _ink, 2);
        line(c, 263, 140, 263, 147, _ink, 2);
        for (var i = 0; i < 4; i++) {
          box(c, 200 + i * 17.0, 102, 14, 11, 2, i.isEven ? orange : green);
        }
        box(c, x + 7, 108, 17, 23, 4, const Color(0xffe6f2dd));
        box(c, x + 6, 106, 19, 5, 2, orange);
        glyph(c, Icons.water_drop_rounded, x + 19, 103, 9, blue);
      case 'picnic':
        c.save();
        c.translate(79, 85);
        c.scale(.47, .40);
        fill(
            c,
            Path()
              ..moveTo(75, 137)
              ..lineTo(112, 104)
              ..lineTo(222, 104)
              ..lineTo(257, 137)
              ..close(),
            const Color(0xffd6a974));
        for (var i = 0; i < 4; i++) {
          line(c, 99 + i * 36.0, 118, 120 + i * 26.0, 137,
              const Color(0xffffe4b8), 1.3);
        }
        oval(c, 135, 119, 22, 13, const Color(0xfffaf1d8));
        oval(c, 135, 118, 17, 9, const Color(0xffe0a657));
        for (var i = 0; i < 5; i++) {
          dot(c, 129 + i * 3.0, 117 + (i % 2) * 2.0, 1.3,
              const Color(0xffa65743));
        }
        box(c, 166, 112, 19, 15, 3, const Color(0xff8aaa70));
        dot(c, 175, 109, 5, const Color(0xffd97f70));
        c.restore();
      case 'tour':
        fill(
            c,
            Path()
              ..moveTo(x + 7, 119)
              ..lineTo(x + 19, 116)
              ..lineTo(x + 32, 119)
              ..lineTo(x + 34, 132)
              ..lineTo(x + 20, 129)
              ..lineTo(x + 8, 132)
              ..close(),
            cream);
        line(c, x + 19, 118, x + 20, 129, green, .8);
        line(c, x + 10, 125, x + 19, 122, blue, 1.5);
        line(c, x + 19, 122, x + 28, 126, blue, 1.5);
        dot(c, x + 28, 125, 1.8, orange);
      case 'sportsWatch':
        // Spectators see the scoreboard on posts. The game is still in progress.
        for(final post in [125.0,174.0]) {
          line(c,post,98,post,114,wood,2);
        }
        box(c,119,80,62,20,2,const Color(0xff365565));
        glyph(c,Icons.sports_soccer_rounded,150,90,8,cream);
        for(final xx in [132.0,167.0]){
          outline(c,Path()..addRect(Rect.fromLTWH(xx-2,86,4,8)),cream,1.2);
        }
      case 'travelPhoto':
        box(c, x + (x < 150 ? 8 : -24), 105, 17, 13, 3,
            const Color(0xff465566));
        oval(c, x + (x < 150 ? 16 : -16), 111, 7, 7, blue);
        for (var i = 0; i < 4; i++) {
          line(c, 184 + i * 5.0, 78, 184 + i * 5.0, 97, green, 1);
        }
        line(c, 180, 98, 211, 98, wood, 2);
        if (t > .47 && t < .54) {
          oval(c, 183, 86, 23, 23, const Color(0x88fff2bd));
        }
        glyph(c, Icons.filter_center_focus_rounded, 194, 87, 23,
            const Color(0xfff5e8c9));
      case 'exchange':
        box(c, 211, 112, 31, 30, 4, const Color(0xff657b87));
        box(c, 216, 105, 21, 9, 3, const Color(0xff657b87));
        line(c, 221, 115, 221, 139, cream, 1);
        line(c, 230, 115, 230, 139, cream, 1);
        box(c, 91, 86, 100, 49, 2, const Color(0xff768c78));
        box(c, 95, 90, 92, 41, 1, cream);
        line(c, 101, 122, 121, 117, green, 2);
        line(c, 121, 117, 143, 121, orange, 2);
        line(c, 143, 121, 174, 99, green, 2);
        glyph(c, Icons.place_rounded, 174, 98, 12, orange);
      case 'catMeet':
        final asleep = id == 'cat';
        final cx = asleep ? 210.0 : 197.0;
        final cy = asleep ? 124.0 : 141.0;
        const fur = Color(0xffbd8559), stripes = Color(0xff715044);
        if (asleep) {
          box(c, 189, 132, 41, 4, 2, wood);
          for (final leg in [192.0, 225.0]) {
            line(c, leg, 136, leg, 147, wood, 2.4);
          }
        }
        final breath = math.sin(t * math.pi * 4) * .55;
        oval(c, cx, cy + 1, 22, 13 + breath, fur);
        final hx = cx - 8, hy = cy - 5 + breath;
        oval(c, hx, hy, 13, 11, fur);
        for (final s in [-1.0, 1.0]) {
          fill(
              c,
              Path()
                ..moveTo(hx + s * 5.8, hy - 2)
                ..lineTo(hx + s * 5.8, hy - 8)
                ..lineTo(hx + s * 1.8, hy - 4)
                ..close(),
              fur);
          if (asleep) {
            line(c, hx + s * 2.7 - 1.1, hy, hx + s * 2.7 + 1.1, hy + .25,
                stripes, .85);
          } else {
            dot(c, hx + s * 2.6, hy, 1.05, stripes);
          }
        }
        dot(c, hx, hy + 2, 1, const Color(0xff965f55));
        outline(
            c,
            Path()
              ..moveTo(cx + 8, cy + 3)
              ..quadraticBezierTo(
                  cx + 19, cy + 4, cx + 14, cy - 6 + breath * 2),
            stripes,
            2.8);
        if (!asleep) {
          final leafX = cx - 17 + 3 * math.sin(t * math.pi * 4);
          oval(c, leafX, cy + 5, 5, 2, green);
          line(c, cx - 4, cy + 4, cx - 10 - pulse.abs() * 2, cy + 5, fur, 2.8);
        }
      case 'find':
        box(c, 214, 88, 57, 51, 3, const Color(0xff778a78));
        box(c, 220, 94, 45, 39, 1, cream);
        for (var i = 0; i < 3; i++) {
          line(c, 226, 101 + i * 9.0, 257, 101 + i * 9.0,
              const Color(0xffb8c6ac), 1);
        }
        final icon = id == 'boardLost'
            ? Icons.skateboarding_rounded
            : id == 'idBoardLost' || id.toLowerCase().contains('id')
                ? Icons.badge_rounded
                : id == 'keyLost'
                    ? Icons.key_rounded
                    : Icons.vpn_key_rounded;
        glyph(c, icon, 161, 135 - phase * 13, 19, const Color(0xffdda544));
        glyph(c, Icons.search_rounded, x + 12, 105, 11, blue);
      case 'countdown':
        box(c, 112, 68, 76, 37, 3, const Color(0xff4b5d5d));
        box(c, 117, 73, 66, 27, 2, const Color(0xffe5efcf));
        final seconds = (10 * (1 - phase)).ceil().clamp(0, 10);
        glyph(c, seconds == 0 ? Icons.celebration_rounded : Icons.timer_rounded,
            150, 86, 20, seconds == 0 ? orange : green);
        dot(c, 150, 90, 2.2, const Color(0xff53675a));
      case 'ride':
        for (final rider in [x, fx]) {
          final cx = rider - 13;
          const cy = 141.0;
          outline(
              c,
              Path()
                ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 13)),
              _ink,
              1.8);
          outline(
              c,
              Path()
                ..addOval(
                    Rect.fromCircle(center: Offset(cx + 25, cy), radius: 13)),
              _ink,
              1.8);
          final spin = t * math.pi * 6;
          for (final center in [Offset(cx, cy), Offset(cx + 25, cy)]) {
            line(
                c,
                center.dx - 10 * math.cos(spin),
                center.dy - 10 * math.sin(spin),
                center.dx + 10 * math.cos(spin),
                center.dy + 10 * math.sin(spin),
                const Color(0xff9caca2),
                .8);
          }
          line(c, cx, cy, cx + 20, cy - 13, green, 2);
          line(c, cx + 20, cy - 13, cx + 25, cy, green, 2);
          line(c, cx + 25, cy, cx, cy, green, 2);
          line(c, cx + 20, cy - 13, cx + 9, cy - 19, green, 2);
          line(c, cx + 9, cy - 19, cx - 2, cy - 21, wood, 2);
          line(c, cx + 20, cy - 13, cx + 26, cy - 24, green, 2);
          line(c, cx + 22, cy - 25, cx + 31, cy - 25, wood, 2);
          line(c, cx + 25, cy, cx + 12, cy + 3 * math.sin(spin), orange, 1.8);
          line(c, cx + 3, cy - 1, cx + 11, cy + 1, orange, 1.6);
        }
      case 'swim':
        // 泳道水面 + 分道浮标 + 划水涟漪；人物本体由 choreography 的 runner
        // 绘制，本分支只画水面、道具与附加水纹，配色对齐 pool 场景。
        box(c, 0, 110, 300, 32, 0, const Color(0xff78b8c5));
        for (var i = 0; i < 3; i++) {
          final ly = 116.0 + i * 8.0;
          line(c, 0, ly, 300, ly, const Color(0xffc4e1db), 1.1);
          for (var j = 0; j < 18; j++) {
            box(c, j * 17.0, ly - 1, 6, 2, .8,
                j.isEven ? const Color(0xff578b9c) : cream);
          }
        }
        for (final ax in [x, fx]) {
          oval(c, ax, 127, 26, 4, const Color(0xffdcf2ec));
          oval(c, ax + 6, 123, 14, 3, const Color(0xffbfe6e4));
          line(c, ax - 12, 129, ax - 20, 130, const Color(0xffdcf2ec), 1.3);
        }
      case 'part':
        // 分别走开：两人脚边向外的步迹浅影；人物本体由 runner 绘制，不重复画人。
        line(c, x - 10, 138, x - 22, 138, cream.withAlpha(110), 1.4);
        line(c, fx + 10, 138, fx + 22, 138, cream.withAlpha(110), 1.4);
    }
  }
}
