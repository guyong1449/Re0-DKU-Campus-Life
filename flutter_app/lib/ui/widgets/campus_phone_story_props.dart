part of 'campus_event_scene.dart';

extension _CampusPhoneStoryProps on _EventPainter {
  bool drawSpecificPhoneScene(Canvas c, double t) {
    final variant = switch (id) {
      'ev_album_full' || 'phoneStorageAlbum' => 0,
      'anonymous_treehole' => 1,
      'concert_ticket_scam' => 2,
      _ => -1,
    };
    if (variant < 0) return false;

    // The props track the same movement as the hand; the screen stays well
    // outside the face silhouette even at the top of the gesture.
    final ambient = sceneAmbientPhase;
    final beat = ambient ??
        (timelineMilliseconds > 0 ? t * timelineMilliseconds / 2550 : 0.0);
    final wave = math.sin(beat * 2 * math.pi);
    final lift = (1 - math.cos(beat * 2 * math.pi)) * 2.3;
    final float = ambient == null ? 0.0 : wave * .65;
    final actor = Offset(variant == 0 ? 124 : 103, 148);
    final hand = Offset(13.2 + lift * .25, -17.5 - lift);
    final worried = math.cos(beat * 2 * math.pi) < -.22;
    final look = worried
        ? switch (variant) {
            0 => CampusSpriteExpression.squeeze,
            1 => CampusSpriteExpression.surprise,
            _ => CampusSpriteExpression.stern,
          }
        : CampusSpriteExpression.calm;

    _drawPhoneSeat(c, actor);
    runner(c, actor, false, true, 0, false, character,
        seated: true,
        frontHand: hand,
        headTilt: -.06 + lift * .024,
        headShift: lift * .16,
        expression: settledPlayerFace ?? look);
    _drawStoryHeldPhone(c, actor + hand + Offset(1.6, -10 + float),
        gallery: variant == 0);

    if (variant == 1) _drawAnonymizedScreenshot(c, wave);
    if (variant == 2) {
      // Reveal in sequence, then hold the completed chat. An instantaneous
      // or reduced-motion frame presents the meaningful final state.
      final reveal = ambient != null
          ? (timelineMilliseconds / 1650).clamp(0.0, 1.0)
          : timelineMilliseconds > 0
              ? t.clamp(0.0, 1.0)
              : 1.0;
      _drawTicketChat(c, reveal);
    }
    return true;
  }

  void _drawPhoneSeat(Canvas c, Offset p) {
    final x = p.dx, y = p.dy;
    box(c, x - 15, y - 30, 8, 22, 3, const Color(0xffbaa98e));
    box(c, x - 16, y - 11, 22, 5, 2.5, const Color(0xffd1bea0));
    line(c, x - 13, y - 7, x - 14, y + 1, const Color(0xff897965), 2);
    line(c, x + 3, y - 7, x + 5, y + 1, const Color(0xff897965), 2);
  }

  void _drawStoryHeldPhone(Canvas c, Offset top, {required bool gallery}) {
    c.save();
    c.translate(top.dx, top.dy);
    c.rotate(.17);
    box(c, 0, 0, 8.1, 12, 1.75, const Color(0xff374044));
    box(c, .85, .95, 6.4, 9.9, .95, const Color(0xffe6f3ee));
    if (gallery) {
      const tiles = [Color(0xff92b9ad), Color(0xffefc38a), Color(0xff9eaec8)];
      for (var i = 0; i < 6; i++) {
        box(c, 1.35 + (i % 3) * 1.9, 2.0 + (i ~/ 3) * 2.05, 1.57, 1.6, .25,
            tiles[(i + i ~/ 3) % tiles.length]);
      }
      box(c, 1.35, 7.5, 5.45, 1.65, .65, const Color(0xffd97767));
    } else {
      box(c, 1.5, 2.4, 5.1, 2.5, .6, const Color(0xffa4c9b7));
      box(c, 1.5, 5.5, 4.3, 1.0, .5, const Color(0xffb1c8c8));
      box(c, 1.5, 7.5, 3.6, 1.0, .5, const Color(0xffb1c8c8));
    }
    c.restore();
  }

  void _drawAnonymizedScreenshot(Canvas c, double wave) {
    final y = 58 + wave * .65;
    box(c, 179, y + 3, 92, 62, 7, const Color(0x24434d54));
    box(c, 176, y, 92, 62, 7, const Color(0xfffaf9f6));
    box(c, 182, y + 5, 80, 11, 4, const Color(0xffe8edeb));
    dot(c, 189, y + 10.5, 2.6, const Color(0xff8aa899));
    box(c, 195, y + 9, 23, 3, 1.5, const Color(0xffadbcb5));
    box(c, 182, y + 21, 80, 21, 4, const Color(0xffebefed));
    // The dark bars make it visibly a cropped / anonymized screenshot.
    box(c, 188, y + 26, 38, 3, 1, const Color(0xff56636a));
    box(c, 188, y + 33, 59, 3, 1, const Color(0xff56636a));
    box(c, 183, y + 48, 35, 3, 1.5, const Color(0xffb8c1bd));
    box(c, 183, y + 54, 24, 3, 1.5, const Color(0xffb8c1bd));
    for (final x in [246.0, 251.0, 256.0]) {
      dot(c, x, y + 52, .9, const Color(0xff8f9d96));
    }
  }

  void _drawTicketChat(Canvas c, double t) {
    const x = 171.0, y = 51.0, w = 103.0;
    box(c, x + 3, y + 4, w, 85, 7, const Color(0x28434d54));
    box(c, x, y, w, 85, 7, const Color(0xfffdfcf9));
    box(c, x + 1, y + 1, w - 2, 13, 6, const Color(0xfff3f5f2));
    oval(c, x + 15, y + 7, 9, 6, const Color(0xff5eaa72));
    oval(c, x + 18, y + 9, 6, 4.8, const Color(0xff86c78b));
    for (final dx in [13.5, 16.0, 18.4, 20.3]) {
      dot(c, x + dx, y + (dx > 17 ? 9.1 : 6.7), .55, const Color(0xfffdfcf9));
    }
    box(c, x + 25, y + 5.5, 32, 2, 1, const Color(0xff9ca8a0));

    _drawChatBeat(c, t, .02, () {
      box(c, x + 7, y + 21, 9, 9, 2, const Color(0xffb4c7c1));
      box(c, x + 19, y + 20, 49, 12, 3, const Color(0xffb3ddaa));
      box(c, x + 23, y + 24.5, 36, 2, 1, const Color(0xff71996e));
    });
    _drawChatBeat(c, t, .22, () {
      box(c, x + 86, y + 38, 9, 9, 2, const Color(0xffaec0cb));
      box(c, x + 36, y + 36, 47, 12, 3, const Color(0xff9ed498));
      box(c, x + 41, y + 40.5, 32, 2, 1, const Color(0xff689265));
    });
    _drawChatBeat(c, t, .44, () {
      box(c, x + 35, y + 53, 48, 23, 3, const Color(0xffe89754));
      oval(c, x + 44, y + 63, 8, 8, const Color(0xfff8cd9c));
      line(c, x + 42, y + 64, x + 46, y + 62, const Color(0xffaf6033), .8);
      line(c, x + 44.4, y + 61.7, x + 46, y + 62, const Color(0xffaf6033), .8);
      line(c, x + 46, y + 62, x + 45.6, y + 63.5, const Color(0xffaf6033), .8);
      box(c, x + 51, y + 60, 23, 2, 1, const Color(0xfffff1df));
      box(c, x + 51, y + 66, 16, 1.4, .7, const Color(0xfff8d4b2));
    });
  }

  void _drawChatBeat(Canvas c, double t, double start, void Function() draw) {
    if (t < start) return;
    final slide = ((t - start) / .11).clamp(0.0, 1.0);
    c.save();
    c.translate(0, 4 * (1 - Curves.easeOutCubic.transform(slide)));
    draw();
    c.restore();
  }
}
