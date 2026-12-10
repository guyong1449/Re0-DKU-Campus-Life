part of 'campus_event_scene.dart';

const _discussionRoomDoor = CampusSceneDoor(
  opening: Rect.fromLTRB(157, 57, 208, 132),
  hingeRight: true,
  swing: 38,
  skew: 7,
  latchTopOffset: 6,
  latchBottomOffset: -12,
  panel: Color(0xffac9579),
  edge: Color(0xff776858),
  handle: Color(0xfff6e0a7),
  panelDetail: Color(0xffd4b796),
);

extension _EventSetR101 on _EventPainter {
  // ── 第七轮：R101 危机/转折事件专属背景 ──
  // 真实链路里 task.id 是 snake 事件 id（同时是注册表 key），painter 侧 source 为 null，
  // 因此分派同时匹配 id 与 sceneSource 别名；只画环境与背景道具，人物站位区留空，
  // 与 campus_scene_live 的 doorRain / microwave / wakeRush 前景 overlay 对齐，
  // 不重复绘制微波炉、门板、床铺与 runner。
  bool _r7Background(Canvas c, double t) {
    if (id == 'crisis_rainy_door') {
      _drawRainDiscussionBackdrop(c);
      return true;
    }
    final token = source ?? id;
    switch (token) {
      case 'rainyHallwayDoor':
        _r7RainyHallway(c, t);
        return true;
      case 'midnightCallScreen':
      case 'crisis_midnight_call':
        _r7MidnightCall(c, t);
        return true;
      case 'autumnCrossroad':
      case 'crisis_autumn_crossroad':
        _r7AutumnCrossroad(c, t);
        return true;
      case 'adventGlowingScreen':
      case 'ev_ai_neuro_quip':
        _r7AdventGlow(c, t);
        return true;
      case 'dormCurtainMorning':
      case 'ev_825_morning':
        _r7CurtainMorning(c, t);
        return true;
      case 'phoneStorageAlbum':
      case 'ev_album_full':
        _r7AlbumStorage(c, t);
        return true;
      default:
        return false;
    }
  }

  // 深夜十点半空食堂角落；微波炉/转盘/餐盒由 microwave overlay 绘制，
  // 背景只给暗绿瓷砖、空桌椅与偏暗吊灯，留克制的轮回异样暖光。
  void _r7CanteenMicrowave(Canvas c, double t) {
    const wall = Color(0xffd8cbb6),
        floor = Color(0xffa49282),
        tile = Color(0xff68867b),
        tileLine = Color(0x55dbe5d9),
        chair = Color(0xff7e9da5),
        table = Color(0xffeee2c9),
        wood = Color(0xff78645a),
        ink = Color(0xff4e626a),
        warm = Color(0xffefd9a8),
        cool = Color(0xff9fb8ad);
    // 食堂墙面与地面。
    box(c, 0, 34, 300, 128, 0, wall);
    _drawInteriorFloor(c, 106, floor, tiles: true);
    line(c, 0, 106, 300, 106, ink.withAlpha(80), 2);
    // 绿瓷砖 backsplash 墙裙。
    box(c, 0, 56, 300, 42, 0, tile);
    for (var gx = 12.0; gx < 300; gx += 12) {
      line(c, gx, 56, gx, 98, tileLine, .7);
    }
    for (final gy in [66.0, 76.0, 86.0, 96.0]) {
      line(c, 0, gy, 300, gy, tileLine, .7);
    }
    // 两块偏暗挂式菜单屏，吊杆落边框。
    for (final mx in [30.0]) {
      line(c, mx + 8, 34, mx + 8, 42, ink, 1.4);
      line(c, mx + 38, 34, mx + 38, 42, ink, 1.4);
      box(c, mx, 42, 46, 20, 2, ink);
      box(c, mx + 3, 45, 40, 14, 1, const Color(0xffe2d7c0));
      line(c, mx + 6, 49, mx + 38, 49, cool, 1.1);
      line(c, mx + 6, 53, mx + 32, 53, warm, 1.1);
    }
    // 暖光落在微波炉角落，冷光在左侧；顶灯压低亮度。
    line(c, 188, 34, 188, 50, ink, 1.4);
    oval(c, 188, 52, 18, 6, warm.withAlpha(90));
    dot(c, 188, 53, 2.5, const Color(0xffffe7a3));
    line(c, 52, 34, 52, 50, ink, 1.4);
    oval(c, 52, 52, 16, 5, cool.withAlpha(80));
    // 两侧空餐桌椅接地，中央/右侧留给 overlay 微波炉。
    for (final cx in [14.0, 262.0]) {
      box(c, cx, 116, 24, 4, 1, table);
      line(c, cx + 4, 120, cx + 4, 138, wood, 1.5);
      line(c, cx + 20, 120, cx + 20, 138, wood, 1.5);
      box(c, cx - 2, 122, 8, 12, 2, chair);
      oval(c, cx + 12, 140, 26, 2.4, const Color(0x2b756659));
    }
    oval(c, 188, 100, 52, 10, warm.withAlpha(38));
  }

  // 雨夜走廊：门板/把手/雨丝/runner 由 doorRain overlay 绘制；背景给墙面门套开口、
  // 透视走廊、远端大玻璃窗、夜色光晕与地面倒影，不重复画门板与内框。
  void _r7RainyHallway(Canvas c, double t) {
    const wall = Color(0xff4a5966),
        floor = Color(0xff46525c),
        frame = Color(0xff6b7672),
        recess = Color(0xff2c3741),
        glass = Color(0xff33424e),
        sky = Color(0xff2e3b47),
        halo = Color(0xffd6c69c),
        sheen = Color(0x559fb6ad),
        lineC = Color(0x9964717a);
    // 走廊墙面与湿地面。
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 108, 300, 54, 0, floor);
    box(c, 148, 50, 56, 80, 2, frame);
    box(c, 156, 55, 42, 75, 1, recess);
    line(c, 148, 50, 148, 130, frame, 2);
    line(c, 204, 50, 204, 130, frame, 2);
    // 透视：侧墙脚线与顶线向远端窗口收拢。
    line(c, 0, 108, 196, 102, lineC, 1.2);
    line(c, 300, 108, 260, 102, lineC, 1.2);
    line(c, 0, 42, 196, 46, lineC, 1.2);
    line(c, 300, 42, 260, 46, lineC, 1.2);
    // 远端大玻璃窗（靠右）：框料、夜色和柔和路灯光晕。
    box(c, 196, 44, 64, 58, 2, frame);
    box(c, 199, 47, 58, 52, 1, sky);
    line(c, 228, 47, 228, 99, frame, 1.4);
    line(c, 199, 73, 257, 73, frame, 1.2);
    oval(c, 232, 60, 22, 12, halo.withAlpha(60));
    dot(c, 232, 60, 3, halo);
    box(c, 206, 80, 12, 19, 0, glass);
    box(c, 220, 84, 10, 15, 0, glass);
    // 湿地面倒影 + 门缝冷白光梯形向左侧地面漫开。
    oval(c, 228, 116, 62, 8, sheen);
    line(c, 210, 112, 210, 134, sheen, 1);
    line(c, 246, 112, 246, 134, sheen, 1);
    fill(
        c,
        Path()
          ..moveTo(150, 108)
          ..lineTo(118, 128)
          ..lineTo(150, 128)
          ..close(),
        const Color(0x66dbe7ea));
  }

  void _drawRainDiscussionBackdrop(Canvas c) {
    const leftTop = Offset(0, 36);
    const leftFloor = Offset(0, 150);
    const cornerTop = Offset(125, 51);
    const cornerFloor = Offset(125, 113);
    const rightTop = Offset(300, 35);
    const rightFloor = Offset(300, 154);
    const trim = Color(0xffa2947e);

    box(c, 0, 34, 300, 128, 0, const Color(0xffdad4c6));
    final leftWall =
        _storyPolygon(const [leftTop, cornerTop, cornerFloor, leftFloor]);
    final rightWall =
        _storyPolygon(const [cornerTop, rightTop, rightFloor, cornerFloor]);
    for (final (wall, upper, lower) in [
      (leftWall, const Color(0xfff5eedc), const Color(0xffe0d3bc)),
      (rightWall, const Color(0xfffff7e2), const Color(0xffe9ddc2)),
    ]) {
      c.drawPath(
        wall,
        Paint()..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [upper, lower],
        ).createShader(wall.getBounds()),
      );
    }
    fill(c, _storyPolygon(const [
      leftFloor, cornerFloor, rightFloor, Offset(300, 162), Offset(0, 162),
    ]), const Color(0xffc8b393));
    line(c, 0, 36, 125, 51, const Color(0xffc2b7a1), 1);
    line(c, 125, 51, 300, 35, const Color(0xffb9ad98), 1.1);
    line(c, 125, 51, 125, 113, const Color(0xffc9baa2), 1.4);
    line(c, 0, 150, 125, 113, trim, 2);
    line(c, 125, 113, 300, 154, trim, 2);
    for (final x in [36.0, 102.0, 180.0, 256.0]) {
      line(c, 125 + (x - 125) * .34, 130, x, 162,
          const Color(0x659b866e), .7);
    }
    oval(c, 140, 153, 136, 15, const Color(0x30fff2cf));

    fill(c, _storyPolygon(const [
      Offset(88, 35), Offset(183, 35), Offset(177, 43), Offset(96, 46),
    ]), const Color(0xffbdb3a1));
    fill(c, _storyPolygon(const [
      Offset(92, 36), Offset(179, 36), Offset(174, 41), Offset(98, 44),
    ]), const Color(0xfffffdf0));

    final board = _storyPolygon(const [
      Offset(20, 54), Offset(113, 65), Offset(113, 92), Offset(20, 106),
    ]);
    fill(c, board, const Color(0xfff9f8ef));
    outline(c, board, const Color(0xff8b938c), 1.6);
    line(c, 20, 106, 113, 92, const Color(0xff75857a), 2.4);
    for (final (x, y, width) in [
      (30.0, 71.0, 34.0), (31.0, 81.0, 44.0), (31.0, 89.0, 22.0),
    ]) {
      line(c, x, y, x + width, y + (79 - y) * .22,
          const Color(0xff889a94), .9);
    }
    line(c, 77, 80, 101, 80, const Color(0xffa8ada0), .75);
    line(c, 82, 71, 82, 86, const Color(0xffa8ada0), .75);
    line(c, 83, 84, 97, 75, const Color(0xff79938c), 1.1);

    final window = _storyPolygon(const [
      Offset(220, 66), Offset(280, 60), Offset(280, 109), Offset(220, 100),
    ]);
    fill(c, window, const Color(0xff243746));
    c.save();
    c.clipPath(window);
    oval(c, 255, 82, 24, 13, const Color(0x53d6c69c));
    dot(c, 255, 82, 2.5, const Color(0xffd6c69c));
    for (final (x, y) in [(228.0, 75.0), (239.0, 86.0), (270.0, 73.0)]) {
      line(c, x, y, x - 3, y + 8, const Color(0x6084a2bc), .75);
    }
    line(c, 249, 63, 249, 104, trim, 1);
    line(c, 220, 83, 280, 86, trim, 1);
    c.restore();
    outline(c, window, trim, 2);
  }

  // 深夜书桌俯斜视角：打开的笔记本（提交界面色块）、平放桌面的来电手机、
  // 桌角水杯与集中台灯光圈。
  void _r7MidnightCall(Canvas c, double t) {
    const wall = Color(0xff30496f),
        floor = Color(0xff474362),
        wood = Color(0xffb17752),
        ink = Color(0xff243551),
        screen = Color(0xffcfe3dd),
        cool = Color(0xff9fb8ad),
        lamp = Color(0xffefd9a8);
    // 深夜宿舍墙面与木地板。
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 112, 300, 50, 0, floor);
    box(c, 248, 40, 43, 70, 1, const Color(0xff223b63));
    box(c, 251, 43, 37, 65, 0, const Color(0xff365a84));
    line(c, 269, 43, 269, 108, const Color(0xff263e64), 1.4);
    dot(c, 278, 52, 3, const Color(0xffe7d7a3));
    // 书桌台面与桌腿。
    box(c, 24, 100, 210, 5, 2, wood);
    line(c, 30, 105, 30, 138, wood, 1.8);
    line(c, 228, 105, 228, 138, wood, 1.8);
    oval(c, 129, 139, 200, 3, const Color(0x2b756659));
    // 中左打开的笔记本：底座 + 屏幕，文档/提交界面色块，无乱码。
    box(c, 56, 86, 56, 13, 2, ink);
    box(c, 58, 60, 52, 27, 2, ink);
    box(c, 61, 63, 46, 21, 1, screen);
    line(c, 65, 68, 101, 68, cool, 1.4);
    line(c, 65, 73, 95, 73, const Color(0xffb56c5e), 1.2);
    line(c, 65, 78, 99, 78, cool, 1.2);
    box(c, 65, 82, 16, 3, 1, const Color(0xff88ac9d));
    // 平放桌面的手机：来电圆环波纹 + 绿接听 / 红挂断。
    box(c, 132, 92, 30, 18, 3, ink);
    box(c, 135, 94, 24, 14, 1, const Color(0xff3a4650));
    final pulse = (((eyeTime ?? 0) / .863) % 1).clamp(0.0, 1.0);
    oval(c, 147, 101, 10 + pulse * 12, 6 + pulse * 7,
        const Color(0xff8de0cb).withValues(alpha: .50 * (1 - pulse)));
    oval(c, 147, 101, 10, 6, const Color(0x5596d2ce));
    dot(c, 147, 101, 3, screen);
    dot(c, 139, 107, 3, const Color(0xff6fae7a));
    dot(c, 155, 107, 3, const Color(0xffc16d59));
    // 桌角一杯水。
    box(c, 196, 90, 12, 10, 2, const Color(0x66cfe3dd));
    line(c, 198, 93, 206, 93, const Color(0x88ffffff), 1);
    // 台灯臂 + 集中光圈落在桌面。
    line(c, 210, 100, 210, 72, ink, 1.6);
    box(c, 204, 68, 13, 6, 2, ink);
    oval(c, 192, 103, 83, 13, lamp.withAlpha(85));
  }

  // 深秋黄昏岔路口：冷灰蓝天空、接地的远处学术楼、两条分岔石板路、左侧金黄银杏；
  // 不画深色远景柱状人影，路侧以一盏简洁路灯点缀。
  void _r7AutumnCrossroad(Canvas c, double t) {
    // 天空（低饱和冷灰蓝）。
    box(c, 0, 34, 300, 128, 0, const Color(0xff516479));
    // 远处草地与地面。
    box(c, 0, 80, 300, 72, 0, const Color(0xffa8b28a));
    // 远处 DKU 学术楼：白墙 + 玻璃条带，底部落到草地线。
    box(c, 100, 78, 100, 26, 1, const Color(0xffece3d0));
    for (var i = 0; i < 6; i++) {
      box(c, 106 + i * 15, 82, 10, 16, 0, const Color(0xffa9bfbc));
    }
    line(c, 100, 104, 200, 104, const Color(0xff8fa078), 1.2);
    // 前方分岔的两条石板路。
    fill(
        c,
        Path()
          ..moveTo(120, 104)
          ..lineTo(150, 104)
          ..lineTo(96, 146)
          ..lineTo(40, 146)
          ..close(),
        const Color(0xffcfc3aa));
    fill(
        c,
        Path()
          ..moveTo(150, 104)
          ..lineTo(180, 104)
          ..lineTo(260, 146)
          ..lineTo(204, 146)
          ..close(),
        const Color(0xffc8bc9d));
    line(c, 120, 104, 40, 146, const Color(0xffb7ab92), 1.2);
    line(c, 180, 104, 260, 146, const Color(0xffb7ab92), 1.2);
    // 左侧利落金黄银杏：树干 + 两层叶冠。
    for (final (tx, s) in [(18.0, 1.0), (48.0, .82)]) {
      line(c, tx, 104, tx, 70, const Color(0xff7d5a41), 3 * s);
      oval(c, tx, 62, 30 * s, 24 * s, const Color(0xffbfa266));
      oval(c, tx + 5, 58, 20 * s, 16 * s, const Color(0xffceba89));
    }
    // 飘落矢量秋叶。
    for (var i = 0; i < 9; i++) {
      final a = (t * .5 + i * .17) % 1;
      final x = 30 + i * 24 + math.sin(a * 6 + i) * 6;
      oval(c, x, 50 + a * 70, 3.4, 1.8, const Color(0xffc9943f));
    }
    // 路侧一盏简洁路灯（细杆 + 灯头）。
    line(c, 252, 104, 252, 74, const Color(0xff5b6462), 2);
    box(c, 247, 70, 10, 6, 2, const Color(0xff5b6462));
    dot(c, 252, 78, 1.8, const Color(0xffe8d7a4));
  }

  // 深夜工位；中左主光源 IDE+Terminal 屏幕由背景层自绘，共享 compute 显示器已抑制；
  // 背景给暗室、窗外薄雾、桌面与冷白微光溢出，克制冷峻。
  void _r7AdventGlow(Canvas c, double t) {
    const wall = Color(0xff434e57),
        floor = Color(0xff4b555c),
        wood = Color(0xff6b5d52),
        ink = Color(0xff364958),
        inkDark = Color(0xff364048),
        screenDeep = Color(0xff2a333a),
        treeBg = Color(0xff333d43),
        termBg = Color(0xff262e33),
        teal = Color(0xff618b81),
        tealLight = Color(0xff81a69c),
        terra = Color(0xffb56c5e),
        paper = Color(0xffd9cbb8),
        paperLight = Color(0xffe6ddc9),
        cursor = Color(0xfff0ddc3),
        cool = Color(0xffcfe3dd),
        mist = Color(0x559fb6b4);
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 112, 300, 50, 0, floor);
    // 远处窗户 + 深夜薄雾 + 零星远灯。
    box(c, 196, 44, 80, 52, 2, ink);
    box(c, 199, 47, 74, 46, 1, const Color(0xff2b3742));
    line(c, 236, 47, 236, 93, ink, 1.4);
    box(c, 199, 72, 74, 10, 0, mist);
    for (final dx in [206.0, 224.0, 248.0, 262.0]) {
      dot(c, dx, 66, 1.2, const Color(0xffc9b98f));
    }
    // 桌面 + 双腿落地；桌底接触阴影。
    box(c, 24, 100, 210, 5, 2, wood);
    line(c, 30, 105, 30, 138, wood, 1.8);
    line(c, 228, 105, 228, 138, wood, 1.8);
    oval(c, 129, 139, 210, 4, const Color(0x2b756659));
    oval(c, 95, 78, 112, 42, cool.withAlpha(24));
    // 中左主光源：深灰低饱和 IDE + Terminal 屏幕（背景层自绘，不依赖共享 compute 显示器）。
    box(c, 40, 54, 110, 46, 3, inkDark);
    box(c, 43, 57, 104, 40, 1, screenDeep);
    // 左侧文件树色条。
    box(c, 43, 57, 20, 40, 0, treeBg);
    const treeRows = [teal, terra, paper];
    for (var i = 0; i < 3; i++) {
      final ry = 61.0 + i * 6.0;
      dot(c, 47, ry + 1, 1.2, treeRows[i]);
      box(c, 51, ry, 9, 2, .5, treeRows[i].withAlpha(170));
    }
    line(c, 63, 57, 63, 97, inkDark, 1);
    // 主区代码语法高亮色块（雾绿 / 陶土 / 暖纸石）。
    box(c, 67, 61, 22, 2, .5, teal);
    box(c, 95, 61, 12, 2, .5, paper);
    box(c, 67, 66, 16, 2, .5, terra);
    box(c, 89, 66, 8, 2, .5, tealLight);
    box(c, 67, 71, 26, 2, .5, paperLight);
    box(c, 99, 71, 10, 2, .5, terra);
    box(c, 67, 76, 14, 2, .5, teal);
    box(c, 85, 76, 9, 2, .5, paper);
    // 底部终端命令行 + 一行高亮闪烁矩形光标。
    box(c, 67, 83, 77, 11, 0, termBg);
    box(c, 70, 86, 30, 2, 1, paper.withAlpha(180));
    final cursorOn = (t * 2).floor() % 2 == 0;
    if (cursorOn) box(c, 102, 85, 3, 5, 1, cursor);
    // 支架 + 键盘边缘。
    line(c, 85, 100, 85, 103, inkDark, 2);
    line(c, 105, 100, 105, 103, inkDark, 2);
    box(c, 66, 102, 50, 2, 1, const Color(0xff4a555c));
    for (var i = 0; i < 6; i++) {
      line(c, 70 + i * 7.5, 103, 73 + i * 7.5, 103, const Color(0xff5b6462), .8);
    }
    // 左侧空书架剪影。
    box(c, 12, 62, 18, 3, 1, const Color(0xff454f55));
    box(c, 14, 66, 8, 10, 0, const Color(0xff4f5a60));
    box(c, 24, 68, 6, 8, 0, const Color(0xff5b6462));
  }

  // 两人寝床铺视角；床体/枕头由 wakeRush overlay 绘制，背景给拉严的米白
  // 遮光床帘、帘缝清晨暖白斜光束、床头亮屏时间 08:25 与微皱被角。
  void _r7CurtainMorning(Canvas c, double t) {
    _drawDormLoft(c, CampusSceneLighting.morning);
  }

  void _r7AlbumStorage(Canvas c, double t) {
    _drawDormLoft(c, sceneLighting);
    const wood = Color(0xff896c65);
    for (var i = 0; i < 3; i++) {
      final x = 31.0 + 14 * i;
      box(c, x, 89, 10, 13, 1, const Color(0xfff8ecdb));
      box(c, x + 1, 90, 8, 8, .7,
          [const Color(0xff9db7af), const Color(0xffd19a82), const Color(0xff978ba9)][i]);
      line(c, x + 2, 98, x + 8, 98, wood, .45);
    }
  }
}
