part of 'campus_event_scene.dart';

// ── 动作层 · 社交类动作 ──
// 英文：Social actions.
// 绘制人物：围桌发牌掷骰、展台递资料/简历、聊天交换联系方式、两人靠近、分享食物饮品、递物合影等社交动作。
// 动作枚举入口：campus_choreography.dart 的 _Activity 映射；本文件负责对应分支的人物姿势与手部道具。
// QA 重点：多人间距不压团、递物前后手物闭合、人物与背景层级正确（见方案第 5 节 A1–A7）。

extension _SocialActions on _EventPainter {
  void _drawSocialAction(
      Canvas c, String action, double t, double x, double fx) {
    const wood = Color(0xff9a684b);
    const paper = Color(0xfffff4d5);
    const accent = Color(0xffc66f50);
    final pulse = math.sin(t * math.pi * 4);
    final left = math.min(x, fx), right = math.max(x, fx);
    final mid = (left + right) / 2;
    switch (action) {
      case 'audience':
        if ({CampusSetting.tieredCinema, CampusSetting.screeningRoom, CampusSetting.avLounge, CampusSetting.mediaClass, CampusSetting.hybridForum}.contains(setting)) {
          // The film or sound display is already part of this room.
          break;
        }
        // Small stage and a compact audience row leave the scene open.
        box(c, 130, 102, 40, 12, 2, const Color(0xff825c70));
        _drawCrowdMember(c, const Offset(150, 105), 0,
            right: true, scale: .34, cheerful: true);
        final inTheatre = setting == CampusSetting.theatre;
        final seats = inTheatre
            ? const [51.0, 77.0, 103.0, 207.0, 233.0, 259.0]
            : const [78.0, 92.0, 106.0, 194.0, 208.0, 222.0];
        for (final (slot, xx) in seats.indexed) {
          _drawCrowdMember(c, Offset(xx, inTheatre ? 160 : 132), slot + 3,
              right: xx < mid,
              scale: inTheatre ? .31 : .25,
              seated: true,
              gesture: pulse.abs() * 4);
        }
      case 'backstage':
        line(c, 122, 77, 122, 115, wood, 3);
        line(c, 179, 77, 179, 115, wood, 3);
        line(c, 122, 78, 179, 78, wood, 2);
        fill(
            c,
            Path()
              ..moveTo(126, 80)
              ..lineTo(142, 80)
              ..lineTo(138, 113)
              ..lineTo(126, 113)
              ..close(),
            const Color(0xffb37984));
        final pull = 3 * pulse;
        line(c, 138, 83, 143 + pull, 107, const Color(0xffead6a5), 1.5);
        box(c, 151, 108, 11, 6, 1, const Color(0xffd59a54));
      case 'soundcheck':
        line(c, mid, 93, mid, 118, _ink, 2);
        line(c, mid - 8, 118, mid + 8, 118, _ink, 2);
        oval(c, mid, 92, 10, 13, const Color(0xff6e657c));
        for (var i = 0; i < 5; i++) {
          final h = 3 + (i % 3) * 2.0 + pulse.abs() * 2;
          box(c, mid - 27 + i * 4.0, 119 - h, 2.5, h, 1,
              const Color(0xff71a58a));
          box(c, mid + 10 + i * 4.0, 119 - (h + (i % 2) * 2), 2.5,
              h + (i % 2) * 2, 1, accent);
        }
      case 'perform':
        line(c, mid + 12, 90, mid + 12, 120, _ink, 2);
        line(c, mid + 4, 120, mid + 20, 120, _ink, 2);
        oval(c, mid + 12, 90, 9, 12, const Color(0xff665b76));
        oval(c, mid - 12, 112, 27, 6, const Color(0xffb17b49));
        line(c, mid - 24, 108, mid - 2, 107, _ink, 1.2);
        line(c, mid - 17, 106, mid - 25, 100 - pulse, _ink, 2);
        for (var i = 0; i < 3; i++) {
          glyph(c, Icons.music_note_rounded, mid - 21 + i * 12.0, 87 - i * 3,
              12, const Color(0xff85688b));
        }
      case 'hangPhoto':
        box(c, mid - 17, 83, 34, 29, 2, wood);
        box(c, mid - 13, 87, 26, 21, 1, paper);
        line(c, mid - 9, 103, mid - 1, 94, const Color(0xff79a08b), 2);
        line(c, mid - 1, 94, mid + 8, 103, const Color(0xff79a08b), 2);
        dot(c, mid + 5, 92, 2, accent);
      case 'viewPhoto':
        box(c, mid - 22, 83, 44, 31, 2, wood);
        box(c, mid - 18, 87, 36, 23, 1, paper);
        line(c, mid - 14, 105, mid - 5, 94, const Color(0xff79a08b), 2);
        dot(c, mid + 8, 94, 3, accent);
      case 'portrait':
        box(c, left + 10, 104, 17, 11, 2, const Color(0xff4c5963));
        dot(c, left + 19, 109, 4, const Color(0xffa9d2d0));
        if (t > .46 && t < .55) {
          dot(c, left + 19, 109, 7, const Color(0xffffefb1));
        }
      case 'booth':
        if (setting == CampusSetting.parcelDesk) {
          // The club carton stays on the packing table as the tape is drawn across its seam.
          box(c,mid-14,106,28,16,1.4,wood);
          line(c,mid-14,109,mid+13,109,_ink,.8);
          box(c,mid-14,107,3+24*t,3,.5,paper);
          box(c,mid-9,113,7,5,.5,paper);
          outline(c,Path()..addOval(Rect.fromCircle(center:Offset(mid+18,118),radius:3)),accent,1.6);
          break;
        }
        box(c, mid - 15, 108, 24, 13, 1, paper);
        line(c, mid - 10, 112, mid + 5, 112, const Color(0xff89a494), 1);
        line(c, mid - 10, 116, mid + 2, 116, const Color(0xff89a494), 1);
      case 'packBooth':
        box(c, mid - 34, 111, 24, 5, 2, const Color(0xff79958b));
        line(c, mid - 10, 112, mid - 2, 120 + pulse.abs(), accent, 2);
        box(c, mid + 9, 108, 21, 14, 2, const Color(0xffd49b59));
        line(c, mid + 11, 108, mid + 28, 108, const Color(0xfff0d6a0), 1.5);
      case 'career':
        box(c, mid - 17, 101, 32, 20, 1, paper);
        box(c, mid - 8, 97, 14, 5, 1, const Color(0xff73988a));
        for (var i = 0; i < 3; i++) {
          line(c, mid - 12, 106 + i * 4.0, mid + 9, 106 + i * 4.0,
              const Color(0xff87978a), 1);
        }
      case 'gameTable':
        box(c, mid - 25, 115, 50, 4, 2, const Color(0xff6f967e));
        for (var i = 0; i < 3; i++) {
          box(c, mid - 15 + i * 12.0, 107, 8, 11, 1, paper);
        }
        box(c, mid + 17 + pulse.abs() * 3, 108, 7, 7, 1,
            const Color(0xfffaf3de));
        dot(c, mid + 19 + pulse.abs() * 3, 110, 1, _ink);
      case 'arcadePlay':
        if (setting == CampusSetting.dormGaming || setting == CampusSetting.groupGaming) {
          // Two seats share a screen mounted on the table; both controllers stay in reach.
          box(c,mid-17,96,34,19,1.5,_ink);box(c,mid-15,98,30,15,.7,const Color(0xffa8cbbd));
          line(c,mid,115,mid,120,wood,2);box(c,mid-6,119,12,2,1,_ink);
          for(var i=0;i<4;i++){box(c,mid-13+i*7,108-(i%2)*3,6,1.6,.4,wood);}
          dot(c,mid-9+12*t,105-pulse*1.8,1.5,_campusBlue);dot(c,mid+10-8*t,104-pulse,1.5,accent);
          for(final pos in [left+9,right-9]){box(c,pos-4,118,8,4,1.8,_ink);dot(c,pos-1.5,119.6,.6,paper);dot(c,pos+1.7,119.6,.6,accent);}
          break;
        }

        box(c, mid - 22, 78, 44, 34, 4, const Color(0xff544968));
        box(c, mid - 18, 81, 36, 24, 2, const Color(0xffb8dfc4));
        line(c, mid - 13, 99, mid - 6, 91, const Color(0xff6976a0), 2);
        line(c, mid - 6, 91, mid + 2, 98, accent, 2);
        dot(c, mid + 10, 88 + pulse, 2, const Color(0xffd66c5f));
        dot(c, left + 11, 119, 2.4, wood);
        line(c, left + 11, 119, left + 11 + pulse, 112, _ink, 2);
        dot(c, right - 11, 119, 2.4, wood);
        line(c, right - 11, 119, right - 11 - pulse, 112, _ink, 2);
      case 'drink':
        box(c, mid - 5, 107, 11, 16, 2, const Color(0xff8dc1ae));
        line(c, mid + 1, 107, mid + 4, 100, paper, 1.4);
      case 'cart':
        final pass =
            Curves.easeInOut.transform(((t - .35) / .45).clamp(0.0, 1.0));
        final bagX = right - 8 + (left + 8 - (right - 8)) * pass;
        final bagY = 122 - 3 * math.sin(pass * math.pi);
        box(c, bagX - 4, bagY, 9, 9, 1, const Color(0xffc49861));
        outline(
            c,
            Path()
              ..moveTo(bagX - 2, bagY)
              ..quadraticBezierTo(bagX, bagY - 5, bagX + 2, bagY),
            _ink,
            1);
      case 'prep':
      case 'dumpling':
      case 'zongzi':
        c.save();
        c.translate(0, 6);
        box(c, mid - 23, 114, 46, 5, 2, const Color(0xffd5b783));
        if (action == 'prep') {
          oval(c, mid - 10, 110, 11, 7, const Color(0xff7f9e6c));
          box(c, mid + 2, 106, 15, 8, 2, const Color(0xffd49c55));
          line(c, mid - 3, 102, mid + 5, 110, _ink, 2);
        } else if (action == 'dumpling') {
          for (var i = 0; i < 3; i++) {
            fill(
                c,
                Path()
                  ..moveTo(mid - 13 + i * 12.0, 114)
                  ..quadraticBezierTo(
                      mid - 8 + i * 12.0, 102, mid - 3 + i * 12.0, 114)
                  ..close(),
                const Color(0xffffe7bb));
            line(c, mid - 13 + i * 12.0, 114, mid - 3 + i * 12.0, 114, accent,
                1);
          }
        } else {
          fill(
              c,
              Path()
                ..moveTo(mid - 9, 114)
                ..lineTo(mid, 101)
                ..lineTo(mid + 10, 114)
                ..close(),
              const Color(0xff7d9b59));
          line(c, mid, 102, mid, 114, const Color(0xffe2d69a), 1.2);
        }
        c.restore();
      case 'pumpkin':
        // A contrasting cutting board separates the work surface from the rear counter.
        fill(
            c,
            Path()
              ..moveTo(mid - 18, 119)
              ..lineTo(mid + 18, 119)
              ..lineTo(mid + 22, 124)
              ..lineTo(mid - 22, 124)
              ..close(),
            const Color(0xff4c746a));
        box(c, mid - 22, 124, 44, 2, 1, const Color(0xff345748));
        oval(c, mid, 122, 18, 3, const Color(0xff355d53));
        c.save();
        c.translate(0, -3);
        oval(c, mid, 116, 26, 19, const Color(0xffdb8a3f));
        oval(c, mid, 116, 8, 20, const Color(0xffbf7139));
        line(c, mid, 105, mid + 2, 101, const Color(0xff66854f), 2);
        line(c, left + 9, 126, mid - 6, 117 + pulse * 2, wood, 2);
        final lantern =
            t > .55 ? const Color(0xffffdc7a) : const Color(0xff774f3e);
        for (final xx in [mid - 5, mid + 5]) {
          fill(
              c,
              Path()
                ..moveTo(xx - 2, 115)
                ..lineTo(xx, 111)
                ..lineTo(xx + 2, 115)
                ..close(),
              lantern);
        }
        outline(
            c,
            Path()
              ..moveTo(mid - 5, 119)
              ..quadraticBezierTo(mid, 123, mid + 5, 119),
            lantern,
            1.5);

        c.restore();
      case 'couplet':
        box(c, mid - 29, 81, 14, 39, 1, const Color(0xffb95143));
        box(c, mid + 15, 81, 14, 39, 1, const Color(0xffb95143));
        box(c, mid - 16, 80, 32, 13, 1, const Color(0xffc95e48));
        for (var i = 0; i < 4; i++) {
          line(c, mid - 22, 88 + i * 8.0, mid - 19, 88 + i * 8.0,
              const Color(0xffffd98d), 1.5);
        }
        line(c, left + 9, 123, mid - 13, 104, const Color(0xff443e38), 2);
        line(c, mid - 13, 104, mid - 5, 104 + pulse, const Color(0xff443e38),
            1.4);
      case 'card':
        box(c, mid - 12, 103, 13, 18, 2, const Color(0xff9bb9ae));
        box(c, mid + 1, 101, 13, 18, 2, const Color(0xffdca27d));
        dot(c, mid - 5, 109, 2, const Color(0xffffe6ad));
        dot(c, mid + 8, 107, 2, const Color(0xffffe6ad));
    }
  }
}
