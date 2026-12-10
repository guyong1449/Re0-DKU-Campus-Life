part of 'campus_event_scene.dart';

extension _SpaceRoomPainterExtended on _SpaceRoomPainter {
  void drawExtended() {
    switch (room) {
      case CampusSetting.atrium:
        indoor(_SpaceRoomPainter.linen);
        glazing(30, 34, 238, 67, 9);
        for (final x in [16.0, 87.0, 206.0, 276.0]) {
          rect(x, 34, 5, 68, _SpaceRoomPainter.plaster);
        }
        for (final y in [52.0, 76.0]) {
          rect(0, y, 84, 5, _SpaceRoomPainter.timber);
          rect(210, y, 90, 5, _SpaceRoomPainter.timber);
          for (final x in [4.0, 26.0, 48.0, 70.0, 215.0, 240.0, 266.0, 292.0]) {
            rect(x, y - 9, 1.2, 9, _SpaceRoomPainter.metal);
          }
          line(c, 0, y - 9, 83, y - 9, _SpaceRoomPainter.metal, 1);
          line(c, 210, y - 9, 300, y - 9, _SpaceRoomPainter.metal, 1);
        }
        for (var i = 0; i < 6; i++) {
          rect(114 + i * 4, 95 - i * 4, 90 - i * 8, 4, _SpaceRoomPainter.timber);
        }
        // 一层沙发组团：左侧深蓝双人沙发 + 绿椅 + 白圆桌；右侧蓝绿黄模块化
        // 座席（对照 08-07 蓝绿沙发、08-09 蓝黄绿模块化沙发+白色小圆桌）。
        // 组团贴背景两侧布置，留出中央前景站位。
        contact(10, 107, 66);
        sofa(10, 86, 66, const Color(0xff2f4f86), _SpaceRoomPainter.forest);
        chair(86, 96, _SpaceRoomPainter.forest);
        roundTable(60, 100, 22, _SpaceRoomPainter.linen);
        contact(216, 107, 44);
        sofa(216, 87, 44, _SpaceRoomPainter.mint, _SpaceRoomPainter.forest);
        rect(262, 92, 22, 14, _SpaceRoomPainter.ochre, 3);
        rect(264, 104, 3, 3, _SpaceRoomPainter.edge);
        roundTable(196, 100, 20, _SpaceRoomPainter.linen);
      case CampusSetting.readingWindows:
        indoor();
        // Floor-to-ceiling glazing along the back, split by white square
        // columns (04-02 落地窗阅览区彩色吊灯 / 04-03 阅览区黄椅长桌).
        glazing(0, 34, 300, 62, 10);
        for (final col in [28.0, 86.0, 144.0, 202.0, 260.0]) {
          rect(col, 34, 4, 74, _SpaceRoomPainter.plaster);
        }
        // White guardrail along the window at table height (04-03).
        line(c, 0, 88, 300, 88, _SpaceRoomPainter.plaster, 1.6);
        for (final rx in [20.0, 70.0, 120.0, 170.0, 220.0, 270.0]) {
          rect(rx, 80, 1.4, 8, _SpaceRoomPainter.plaster);
        }
        // Triangular pendants alternate navy, _SpaceRoomPainter.mint, yellow and blue, staggered
        // in depth like the reference row.
        final pendantTones = [
          const Color(0xff3d5a8c),
          _SpaceRoomPainter.mint,
          _SpaceRoomPainter.ochre,
          const Color(0xff5b8fb8),
          _SpaceRoomPainter.forest
        ];
        final drops = [46.0, 53.0, 46.0, 53.0, 48.0];
        for (var i = 0; i < 5; i++) {
          pendant(34 + i * 58.0, drops[i], pendantTones[i]);
        }
        // Two long light-wood tables with yellow chairs by the window.
        for (final dx in [18.0, 156.0]) {
          contact(dx, 107, 126);
          desk(dx, 94, 126, _SpaceRoomPainter.linen);
          chair(dx + 12, 96, _SpaceRoomPainter.ochre);
          chair(dx + 62, 96, _SpaceRoomPainter.ochre);
          chair(dx + 96, 96, _SpaceRoomPainter.ochre);
          // Stacked books and a small desk lamp rest on each table.
          rect(dx + 100, 91, 16, 3, _SpaceRoomPainter.mint);
          rect(dx + 104, 88, 12, 3, _SpaceRoomPainter.rose);
          line(c, dx + 40, 94, dx + 40, 84, _SpaceRoomPainter.metal, 1);
          rect(dx + 36, 81, 8, 3, _SpaceRoomPainter.slate, 1);
        }
        // White side cabinet and plant, leaving the central aisle clear.
        contact(267, 110, 23);
        rect(269, 83, 19, 26, _SpaceRoomPainter.plaster, 1);
        rect(267, 82, 23, 2, _SpaceRoomPainter.linen, .7);
        rect(271, 99, 15, 1, _SpaceRoomPainter.metal, .3);
        plant(279, 76);
        // Library B: a low tea table and a deep blue bench flank the aisle.
        contact(245, 127, 43);
        sofa(250, 105, 36, const Color(0xff66869e), const Color(0xff889dac));
        roundTable(221, 116, 23, _SpaceRoomPainter.linen);
        rect(228, 111, 6, 3, _SpaceRoomPainter.ochre, .5);
        // 绿灰几何地毯拼色方块（对照 04-03）。
        rect(20, 116, 40, 10, _SpaceRoomPainter.mint);
        rect(80, 116, 40, 10, _SpaceRoomPainter.carpet);
        rect(160, 116, 40, 10, _SpaceRoomPainter.ochre);
        rect(220, 116, 40, 10, _SpaceRoomPainter.carpet);
      case CampusSetting.teamStudy:
        indoor();
        // Linear ceiling lights over the shared long table.
        rect(70, 36, 52, 2.4, _SpaceRoomPainter.linen, 1);
        rect(178, 36, 52, 2.4, _SpaceRoomPainter.linen, 1);
        // Whiteboard wall on the left, fritted _SpaceRoomPainter.glass wall on the right
        // (08 研讨会议室白板长桌).
        board(10, 46, 116, 38);
        final night = sceneLighting == CampusSceneLighting.midnight;
        panel(176, 46, 114, 38, _SpaceRoomPainter.metal,
            night ? const Color(0xff414c61) : _SpaceRoomPainter.glass);
        for (var i = 0; i < 5; i++) {
          rect(180 + i * 21.0, 48, 1.6, 34, _SpaceRoomPainter.plaster);
        }
        // Shared rectangular long table with chairs on both approaches.
        contact(48, 107, 204);
        desk(48, 94, 204, _SpaceRoomPainter.timber);
        for (final cx in [72.0, 122.0, 172.0, 222.0]) {
          chair(cx, 96, _SpaceRoomPainter.mint);
        }
        // 桌面笔记本与水杯（对照 02-08 研讨长桌），道具落在桌面。
        rect(132, 88, 26, 6, _SpaceRoomPainter.slate);
        rect(135, 83, 20, 5, const Color(0xffb6d6dd));
        dot(c, 96, 91, 2.4, const Color(0xff7fb6c9));
        dot(c, 204, 91, 2.4, const Color(0xff7fb6c9));
      case CampusSetting.digitalHub:
        indoor(const Color(0xffc3c6c7));
        glazing(15, 35, 270, 40, 8);
        // Upper supply shelf running along the back wall (01 创新楼实验台长廊).
        rect(20, 52, 260, 2, _SpaceRoomPainter.metal);
        for (var i = 0; i < 6; i++) {
          final sx = 26 + i * 42.0;
          rect(sx, 45, 12, 7, [_SpaceRoomPainter.mint, _SpaceRoomPainter.rose, _SpaceRoomPainter.ochre, _SpaceRoomPainter.linen][i % 4]);
        }
        // Back-row bench stations: monitor on a stand above the worktop.
        for (final x in [21.0, 88.0, 166.0, 231.0]) {
          desk(x - 6, 89, 61, _SpaceRoomPainter.linen);
          panel(x, 67, 35, 20, _SpaceRoomPainter.slate, _SpaceRoomPainter.glass);
          rect(x + 15, 86, 4, 3, _SpaceRoomPainter.metal);
          chair(x + 9, 96, _SpaceRoomPainter.slate);
        }
        // 深色实验台台面、抽屉柜与左侧通风柜（对照 03-01 创新楼实验台长廊）。
        for (final x in [21.0, 88.0, 166.0, 231.0]) {
          rect(x - 6, 89, 61, 2, _SpaceRoomPainter.slate);
        }
        box(c, 26, 95, 16, 18, 1, _SpaceRoomPainter.linen);
        line(c, 26, 101, 42, 101, _SpaceRoomPainter.metal, .8);
        line(c, 26, 107, 42, 107, _SpaceRoomPainter.metal, .8);
        contact(2, 111, 24);
        box(c, 2, 58, 24, 51, 1, _SpaceRoomPainter.linen);
        box(c, 5, 62, 18, 18, 1, const Color(0xff9fb6b4));
        rect(6, 88, 16, 2, _SpaceRoomPainter.metal, .4);
        for (final x in [5.0, 20.0]) {
          rect(x, 108, 3, 3, _SpaceRoomPainter.metal, .5);
        }
      case CampusSetting.printCorner:
        indoor();
        panel(179, 42, 99, 49, _SpaceRoomPainter.timber, _SpaceRoomPainter.linen);
        for (var i = 0; i < 3; i++) {
          rect(184 + i * 30, 46, 24, 38, [_SpaceRoomPainter.mint, _SpaceRoomPainter.rose, _SpaceRoomPainter.ochre][i]);
          rect(188 + i * 30, 52, 14, 2, _SpaceRoomPainter.linen);
        }
        rect(22, 72, 107, 28, _SpaceRoomPainter.metal, 4);
        rect(25, 68, 103, 8, _SpaceRoomPainter.slate, 2);
        rect(33, 77, 76, 4, _SpaceRoomPainter.edge);
        rect(41, 81, 62, 18, _SpaceRoomPainter.linen);
        rect(48, 84, 28, 4, _SpaceRoomPainter.mint);
        for (final x in [29.0, 116.0]) {
          rect(x, 99, 4, 7, _SpaceRoomPainter.slate);
        }
      case CampusSetting.mediaBooth:
        indoor();
        rect(30, 38, 245, 66, _SpaceRoomPainter.slate);
        for (var i = 0; i < 24; i++) {
          rect(34 + i * 10, 41, 4, 59, _SpaceRoomPainter.metal);
        }
        panel(133, 45, 89, 40, _SpaceRoomPainter.edge, const Color(0xffacc6cb));
        desk(46, 93, 205);
        rect(67, 78, 6, 13, _SpaceRoomPainter.slate, 3);
        line(c, 70, 90, 70, 93, _SpaceRoomPainter.linen, 1);
        rect(66, 92, 8, 1.4, _SpaceRoomPainter.slate, .4);
        chair(171, 92, _SpaceRoomPainter.ochre);
        contact(232, 112, 31);
        rect(234, 98, 26, 14, _SpaceRoomPainter.timber, 1.2);
        rect(237, 100, 20, 6, _SpaceRoomPainter.slate, .7);
        dot(c, 253, 103, .7, _SpaceRoomPainter.mint);
        dot(c, 250, 103, .7, _SpaceRoomPainter.ochre);
      case CampusSetting.coveredWalk:
        outdoors();
        glazing(0, 57, 92, 40, 4);
        for (var i = 0; i < 7; i++) {
          final x = i * 48.0;
          rect(x, 44, 3, 62, _SpaceRoomPainter.metal);
          line(c, x, 44, x + 24, 34, _SpaceRoomPainter.metal, 2);
        }
        rect(0, 41, 300, 4, _SpaceRoomPainter.slate);
        rect(0, 55, 300, 2, _SpaceRoomPainter.plaster);
        tree(264, 101, .65);
      case CampusSetting.catLane:
        _drawCatLaneAtAb(c);
      case CampusSetting.treeAvenue:
        outdoors();
        // The clock is seen between the trees, beyond the running path.
        rect(137, 62, 24, 27, const Color(0xffb4ab92));
        rect(139, 48, 20, 18, const Color(0xffe1d8bd));
        rect(136, 47, 26, 2.5, _SpaceRoomPainter.slate);
        fill(
            c,
            Path()
              ..moveTo(136, 47)
              ..lineTo(149, 38)
              ..lineTo(162, 47)
              ..close(),
            _SpaceRoomPainter.slate);
        dot(c, 149, 56, 6.4, _SpaceRoomPainter.slate);
        dot(c, 149, 56, 5.4, _SpaceRoomPainter.linen);
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          dot(c, 149 + 4.5 * math.cos(a), 56 + 4.5 * math.sin(a), .43, _SpaceRoomPainter.edge);
        }
        line(c, 149, 56, 147.4, 53.3, _SpaceRoomPainter.slate, 1.1);
        line(c, 149, 56, 152, 55, _SpaceRoomPainter.slate, 1);
        for (final x in [141.0, 147.0, 153.0]) {
          rect(x, 70, 2.6, 10, _SpaceRoomPainter.slate, 1);
        }

        for (var i = 0; i < 5; i++) {
          final d = i * 18.0;
          tree(7 + d, 104 - i * 4.0, 1.25 - i * .17);
          tree(293 - d, 104 - i * 4.0, 1.25 - i * .17);
        }
        // 左侧水面倒影与芦苇（对照 10-03 临水建筑倒影步道）。
        rect(0, 96, 34, 16, const Color(0xff9fc4c2));
        for (var rx = 4.0; rx < 32; rx += 7) {
          line(c, rx, 100, rx, 108, const Color(0xff7fa88a), 1);
        }
        fill(
            c,
            Path()
              ..moveTo(129, 87)
              ..lineTo(168, 87)
              ..lineTo(241, 111)
              ..lineTo(49, 111)
              ..close(),
            const Color(0xffd8ceba));
        // Foreground paved jogging strip; runners anchor on the paving
        // (anchor y≈145). Light stone tone matching the waterside walkway,
        // with thin curb edges; the clock sightline above stays clear.
        fill(
            c,
            Path()
              ..moveTo(118, 111)
              ..lineTo(182, 111)
              ..lineTo(262, 145)
              ..lineTo(38, 145)
              ..close(),
            const Color(0xffcfc3ab));
        line(c, 118, 111, 38, 145, const Color(0xffb7ab92), 1.2);
        line(c, 182, 111, 262, 145, const Color(0xffb7ab92), 1.2);
        for (var i = 0; i < 3; i++) {
          final jy = 118 + i * 9.0;
          line(c, 78 + i * 8, jy, 222 - i * 8, jy, const Color(0xffbdb199), .7);
        }
      case CampusSetting.roofGarden:
        outdoors();
        glazing(0, 73, 300, 18, 9);
        for (final x in [9.0, 84.0, 218.0]) {
          rect(x, 93, 58, 9, _SpaceRoomPainter.timber);
          for (var i = 0; i < 5; i++) {
            oval(c, x + 6 + i * 11, 91, 15, 9, _SpaceRoomPainter.forest);
          }
        }
        oval(c, 174, 87, 34, 5, _SpaceRoomPainter.mint);
        line(c, 174, 89, 174, 103, _SpaceRoomPainter.metal, 1.8);
        chair(149, 91);
        chair(188, 91);
      case CampusSetting.posterHall:
        indoor(_SpaceRoomPainter.linen);
        final science = spec.posterStyle == CampusPosterStyle.scientific;
        for (var i = 0; i < 5; i++) {
          if (science) {
            _dkuResearchPoster(c, 9.0 + i * 58, 46, 43, 57, variant: i);
            continue;
          }
          final x = 9.0 + i * 58;
          panel(x, 45, 47, 47, _SpaceRoomPainter.timber, _SpaceRoomPainter.linen);
          rect(x + 5, 50, 37, 5, [_SpaceRoomPainter.mint, _SpaceRoomPainter.ochre, _SpaceRoomPainter.rose][i % 3]);
          for (var col = 0; col < 3; col++) {
            final xx = x + 5 + col * 12.4;
            if (col == i % 3) {
              rect(xx, 60, 10, 10, [_SpaceRoomPainter.rose, _SpaceRoomPainter.mint, _SpaceRoomPainter.ochre][i % 3]);
            }
            for (var k = 0; k < 5; k++) {
              rect(xx, 73 + k * 2.6, 9 - ((col + k) % 3), .6, _SpaceRoomPainter.metal);
            }
          }
          rect(x + 21, 92, 3, 14, _SpaceRoomPainter.edge);
        }
      case CampusSetting.innovationStudio:
        // 大创协作研讨室（对照 08-10/11/12 创新协作空间）：灰蓝地毯、白转椅、
        // 蓝色沙发/扶手椅，黄与绿座椅点缀；保留长桌、白板与投影幕，不画成阶梯教室。
        const studioBlue = Color(0xff3f6e9e);
        indoor(const Color(0xffb7c3cf));
        // 木格栅吊顶 + 垂吊线性灯（对照 10 木格栅吊顶线性灯）。
        rect(0, 34, 300, 12, _SpaceRoomPainter.timber);
        for (var i = 0; i < 20; i++) {
          rect(i * 15.0, 34, 1.6, 12, _SpaceRoomPainter.edge);
        }
        for (final lx in [48.0, 150.0, 252.0]) {
          line(c, lx, 34, lx, 52, _SpaceRoomPainter.metal, 1);
          rect(lx - 2, 52, 4, 14, _SpaceRoomPainter.linen);
        }
        // 后墙通高落地玻璃幕墙 + 竖梃（对照 10 落地玻璃墙）。
        glazing(24, 48, 252, 46, 8);
        // 左侧研讨白板。
        board(16, 52, 54, 30);
        // 中央协作长桌：桌面 + 两侧白色脚轮转椅，桌下接触阴影。
        contact(96, 107, 108);
        desk(96, 94, 108, _SpaceRoomPainter.slate);
        for (var i = 0; i < 3; i++) {
          chair(110 + i * 30.0, 95, _SpaceRoomPainter.linen);
          chair(110 + i * 30.0, 111, _SpaceRoomPainter.linen);
        }
        // 桌边文件与笔记本。
        rect(118, 91, 16, 3, _SpaceRoomPainter.mint);
        rect(146, 90, 14, 3, _SpaceRoomPainter.rose);
        // 右侧蓝色沙发组团 + 绿色六角软墩 + 黄色座椅点缀（对照 11/12）。
        contact(214, 107, 74);
        sofa(214, 88, 44, studioBlue, _SpaceRoomPainter.linen);
        chair(262, 95, _SpaceRoomPainter.ochre);
        oval(c, 226, 100, 18, 10, _SpaceRoomPainter.forest);
        // 后墙投影幕布。
        panel(188, 50, 60, 26, _SpaceRoomPainter.slate, _SpaceRoomPainter.glass);
        line(c, 195, 58, 241, 58, _SpaceRoomPainter.metal, 1);
        rect(198, 59, 4, 10, _SpaceRoomPainter.mint);
        rect(214, 61, 4, 8, _SpaceRoomPainter.ochre);
        rect(230, 57, 4, 12, _SpaceRoomPainter.rose);
      case CampusSetting.corporateOffice:
        // 通用公司开放办公室（对照 08-13 玻璃隔断工位）：玻璃隔断黑框、白色工位、
        // 白色人体工学转椅、绿色工位隔板、黄色点缀休闲方墩与墙面数据看板。
        indoor(const Color(0xffd9dcd6));
        // 后墙通高玻璃隔断 + 深色金属竖梃，远处办公轮廓。
        glazing(18, 40, 264, 50, 6);
        for (final px in [18.0, 62.0, 106.0, 150.0, 194.0, 238.0, 282.0]) {
          rect(px - 1, 40, 2, 50, _SpaceRoomPainter.edge);
        }
        // 左侧白色工位组：长桌 + 三台显示器 + 白色转椅。
        contact(12, 107, 110);
        desk(12, 94, 110, _SpaceRoomPainter.linen);
        rect(12, 88, 110, 3, _SpaceRoomPainter.mint);
        for (var i = 0; i < 3; i++) {
          final wx = 20 + i * 34.0;
          rect(wx, 80, 26, 13, _SpaceRoomPainter.slate);
          rect(wx + 3, 83, 20, 8, _SpaceRoomPainter.glass);
          rect(wx + 10, 93, 3, 3, _SpaceRoomPainter.metal);
          chair(wx + 7, 95, _SpaceRoomPainter.linen);
        }
        // 右侧墙面数据看板屏。
        panel(206, 47, 70, 30, _SpaceRoomPainter.slate, _SpaceRoomPainter.glass);
        line(c, 214, 55, 268, 55, _SpaceRoomPainter.metal, 1);
        rect(220, 56, 4, 10, _SpaceRoomPainter.mint);
        rect(236, 58, 4, 8, _SpaceRoomPainter.ochre);
        rect(252, 54, 4, 12, _SpaceRoomPainter.rose);
        // 黄色点缀休闲方墩 + 小边几 + 角落绿植。
        contact(214, 107, 64);
        rect(214, 94, 26, 13, _SpaceRoomPainter.ochre);
        rect(216, 96, 22, 3, _SpaceRoomPainter.linen);
        roundTable(250, 100, 22, _SpaceRoomPainter.linen);
        plant(278, 88);
      case CampusSetting.backstage:
        indoor(_SpaceRoomPainter.edge);
        rect(0, 34, 300, 70, const Color(0xff615263));
        for (var i = 0; i < 7; i++) {
          rect(i * 8.0, 34, 7, 67 - i % 3 * 2, const Color(0xff99646f), 2);
        }
        panel(152, 48, 84, 39, _SpaceRoomPainter.timber, _SpaceRoomPainter.glass);
        for (final x in [156.0, 177.0, 199.0, 227.0]) {
          dot(c, x, 49, 2, _SpaceRoomPainter.linen);
        }
        desk(143, 92, 104);
        line(c, 66, 63, 121, 63, _SpaceRoomPainter.metal, 2);
        for (final x in [72.0, 88.0, 105.0]) {
          rect(x, 66, 12, 24, _SpaceRoomPainter.rose, 3);
        }
      case CampusSetting.sportsLawn:
        outdoors();
        // A ribbon and arrows identify the five-kilometre finish and water station.
        for (final x in [158.0, 245.0]) {
          rect(x, 68, 2, 36, _SpaceRoomPainter.metal);
        }
        rect(157, 68, 91, 7, _campusBlue);
        for (var i = 0; i < 14; i++) {
          rect(160 + i * 6.0, 69 + (i % 2) * 2, 3, 3, _SpaceRoomPainter.linen);
        }
        for (final x in [128.0, 260.0]) {
          rect(x, 88, 2, 17, _SpaceRoomPainter.edge);
          rect(x - 3, 83, 14, 7, _SpaceRoomPainter.linen, 1);
          line(c, x, 86, x + 7, 86, _SpaceRoomPainter.forest, 1.4);
          line(c, x + 6, 84, x + 8, 86, _SpaceRoomPainter.forest, 1);
          line(c, x + 8, 86, x + 6, 88, _SpaceRoomPainter.forest, 1);
        }
        rect(0, 75, 300, 29, const Color(0xff9bb692));
        for (var i = 0; i < 4; i++) {
          line(c, 0, 96 - i * 4.0, 300, 96 - i * 4.0, _SpaceRoomPainter.linen, .7);
        }
        fill(
            c,
            Path()
              ..moveTo(15, 73)
              ..lineTo(51, 54)
              ..lineTo(90, 73)
              ..close(),
            _SpaceRoomPainter.mint);
        line(c, 20, 73, 20, 106, _SpaceRoomPainter.metal, 1.6);
        line(c, 84, 73, 84, 106, _SpaceRoomPainter.metal, 1.6);
        desk(24, 90, 55);
        for (var i = 0; i < 6; i++) {
          rect(29 + i * 7, 84, 3, 6, _SpaceRoomPainter.glass, 1);
        }
      case CampusSetting.campusGate:
        if (!id.startsWith('fieldTrip') &&
            id != 'shuttle' &&
            !(source?.startsWith('fieldTrip') ?? false)) {
          _dkuPhotoCrossing(c, progress, southGate: true);
          break;
        }
        // 南门帆塔外景：中央收分白色帆塔 + 三旗杆蓝旗 + 前景校名砖墙，

        const gateBlue = Color(0xff3f7fb0);
        outdoors();
        // 背景压低留白的现代玻璃/石材教学楼体（左右两侧）。
        rect(8, 60, 66, 32, _SpaceRoomPainter.plaster);
        rect(12, 64, 58, 24, _SpaceRoomPainter.glass);
        for (final wx in [20.0, 32.0, 44.0, 56.0, 66.0]) {
          line(c, wx, 64, wx, 88, _SpaceRoomPainter.metal, .8);
        }
        rect(226, 60, 66, 32, _SpaceRoomPainter.plaster);
        rect(230, 64, 58, 24, _SpaceRoomPainter.glass);
        for (final wx in [238.0, 250.0, 262.0, 274.0]) {
          line(c, wx, 64, wx, 88, _SpaceRoomPainter.metal, .8);
        }
        tree(20, 104, .7);
        tree(284, 104, .7);
        // 塔脚低石台 + 接触阴影。
        rect(126, 106, 48, 5, _SpaceRoomPainter.timber);
        contact(126, 112, 48);
        // 中央白色锥形帆塔：向上收分，竖向肋条自塔脚扇形展开。
        fill(
            c,
            Path()
              ..moveTo(132, 106)
              ..lineTo(143, 40)
              ..lineTo(157, 40)
              ..lineTo(168, 106)
              ..close(),
            _SpaceRoomPainter.plaster);
        line(c, 150, 40, 150, 106, _SpaceRoomPainter.metal, 1.2);
        for (var i = 0; i < 5; i++) {
          final bx = 134.0 + i * 8.0;
          line(c, bx, 106, 150, 46, _SpaceRoomPainter.metal.withAlpha(90), 1);
        }
        // 塔底小玻璃拱门入口。
        fill(
            c,
            Path()
              ..moveTo(142, 106)
              ..quadraticBezierTo(150, 94, 158, 106)
              ..close(),
            _SpaceRoomPainter.glass);
        // 塔前三根旗杆：蓝色 DKU 旗面 + 简化三角标，杆脚落地。
        for (final fx in [116.0, 137.0, 158.0]) {
          line(c, fx, 62, fx, 108, _SpaceRoomPainter.metal, 1.4);
          rect(fx + 1, 64, 18, 11, gateBlue, 1);
          fill(
              c,
              Path()
                ..moveTo(fx + 3, 66)
                ..lineTo(fx + 10, 69.5)
                ..lineTo(fx + 3, 73)
                ..close(),
              _SpaceRoomPainter.linen);
        }
        if (id.startsWith('fieldTrip') ||
            (source?.startsWith('fieldTrip') ?? false) ||
            id == 'shuttle') {
          // 右侧停靠候车大巴：车身抬高落在绿地上，侧窗排座 + 腰线 + 两只
          // 加大加深车轮接地；车身与背景楼体/草坪拉开明度差，中央站位留空。
          oval(c, 241, 121, 92, 3, _SpaceRoomPainter.edge);
          box(c, 196, 93, 90, 23, 3, _SpaceRoomPainter.linen);
          line(c, 196, 93, 286, 93, _SpaceRoomPainter.metal, 1.4);
          rect(201, 97, 80, 10, _SpaceRoomPainter.glass);
          rect(201, 97, 80, 2, _SpaceRoomPainter.plaster);
          for (final bx in [213.0, 225.0, 237.0, 249.0, 261.0, 273.0]) {
            line(c, bx, 97, bx, 107, _SpaceRoomPainter.metal, .8);
          }
          rect(196, 112, 90, 5, _SpaceRoomPainter.mint);
          line(c, 286, 95, 286, 116, _SpaceRoomPainter.metal, 1.4);
          oval(c, 216, 119, 17, 8, _SpaceRoomPainter.slate);
          dot(c, 216, 119, 3, _SpaceRoomPainter.linen);
          oval(c, 268, 119, 17, 8, _SpaceRoomPainter.slate);
          dot(c, 268, 119, 3, _SpaceRoomPainter.linen);
        }
      case CampusSetting.readingSteps:
        indoor(_SpaceRoomPainter.linen);
        glazing(7, 34, 286, 47, 8);
        // 上层墙面 DKU LIBRARY 标识牌（对照 04-04）。
        panel(118, 38, 64, 10, _SpaceRoomPainter.plaster, _SpaceRoomPainter.linen);
        rect(126, 41.5, 48, 2, _SpaceRoomPainter.metal);
        // 宽幅木色大台阶，由后向前逐级加宽降低（对照 04-04 大台阶）。
        final treads = [
          [50.0, 76.0, 200.0],
          [38.0, 83.0, 224.0],
          [26.0, 90.0, 248.0],
          [14.0, 97.0, 272.0],
          [7.0, 104.0, 286.0],
        ];
        for (final t in treads) {
          rect(t[0], t[1], t[2], 7, _SpaceRoomPainter.timber);
          rect(t[0], t[1], t[2], 1.4, _SpaceRoomPainter.linen);
        }
        // 两侧玻璃扶手栏杆，沿台阶坡度上升。
        line(c, 12, 106, 42, 78, _SpaceRoomPainter.metal, 1.4);
        line(c, 288, 106, 258, 78, _SpaceRoomPainter.metal, 1.4);
        fill(
            c,
            Path()
              ..moveTo(12, 106)
              ..lineTo(42, 78)
              ..lineTo(42, 86)
              ..lineTo(12, 112)
              ..close(),
            _SpaceRoomPainter.glass);
        fill(
            c,
            Path()
              ..moveTo(288, 106)
              ..lineTo(258, 78)
              ..lineTo(258, 86)
              ..lineTo(288, 112)
              ..close(),
            _SpaceRoomPainter.glass);
        // 座席靠垫落在台阶面上。
        rect(40, 78, 15, 5, _SpaceRoomPainter.rose, 2);
        rect(102, 85, 15, 5, _SpaceRoomPainter.mint, 2);
        rect(150, 92, 15, 5, _SpaceRoomPainter.ochre, 2);
        // 侧边低书架。
        bookcase(6, 56, 20, 34);
        bookcase(274, 56, 20, 34);
      case CampusSetting.teaRoom:
        indoor(const Color(0xffece2ce));
        glazing(69, 40, 162, 54, 5);
        for (final x in [76.0, 109.0, 142.0, 175.0, 208.0]) {
          rect(x, 40, 2, 54, const Color(0xff9a7961));
        }
        for (final dx in [8.0, 233.0]) {
          rect(dx, 43, 58, 75, const Color(0xff89634b), 2);
          rect(dx + 4, 47, 50, 66, const Color(0xffbb9878));
          for (var row = 0; row < 4; row++) {
            final y = 61.0 + row * 15;
            rect(dx + 2, y, 54, 2, const Color(0xff805c48));
            oval(c, dx + 17, y - 4, 10, 7, row.isEven ? _SpaceRoomPainter.mint : _SpaceRoomPainter.linen);
            rect(dx + 33, y - 7, 11, 6, _SpaceRoomPainter.edge, 1.2);
          }
        }
        for (final x in [91.0, 211.0]) {
          pendant(x, 44, const Color(0xfff1d498));
        }
        desk(90, 92, 114, const Color(0xff886249));
        chair(125, 98, _SpaceRoomPainter.timber);
        chair(170, 98, _SpaceRoomPainter.timber);
      default:
        throw StateError('Unsupported campus room: $room');
    }
  }
}
