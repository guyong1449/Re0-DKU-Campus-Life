part of 'campus_event_scene.dart';

enum _SpriteHair {
  sideBob,
  roundBob,
  asymBob,
  waves,
  straightLong,
  curledBob,
  ribbon,
  sideLock,
  bluntBob,
  slightPart,
  longSweep,
  spikes,
  wisps,
  layers,
  cowlick,
  neat,
  oneEye,
  covered,
  softPart,
  closeCrop,
  crewCut,
  brushedUp,
  slickedBack,
  tuckedBob,
  curtainBob,
  curlyCrop,
  looseCurls,
  lowPony,
  highPony,
  topBun,
  sideBraid,
  twinTails,
  halfUp,
  shaved,
}

enum _SpriteClothes {
  casualShirt,
  dress,
  scarf,
  hoodie,
  hoodieDress,
  parka,
  suspenders,
  cardigan,
  knit,
  sailor,
  blazer,
  uniform,
  patient,
  loopTie,
  kimono,
  yukata,
  standCollar,
  tailoredSuit,
  rugby.patterned(),
  varsity.patterned(),
  track.patterned(),
  argyle.patterned(),
  overalls.patterned(),
  daisyDress.patterned(),
  trench.patterned(),
  labCoat.patterned();

  const _SpriteClothes() : patterned = false;
  const _SpriteClothes.patterned() : patterned = true;
  final bool patterned;
}

enum _SpriteBag { none, backpack, sling, tote, satchel, drawstring }

extension _SpriteLowerWear on _SpriteClothes {
  (Color legs, Color shoes) get lowerWear => switch (this) {
        _SpriteClothes.rugby || _SpriteClothes.varsity || _SpriteClothes.track => (
            const Color(0xff37455e),
            const Color(0xffefeee8)
          ),
        _SpriteClothes.overalls => (
            const Color(0xff475b7a),
            const Color(0xffb6784e)
          ),
        _SpriteClothes.casualShirt => (
            const Color(0xff475165),
            const Color(0xff4b505c)
          ),
        _SpriteClothes.dress || _SpriteClothes.daisyDress => (
            const Color(0xffbbb2be),
            const Color(0xff806e81)
          ),
        _SpriteClothes.scarf => (
            const Color(0xff49455b),
            const Color(0xff465169)
          ),
        _SpriteClothes.hoodie || _SpriteClothes.hoodieDress => (
            const Color(0xff484150),
            const Color(0xffded5d8)
          ),
        _SpriteClothes.parka || _SpriteClothes.trench => (
            const Color(0xff5b564d),
            const Color(0xff4b524d)
          ),
        _SpriteClothes.suspenders || _SpriteClothes.cardigan => (
            const Color(0xff68595d),
            const Color(0xff64606d)
          ),
        _SpriteClothes.knit || _SpriteClothes.argyle => (
            const Color(0xff565372),
            const Color(0xff785c50)
          ),
        _SpriteClothes.sailor => (
            const Color(0xff565372),
            const Color(0xff3e4868)
          ),
        _SpriteClothes.blazer || _SpriteClothes.uniform => (
            const Color(0xff414555),
            const Color(0xff454b62)
          ),
        _SpriteClothes.standCollar => (
            const Color(0xff2e3344),
            const Color(0xff303747)
          ),
        _SpriteClothes.tailoredSuit => (
            const Color(0xff53474c),
            const Color(0xff413743)
          ),
        _SpriteClothes.patient => (
            const Color(0xff907b8c),
            const Color(0xffdfbbc6)
          ),
        _SpriteClothes.loopTie || _SpriteClothes.labCoat => (
            const Color(0xff475165),
            const Color(0xff535f73)
          ),
        _SpriteClothes.kimono || _SpriteClothes.yukata => (
            const Color(0xff66617b),
            const Color(0xff747088)
          ),
      };
}

extension _CampusCrowdHair on CampusNpcStyle {
  _SpriteHair get crowdHair {
    const longStyles = [
      _SpriteHair.sideBob,
      _SpriteHair.roundBob,
      _SpriteHair.asymBob,
      _SpriteHair.waves,
      _SpriteHair.straightLong,
      _SpriteHair.curledBob,
      _SpriteHair.bluntBob,
      _SpriteHair.sideLock,
    ];
    const shortStyles = [
      _SpriteHair.slightPart,
      _SpriteHair.longSweep,
      _SpriteHair.spikes,
      _SpriteHair.wisps,
      _SpriteHair.layers,
      _SpriteHair.cowlick,
      _SpriteHair.neat,
      _SpriteHair.softPart,
    ];
    return (isWoman ? longStyles : shortStyles)[hairShape];
  }

  _SpriteWardrobe get npcWardrobe {
    switch (npcAppearance) {
      case CampusNpcAppearance.interviewer:
        return const _SpriteWardrobe(_SpriteHair.curledBob, _SpriteClothes.blazer,
            _SpriteBag.satchel, Color(0xff7a6351));
      case CampusNpcAppearance.shopClerk:
        return const _SpriteWardrobe(_SpriteHair.longSweep, _SpriteClothes.uniform);
      case CampusNpcAppearance.facultyMentor:
        return const _SpriteWardrobe(_SpriteHair.layers, _SpriteClothes.cardigan,
            _SpriteBag.satchel, Color(0xff575d6d));
      case null:
        break;
    }
    if (staffRole != null) {
      return switch (staffRole) {
        'guard' => _SpriteWardrobe(crowdHair, _SpriteClothes.uniform),
        'curator' || 'community-host' =>
          _SpriteWardrobe(crowdHair, _SpriteClothes.cardigan),
        _ => _SpriteWardrobe(
            crowdHair,
            const [
              _SpriteClothes.casualShirt,
              _SpriteClothes.cardigan,
              _SpriteClothes.parka,
            ][code % 3],
          ),
      };
    }
    if (faculty) {
      const facultyWomenHair = [
        _SpriteHair.sideBob,
        _SpriteHair.roundBob,
        _SpriteHair.bluntBob,
        _SpriteHair.waves,
      ];
      const facultyMenHair = [
        _SpriteHair.neat,
        _SpriteHair.slightPart,
        _SpriteHair.softPart,
        _SpriteHair.layers,
      ];
      final hairPool = isWoman ? facultyWomenHair : facultyMenHair;
      return _SpriteWardrobe(
        hairPool[hairShape % hairPool.length],
        switch (portrait) {
          CampusPortraitLook.m16 => _SpriteClothes.blazer,
          null ||
          CampusPortraitLook.f03 ||
          CampusPortraitLook.f04 ||
          CampusPortraitLook.f20 ||
          CampusPortraitLook.m03 ||
          CampusPortraitLook.m09 ||
          CampusPortraitLook.m14 ||
          CampusPortraitLook.f01 ||
          CampusPortraitLook.f06 ||
          CampusPortraitLook.f07 ||
          CampusPortraitLook.m01 ||
          CampusPortraitLook.m05 ||
          CampusPortraitLook.m06 ||
          CampusPortraitLook.f11 ||
          CampusPortraitLook.m15 ||
          CampusPortraitLook.f05 ||
          CampusPortraitLook.m04 ||
          CampusPortraitLook.m07Black ||
          CampusPortraitLook.m07White ||
          CampusPortraitLook.f09Black ||
          CampusPortraitLook.f09White =>
            _SpriteClothes.loopTie,
        },
        _SpriteBag.satchel,
        const Color(0xff7b6656),
      );
    }
    if (ta) {
      const taClothes = [
        _SpriteClothes.casualShirt,
        _SpriteClothes.knit,
        _SpriteClothes.cardigan,
      ];
      return _SpriteWardrobe(
        crowdHair,
        taClothes[(code ~/ 4) % taClothes.length],
        _SpriteBag.tote,
        const Color(0xff6b7c74),
      );
    }
    const plainStudentClothes = [
      _SpriteClothes.casualShirt,
      _SpriteClothes.knit,
      _SpriteClothes.cardigan,
      _SpriteClothes.hoodie,
      _SpriteClothes.parka,
    ];
    const studentBags = [
      _SpriteBag.none,
      _SpriteBag.backpack,
      _SpriteBag.tote,
      _SpriteBag.sling,
    ];
    const bagColors = [
      Color(0xff64736b),
      Color(0xff7a6a5e),
      Color(0xff5b6e80),
      Color(0xff8c7a6b),
    ];
    final ov = spriteOverride;
    final resolvedHair = ov?.hairStyle == null
        ? crowdHair
        : _SpriteHair.values.where((h) => h.name == ov!.hairStyle).firstOrNull ??
            crowdHair;
    final defaultClothes =
        plainStudentClothes[(code ~/ 4) % plainStudentClothes.length];
    final resolvedClothes = ov?.clothes == null
        ? defaultClothes
        : _SpriteClothes.values
                .where((c) => c.name == ov!.clothes)
                .firstOrNull ??
            defaultClothes;
    final defaultBag = studentBags[(code ~/ 12) % studentBags.length];
    final resolvedBag = ov?.bag == null
        ? defaultBag
        : _SpriteBag.values.where((b) => b.name == ov!.bag).firstOrNull ??
            defaultBag;
    return _SpriteWardrobe(
      resolvedHair,
      resolvedClothes,
      resolvedBag,
      bagColors[(code ~/ 16) % bagColors.length],
    );
  }
}

class _SpriteWardrobe {
  const _SpriteWardrobe(this.hair, this.clothes,
      [this.bag = _SpriteBag.none, this.bagColor = const Color(0xff64736b)]);
  final _SpriteHair hair;
  final _SpriteClothes clothes;
  final _SpriteBag bag;
  final Color bagColor;
}

extension _SpriteLookStyle on CampusPortraitLook {
  _SpriteWardrobe get wardrobe => switch (this) {
        CampusPortraitLook.f03 => const _SpriteWardrobe(_SpriteHair.sideBob,
            _SpriteClothes.dress, _SpriteBag.backpack, Color(0xff82718e)),
        CampusPortraitLook.f04 => const _SpriteWardrobe(_SpriteHair.roundBob,
            _SpriteClothes.scarf, _SpriteBag.sling, Color(0xff996856)),
        CampusPortraitLook.f20 => const _SpriteWardrobe(
            _SpriteHair.asymBob, _SpriteClothes.hoodieDress),
        CampusPortraitLook.m03 => const _SpriteWardrobe(_SpriteHair.slightPart,
            _SpriteClothes.hoodie, _SpriteBag.backpack, Color(0xff77534c)),
        CampusPortraitLook.m09 => const _SpriteWardrobe(_SpriteHair.longSweep,
            _SpriteClothes.parka, _SpriteBag.sling, Color(0xffb19a69)),
        CampusPortraitLook.m14 =>
          const _SpriteWardrobe(_SpriteHair.spikes, _SpriteClothes.suspenders),
        CampusPortraitLook.m16 => const _SpriteWardrobe(_SpriteHair.wisps,
            _SpriteClothes.cardigan, _SpriteBag.tote, Color(0xffbb9c83)),
        CampusPortraitLook.f01 => const _SpriteWardrobe(_SpriteHair.waves,
            _SpriteClothes.knit, _SpriteBag.backpack, Color(0xffad655f)),
        CampusPortraitLook.f06 => const _SpriteWardrobe(
            _SpriteHair.straightLong,
            _SpriteClothes.sailor,
            _SpriteBag.satchel,
            Color(0xff536882)),
        CampusPortraitLook.f07 => const _SpriteWardrobe(_SpriteHair.curledBob,
            _SpriteClothes.sailor, _SpriteBag.tote, Color(0xff879b7c)),
        CampusPortraitLook.m01 => const _SpriteWardrobe(_SpriteHair.layers,
            _SpriteClothes.blazer, _SpriteBag.backpack, Color(0xff9c745c)),
        CampusPortraitLook.m05 => const _SpriteWardrobe(_SpriteHair.cowlick,
            _SpriteClothes.uniform, _SpriteBag.satchel, Color(0xff695975)),
        CampusPortraitLook.m06 => const _SpriteWardrobe(_SpriteHair.neat,
            _SpriteClothes.uniform, _SpriteBag.backpack, Color(0xff4f826e)),
        CampusPortraitLook.f11 =>
          const _SpriteWardrobe(_SpriteHair.bluntBob, _SpriteClothes.patient),
        CampusPortraitLook.m15 => const _SpriteWardrobe(_SpriteHair.oneEye,
            _SpriteClothes.loopTie, _SpriteBag.satchel, Color(0xff85655b)),
        CampusPortraitLook.f05 =>
          const _SpriteWardrobe(_SpriteHair.ribbon, _SpriteClothes.kimono),
        CampusPortraitLook.m04 =>
          const _SpriteWardrobe(_SpriteHair.covered, _SpriteClothes.kimono),
        CampusPortraitLook.m07Black ||
        CampusPortraitLook.m07White =>
          const _SpriteWardrobe(_SpriteHair.softPart, _SpriteClothes.yukata),
        CampusPortraitLook.f09Black => const _SpriteWardrobe(
            _SpriteHair.sideLock,
            _SpriteClothes.yukata,
            _SpriteBag.drawstring,
            Color(0xffad7c9e)),
        CampusPortraitLook.f09White => const _SpriteWardrobe(
            _SpriteHair.sideLock,
            _SpriteClothes.yukata,
            _SpriteBag.drawstring,
            Color(0xff889acc)),
      };
}

extension _SpriteWardrobeArt on _CampusBrushes {
  void _drawBackHair(Canvas c, _SpriteHair shape, Color hair,
      {required bool trimShort}) {
    // Side lengths follow the bob, lobe, or longer locks of the portrait.
    final profile = switch (shape) {
      _SpriteHair.shaved => null,
      _SpriteHair.sideBob => (-14.6, -23.0, 13.0, -25.8),
      _SpriteHair.roundBob => (-14.8, -26.0, 14.7, -26.8),
      _SpriteHair.bluntBob => (-14.7, -25.0, 14.8, -25.6),
      _SpriteHair.asymBob => (-14.4, -22.5, 14.2, -27.0),
      _SpriteHair.waves => (-17.3, -14.0, 16.2, -18.4),
      _SpriteHair.straightLong => (-15.5, -15.5, 15.4, -17.0),
      _SpriteHair.curledBob => (-17.4, -23.2, 16.5, -24.6),
      _SpriteHair.ribbon => (-14.2, -19.3, 12.2, -20.8),
      _SpriteHair.sideLock => (-15.2, -14.7, 13.3, -28.0),
      _SpriteHair.neat => (-13.6, -31.6, 10.0, -33.0),
      _SpriteHair.softPart =>
        trimShort ? (-13.7, -33.5, 10.8, -34.1) : (-15.4, -27.2, 11.8, -29.1),
      _SpriteHair.closeCrop => (-12.8, -35.9, 11.0, -36.0),
      _SpriteHair.crewCut || _SpriteHair.brushedUp => (-13.6, -34.2, 12.0, -35.5),
      _SpriteHair.slickedBack || _SpriteHair.topBun => (-13.8, -33.3, 13.0, -34.2),
      _SpriteHair.tuckedBob => (-14.7, -26.0, 11.0, -32.4),
      _SpriteHair.curtainBob => (-15.5, -25.0, 15.0, -25.8),
      _SpriteHair.curlyCrop => (-15.8, -30.0, 13.8, -31.3),
      _SpriteHair.looseCurls => (-17.9, -13.5, 17.0, -14.4),
      _SpriteHair.lowPony || _SpriteHair.highPony => (-14.1, -32.4, 12.8, -33.4),
      _SpriteHair.sideBraid => (-14.7, -25.8, 13.7, -27.5),
      _SpriteHair.twinTails => (-14.2, -26.0, 13.6, -26.8),
      _SpriteHair.halfUp => (-16.5, -16.4, 15.5, -19.2),
      _SpriteHair.longSweep || _SpriteHair.oneEye || _SpriteHair.layers =>
        trimShort ? (-13.9, -33.5, 8.3, -34.5) : (-15.2, -26.4, 8.0, -29.0),
      _SpriteHair.slightPart ||
      _SpriteHair.spikes ||
      _SpriteHair.wisps ||
      _SpriteHair.cowlick ||
      _SpriteHair.covered =>
        trimShort ? (-13.6, -33.6, 7.0, -34.8) : (-14.5, -28.2, 7.0, -31.0),
    };
    if (profile == null) return;
    final (left, leftTip, right, rightTip) = profile;
    final shade = Color.lerp(hair, const Color(0xff262233), .17)!;
    _drawTiedOrCurledHair(c, shape, shade);
    if (shape == _SpriteHair.ribbon) {
      final bow = Path()
        ..moveTo(-11, -39)
        ..cubicTo(-16, -46, -21, -46, -20, -40)
        ..quadraticBezierTo(-19, -36.5, -12, -38)
        ..cubicTo(-19, -38, -20, -33, -17, -33)
        ..quadraticBezierTo(-13, -33, -11, -39)
        ..close();
      fill(c, bow, const Color(0xff302c35));
    }
    final silhouette = Path()
      ..moveTo(-11.5, -44)
      ..cubicTo(left - 2.3, -39.5, left - .35, leftTip - 5, left, leftTip)
      ..cubicTo(left + 2.3, leftTip + 2, left + 6, leftTip + 1, -6, -26)
      ..quadraticBezierTo(0, -25, 6, -26)
      ..cubicTo(
          right - 4, rightTip + 1, right - 1.4, rightTip + .6, right, rightTip)
      ..cubicTo(right - .9, rightTip - 5, right + 1, -39, 10, -44)
      ..close();
    fill(c, silhouette, shade);
  }

  void _drawTiedOrCurledHair(Canvas c, _SpriteHair shape, Color shade) {
    final hairPaint = Paint()..color = shade;
    void curl(double x, double y, double w, double h) {
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), hairPaint);
    }

    void tail(double startX, double startY, double endX, double endY) {
      final width = endX < startX ? -1.0 : 1.0;
      fill(
        c,
        Path()
          ..moveTo(startX, startY)
          ..cubicTo(startX + width * 11, startY - 3, endX + width * 5,
              endY - 7, endX, endY)
          ..cubicTo(endX - width * 1, endY - 7, startX + width * 4,
              startY + 8, startX - width * 1, startY + 4)
          ..close(),
        shade,
      );
      curl(startX + width * 2, startY + 2, 5, 5);
    }

    switch (shape) {
      case _SpriteHair.lowPony:
        tail(-12, -34, -21, -18);
      case _SpriteHair.highPony:
        tail(-11, -46, -22, -26);
      case _SpriteHair.twinTails:
        tail(-12, -39, -23, -19);
        tail(11, -39, 22, -19);
      case _SpriteHair.topBun:
        curl(-2, -51, 13, 11);
      case _SpriteHair.halfUp:
        curl(-10, -46, 10, 10);
        tail(-11, -42, -17, -22);
      case _SpriteHair.sideBraid:
        for (var i = 0; i < 5; i++) {
          curl(-14.5 - i * 1.15, -30 + i * 3.6, 8 - i * .9, 6);
        }
        line(c, -20.5, -15.2, -17.3, -15.4, const Color(0xffbf8b71), 1.2);
      case _SpriteHair.looseCurls:
        for (final side in [-1, 1]) {
          for (var i = 0; i < 5; i++) {
            curl(side * (14.5 + (i.isEven ? 2.3 : .3)), -34 + i * 4.2, 10, 9);
          }
        }
      case _SpriteHair.curlyCrop:
        for (final (x, y) in const [(-12.0, -43.0), (-9.0, -48.0),
          (-4.0, -49.5), (2.0, -49.5), (8.0, -47.7), (12.5, -43.5)]) {
          curl(x, y, 8.5, 9);
        }
      default:
        break;
    }
  }

  void _drawFringe(Canvas c, _SpriteHair shape, Color hair,
      {required bool detailed}) {
    if (shape == _SpriteHair.shaved) {
      fill(
        c,
        Path()
          ..moveTo(-7.6, -39.7)
          ..cubicTo(-5.8, -42.1, -2.5, -43.35, 1.4, -43.4)
          ..cubicTo(5.2, -43.35, 8.3, -42, 10.1, -39.7)
          ..cubicTo(7.4, -41, 4.4, -41.75, 1.4, -41.75)
          ..cubicTo(-2, -41.75, -5.1, -41.0, -7.6, -39.7)
          ..close(),
        hair,
      );
      return;
    }
    if (shape == _SpriteHair.closeCrop || shape == _SpriteHair.crewCut) {
      final close = shape == _SpriteHair.closeCrop;
      fill(
        c,
        Path()
          ..moveTo(-12.6, -37)
          ..cubicTo(-14.4, -43, -8, close ? -47.5 : -49.8, -3,
              close ? -47.8 : -49.5)
          ..cubicTo(6, close ? -48 : -50.2, 13, -46, 14, -39)
          ..quadraticBezierTo(9, -41.2, 5, -42.2)
          ..quadraticBezierTo(0, -42.7, -8, -40)
          ..quadraticBezierTo(-10.8, -38.4, -12.6, -37)
          ..close(),
        hair,
      );
      return;
    }
    // Keep the original round cap and vary the parting and fringe inside it.
    final bangs = Path()
      ..moveTo(-12, -33);
    if (shape == _SpriteHair.brushedUp) {
      bangs
        ..cubicTo(-14.3, -41.5, -11.8, -46.7, -6.0, -48.1)
        ..cubicTo(-1.3, -49.4, 4.2, -49.8, 7.6, -47.7);
    } else {
      bangs.quadraticBezierTo(-16, -51, 1, -48);
    }
    if (shape == _SpriteHair.wisps) {
      bangs.quadraticBezierTo(4.2, -49.0, 3, -51);
      bangs.quadraticBezierTo(6.9, -50.1, 7, -47);
    } else if (shape == _SpriteHair.cowlick) {
      bangs.quadraticBezierTo(4, -47.5, 5.1, -54.0);
      bangs.quadraticBezierTo(9, -52.3, 8, -47.4);
    }
    bangs.quadraticBezierTo(13.8, -49, 14.7, -38);
    switch (shape) {
      case _SpriteHair.straightLong || _SpriteHair.bluntBob:
        bangs.quadraticBezierTo(7, -36.3, 3, -37);
        bangs.quadraticBezierTo(-5, -36.4, -11, -38);
      case _SpriteHair.roundBob || _SpriteHair.curledBob || _SpriteHair.ribbon:
        bangs.quadraticBezierTo(11, -35.5, 8, -36.7);
        bangs.quadraticBezierTo(6, -41, 1.6, -43);
        bangs.quadraticBezierTo(-3.8, -37, -10.5, -35);
      case _SpriteHair.covered:
        bangs.quadraticBezierTo(11, -35, 7, -35.5);
        bangs.quadraticBezierTo(0, -34.4, -2, -38);
        bangs.quadraticBezierTo(-7, -35, -11, -34);
      case _SpriteHair.oneEye || _SpriteHair.longSweep || _SpriteHair.asymBob:
        bangs.quadraticBezierTo(13, -34.6, 9, -35.9);
        bangs.quadraticBezierTo(3, -36.3, -3.6, -43.4);
        bangs.quadraticBezierTo(-7, -36, -10.5, -35);
      case _SpriteHair.slightPart:
        bangs.quadraticBezierTo(9, -37, 4.8, -42);
        bangs.quadraticBezierTo(-1.5, -37.2, -10.5, -35);
      case _SpriteHair.neat:
        bangs.quadraticBezierTo(9.4, -39.7, 4.9, -42.8);
        bangs.quadraticBezierTo(-2.8, -39.8, -10.7, -36.7);
      case _SpriteHair.softPart:
        bangs.quadraticBezierTo(11.2, -35.4, 9.6, -34.1);
        bangs.quadraticBezierTo(4.7, -37.1, .8, -43.7);
        bangs.quadraticBezierTo(-4.1, -36.2, -10.6, -34.7);
      case _SpriteHair.curtainBob || _SpriteHair.looseCurls:
        bangs.quadraticBezierTo(12.9, -33.4, 11.4, -31.8);
        bangs.quadraticBezierTo(6.9, -36.3, .8, -44.7);
        bangs.quadraticBezierTo(-2.7, -36.7, -9.5, -33.8);
      case _SpriteHair.slickedBack || _SpriteHair.brushedUp || _SpriteHair.topBun:
        bangs.quadraticBezierTo(10.8, -41, 6, -43);
        bangs.quadraticBezierTo(-2, -44.5, -10.8, -37.2);
      case _SpriteHair.curlyCrop:
        bangs.quadraticBezierTo(10, -35.4, 7.6, -39);
        bangs.quadraticBezierTo(4.3, -34, 1.5, -39.6);
        bangs.quadraticBezierTo(-1, -34, -3.4, -38.9);
        bangs.quadraticBezierTo(-6, -35.7, -9.5, -37);
      case _SpriteHair.tuckedBob || _SpriteHair.halfUp || _SpriteHair.sideBraid:
        bangs.quadraticBezierTo(7.1, -38, 2.7, -44.7);
        bangs.quadraticBezierTo(-4, -37.5, -10.7, -34.0);
      case _SpriteHair.lowPony || _SpriteHair.highPony || _SpriteHair.twinTails:
        bangs.quadraticBezierTo(9.5, -36.1, 6.1, -37.2);
        bangs.quadraticBezierTo(1.8, -38.5, -1.4, -44.1);
        bangs.quadraticBezierTo(-5.9, -38.1, -10.4, -35.0);
      case _SpriteHair.closeCrop || _SpriteHair.crewCut || _SpriteHair.shaved:
        break;
      case _SpriteHair.sideBob ||
          _SpriteHair.waves ||
          _SpriteHair.sideLock ||
          _SpriteHair.spikes ||
          _SpriteHair.wisps ||
          _SpriteHair.layers ||
          _SpriteHair.cowlick:
        bangs.quadraticBezierTo(8, -37, 4, -42);
        bangs.lineTo(4, -38);
        bangs.lineTo(-1, -41);
        bangs.quadraticBezierTo(-6, -34, -9, -35);
    }
    bangs
      ..quadraticBezierTo(-6.7, -34.7, -6.65, -32.8)
      ..quadraticBezierTo(-7.25, -30, -10.55, -28.9)
      ..quadraticBezierTo(-11.5, -30.5, -12, -33);
    fill(c, bangs..close(), hair);
    if (!detailed) return;
    outline(
        c,
        Path()
          ..moveTo(-9, -42)
          ..quadraticBezierTo(-6, -46, -1.5, -46),
        Color.lerp(hair, Colors.white, .24)!,
        .75);
  }

  void _drawSpriteBag(Canvas c, _SpriteBag bag, Color color, double stride) {
    final highlight = Color.lerp(color, Colors.white, .34)!;
    final sway = stride * .75;
    c.save();
    c.translate(-10, -16);
    c.scale(.86);
    c.translate(10, 16);
    switch (bag) {
      case _SpriteBag.none:
        break;
      case _SpriteBag.backpack:
        box(c, -17, -23.5, 13, 17, 4, _ink);
        box(c, -16.4, -22.8, 12, 15.5, 3.5, color);
        box(c, -16, -15.8, 7.5, 6, 2.2, highlight);
        line(c, -15, -16, -10, -16, _ink, .8);
      case _SpriteBag.sling:
        box(c, -16, -16, 12, 8, 2.5, _ink);
        box(c, -15.5, -15.6, 11, 7, 2, color);
        line(c, -15, -13, -7, -13, highlight, 1.1);
      case _SpriteBag.tote:
        outline(
            c,
            Path()
              ..moveTo(-16, -12)
              ..quadraticBezierTo(-16, -21, -11, -21)
              ..quadraticBezierTo(-8, -20, -8, -12),
            color,
            1.5);
        box(c, -18, -12, 13, 12, 1.6, _ink);
        box(c, -17.4, -11.4, 11.8, 10.8, 1, color);
        line(c, -15, -9, -8, -9, highlight, 1.1);
      case _SpriteBag.satchel:
        box(c, -15.5 + sway, -13.5, 7, 4, 1.7, _ink);
        box(c, -19 + sway, -11, 14, 8, 2, _ink);
        box(c, -18.4 + sway, -10.4, 13, 7, 1.6, color);
        line(c, -17 + sway, -8.2, -7 + sway, -8.2, highlight, 1);
        dot(c, -12 + sway, -7.7, 1, const Color(0xffeecb85));
      case _SpriteBag.drawstring:
        outline(
            c,
            Path()
              ..moveTo(-15, -9)
              ..quadraticBezierTo(-16, -16, -11, -16)
              ..quadraticBezierTo(-7, -16, -9, -9),
            color,
            1.2);
        oval(c, -12.5 + sway, -7, 11, 8.5, _ink);
        oval(c, -12.5 + sway, -7, 9.5, 7.3, color);
        line(c, -16 + sway, -8.5, -9 + sway, -8.5, highlight, 1);
    }
    c.restore();
  }

  void _drawSpriteClothes(
      Canvas c, _SpriteClothes shape, Color shirt, Color accent,
      {required bool seated, required int neckline, bool fineStripes = false}) {
    const cream = Color(0xfff3ebe1);
    void v(Color color, {double bottom = -17.5, double width = 1.6}) {
      line(c, -5.5, -24, 1, bottom, color, width);
      line(c, 6, -24, 1, bottom, color, width);
    }

    final tone = HSLColor.fromColor(shirt);
    final edge = tone
        .withSaturation(tone.saturation * .72)
        .withLightness(tone.lightness - math.min(.13, tone.lightness * .30))
        .toColor();
    final hem = switch (shape) {
      _SpriteClothes.dress || _SpriteClothes.daisyDress => -8.0,
      _SpriteClothes.labCoat || _SpriteClothes.trench => -7.5,
      _ => -9.3,
    };
    final body = Path()
      ..moveTo(-5.2, -24)
      ..lineTo(5.2, -24)
      ..quadraticBezierTo(6.8, -24, 7.1, -22.3)
      ..lineTo(9.3, hem - 1.7)
      ..quadraticBezierTo(9.7, hem, 7.8, hem)
      ..lineTo(-8.5, hem)
      ..quadraticBezierTo(-11.3, hem + .1, -10.5, hem - 2)
      ..quadraticBezierTo(-8.3, -15, -7.1, -22.3)
      ..quadraticBezierTo(-6.7, -24, -5.2, -24)
      ..close();
    fill(c, body, shirt);
    final casual = shape == _SpriteClothes.casualShirt;
    if (!casual) {
      fill(
          c,
          Path()
            ..moveTo(-8, -18.1)
            ..quadraticBezierTo(-7.8, -12.7, -4.2, hem)
            ..lineTo(-8.5, hem)
            ..quadraticBezierTo(-11.3, hem + .1, -10.5, hem - 2)
            ..quadraticBezierTo(-9, -14, -8, -18.1)
            ..close(),
          Color.lerp(shirt, edge, .62)!);
    }
    if (shape.patterned) {
      c.save();
      c.clipPath(body);
      _drawCampusOutfit(c, shape, shirt, accent, edge, hem);
      c.restore();
    } else if (fineStripes) {
      c.save();
      c.clipPath(body);
      final stripe = Color.lerp(shirt, cream, .44)!;
      for (final y in [-17.5, -14.2, -10.9]) {
        line(c, -11, y, 10, y, stripe, .62);
      }
      c.restore();
    }
    outline(c, body, edge, casual ? 1.05 : 1.25);
    if (shape.patterned) return;
    switch (shape) {
      case _SpriteClothes.casualShirt:
        final trim = Color.lerp(edge, accent, .52)!;
        switch (neckline) {
          case 1:
            v(trim, bottom: -19, width: 1.3);
          case 2:
            line(c, 1, -24, 1, -12, trim, 1.2);
          default:
            outline(
                c,
                Path()
                  ..moveTo(-4, -23.8)
                  ..quadraticBezierTo(0, -18.8, 4.2, -23.8),
                trim,
                1.2);
        }
      case _SpriteClothes.dress:
        for (final x in [-4.5, -2.25, 0.0, 2.25, 4.5]) {
          dot(c, x, -23 + 2 * (1 - x.abs() / 4.5), 1.05, accent);
        }
        const laceY = -11.6;
        final lace = Path()..moveTo(-8.7, laceY);
        for (var x = -8.7; x < 7; x += 3.2) {
          lace.quadraticBezierTo(x + 1.6, laceY + 3.5, x + 3.2, laceY);
        }
        outline(c, lace, Color.lerp(shirt, _ink, .4)!, 1.95);
        outline(c, lace, accent, 1.05);
        dot(c, 0, -18.8, .83, accent);
      case _SpriteClothes.scarf:
        box(c, -6.8, -24.5, 13.6, 3.8, 1.8, accent);
        box(c, 1.7, -22.7, 2.7, 8.4, 1, accent);
        line(c, 2.4, -15.7, 4, -15.7, cream, .7);
      case _SpriteClothes.hoodie || _SpriteClothes.hoodieDress:
        v(accent, bottom: -20);
        line(c, -2.4, -21, -2, -16, cream, .72);
        line(c, 2.4, -21, 2.7, -17, cream, .72);
        box(c, -3, -14.5, 6, 2.7, .8, Color.lerp(shirt, accent, .38)!);
      case _SpriteClothes.parka:
        box(c, -6.7, -24, 13.4, 3.5, 1.7, accent);
        line(c, 0, -20, 0, -11, cream, .9);
        line(c, -5.9, -15.2, -2.6, -15.2, accent, 1.1);
      case _SpriteClothes.suspenders:
        line(c, -4, -23, -4, -10, accent, 1.4);
        line(c, 4, -23, 4, -10, accent, 1.4);
        line(c, -2.5, -21, 2.5, -21, accent, 1.65);
        dot(c, -4, -13, .9, const Color(0xffc8a66f));
        dot(c, 4, -13, .9, const Color(0xffc8a66f));
      case _SpriteClothes.cardigan || _SpriteClothes.patient:
        v(accent, bottom: -15.5, width: 1.85);
        line(c, 1, -15.5, 1, -10.6, accent, 1.2);
        if (shape == _SpriteClothes.patient) {
          box(c, -5.3, -17.8, 2.6, 2.1, .5, cream);
          line(c, -4.8, -16.8, -3.2, -16.8, shirt, .6);
        } else {
          dot(c, 1, -13.2, .7, _ink);
        }
      case _SpriteClothes.knit:
        v(cream, width: 1.8);
        line(c, -2.9, -20.4, 3.1, -20.4, accent, 1.8);
      case _SpriteClothes.sailor:
        v(cream, bottom: -16.5, width: 2.5);
        line(c, 1, -18, -.5, -13.4, accent, 1.55);
        line(c, 1, -18, 2.5, -13.4, accent, 1.55);
        dot(c, 1, -18, 1.12, accent);
      case _SpriteClothes.blazer || _SpriteClothes.tailoredSuit:
        final tailored = shape == _SpriteClothes.tailoredSuit;
        final lapel =
            tailored ? shirt : Color.lerp(shirt, const Color(0xffbac3cb), .22)!;
        final linen = tailored ? accent : Color.lerp(cream, accent, .53)!;
        fill(c, Path()
          ..moveTo(-4.6, -24)
          ..lineTo(5.5, -24)
          ..lineTo(.8, -16.5)
          ..close(), linen);
        fill(c, Path()
          ..moveTo(-5.2, -24)
          ..lineTo(-2.8, -24)
          ..lineTo(.65, -16.3)
          ..lineTo(-5.1, -20.3)
          ..lineTo(-4.1, -21.5)
          ..lineTo(-6.3, -22)
          ..close(), lapel);
        fill(c, Path()
          ..moveTo(4.8, -24)
          ..lineTo(2.8, -24)
          ..lineTo(.65, -16.3)
          ..lineTo(6.4, -20.4)
          ..lineTo(5, -21.5)
          ..lineTo(7.1, -22.3)
          ..close(), lapel);
        final tie = tailored
            ? const Color(0xff25162e)
            : Color.lerp(shirt, const Color(0xff744853), .55)!;
        line(c, .6, -23, .8, -17.1, tie, 1.38);
        dot(c, .8, -14.4, .68, edge);
        line(c, -5.7, -16.6, -3.3, -16.6, tailored ? edge : lapel, .83);
      case _SpriteClothes.standCollar:
        final raisedCollar = Path()
          ..moveTo(-5.5, -22)
          ..lineTo(-4.6, -26.2)
          ..quadraticBezierTo(-2.6, -25.2, -.6, -23.1)
          ..lineTo(1.1, -21.2)
          ..lineTo(3.8, -25.8)
          ..lineTo(5.3, -25.0)
          ..lineTo(5.7, -21.0)
          ..quadraticBezierTo(2.8, -19.8, 1.1, -19.8)
          ..quadraticBezierTo(-2.9, -20.2, -5.5, -22)
          ..close();
        fill(c, raisedCollar, shirt);
        outline(c, raisedCollar, edge, .65);
        line(c, 1.1, -21.2, 1.45, -10.8, edge, .72);
        dot(c, 2.65, -16.9, .71, const Color(0xff68625f));
      case _SpriteClothes.uniform:
        box(c, -3.4, -24.6, 6.8, 2.5, .8, shirt);
        for (final y in [-21.0, -17.6, -14.2]) {
          dot(c, .7, y, .78, accent);
        }
      case _SpriteClothes.loopTie:
        v(accent, bottom: -18.2, width: 1.8);
        line(c, 1, -21, 1, -13, _ink, 1.0);
        dot(c, 1, -20.5, 1.1, accent);
      case _SpriteClothes.kimono || _SpriteClothes.yukata:
        line(c, -5.5, -24, 4, -17, accent, 1.7);
        line(c, 5, -24, -.5, -19.4, accent, 1.7);
        box(c, -7, -14.5, 14, 2.7, .7, accent);
        if (shape == _SpriteClothes.yukata && !seated) {
          line(c, -4, -12, -4.5, -9, accent, .78);
          line(c, 3.2, -12, 3.5, -9, accent, .78);
        }
      default:
        throw StateError('Missing outfit: $shape');
    }
  }

  void _drawCampusOutfit(Canvas c, _SpriteClothes shape, Color shirt,
      Color accent, Color edge, double hem) {
    const ivory = Color(0xfffff4dd);
    const navy = Color(0xff253651);
    const brass = Color(0xffefb95f);
    final contrast = HSLColor.fromColor(shirt).lightness > .63 ? navy : ivory;
    final trim = Color.lerp(accent, contrast, .40)!;
    switch (shape) {
      case _SpriteClothes.rugby:
        for (final y in [-18.2, -12.9]) {
          line(c, -11, y, 10, y, trim, 2.8);
          line(c, -11, y + 1.4, 10, y + 1.4, contrast, .55);
        }
        for (final side in [-1.0, 1.0]) {
          fill(c, Path()
            ..moveTo(0, -22.4)
            ..lineTo(side * 5, -24)
            ..lineTo(side * 3.8, -19.1)
            ..close(), ivory);
        }
        dot(c, 0, -20.3, .55, navy);
      case _SpriteClothes.varsity:
        line(c, 0, -23, 0, hem, trim, 1.2);
        for (final y in [-20.0, -16.6, -13.2]) {
          dot(c, 0, y, .65, brass);
        }
        for (final side in [-1.0, 1.0]) {
          line(c, side * 6, -23, side * 9, -15, trim, 3.5);
          line(c, side * 6.2, -14.5, side * 3.6, -12.8, contrast, .9);
        }
        line(c, -11, -11, 10, -11, trim, 2.3);
        line(c, -11, -11, 10, -11, shirt, .7);
        // A stitched D patch stays legible at thumbnail size.
        final patch = Path()
          ..moveTo(2.5, -20)
          ..lineTo(2.5, -16)
          ..cubicTo(7, -16, 7, -20, 2.5, -20);
        outline(c, patch, edge, 1.9);
        outline(c, patch, contrast, 1.1);
      case _SpriteClothes.track:
        for (final side in [-1.0, 1.0]) {
          line(c, side * 9, -21, 0, -15.5, trim, 3);
          line(c, side * 9, -17.8, 0, -12.3, contrast, .85);
        }
        line(c, 0, -24, 0, hem, edge, 1.8);
        line(c, 0, -24, 0, hem, contrast, .6);
        box(c, -.8, -21.5, 1.6, 2.8, .5, accent);
      case _SpriteClothes.argyle:
        for (final x in [-6.0, 0.0, 6.0]) {
          fill(c, Path()
            ..moveTo(x, -19)
            ..lineTo(x + 3, -15.4)
            ..lineTo(x, -11.8)
            ..lineTo(x - 3, -15.4)
            ..close(), x == 0 ? trim : Color.lerp(shirt, contrast, .32)!);
          line(c, x - 3, -19, x + 3, -11.8, contrast, .48);
          line(c, x + 3, -19, x - 3, -11.8, contrast, .48);
        }
        line(c, -5, -24, 0, -19.8, trim, 1.6);
        line(c, 5, -24, 0, -19.8, trim, 1.6);
        line(c, -11, -10.9, 10, -10.9, trim, 1.1);
      case _SpriteClothes.overalls:
        for (final x in [-4.0, 4.0]) {
          line(c, x, -24, x, -17, trim, 2.2);
          dot(c, x, -18.5, 1.1, brass);
        }
        box(c, -5.7, -18, 11.4, 10, 1.3, trim);
        line(c, -10, -11, 10, -11, trim, 3.8);
        outline(c, Path()
          ..moveTo(-2.8, -16)
          ..lineTo(2.8, -16)
          ..lineTo(2.8, -13)
          ..lineTo(0, -12)
          ..lineTo(-2.8, -13)
          ..close(), shirt, .75);
      case _SpriteClothes.daisyDress:
        line(c, -9, -18, 9, -18, trim, 2.2);
        for (final (x, y) in [(-5.6, -12.3), (0.0, -14.3), (5.3, -11.8)]) {
          for (final (dx, dy) in const [(1.3, 0.0), (-1.3, 0.0), (0.0, 1.3), (0.0, -1.3)]) {
            dot(c, x + dx, y + dy, 1, contrast);
          }
          dot(c, x, y, .9, brass);
        }
      case _SpriteClothes.trench:
        for (final side in [-1.0, 1.0]) {
          line(c, side * 6, -23, 0, -18.5, trim, 2.6);
          for (final y in [-17.5, -14.8, -9.8]) {
            dot(c, side * 2.6, y, .85, contrast);
          }
        }
        line(c, -11, -12.3, 10, -12.3, trim, 2);
        box(c, -2, -13.7, 4, 2.8, .45, brass);
        box(c, -1.2, -13, 2.4, 1.4, .2, edge);
      case _SpriteClothes.labCoat:
        fill(c, Path()
          ..moveTo(-4, -24)
          ..lineTo(4, -24)
          ..lineTo(1.3, hem)
          ..lineTo(-1.3, hem)
          ..close(), accent);
        for (final side in [-1.0, 1.0]) {
          line(c, side * 5, -23, side * 2, -16, trim, 1.5);
          box(c, side * 5.3 - 2, -12.7, 4, 3.2, .5, edge);
        }
        line(c, 4.5, -19.5, 4.5, -16, navy, .95);
        line(c, 6, -19, 6, -16, const Color(0xffbc514a), .95);
        box(c, 3.2, -17.5, 4, 2.9, .4, trim);
        line(c, 4, -16.5, 6.4, -16.5, shirt, .6);
      default:
        throw StateError('Missing pattern: $shape');
    }
  }
}
