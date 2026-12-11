part of 'campus_event_scene.dart';

enum CampusScenePreviewProp { desk, chair, plant, cup, book }

/// Hit targets and edit reactions for the interactive appearance preview.
class CampusScenePreviewInteraction extends ChangeNotifier {
  CampusScenePreviewInteraction(this.reaction, this.colors);

  final AnimationController reaction;
  late final Listenable changes = Listenable.merge([this, reaction]);
  final List<Color> colors;
  final _actors = <(int, Rect)>[];
  final _previousActors = <(int, Rect)>[];
  final _extras = <({int id, CampusNpcStyle style, Offset position})>[];
  var _nextActor = 2;
  int? _draggingActor;
  Offset _grabOffset = Offset.zero;
  int? _drawingExtra;
  double _time = 0;
  Size _size = Size.zero;
  int? _selected;
  int _beat = 0;
  final _props = <(CampusScenePreviewProp, Offset)>[];
  int? _dragging;

  bool get canAddActor => _extras.length < 4;
  bool get hasAddedActors => _extras.isNotEmpty;

  void addActor(CampusNpcStyle style) {
    if (!canAddActor) return;
    final index = _extras.length;
    _extras.add((
      id: _nextActor++,
      style: style,
      position: Offset(index.isEven ? 64 + index * 19 : 248 - index * 17,
          145 - (index ~/ 2) * 16),
    ));
    notifyListeners();
  }

  void undoActor() {
    if (_extras.isEmpty) return;
    _draggingActor = null;
    _extras.removeLast();
    notifyListeners();
  }

  bool get hasProps => _props.isNotEmpty;
  bool get canAddProp => _props.length < 10;

  void addProp(CampusScenePreviewProp prop) {
    if (_props.length >= 10) return;
    final index = _props.length;
    _props.add((prop, Offset(44 + (index % 6) * 41, 145 - (index ~/ 6) * 19)));
    notifyListeners();
  }

  void undoProp() {
    if (_props.isEmpty) return;
    _dragging = null;
    _props.removeLast();
    notifyListeners();
  }

  Offset _scenePosition(Offset point) {
    final scale = math.min(_size.width / 300, _size.height / 128);
    if (scale == 0) return Offset.zero;
    return (point -
                Offset(
                  (_size.width - 300 * scale) / 2,
                  (_size.height - 128 * scale) / 2,
                )) /
            scale +
        const Offset(0, 34);
  }

  void beginDrag(Offset point) {
    _draggingActor = null;
    _dragging = null;
    final at = _scenePosition(point);
    for (final (actor, bounds) in _actors.reversed) {
      if (actor >= 2 && _viewportBounds(bounds).inflate(3).contains(point)) {
        final index = _extras.indexWhere((item) => item.id == actor);
        if (index < 0) continue;
        _draggingActor = actor;
        _grabOffset = _extras[index].position - at;
        return;
      }
    }
    for (var i = _props.length - 1; i >= 0; i--) {
      final (kind, anchor) = _props[i];
      final tabletop = kind == CampusScenePreviewProp.desk ||
          kind == CampusScenePreviewProp.chair;
      final rect = Rect.fromCenter(
        center: anchor - Offset(0, tabletop ? 10 : 6),
        width: kind == CampusScenePreviewProp.desk ? 56 : 25,
        height: tabletop ? 30 : 19,
      );
      if (rect.contains(at)) {
        _dragging = i;
        _grabOffset = anchor - at;
        return;
      }
    }
    _dragging = null;
  }

  void moveItem(Offset point) {
    final position = _scenePosition(point) + _grabOffset;
    final actor = _extras.indexWhere((item) => item.id == _draggingActor);
    if (actor >= 0) {
      final item = _extras[actor];
      _extras[actor] = (
        id: item.id,
        style: item.style,
        position:
            Offset(position.dx.clamp(22, 278), position.dy.clamp(94, 154)),
      );
      notifyListeners();
      return;
    }
    final index = _dragging;
    if (index == null) return;
    _props[index] = (
      _props[index].$1,
      Offset(position.dx.clamp(25, 275), position.dy.clamp(68, 155)),
    );
    notifyListeners();
  }

  void endDrag() {
    _dragging = null;
    _draggingActor = null;
  }

  bool tapActor(Offset point) {
    for (final (friend, bounds) in _actors.reversed) {
      if (_viewportBounds(bounds).inflate(5).contains(point)) {
        _selected = friend;
        _beat++;
        reaction.forward(from: 0);
        return true;
      }
    }
    return false;
  }

  void _startFrame(Size size, double time) {
    _size = size;
    _time = time;
    _previousActors
      ..clear()
      ..addAll(_actors);
    _actors.clear();
  }

  void _register(bool friend, Rect bounds) =>
      _actors.add((_drawingExtra ?? (friend ? 1 : 0), bounds));

  Rect _viewportBounds(Rect scene) {
    final scale = math.min(_size.width / 300, _size.height / 128);
    final x = (_size.width - 300 * scale) / 2;
    final y = (_size.height - 128 * scale) / 2 - 34 * scale;
    return Rect.fromLTRB(x + scene.left * scale, y + scene.top * scale,
        x + scene.right * scale, y + scene.bottom * scale);
  }

  CampusSpriteExpression? _reactionFace(int actor) {
    if (_selected != actor || reaction.value >= .83) return null;
    return switch (_beat % 3) {
      0 => CampusSpriteExpression.smile,
      1 => CampusSpriteExpression.grin,
      _ => CampusSpriteExpression.surprise,
    };
  }

  CampusSpriteExpression? _expressionFor(bool friend) {
    final id = friend ? 1 : 0;
    final tap = _reactionFace(id);
    if (tap != null) return tap;
    for (final (actor, area) in _previousActors) {
      if (actor == id &&
          _extras.any(
              (extra) => (extra.position - area.bottomCenter).distance < 67)) {
        return CampusSpriteExpression.smile;
      }
    }
    return null;
  }

  void _paintExtras(_EventPainter scene, Canvas canvas) {
    if (_extras.isEmpty) return;
    final cast = [
      for (final (id, room) in _actors) (id, room.bottomCenter),
      for (final actor in _extras) (actor.id, actor.position),
    ];
    final actors = [..._extras]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));
    final scale = math.min(_size.width / 300, _size.height / 128);
    canvas.save();
    canvas.clipRect(Offset.zero & _size);
    canvas.translate(
        (_size.width - 300 * scale) / 2, (_size.height - 128 * scale) / 2);
    canvas.scale(scale);
    canvas.translate(0, -34);
    for (final item in actors) {
      Offset? neighbor;
      var distance = 67.0;
      for (final (id, at) in cast) {
        if (id == item.id) continue;
        final candidate = (at - item.position).distance;
        if (candidate < distance) {
          neighbor = at;
          distance = candidate;
        }
      }
      final phase = ((_time + item.id * 430) % 3700) / 3700;
      final waving = neighbor != null && phase < .27;
      final hand =
          waving ? math.sin(phase / .27 * math.pi).clamp(0.0, 1.0) : 0.0;
      _drawingExtra = item.id;
      scene._drawCrowdMember(
        canvas,
        item.position,
        item.id,
        right: neighbor == null || neighbor.dx >= item.position.dx,
        scale: .86,
        authoredBackground: true,
        handPose: waving ? CampusHandPose.desk : null,
        handMotion: hand,
        previewStyle: item.style,
        previewExpression: _reactionFace(item.id) ??
            (neighbor == null
                ? CampusSpriteExpression.calm
                : CampusSpriteExpression.smile),
      );
      _drawingExtra = null;
    }
    canvas.restore();
  }

  void _paintProps(_EventPainter scene, Canvas canvas) {
    if (_props.isEmpty) return;
    final clip = Path()..fillType = PathFillType.evenOdd;
    clip.addRect(Offset.zero & _size);
    for (final (_, actor) in _actors) {
      clip.addRect(_viewportBounds(actor).inflate(1));
    }
    final scale = math.min(_size.width / 300, _size.height / 128);
    canvas.save();
    canvas.clipPath(clip);
    canvas.translate(
        (_size.width - 300 * scale) / 2, (_size.height - 128 * scale) / 2);
    canvas.scale(scale);
    canvas.translate(0, -34);
    for (final (kind, at) in _props) {
      final dx = at.dx;
      final dy = at.dy;
      switch (kind) {
        case CampusScenePreviewProp.desk:
          scene._drawSceneDesk(canvas, Rect.fromLTWH(dx - 24, dy - 21, 48, 5),
              dy, const Color(0xffb48763));
        case CampusScenePreviewProp.chair:
          scene._drawSceneChair(canvas, (feet: at, scale: .82));
        case CampusScenePreviewProp.plant:
          scene.box(canvas, dx - 4, dy - 7, 8, 7, 1, const Color(0xffba9274));
          scene.oval(canvas, dx, dy - 10, 10, 10, const Color(0xff71987c));
          scene.oval(canvas, dx - 4, dy - 12, 6, 5, const Color(0xff94ad82));
        case CampusScenePreviewProp.cup:
          scene.oval(canvas, dx + 4, dy - 4, 5, 5, const Color(0xffa78572));
          scene.box(canvas, dx - 4, dy - 8, 8, 8, 1.7, const Color(0xfff4e2c8));
          scene.oval(canvas, dx, dy - 7, 5, 2, const Color(0xffb68158));
        case CampusScenePreviewProp.book:
          scene.box(canvas, dx - 7, dy - 5, 14, 5, 1, const Color(0xff486f69));
          scene.box(canvas, dx - 5, dy - 4, 10, 2, .5, const Color(0xfff9edda));
      }
    }
    canvas.restore();
  }

  void _paintReaction(Canvas canvas) {
    if (colors.isEmpty || reaction.value <= 0 || reaction.value >= 1) return;
    for (final (friend, scene) in _actors.reversed) {
      if (friend != _selected) continue;
      final bounds = _viewportBounds(scene);
      final t = reaction.value;
      final fade = math.sin(t * math.pi);
      final rise = 10 * Curves.easeOutCubic.transform(t);
      canvas.save();
      canvas.clipRect(Offset.zero & _size);
      drawCampusFxStar(
        canvas,
        Offset(bounds.right + 5, bounds.top + 12 - rise),
        5.5,
        Paint()..color = colors.first.withValues(alpha: fade),
      );
      drawCampusFxStar(
        canvas,
        Offset(bounds.left - 4, bounds.top + 22 - rise),
        3.5,
        Paint()..color = colors.last.withValues(alpha: fade * .84),
      );
      canvas.restore();
      return;
    }
  }
}
