part of 'campus_event_scene.dart';

extension _FamilyMartOdenMotion on _EventPainter {
  void _drawFamilyMartOden(Canvas c, double t) {
    final phase = sceneAmbientPhase ?? t;
    // Serve forward; after settlement only the steam continues.
    final service = t >= 1 ? 1.0 : phase;
    final handoff =
        Curves.easeInOut.transform(((service - .15) / .42).clamp(0.0, 1.0));
    final second =
        Curves.easeInOut.transform(((service - .36) / .48).clamp(0.0, 1.0));
    const steel = Color(0xff7b8b84);
    const green = Color(0xff287a52);
    const trim = Color(0xff2c9d51);
    const counterBlue = Color(0xff1689bd);
    const ivory = Color(0xfffff8e6);
    const broth = Color(0xffbb724a);
    const daikon = Color(0xfff2cf87);
    final clerk = campusPersonStyle(null, 'npc:clerk');

    // Authored, identifiable shop worker behind a low counter. The two
    // customers stand in the open foreground rather than behind a locker.
    const clerkX = 91.0;
    if (hasScenePartner) {
      runner(c, const Offset(clerkX, 127), false, true, 0, false, character,
          scale: .90,
          actorStyle: clerk,
          paintGroundShadow: false,
          frontHand: CampusHandPose.desk);
    }
    box(c, clerkX - 6, 109, 12, 8, 1.2, green);
    line(c, clerkX - 3, 109, clerkX + 3, 109, ivory, .85);
    box(c, clerkX, 111, 3, 2, .5, ivory);
    box(c, 44, 122, 106, 15, 2, const Color(0xfffafcfb));
    box(c, 42, 119, 110, 3, 1, trim);
    box(c, 44, 134, 106, 2, 1, counterBlue);
    // Uncovered stainless oden pan with separate broth wells and daikon.
    box(c, 105, 110, 28, 9, 1.5, steel);
    oval(c, 119, 110, 28, 6, steel);
    oval(c, 119, 110, 24, 4.5, broth);
    line(c, 116, 108.2, 116, 112, steel, .85);
    oval(c, 110, 109.5, 5, 2.5, daikon);
    oval(c, 124, 109.7, 6, 2.5, daikon);
    final ladle = 2 * math.sin(phase * math.pi * 2);
    line(c, 118, 110, 129, 101 + ladle, steel, 1.3);
    oval(c, 118, 110, 6, 2.5, const Color(0xffa8b7ab));

    const player = Offset(151, 148);
    const guest = Offset(183, 154);
    runner(c, player, false, false, 0, false, character,
        frontHand: CampusHandPose.hold);
    if (hasScenePartner) {
      runner(c, guest, true, false, 0, false, _partner,
          castFriend: true, frontHand: CampusHandPose.hold);
    }

    void cup(
        double startX, double endX, double progress, double beat, double endY) {
      final x = startX + (endX - startX) * progress;
      final y =
          113 + (endY - 113) * progress - 5 * math.sin(progress * math.pi);
      // Straight sides, a paper band and an open rim. No takeout lid or clips.
      box(c, x - 4, y, 8, 10, .8, ivory);
      oval(c, x, y + 10, 8, 2.3, ivory);
      box(c, x - 4, y + 4.5, 8, 2.3, 0, trim);
      oval(c, x, y, 8.3, 2.9, ivory);
      oval(c, x, y, 6.7, 1.7, broth);
      dot(c, x - .8, y - .3, 1.05, daikon);
      final drift = (phase + beat) % 1;
      outline(
          c,
          Path()
            ..moveTo(x + 1, y - 3 - drift * 4)
            ..quadraticBezierTo(
                x - 2, y - 6 - drift * 4, x + 1, y - 9 - drift * 4),
          ivory.withValues(alpha: .70 * (1 - drift)),
          .9);
    }

    cup(110, player.dx - 13, handoff, 0, 124);
    if (hasScenePartner) cup(120, guest.dx - 13, second, .45, 129);
  }
}
