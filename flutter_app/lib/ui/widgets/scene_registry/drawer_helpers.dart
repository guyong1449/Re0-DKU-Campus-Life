part of '../campus_event_scene.dart';

/// Paired authored scenes must be validated even when cast resolution failed.
bool campusHasAuthoredSceneDrawer(String sceneId) =>
    _sceneDrawers.containsKey(sceneId);

void _lateNightDesk(_EventPainter a, Canvas c, double _) {
  a._drawLateNightDm(c);
  a.box(c, 143, 128, 8, 2, 1, const Color(0xff52616e));
  a.line(c, 147, 128, 147, 123, const Color(0xff52616e), 1);
  a.oval(c, 147, 122, 4.8, 3.8, const Color(0xff7e8e9b));
}

void _studyWhiteboard(_EventPainter a, Canvas c, double t) {
  final phase = a.sceneAmbientPhase ?? (t / _resultStart).clamp(0.0, 1.0);
  final motion = a.sceneAmbientPhase ?? t;
  a._drawAmbientDetail(c);
  a._sceneOccupied.add(const Rect.fromLTRB(118, 53, 187, 132));
  c.save();
  c.translate(0, -16);
  a._drawRollingWhiteboardScene(c, phase);
  c.restore();
  a.runner(c, const Offset(79, 150), false, true, 0, false, a.character);
  a.runner(c, const Offset(222, 150), true, false, 0, false,
      a._partner,
      castFriend: true,
      frontHand: CampusHandPose.raise,
      handMotion: .5 + .5 * math.sin(motion * math.pi * 8));
  a._drawActivityAccent(c);
}

void _gardenSearch(_EventPainter a, Canvas c, double t) {
  a._drawAmbientDetail(c);
  a._drawGardenSearch(c, a._highlightProgress(.64));
  a._drawActivityAccent(c);
}
