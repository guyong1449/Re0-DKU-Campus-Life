part of 'campus_event_scene.dart';

extension _ResearchSceneProps on _EventPainter {
  bool drawResearchSceneProps(Canvas c, double t) {
    final p = sceneAmbientPhase ??
        (t >= _resultStart || timelineMilliseconds <= 0
            ? .0
            : (t / _resultStart).clamp(0.0, 1.0));
    switch (id) {
      case 'interactive_installation':
        _researchRobot(c, p);
      case 'parametric_model_fail':
        _researchModel(c, p);
      case 'health_community_survey':
        _researchSurvey(c, p);
      case 'archive_manuscript':
        _researchArchive(c, p);
      case 'behavior_replication_check':
        _researchBehavior(c, p);
      case 'ppe_argument_map':
        _researchArgument(c, p);
      default:
        return false;
    }
    return true;
  }

  static const _rsInk = Color(0xff526773);
  static const _rsPaper = Color(0xfff5ebd4);
  static const _rsWood = Color(0xffaf9980);
  static const _rsSage = Color(0xff719382);
  static const _rsClay = Color(0xffb77668);

  void _researchRoom(Canvas c, Color wall, Color floor) {
    box(c, 0, 34, 300, 128, 0, wall);
    box(c, 0, 123, 300, 39, 0, floor);
  }

  void _researchPerson(Canvas c, Offset at,
      {bool primary = true,
      int crowdSlot = 1,
      bool right = false,
      bool seated = false,
      double size = .78,
      double gesture = 0,
      CampusSpriteExpression face = CampusSpriteExpression.calm}) {
    if (!hasScenePartner) return;
    if (!primary) {
      _drawCrowdMember(c, at, crowdSlot,
          right: right, scale: size, seated: seated, gesture: gesture);
      return;
    }
    runner(c, at, true, right, 0, false, companion ?? character,
        scale: size,
        seated: seated,
        bond: bond,
        castFriend: companion != null,
        gesture: gesture,
        expression: face);
  }

  void _researchTable(Canvas c, double x, double y, double w) {
    line(c, x + 7, y, x + 7, y + 23, _rsWood, 3);
    line(c, x + w - 7, y, x + w - 7, y + 23, _rsWood, 3);
    box(c, x, y, w, 6, 2, _rsWood);
  }

  void _researchRobot(Canvas c, double p) {
    final reach = math.sin(p * 2 * math.pi);
    _researchRoom(c, const Color(0xffdedbcf), const Color(0xffb7b3ae));
    box(c, 39, 45, 222, 74, 3, const Color(0xffc3c8c0));
    for (final x in [53.0, 223.0]) {
      box(c, x, 53, 24, 56, 1, _rsPaper);
      for (var i = 0; i < 3; i++) {
        line(c, x + 4, 70.0 + i * 7, x + 20, 70.0 + i * 7, _rsWood, 1);
      }
    }
    box(c, 113, 128, 78, 18, 3, _rsInk);
    box(c, 125, 100, 53, 29, 4, const Color(0xffaabbb5));
    box(c, 128, 107, 47, 14, 2, _rsInk);
    for (var i = 0; i < 4; i++) {
      dot(c, 136.0 + i * 10, 113, 2.4,
          i == 0 ? const Color(0xffe4bb70) : const Color(0xff687c81));
    }
    box(c, 137, 77, 29, 23, 5, const Color(0xffc5d3ca));
    dot(c, 152, 84, 2.5, _rsInk);
    line(c, 152, 77, 152 + reach * 4, 70, _rsInk, 1.5);
    dot(c, 152 + reach * 4, 70, 2, _rsClay);
    for (final dir in [-1.0, 1.0]) {
      final elbow = Offset(151 + dir * 37, 105 - reach * dir * 6);
      final gripper = Offset(elbow.dx + dir * 7, elbow.dy - 16);
      line(c, 151 + dir * 19, 106, elbow.dx, elbow.dy, _rsInk, 3.5);
      line(c, elbow.dx, elbow.dy, gripper.dx, gripper.dy, _rsInk, 3);
      dot(c, elbow.dx, elbow.dy, 3, _rsSage);
      dot(c, gripper.dx, gripper.dy, 2.4, _rsClay);
    }
    runner(c, const Offset(79, 148), false, true, 0, false, character,
        scale: .88,
        frontHand: Offset(16 + reach * 4, -24 - reach * 6),
        expression: CampusSpriteExpression.stern);
    _researchPerson(c, const Offset(220, 146), gesture: 3 - reach * 2);
  }

  void _researchModel(Canvas c, double p) {
    final fold = (1 - math.cos(p * math.pi * 2)) * .5;
    _researchRoom(c, const Color(0xffd8ddd7), const Color(0xffa7b1ab));
    box(c, 128, 48, 147, 79, 4, _rsInk);
    box(c, 134, 54, 135, 67, 2, const Color(0xff354956));
    for (var i = 0; i < 6; i++) {
      line(
          c, 143, 61.0 + i * 8, 257, 61.0 + i * 8, const Color(0xff4d616b), .7);
    }
    for (var layer = 0; layer < 7; layer++) {
      final f = layer / 6;
      final x = 159 + math.sin(layer * 1.05) * fold * 14;
      final y = 108 - f * (43 - fold * 16);
      final inset = f * 7;
      final mesh = Path()
        ..moveTo(x + inset, y)
        ..lineTo(x + 50 - inset - fold * f * 11, y + fold * f * 14)
        ..lineTo(x + 67 - inset + fold * f * 8, y - 5)
        ..lineTo(x + 17 + inset, y - 5)
        ..close();
      outline(
          c,
          mesh,
          layer.isEven ? const Color(0xffe3bc87) : const Color(0xffa1c5c1),
          1.3);
    }
    line(c, 239, 67, 239, 111, const Color(0xff8fa5aa), 1.5);
    dot(c, 239, 101 - fold * 31, 4, _rsClay);
    _researchTable(c, 82, 129, 194);
    box(c, 88, 122, 33, 7, 1, const Color(0xffdac6a4));
    for (var i = 0; i < 5; i++) {
      box(c, 93.0 + i * 4, 109 - i * 1.2, 4, 13 + i * 1.2, 0,
          const Color(0xffc8af91));
    }
    runner(c, const Offset(59, 151), false, true, 0, false, character,
        scale: .9,
        gesture: 3 + fold * 2,
        expression: fold > .6
            ? CampusSpriteExpression.surprise
            : CampusSpriteExpression.calm);
  }

  void _researchSurvey(Canvas c, double p) {
    final nod = math.sin(p * math.pi * 2);
    _researchRoom(c, const Color(0xffdee5dc), const Color(0xffb7c1ab));
    for (var i = 0; i < 5; i++) {
      final x = 11.0 + i * 57;
      final top = 45.0 + (i * 7 % 25);
      box(
          c,
          x,
          top,
          51,
          105 - top,
          1,
          const [
            Color(0xffaebabb),
            Color(0xffbcb5a9),
            Color(0xff99acaf)
          ][i % 3]);
      for (var col = 0; col < 4; col++) {
        for (var row = 0; row < 3; row++) {
          box(c, x + 5 + col * 11, top + 5 + row * 9, 6, 5, .4,
              const Color(0xffdfe1d4));
        }
      }
    }
    box(c, 0, 112, 300, 18, 0, const Color(0xffd3c6ad));
    line(c, 0, 133, 300, 133, const Color(0xffddd6be), 1.4);
    runner(c, const Offset(89, 151), false, true, 0, false, character,
        scale: .88, frontHand: Offset(17, -25 + nod * 2));
    _researchPerson(c, const Offset(212, 148),
        gesture: 2 + nod * 2,
        face: nod > .2
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm);
    c.save();
    c.translate(110, 127 + nod * 2);
    c.rotate(-.31);
    box(c, -8, -8, 13, 18, 1.3, _rsPaper);
    for (var i = 0; i < 4; i++) {
      line(
          c, -5, -5.0 + 3 * i, 2, -5.0 + 3 * i, i == 2 ? _rsClay : _rsSage, .8);
    }
    c.restore();
  }

  void _researchArchive(Canvas c, double p) {
    final lean = math.sin(p * 2 * math.pi);
    _researchRoom(c, const Color(0xffded2bd), const Color(0xffb8a48d));
    for (final row in [67.0, 86.0, 105.0]) {
      box(c, 10, row - 17, 112, 20, 1, const Color(0xff998777));
      for (var i = 0; i < 11; i++) {
        final h = 8.0 + (i % 3) * 3;
        box(
            c,
            15.0 + i * 9,
            row - h,
            7,
            h,
            1,
            const [
              Color(0xffb5997f),
              Color(0xff71887a),
              Color(0xffad736a)
            ][i % 3]);
      }
    }
    runner(c, const Offset(61, 149), false, true, 0, false, character,
        scale: .86, frontHand: Offset(18 + lean * 2, -25));
    _researchTable(c, 86, 119, 76);
    for (var i = 0; i < 3; i++) {
      box(c, 88.0 + i * 2, 116.0 - i * 3, 28, 4, 1, _rsSage);
    }
    c.save();
    c.translate(127, 115);
    c.scale(.55, .32);
    _researchOpenManuscript(c);
    c.restore();
    box(c, 175, 60, 109, 76, 6, const Color(0xffc1ae92));
    box(c, 180, 65, 99, 66, 4, _rsPaper);
    line(c, 142, 116, 175, 106, _rsClay, 1.2);
    c.save();
    c.translate(229, 99);
    c.scale(1.42);
    _researchOpenManuscript(c);
    c.restore();
  }

  void _researchOpenManuscript(Canvas c) {
    for (final side in [-1.0, 1.0]) {
      final page = Path()
        ..moveTo(0, -15)
        ..quadraticBezierTo(side * 13, -19, side * 25, -15)
        ..lineTo(side * 25, 13)
        ..quadraticBezierTo(side * 12, 9, 0, 15)
        ..close();
      fill(c, page, const Color(0xffead8af));
      outline(c, page, _rsWood, .9);
      for (var row = 0; row < 5; row++) {
        final y = -10.0 + row * 4;
        line(c, side * 4, y, side * (row == 4 ? 13 : 20), y - 2, _rsWood, .7);
      }
    }
    box(c, 11, 3, 8, 5, .6, const Color(0x78b77668));
  }

  void _researchBehavior(Canvas c, double p) {
    final tap = math.sin(p * 6 * math.pi);
    _researchRoom(c, const Color(0xffdfe1d7), const Color(0xffb6c0b1));
    box(c, 24, 49, 247, 59, 4, const Color(0xffc1ccc4));
    box(c, 70, 61, 54, 35, 3, _rsInk);
    box(c, 73, 64, 48, 29, 1, const Color(0xfff0e7d1));
    dot(c, 83, 76, 3 + tap.abs(), _rsClay);
    box(c, 100, 73, 8, 8, 1, _rsSage);
    line(c, 96, 96, 96, 110, _rsInk, 2);
    runner(c, const Offset(64, 150), false, true, 0, false, character,
        seated: true, scale: .84, frontHand: Offset(20 + tap * 3, -22));
    _researchPerson(c, const Offset(205, 149),
        seated: true, size: .83, gesture: 3 + tap);
    _researchTable(c, 80, 126, 111);
    box(c, 89, 121, 22, 6, 1, _rsInk);
    for (var i = 0; i < 3; i++) {
      dot(c, 93.0 + 6 * i, 124, 1.2, _rsPaper);
    }
    box(c, 165, 116, 20, 13, 1.4, _rsPaper);
    for (var i = 0; i < 4; i++) {
      line(c, 168, 119.0 + i * 2, 181, 119.0 + i * 2, _rsWood, .6);
    }
  }

  void _researchArgument(Canvas c, double p) {
    final turn = math.sin(p * math.pi * 2);
    _researchRoom(c, const Color(0xffe4decf), const Color(0xffbfb19e));
    box(c, 76, 42, 147, 65, 3, _rsWood);
    box(c, 80, 46, 139, 57, 1, const Color(0xffedf0e4));
    box(c, 134, 53, 31, 12, 2, _rsInk);
    for (var i = 0; i < 3; i++) {
      final x = 107.0 + i * 42;
      final color = [_rsSage, _rsClay, const Color(0xff8b7d9c)][i];
      line(c, 149, 66, x, 85, color, 1.45);
      line(c, x, 85, x + 2, 79, color, 1.45);
      line(c, x, 85, x + 5, 84, color, 1.45);
      box(c, x - 11, 86, 23, 10, 1.5, color);
    }
    runner(c, const Offset(68, 149), false, true, 0, false, character,
        scale: .85,
        gesture: 3 + turn * 3,
        expression: turn > .2
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm);
    _researchPerson(c, const Offset(233, 149),
        gesture: 3 - 2 * turn,
        face: turn < -.2
            ? CampusSpriteExpression.talk
            : CampusSpriteExpression.calm);
    _researchPerson(c, const Offset(155, 139),
        primary: false,
        crowdSlot: 1,
        right: turn > 0,
        seated: true,
        size: .66,
        gesture: 2 + turn.abs());
    _researchTable(c, 111, 135, 86);
    box(c, 139, 131, 17, 5, 1, _rsPaper);
  }
}
