part of 'campus_event_scene.dart';

enum _ActivityFamily { academic, social, daily, special }

enum _HeldFood { lollipop, sandwich, pizza, drumstick, chopsticks, fork }

enum _Activity {
  write(_ActivityFamily.academic),
  peerReview(_ActivityFamily.academic),
  compute(_ActivityFamily.academic),
  compare(_ActivityFamily.academic),
  debug(_ActivityFamily.academic),
  present(_ActivityFamily.academic),
  listen(_ActivityFamily.academic),
  ask(_ActivityFamily.academic),
  poster(_ActivityFamily.academic),
  submit(_ActivityFamily.academic),
  revision(_ActivityFamily.academic),
  accept(_ActivityFamily.academic),
  mentor(_ActivityFamily.academic),
  contest(_ActivityFamily.academic),
  model(_ActivityFamily.academic),
  interview(_ActivityFamily.academic),
  meet(_ActivityFamily.academic),
  prototype(_ActivityFamily.academic),
  audience(_ActivityFamily.social),
  backstage(_ActivityFamily.social),
  soundcheck(_ActivityFamily.social),
  perform(_ActivityFamily.social),
  hangPhoto(_ActivityFamily.social),
  viewPhoto(_ActivityFamily.social),
  portrait(_ActivityFamily.social),
  booth(_ActivityFamily.social),
  packBooth(_ActivityFamily.social),
  career(_ActivityFamily.social),
  gameTable(_ActivityFamily.social),
  arcadePlay(_ActivityFamily.social),
  pizza(_ActivityFamily.social),
  chicken(_ActivityFamily.social),
  eat(_ActivityFamily.social),
  drink(_ActivityFamily.social),
  cart(_ActivityFamily.social),
  prep(_ActivityFamily.social),
  dumpling(_ActivityFamily.social),
  zongzi(_ActivityFamily.social),
  mooncake(_ActivityFamily.social),
  pumpkin(_ActivityFamily.social),
  couplet(_ActivityFamily.social),
  card(_ActivityFamily.social),
  sleep(_ActivityFamily.daily),
  remote(_ActivityFamily.daily),
  pickup(_ActivityFamily.daily),
  phone(_ActivityFamily.daily),
  wash(_ActivityFamily.daily),
  dry(_ActivityFamily.daily),
  payment(_ActivityFamily.daily),
  water(_ActivityFamily.daily),
  record(_ActivityFamily.daily),
  volunteerRun(_ActivityFamily.daily),
  picnic(_ActivityFamily.daily),
  tour(_ActivityFamily.daily),
  sportsWatch(_ActivityFamily.daily),
  travelPhoto(_ActivityFamily.daily),
  catMeet(_ActivityFamily.daily),
  find(_ActivityFamily.daily),
  countdown(_ActivityFamily.daily),
  ride(_ActivityFamily.daily),
  piano(_ActivityFamily.special),
  jog(_ActivityFamily.special),
  riddle(_ActivityFamily.special),
  watchScare(_ActivityFamily.special);

  const _Activity(this.family);
  final _ActivityFamily family;
}

_Activity? _sceneActivity(
    String id, CampusSetting setting, EventAct act, String? source) {
  final edition = campusWorkshopEditions[id] ?? campusWorkshopEditions[source];
  if (edition != null) return _sceneActivity(edition.sceneSource!, setting, act, null);
  final local = campusLocalOutings[id] ?? campusLocalOutings[source];
  if (local != null) return _sceneActivity(local.sceneSource!, setting, act, null);
  final programme = campusProgrammes[id];
  if (programme != null) {
    if (id == 'studentFilm' || id == 'musicListening') return _Activity.audience;
    if (id == 'readingCircle' || id == 'bookTranslation') return _Activity.peerReview;
    return _sceneActivity(programme.sceneSource!, setting, act, null);
  }
  if (id.startsWith('dining:')) return _Activity.eat;
  if (id == 'dateMeet') {
    return switch (source) {
      'guestLecture' => _Activity.peerReview,
      'teachBack' => _Activity.present,
      'fair' => _Activity.booth,
      'hackTeam' => _Activity.prototype,
      'social' => _Activity.gameTable,
      'cultureBooth' => _Activity.packBooth,
      'studyBuddy' => _Activity.compare,
      'majorMixer' => _Activity.present,
      _ => null
    };
  }
  if (id.startsWith('outing:') ||
      id.startsWith('peerMeal:') ||
      id.startsWith('peerInvite:')) {
    if (id.startsWith('outing:') && id.endsWith(':2')) return _Activity.ride;
    return switch (setting) {
      CampusSetting.cafe => _Activity.drink,
      CampusSetting.pizzeria => _Activity.pizza,
      CampusSetting.chicken => _Activity.chicken,
      CampusSetting.foodCart => _Activity.eat,
      CampusSetting.dining => _Activity.eat,
      CampusSetting.theatre => _Activity.audience,
      CampusSetting.gallery => _Activity.viewPhoto,
      CampusSetting.shanghai || CampusSetting.hangzhou => _Activity.travelPhoto,
      _ => null,
    };
  }
  if (id.startsWith('peerStudy:')) {
    return id.endsWith(':research') ? _Activity.compare : _Activity.peerReview;
  }
  if (id.startsWith('course:') || id.startsWith('makeup:')) {
    return _Activity.write;
  }
  if (id == 'social') {
    return setting == CampusSetting.market
        ? _Activity.booth
        : _Activity.gameTable;
  }
  return switch (id) {
    'makeupReview' ||
    'paperDraft' ||
    'studyBuddy' ||
    'pitch' =>
      _Activity.write,
    'peer' || 'teammate' || 'swapNotes' => _Activity.peerReview,
    'desk' ||
    'gpuAuction' ||
    'data' ||
    'baseline' ||
    'lab' ||
    'demoLab' ||
    'labUpdate' ||
    'pilot' ||
    'topicExperiment' ||
    'plannedLab' =>
      _Activity.compute,
    'archive' || 'compare' => _Activity.compare,
    'lessonOffline' || 'cloudHold' || 'hackSprint' || 'work' => _Activity.debug,
    'seminar' ||
    'clubShowcase' ||
    'demoRehearsal' ||
    'courseShowcase' ||
    'share' ||
    'conference' ||
    'teachBack' =>
      _Activity.present,
    'visit' ||
    'guestLecture' ||
    'majorMixer' ||
    'readingCircle' =>
      _Activity.listen,
    'help' ||
    'speakerQuestion' ||
    'contact' ||
    'mentor' ||
    'referral' ||
    'cc3' =>
      _Activity.ask,
    'poster' || 'posterBlank' => _Activity.poster,
    'paperSubmit' || 'innovation' => _Activity.submit,
    'paperReply' => _Activity.revision,
    'paperDecision' => _Activity.accept,
    'mentorJunior' || 'volunteer' => _Activity.mentor,
    'algoRelay' => _Activity.contest,
    'mathModel' => _Activity.model,
    'projectInterview' || 'source' || 'mock' => _Activity.interview,
    'peerChat' => _Activity.meet,
    'nyuChallenge' ||
    'friendProject' ||
    'hackTeam' ||
    'gcc' =>
      _Activity.prototype,
    'band' || 'clubMusical' || 'music' => _Activity.audience,
    'theatreNight' => _Activity.backstage,
    'soundCheck' => _Activity.soundcheck,
    'micEncore' => _Activity.perform,
    'hangPrints' => _Activity.hangPhoto,
    'friendPhoto' || 'exhibit' => _Activity.viewPhoto,
    'gradPhoto' => _Activity.portrait,
    'boothShift' || 'cultureBooth' || 'expo' => _Activity.booth,
    'fair' => _Activity.career,
    'diceThesis' || 'farewell' || 'clubWelcome' => _Activity.gameTable,
    'arcadeDate' || 'online' => _Activity.arcadePlay,
    'dinner' ||
    'arcadeSnake' ||
    'canteen' ||
    'profLunch' ||
    'dumplingAlibi' ||
    'shareTable' ||
    'friendsgiving' =>
      _Activity.eat,
    'friendTea' || 'profCoffee' || 'dateInvite' => _Activity.drink,
    'cultureAfterparty' => _Activity.cart,
    'thanksKitchen' => _Activity.prep,
    'newYearTable' => _Activity.dumpling,
    'dragonBoat' => _Activity.zongzi,
    'moonCake' => _Activity.mooncake,
    'pumpkinCarve' => _Activity.pumpkin,
    'couplets' => _Activity.couplet,
    'winterBreak' => _Activity.card,
    'rest' => _Activity.sleep,
    'ac' => _Activity.remote,
    'takeout' => _Activity.pickup,
    'family' || 'group' => _Activity.phone,
    'washer' => _Activity.wash,
    'dryer' => _Activity.dry,
    'washerUnion' => _Activity.payment,
    'gardenClub' => _Activity.water,
    'earthDay' => _Activity.record,
    'parkRun' => _Activity.volunteerRun,
    'lakePicnic' => _Activity.picnic,
    'visitorDay' || 'travel' || 'shuttle' => _Activity.tour,
    'xjtluCup' => _Activity.sportsWatch,
    'shanghaiDay' || 'hangzhouDay' || 'wuhanVisit' => _Activity.travelPhoto,
    'cat' || 'campusCatPlay' => _Activity.catMeet,
    'commonsMaze' ||
    'sortRush' ||
    'boardLost' ||
    'greenTrail' =>
      _Activity.find,
    'rain' => _Activity.drink,
    'countdown' => _Activity.countdown,
    'mayDay' => _Activity.ride,
    'club' => _Activity.piano,
    'fridayRun' || 'trackLaps' => _Activity.jog,
    'midAutumn' => _Activity.riddle,
    'halloween' => _Activity.watchScare,
    _ => switch (act) {
        EventAct.homework => _Activity.write,
        EventAct.lab => _Activity.compute,
        EventAct.talk => _Activity.present,
        EventAct.meal => _Activity.eat,
        EventAct.repair => _Activity.debug,
        EventAct.music => _Activity.perform,
        EventAct.game => _Activity.gameTable,
        EventAct.laundry => _Activity.wash,
        _ => null,
      }
  };
}

extension _EventChoreography on _EventPainter {
  bool _drawEventActivity(Canvas c, double timeline) {
    final action = _sceneActivity(id, setting, act, source);
    if (action == null) return false;
    final t = (timeline / _resultStart).clamp(0.0, 1.0);
    final meal = switch (action) {
      _Activity.eat when id.startsWith('dining:') => id.substring(7),
      _Activity.eat when id == 'dumplingAlibi' => 'dumpling',
      _Activity.eat when setting == CampusSetting.foodCart => 'skewer',
      _Activity.eat => 'canteen',
      _Activity.pizza => 'pizza',
      _Activity.chicken => 'chicken',
      _Activity.picnic => 'picnic',
      _Activity.mooncake => 'mooncake',
      _ => null,
    };
    if (meal != null) {
      _drawTwoPersonMeal(c, meal, t);
      return true;
    }
    final beat = math.sin(t * math.pi * 4);
    final homeGame = action == _Activity.arcadePlay && (setting == CampusSetting.dormGaming || setting == CampusSetting.groupGaming);
    final workstation = homeGame || {_Activity.compute, _Activity.compare, _Activity.debug, _Activity.model,
      _Activity.contest, _Activity.submit, _Activity.revision, _Activity.accept, _Activity.mentor}.contains(action);
    final seated = homeGame || switch (action) {
      _Activity.write ||
      _Activity.peerReview ||
      _Activity.compute ||
      _Activity.compare ||
      _Activity.model ||
      _Activity.contest ||
      _Activity.debug ||
      _Activity.submit ||
      _Activity.revision ||
      _Activity.accept ||
      _Activity.mentor ||
      _Activity.drink ||
      _Activity.gameTable ||
      _Activity.audience ||
      _Activity.ride ||
      _Activity.phone =>
        true,
      _ => false
    };
    double x = 119, fx = 181;
    final outdoor = action == _Activity.ride || action == _Activity.jog;
    if (outdoor) {
      // Both tracks stay entirely on pavement; neither rider crosses the other.
      final direction = action == _Activity.ride ? 1 : entrance.walkDirection;
      x = 105 + direction * (t - .5) * 100;
      fx = 167 + direction * (t - .5) * 100;
    } else if (action == _Activity.piano) {
      x = 139;
      fx = 238;
    } else if (action == _Activity.riddle) {
      x = 124;
      fx = 176;
    } else if (action == _Activity.viewPhoto || action == _Activity.hangPhoto) {
      x = 122;
      fx = 180;
    }
    final solo = {
      _Activity.phone,
      _Activity.remote,
      _Activity.pickup,
      _Activity.wash,
      _Activity.dry,
      _Activity.payment,
      _Activity.submit,
      _Activity.revision,
      _Activity.write,
      _Activity.catMeet
    }.contains(action);
    final atTable = homeGame ||
            action.family == _ActivityFamily.academic ||
            {
              _Activity.booth,
              _Activity.packBooth,
              _Activity.gameTable,
              _Activity.drink,
              _Activity.prep,
              _Activity.dumpling,
              _Activity.zongzi,
              _Activity.pumpkin,
              _Activity.couplet
            }.contains(action);
    if (atTable) {
      x = 108;
      fx = 192;
    }
    if (action == _Activity.pickup) x = 118;
    if (action == _Activity.cart) {
      x = 145;
      fx = 191;
    }
    if (action == _Activity.water) {
      x = 108;
      fx = 210;
    }
    if (action == _Activity.volunteerRun) {
      x = 168;
      fx = 246;
    }
    if (action == _Activity.catMeet) {
      x = 180;
    }
    if (action == _Activity.sleep) {
      _drawDailyAction(c, action.name, t, x, fx);
      return true;
    }
    final mirror = entrance.walkDirection < 0;
    // A free-standing table has two independent side approaches. Walls,
    // counters and landmarks keep their real orientation.
    final swapRoles = mirror && atTable && !solo;
    final leftWaiting = entrance == CampusEntrance.waitForFriend ||
        entrance == CampusEntrance.fromBack ||
        entrance == CampusEntrance.turnIn;
    final rightWaiting = entrance == CampusEntrance.joinFriend ||
        entrance == CampusEntrance.turnIn ||
        entrance == CampusEntrance.rightTogether;
    const arrival = .24;
    final a = Curves.easeInOut.transform((t / arrival).clamp(0.0, 1.0));
    c.save();
    if (atTable) {
      final offset = switch (entrance) {
        CampusEntrance.leftTogether || CampusEntrance.waitForFriend => -18.0,
        CampusEntrance.rightTogether || CampusEntrance.joinFriend => 19.0,
        _ => 0.0
      };
      c.translate(offset, 0);
      _drawEventTable(c);
    }
    if (seated && !outdoor && action != _Activity.piano) {
      for (final chair in [x, if (!solo) fx]) {
        _drawEventChair(c, chair);
      }
    }
    // Screens, poster stands and the volunteer counter sit behind the actors.
    if (action.family == _ActivityFamily.academic) {
      _drawAcademicAction(c, action.name, t);
    }
    if (action == _Activity.volunteerRun) {
      _drawDailyAction(c, action.name, t, x, fx);
    }
    for (final atRight in [true, false]) {
      if (solo && atRight) continue;
      final other = swapRoles ? !atRight : atRight;
      final anchor = atRight ? fx : x;
      final waiting = atRight ? rightWaiting : leftWaiting;
      final fixed = outdoor ||
          action == _Activity.pickup ||
          workstation ||
          action == _Activity.catMeet ||
          action == _Activity.piano ||
          action == _Activity.riddle;
      // Use only the clear near-side floor, keeping every shoe outside table legs.
      final start = waiting || fixed
          ? 0.0
          : (atRight ? 1 : -1) *
              (entrance == CampusEntrance.fromBack ? 10 : 31);
      final footX = anchor + (1 - a) * start;
      final moving = start != 0 && t > 0 && t < arrival;
      final jog = action == _Activity.jog;
      final stride = (moving || jog)
          ? math.sin((jog ? t * 10 : t / arrival * 4) * math.pi) *
              (atRight ? -1 : 1)
          : 0.0;
      final y = action == _Activity.ride
          ? 137.0
          : action == _Activity.piano
              ? 142.0
              : 145.0;
      final forward =
          action == _Activity.ride || jog && entrance.walkDirection > 0;
      final face = outdoor ? forward : !atRight;
      final crouch = id == 'campusCatPlay';
      final candy = action == _Activity.watchScare && t >= .65;
      final gesture = switch (action) {
        _ when moving => 0.0,
        _Activity.piano when !atRight => 6.0 + beat * 1.5,
        _Activity.present when !other => 3.0 + beat * 2.0,
        _ => 1.5 + beat * 1.5,
      };
      c.save();
      if (crouch) {
        c.translate(footX, y);
        c.scale(1, .83 + .015 * beat);
        c.translate(-footX, -y);
      }
      runner(
          c,
          Offset(footX, y),
          other,
          face,
          stride,
          action == _Activity.accept && t > .70,
          other ? companion ?? character : character,
          bond: other ? bond : null,
          castFriend: other && companion != null,
          seated: crouch ||
              (seated && (waiting || fixed || a >= 1)) ||
              action == _Activity.piano && !atRight,
          gesture: gesture,
          food: candy ? _HeldFood.lollipop : null,
          bite: candy ? _biteBetween(t, .67, .98) : 0);
      c.restore();
    }
    // Items in use appear only once their owners can reach them.
    if (!outdoor &&
        action != _Activity.piano && !homeGame && action != _Activity.pickup &&
        action != _Activity.catMeet &&
        t < arrival) {
      if (action == _Activity.drink) {
        box(c, 144, 108, 11, 14, 2, const Color(0xff8dc1ae));
      }
      c.restore();
      return true;
    }
    switch (action.family) {
      case _ActivityFamily.academic:
        break;
      case _ActivityFamily.social:
        _drawSocialAction(c, action.name, t, x, fx);
      case _ActivityFamily.daily:
        if (action != _Activity.volunteerRun) {
          _drawDailyAction(c, action.name, t, x, fx);
        }
      case _ActivityFamily.special:
        if (action == _Activity.piano) {
          if (t > .44 && t < .80) {
            final lift = math.sin((t - .44) / .36 * math.pi);
            fill(
                c,
                Path()
                  ..moveTo(195, 55)
                  ..lineTo(210 - 12 * lift, 53 - 4 * lift)
                  ..lineTo(213 - 13 * lift, 64 - 3 * lift)
                  ..lineTo(195, 67)
                  ..close(),
                const Color(0xfffff4dd));
          }
        } else if (action == _Activity.riddle) {
          line(c, x + 6, 124, x + 13, 115 - beat, _ink, 2);
        } else if (action == _Activity.watchScare && t < .65) {
          fill(
              c,
              Path()
                ..moveTo(x + 13, 122)
                ..lineTo(x + 40, 105 + beat * 3)
                ..lineTo(x + 43, 120 + beat * 3)
                ..close(),
              const Color(0x66fff1bd));
          line(c, x + 6, 125, x + 14, 121, _ink, 3);
        }
    }
    c.restore();
    return true;
  }
}

extension _EventFurniture on _CampusBrushes {
  void _drawEventTable(Canvas c) {
    const top = Color(0xffbc906a), edge = Color(0xff885d47);
    for (final x in [127.0, 173.0]) {
      box(c, x, 128, 3, 18, 1, edge);
      oval(c, x + 2, 147, 8, 2, const Color(0x407c6b58));
    }
    fill(
        c,
        Path()
          ..moveTo(124, 116)
          ..lineTo(176, 116)
          ..lineTo(183, 126)
          ..lineTo(117, 126)
          ..close(),
        top);
    box(c, 117, 125, 66, 4, 1, edge);
  }

  void _drawEventChair(Canvas c, double x) {
    box(c, x - 8, 128, 16, 8, 1.5, const Color(0xff8a6957));
    for (final dx in [-6.0, 5.0]) {
      line(c, x + dx, 135, x + dx, 146, const Color(0xff735342), 2);
    }
  }
}

double _biteBetween(double t, double start, double end) {
  final phase = ((t - start) / (end - start)).clamp(0.0, 1.0);
  return (1 - math.cos(phase * 2 * math.pi)) / 2;
}
