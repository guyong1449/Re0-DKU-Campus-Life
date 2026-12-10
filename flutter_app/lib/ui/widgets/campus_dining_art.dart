part of 'campus_event_scene.dart';

// ── 背景 · 食堂与餐饮道具 ──
// 英文：Canteen & dining props.
// 绘制 setting：食堂大厅、长桌聚餐、披萨店、炸鸡店、外卖车等餐饮场景的桌面、餐具与食物道具。
// 对照参考图库：reference_images/DKU/ 的 05 食堂与餐饮、11 咖啡社交与周边；餐厅内景参考图待补。
// 分工：只画餐饮环境与道具；人物动作由动作层绘制。


extension _DiningArt on _CampusBrushes {
  static const _returnBeltX = 204.0;
  static const _returnBeltY = 123.0;

  void _drawTrayReturnRoom(Canvas c, double t) {
    const wall = Color(0xfff2efe6);
    const floor = Color(0xffc9cfc6);
    const frame = Color(0xff5b766c);
    const sofa = Color(0xff628275);
    const sofaShade = Color(0xff436056);
    const table = Color(0xfff9f6ec);
    const metal = Color(0xff62767a);
    const belt = Color(0xff467fa3);
    const rails = Color(0xff9db4b8);
    const beltRib = Color(0xff316182);
    const tileDeep = Color(0xff487860);
    const tileLight = Color(0xff7ba88e);
    const grout = Color(0xffc8ddd0);
    const ink = Color(0xff2e423b);
    const panel = Color(0xfffff6e3);
    const header = Color(0xff7a4d44);
    const shadow = Color(0x47354840);
    box(c, 0, 34, 300, 67, 0, wall);
    box(c, 0, 100, 300, 70, 0, floor);
    for (final y in [113.0, 132.0, 156.0]) {
      line(c, 0, y, 300, y, const Color(0xffc9d1c8), .8);
    }
    for (final x in [-42.0, 39.0, 120.0, 201.0, 282.0, 363.0]) {
      line(c, 150 + (x - 150) * .63, 99, x, 164,
          const Color(0xffcbd3cb), .8);
    }
    // Green tile backsplash behind the return counter (ref 02 / 07):
    // two-tone vertical glaze with grout lines and a light tile column.
    box(c, 132, 58, 168, 42, 0, tileDeep);
    for (var gx = 138.0; gx < 300; gx += 12) {
      line(c, gx, 58, gx, 100, grout, .7);
    }
    for (final gy in [68.0, 78.0, 88.0]) {
      line(c, 132, gy, 300, gy, grout, .7);
    }
    for (var gx = 144.0; gx < 300; gx += 24) {
      box(c, gx, 59, 11, 40, 0, tileLight.withAlpha(46));
    }
    box(c, 20, 43, 116, 43, 2, frame);
    box(c, 23, 46, 110, 36, 1, const Color(0xffd0e3e0));
    for (final x in [52.0, 77.0, 103.0]) {
      line(c, x, 45, x, 83, frame, 1.7);
    }
    line(c, 23, 72, 133, 72, frame, 1.2);
    box(c, 16, 83, 124, 5, 1, table);
    // Waiting benches: plinth reaches the ground line, soft shadow below.
    for (final x in [28.0, 76.0]) {
      box(c, x, 96, 52, 34, 5, sofaShade);
      box(c, x + 3, 98, 46, 20, 4, sofa);
      box(c, x + 2, 117, 48, 8, 3, const Color(0xff92a99b));
      line(c, x + 26, 100, x + 26, 116, sofaShade, 1);
      box(c, x + 4, 125, 44, 14, 2, sofaShade);
      oval(c, x + 26, 140, 26, 2.2, shadow);
    }
    box(c, 16, 121, 90, 9, 3, table);
    line(c, 19, 129, 103, 129, const Color(0xffc9d2c9), 1.2);
    for (final x in [25.0, 94.0]) {
      line(c, x, 130, x, 140, metal, 2);
    }
    oval(c, 61, 140, 34, 2.2, shadow);
    // Waste opening sits on a cabinet whose feet reach the ground line.
    box(c, 147, 124, 27, 15, 2, const Color(0xff799586));
    box(c, 149, 117, 23, 26, 3, const Color(0xff799586));
    box(c, 147, 116, 27, 6, 2, const Color(0xff4b6559));
    oval(c, 160, 131, 7, 5, table);
    line(c, 157, 134, 162, 129, const Color(0xff537263), .7);
    for (final x in [150.0, 171.0]) {
      line(c, x, 139, x, 140, metal, 2);
    }
    // Return belt on a counter cabinet; the base and feet rest on the floor.
    box(c, 192, 116, 101, 29, 2, metal);
    box(c, 195, 130, 94, 13, 1, const Color(0xffaab8b9));
    box(c, 197, 117, 93, 13, 2, belt);
    for (var i = 0; i < 15; i++) {
      final x = 198 + (i * 6 + (t * 57) % 6);
      line(c, x, 118, x + 2, 129, beltRib, 1.15);
    }
    line(c, 195, 117, 291, 117, rails, 1.6);
    line(c, 195, 130, 291, 130, rails, 1.6);
    box(c, 195, 131, 94, 9, 1, const Color(0xff6f8284));
    for (final x in [200.0, 286.0]) {
      line(c, x, 139, x, 140, metal, 2);
    }
    oval(c, 243, 140, 46, 2.4, shadow);
    // Right end pillar reaches the ground line with feet and a contact shadow.
    box(c, 283, 105, 13, 35, 2, const Color(0xff6b8184));
    for (final x in [285.5, 293.5]) {
      line(c, x, 139, x, 140, metal, 2);
    }
    oval(c, 289.5, 140, 16, 2.2, shadow);
    // Hanging digital menu screen above the counter (ref 07): two suspension
    // rods, dark bezel, light panel with dish-color strips; no real dish
    // names are rendered. The floor between bin and belt stays open as the
    // queue walkway.
    for (final sx in [208.0, 272.0]) {
      line(c, sx, 34, sx, 44, ink, 1.4);
    }
    box(c, 198, 44, 88, 30, 2, ink);
    box(c, 201, 47, 82, 24, 1, panel);
    box(c, 201, 47, 82, 6, 1, header);
    final swatches = [
      const Color(0xff6b9b82),
      const Color(0xffc88c54),
      const Color(0xffa85e54)
    ];
    for (var i = 0; i < 3; i++) {
      final ry = 55.0 + i * 5.0;
      box(c, 204, ry, 7, 4, 1, swatches[i]);
      box(c, 214, ry + .6, 40, 2.6, 1, const Color(0xffe9d9b0));
      dot(c, 275, ry + 2, 1.4, header);
    }
  }

  void _drawReturnTray(Canvas c, Offset position,
      {required bool hasScraps, double tilt = 0}) {
    const edge = Color(0xff49849e);
    const tray = Color(0xff94c3d3);
    c.save();
    c.translate(position.dx, position.dy);
    c.rotate(tilt);
    box(c, -10, -3.2, 20, 7.2, 2, edge);
    box(c, -9, -3.2, 18, 5.2, 1.7, tray);
    box(c, -8, -2.6, 16, 3.6, 1.2, const Color(0xffaed3de));
    line(c, 3, -2.1, 3, 1.2, edge, .65);
    line(c, 4.4, -.4, 7.9, -.4, edge, .6);
    if (hasScraps) {
      oval(c, -2, -.8, 5.2, 2.1, const Color(0xfff2ead7));
      dot(c, .3, .4, .85, const Color(0xff84985f));
    }
    c.restore();
  }

  void _drawCampusDish(Canvas c, String dish, double t, Offset center,
      {required bool onTable}) {
    c.save();
    c.translate(center.dx - 150, center.dy - 121);
    final bob = math.sin(t * math.pi * 8) * .7;
    void dishShadow(double w) {
      if (onTable) oval(c, 150, 123.4, w, 2.1, const Color(0x337c6b58));
    }

    void plate(double shadowW, double w, double h,
        [Color color = const Color(0xfff4ead2)]) {
      dishShadow(shadowW);
      oval(c, 150, 121, w, h, color);
      oval(c, 150, 120.4, w - 6, h - 1.6, const Color(0xfffbf5e6));
    }

    void bowl(double shadowW, double w, Color contents) {
      dishShadow(shadowW);
      oval(c, 150, 122, w - 2, 3, const Color(0xffc5d5d1));
      oval(c, 150, 120, w - 5, 5, contents);
    }

    if (dish == 'chicken') {
      dishShadow(28);
      oval(c, 150, 122, 28, 6, const Color(0xff855b42));
      oval(c, 150, 120, 26, 5, const Color(0xfff1dfbd));
      void drumstick(double cx, double cy, double angle) {
        c.save();
        c.translate(cx, cy);
        c.rotate(angle);
        // The tapered end meets the short bone; the wide end is a single round lobe.
        line(c, -4, 2, -8, 4, const Color(0xffffe5b4), 2.3);
        dot(c, -8.5, 3.5, 1.5, const Color(0xffffe5b4));
        dot(c, -8, 5, 1.3, const Color(0xffffe5b4));
        final leg = Path()
          ..moveTo(-5, 2)
          ..quadraticBezierTo(-1, -.3, 1, -3.5)
          ..cubicTo(5, -9, 12, -5.5, 11, -.6)
          ..cubicTo(10, 4, 6, 5, 2, 4)
          ..close();
        fill(c, leg, const Color(0xffd99539));
        outline(c, leg, const Color(0xff98572e), 1);
        line(c, 4, -3, 6, -3.9, const Color(0xfff5c470), 1.2);
        c.restore();
      }

      drumstick(149, 117, -.12);
      c.restore();
      return;
    }

    switch (dish) {
      case 'salad':
        plate(29, 27, 4);
        oval(c, 150, 120, 23, 3.2, const Color(0xff83a95f));
        for (final p in const [
          Offset(143, 119),
          Offset(151, 119),
          Offset(158, 120)
        ]) {
          oval(c, p.dx, p.dy, 7, 2.6, const Color(0xffa8c875));
        }
        dot(c, 148, 119.5, 1.2, const Color(0xffbd7262));
        dot(c, 155, 120, 1.1, const Color(0xffffd36d));
        break;
      case 'noodles':
        bowl(28, 28, const Color(0xfff4e6c8));
        for (var i = 0; i < 4; i++) {
          outline(
              c,
              Path()
                ..moveTo(141 + i * 5.0, 120)
                ..quadraticBezierTo(143 + i * 5.0, 115, 146 + i * 5.0, 120),
              const Color(0xffd6a74e),
              1.2);
        }
        // Scallions and peppers sit on the noodles, not over the steam.
        for (final (x, y) in [(143.5, 119.1), (150.0, 118.9), (157.0, 119.6)]) {
          oval(c, x, y, 3.0, 1.25, const Color(0xff60834e));
        }
        for (final (x, y) in [(146.2, 119.4), (154.8, 118.7)]) {
          oval(c, x, y, 2.7, 1.5, const Color(0xffb95b48));
        }
        for (final x in [146.0, 153.0]) {
          final drift = math.sin(t * math.pi * 6 + x) * 1.6;
          outline(
              c,
              Path()
                ..moveTo(x, 116)
                ..quadraticBezierTo(x - 3 + drift, 113, x + drift, 110),
              const Color(0xaafff8de),
              1);
        }
        break;
      case 'sandwich':
        dishShadow(26);
        final tri = Path()
          ..moveTo(138, 122)
          ..lineTo(150, 116 + bob)
          ..lineTo(162, 122)
          ..close();
        fill(c, tri, const Color(0xffe9bf79));
        outline(c, tri, const Color(0xffa96f42), 1.2);
        line(c, 141, 120, 159, 120, const Color(0xff6b9355), 1.4);
        line(c, 143, 121, 157, 121, const Color(0xffb26359), 1.1);
        break;
      case 'steak':
        plate(31, 29, 4, const Color(0xfff0e5d0));
        for (final (x, y) in [(146.0, 119.5), (153.5, 121.0)]) {
          line(c, x + 2, y - .5, x + 8, y - 3, const Color(0xffe9d1ab), 1.8);
          dot(c, x + 8, y - 3, 1.15, const Color(0xffe9d1ab));
          oval(c, x, y, 9.2, 4.4, const Color(0xff865039));
          line(c, x - 2, y, x + 1.5, y + .4, const Color(0xffca8c62), .8);
        }
        break;
      case 'pasta':
        bowl(29, 29, const Color(0xffffe9bd));
        for (var i = 0; i < 4; i++) {
          outline(
              c,
              Path()
                ..moveTo(140 + i * 5.0, 120)
                ..cubicTo(139 + i * 5.0, 115, 151, 117, 145 + i * 4.0, 120),
              const Color(0xffd49c42),
              1.2);
        }
        oval(c, 151, 118, 8, 3, const Color(0xffa85d52));
        dot(c, 149, 117.5, .8, const Color(0xffffd16c));
        oval(c, 146, 119.2, 3.6, 1.2, const Color(0xff688c54));
        oval(c, 156, 118.7, 3.1, 1.3, const Color(0xff688c54));
        break;
      case 'dumpling':
        plate(30, 28, 5);
        for (final x in [142.0, 150.0, 158.0]) {
          oval(c, x, 119, 7, 4, const Color(0xffe6c891));
          oval(c, x, 118, 6, 3, const Color(0xfff6e1b6));
        }
        break;
      case 'pizza':
        plate(28, 27, 5);
        final slice = Path()
          ..moveTo(140, 115)
          ..quadraticBezierTo(152, 112, 160, 117)
          ..lineTo(148, 122)
          ..close();
        fill(c, slice, const Color(0xffe4b46a));
        outline(c, slice, const Color(0xffa76d43), .8);
        dot(c, 148, 116.5, 1.2, const Color(0xffb65349));
        dot(c, 153, 117.7, 1.2, const Color(0xffb65349));
        break;
      case 'mooncake':
        plate(27, 26, 5);
        for (final x in [145.0, 154.0]) {
          box(c, x - 3.5, 114, 7, 6, 1.6, const Color(0xffb47b49));
          line(c, x - 1.8, 116, x + 1.8, 116, const Color(0xffefd094), 1);
        }
        break;
      case 'skewer':
        plate(27, 26, 5);
        for (final offset in [-2.0, 1.0]) {
          line(c, 141, 120 + offset, 158, 117 + offset, const Color(0xffa57748),
              1);
          for (var i = 0; i < 3; i++) {
            box(c, 145 + 4.0 * i, 117.5 + offset - i * .6, 3.6, 2.1, .7,
                const Color(0xff9f6944));
          }
        }
        break;
      default:
        // Unrecognized values retain a simple plated canteen combo:
        // rice mound, leafy greens, glazed patty and aubergine on the plate.
        plate(28, 26, 4, const Color(0xfff2e6ca));
        oval(c, 146, 119.4, 9, 3.2, const Color(0xfffbf2d8));
        oval(c, 156, 119.2, 8, 3.0, const Color(0xff5f8a4a));
        oval(c, 150, 120.3, 8, 3.0, const Color(0xffa86b49));
        oval(c, 145, 120.4, 5, 2.2, const Color(0xff7a5a86));
    }
    c.restore();
  }
}

extension _MealChoreography on _EventPainter {
  /// Two students meet for a first café date, sit together, then share a smile.
  void _drawCafeRelationshipDate(Canvas c, double t) {
    _drawEventTable(c);
    _drawEventChair(c, 108);
    _drawEventChair(c, 192);

    const arrivalEnd = .36;
    const sitStart = .39;
    const seatedAt = .55;
    const heartStart = .63;
    const laughStart = .82;
    final placement = Curves.easeInOut
        .transform(((t - sitStart) / (seatedAt - sitStart)).clamp(0.0, 1.0));

    for (final atRight in [true, false]) {
      final other = entrance.walkDirection < 0 ? !atRight : atRight;
      final seatX = atRight ? 192.0 : 108.0;
      final side = atRight ? 1.0 : -1.0;
      final walk = Curves.easeInOut
          .transform((t / arrivalEnd).clamp(0.0, 1.0));
      final foot = Offset(seatX + side * (1 - walk) * 42, 145);
      final stride = math.sin(walk * math.pi * 4) * (1 - walk) * side;
      final isSeated = placement >= 1;
      final expression = t >= laughStart
          ? finishFace(other)
          : t >= heartStart
              ? CampusSpriteExpression.smile
              : CampusSpriteExpression.calm;
      runner(c, foot, other, !atRight, stride, false,
          other ? _partner : character,
          bond: other ? bond : null,
          castFriend: other && companion != null,
          seated: isSeated,
          seatSupport: _SeatSupport.builtIn,
          expression: expression);
    }

    // The heart appears only after both sprites have reached their seats.
    if (t >= heartStart) {
      final rise = Curves.easeOut.transform(
          ((t - heartStart) / .18).clamp(0.0, 1.0));
      final fade = t >= laughStart
          ? (1 - ((t - laughStart) / .13).clamp(0.0, 1.0))
          : 1.0;
      final scale = (.35 + .65 * rise) * (.92 + .08 * math.sin(t * math.pi * 12));
      c.save();
      c.translate(150, 94 - rise * 12);
      c.scale(scale, scale);
      final heart = Path()
        ..moveTo(0, 7)
        ..cubicTo(-3, 4, -9, 0, -8, -4)
        ..cubicTo(-7, -9, -1, -9, 0, -5)
        ..cubicTo(1, -9, 7, -9, 8, -4)
        ..cubicTo(9, 0, 3, 4, 0, 7)
        ..close();
      fill(c, heart, Color.lerp(const Color(0xffed8292), Colors.transparent,
          1 - fade)!);
      c.restore();
    }
  }

  void _drawMeal(Canvas c, String dish, double t, {required bool solo}) {
    final bistro = setting == CampusSetting.bayBistro ||
        setting == CampusSetting.pizzeria;
    final living = sceneAmbientPhase;
    final dishesStayOnTable = living != null || id == 'two_crushes_table';
    if (bistro) {
      const oak = Color(0xff8e5f47);
      oval(c, 150, 146, 74, 7, const Color(0x437a5146));
      // Turned single pedestal: pinched neck, rounded vase belly, flared foot.
      fill(c, Path()
        ..moveTo(140, 124)
        ..cubicTo(148, 130, 140, 135, 143, 141)
        ..quadraticBezierTo(144, 143, 137, 144)
        ..lineTo(163, 144)
        ..quadraticBezierTo(156, 143, 157, 141)
        ..cubicTo(160, 135, 152, 130, 160, 124)
        ..close(), oak);
      outline(c, Path()
        ..moveTo(147, 129)
        ..quadraticBezierTo(144, 136, 146, 140),
        const Color(0xffc3926b), 1.25);
      oval(c, 150, 144, 29, 4, oak);
      oval(c, 150, 124, 63, 10, oak);
      oval(c, 150, 121, 63, 11, const Color(0xfff4e6c9));
      oval(c, 150, 121, 17, 4.4, const Color(0xffba7d74));
    } else {
      _drawEventTable(c);
    }
    final tabletop = bistro
        ? const _SceneTabletop(Rect.fromLTRB(118.5, 115.5, 181.5, 126.5))
        : _SceneTabletop.foreground;
    if (id == 'ev_dayuwan_new_spot') {
      // The booking is for a group, not the two-seat regular dinner.
      oval(c, 150, 122, 87, 14, const Color(0xfff4e6c9));
      for (final (x, slot) in [(130.0, 1), (169.0, 2), (200.0, 3)]) {
        runner(c, Offset(x, 120), false, x < 150, 0, false, character,
            crowdStyle: campusPersonStyle(null, 'crowd:$_crowdSeed:$slot'),
            seated: true, blocking: CampusActorBlocking.fixedMark, scale: .58);
      }
      for (final (x, y) in [(129.0, 121.0), (169.0, 121.0)]) {
        oval(c, x, y, 11, 4.1, const Color(0xfffaf0d8));
        oval(c, x, y - 1, 5.5, 2.2, const Color(0xffbf8b64));
      }
    }
    _drawEventChair(c, 108);
    if (!solo) _drawEventChair(c, 192);
    const readyAt = .39;
    const seatedAt = .53;
    final placement = dishesStayOnTable ? 1.0 : Curves.easeInOut
        .transform(((t - readyAt) / (seatedAt - readyAt)).clamp(0.0, 1.0));
    for (final atRight in [if (!solo) true, false]) {
      final other = !solo && (entrance.walkDirection < 0 ? !atRight : atRight);
      final sitX = atRight ? 192.0 : 108.0;
      final side = atRight ? 1.0 : -1.0;
      final arrival = atRight ? readyAt : .34;
      final walk = dishesStayOnTable ? 1.0
          : Curves.easeInOut.transform((t / arrival).clamp(0.0, 1.0));
      final foot = Offset(sitX + side * (1 - walk) * 36, 145);
      final stride = math.sin(walk * math.pi * 4) * (1 - walk) * side;
      final serving = dish == 'picnic' ? (other ? 'salad' : 'pasta') : dish;
      final utensil = switch (serving) {
        'sandwich' => _HeldFood.sandwich,
        'noodles' || 'dumpling' => _HeldFood.chopsticks,
        'pizza' => _HeldFood.pizza,
        'chicken' => _HeldFood.drumstick,
        _ => _HeldFood.fork,
      };
      final offset = atRight ? .04 : 0.0;
      final bite = living == null
          ? math.max(_biteBetween(t, seatedAt + offset, .70 + offset),
              _biteBetween(t, .75 + offset, .93 + offset))
          : _biteBetween((living + (other ? .48 : 0)) % 1, .18, .68);
      final carrying = placement < 1;
      Offset? hand;
      runner(c, foot, other, !atRight, stride, false,
          other ? _partner : character,
          bond: other ? bond : null,
          castFriend: other && companion != null,
          seated: !carrying,
          seatSupport: _SeatSupport.builtIn,
          carryingPlate: carrying,
          onWorldGrip: carrying ? (grip) => hand = grip : null,
          food: carrying ? null : utensil,
          bite: bite);
      final landing = tabletop.contact(
          across: solo ? .34 : (atRight ? .75 : .25), depth: .57);
      final center = carrying
          ? Offset.lerp(hand!.translate(atRight ? -7 : 7, -2),
              landing, placement)!
          : landing;
      _drawCampusDish(c, serving, t, center, onTable: !carrying);
    }
  }
}
