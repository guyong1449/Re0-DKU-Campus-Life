part of 'campus_event_scene.dart';

// ── 背景 · 食堂与餐饮道具 ──
// 英文：Canteen & dining props.
// 绘制 setting：食堂大厅、长桌聚餐、披萨店、炸鸡店、外卖车等餐饮场景的桌面、餐具与食物道具。
// 对照参考图库：reference_images/DKU/ 的 05 食堂与餐饮、11 咖啡社交与周边；餐厅内景参考图待补。
// 分工：只画餐饮环境与道具；人物动作由动作层绘制。

typedef _MealPlate = ({String dish, double time, double placement});

extension _DiningArt on _CampusBrushes {
  void _drawCampusDish(Canvas c, String dish, double t, Offset center,
      {required bool onTable}) {
    c.save();
    c.translate(center.dx - 150, center.dy - 121);
    final bob = math.sin(t * math.pi * 8) * .7;
    void dishShadow(double w) {
      if (onTable) oval(c, 150, 123.4, w, 2.1, const Color(0x337c6b58));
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
        dishShadow(29);
        oval(c, 150, 121, 27, 4, const Color(0xfff4ead2));
        oval(c, 150, 120, 23, 3.2, const Color(0xff83a95f));
        for (final p in const [
          Offset(143, 119),
          Offset(151, 119),
          Offset(158, 120)
        ]) {
          oval(c, p.dx, p.dy, 7, 2.6, const Color(0xffa8c875));
        }
        dot(c, 148, 119.5, 1.2, const Color(0xffd9684c));
        dot(c, 155, 120, 1.1, const Color(0xffffd36d));
        break;
      case 'noodles':
        dishShadow(28);
        oval(c, 150, 122, 26, 3, const Color(0xffc5d5d1));
        oval(c, 150, 120, 23, 5, const Color(0xfff4e6c8));
        for (var i = 0; i < 4; i++) {
          outline(
              c,
              Path()
                ..moveTo(141 + i * 5.0, 120)
                ..quadraticBezierTo(143 + i * 5.0, 115, 146 + i * 5.0, 120),
              const Color(0xffd6a74e),
              1.2);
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
        line(c, 143, 121, 157, 121, const Color(0xffc94f41), 1.1);
        break;
      case 'steak':
        dishShadow(31);
        oval(c, 150, 121, 29, 4, const Color(0xfff0e5d0));
        oval(c, 150, 119.5, 17, 5, const Color(0xff865039));
        line(c, 144, 119, 156, 120, const Color(0xffd7a06d), 1.1);
        line(c, 159, 118, 164, 122, const Color(0xffbfc2bb), 1.5);
        line(c, 161, 117, 166, 121, const Color(0xffbfc2bb), 1.5);
        break;
      case 'pasta':
        dishShadow(29);
        oval(c, 150, 122, 27, 3, const Color(0xffc5d5d1));
        oval(c, 150, 120, 24, 5, const Color(0xffffe9bd));
        for (var i = 0; i < 4; i++) {
          outline(
              c,
              Path()
                ..moveTo(140 + i * 5.0, 120)
                ..cubicTo(139 + i * 5.0, 115, 151, 117, 145 + i * 4.0, 120),
              const Color(0xffd49c42),
              1.2);
        }
        oval(c, 151, 118, 8, 3, const Color(0xffbd4937));
        dot(c, 149, 117.5, .8, const Color(0xffffd16c));
        break;
      case 'dumpling':
        dishShadow(30);
        oval(c, 150, 121, 28, 5, const Color(0xfff4ead2));
        for (final x in [142.0, 150.0, 158.0]) {
          oval(c, x, 119, 7, 4, const Color(0xffe6c891));
          oval(c, x, 118, 6, 3, const Color(0xfff6e1b6));
        }
        break;
      case 'pizza':
        dishShadow(28);
        oval(c, 150, 121, 27, 5, const Color(0xfff4ead2));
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
        dishShadow(27);
        oval(c, 150, 121, 26, 5, const Color(0xfff4ead2));
        for (final x in [145.0, 154.0]) {
          box(c, x - 3.5, 114, 7, 6, 1.6, const Color(0xffb47b49));
          line(c, x - 1.8, 116, x + 1.8, 116, const Color(0xffefd094), 1);
        }
        break;
      case 'skewer':
        dishShadow(27);
        oval(c, 150, 121, 26, 5, const Color(0xfff4ead2));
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
        // Unrecognized values retain a simple plated meal.
        dishShadow(28);
        oval(c, 150, 121, 26, 4, const Color(0xfff2e6ca));
        oval(c, 145, 119.2, 9, 3.2, const Color(0xfffbf2d8));
        oval(c, 151, 118.6, 7, 3, const Color(0xffa86b49));
        oval(c, 155, 120.2, 7, 2.6, const Color(0xff789756));
    }
    c.restore();
  }
}

extension _MealChoreography on _EventPainter {
  void _drawTwoPersonMeal(Canvas c, String dish, double t) {
    _drawEventTable(c);
    _drawEventChair(c, 108);
    _drawEventChair(c, 192);
    const readyAt = .39;
    const seatedAt = .53;
    final placement = Curves.easeInOut
        .transform(((t - readyAt) / (seatedAt - readyAt)).clamp(0.0, 1.0));
    for (final atRight in [true, false]) {
      final other = entrance.walkDirection < 0 ? !atRight : atRight;
      final sitX = atRight ? 192.0 : 108.0;
      final side = atRight ? 1.0 : -1.0;
      final arrival = atRight ? readyAt : .34;
      final walk = Curves.easeInOut.transform((t / arrival).clamp(0.0, 1.0));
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
      final bite = math.max(
        _biteBetween(t, seatedAt + offset, .70 + offset),
        _biteBetween(t, .75 + offset, .93 + offset),
      );
      runner(c, foot, other, !atRight, stride, false,
          other ? companion ?? character : character,
          bond: other ? bond : null,
          castFriend: other && companion != null,
          seated: placement >= 1,
          plate: (dish: serving, time: t, placement: placement),
          food: t >= seatedAt ? utensil : null,
          bite: bite);
    }
  }
}
