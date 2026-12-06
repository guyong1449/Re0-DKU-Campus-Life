import '../models/campus_appearance.dart';
import '../models/campus_run.dart';
import 'campus_catalog.dart';

export '../models/campus_appearance.dart' show CampusExpression;

typedef _Face = CampusExpression;
typedef _Cast = CampusCharacter;

enum _Moment {
  opening(('At the start', '事件开场')),
  completed(('When completed', '行动完成')),
  declined(('When passed over', '决定先不接')),
  missed(('When attempted but missed', '接下后确实没完成'));

  const _Moment(this.label);
  final CampusCopy label;
}

class _EventFaces {
  const _EventFaces({this.opening, this.completed, this.declined, this.missed});

  final _Face? opening;
  final _Face? completed;
  final _Face? declined;
  final _Face? missed;

  _Face? at(_Moment moment) => switch (moment) {
        _Moment.opening => opening,
        _Moment.completed => completed,
        _Moment.declined => declined,
        _Moment.missed => missed,
      };
}

const _eventFaces = {
  'profCoffee': _EventFaces(opening: _Face.talk, completed: _Face.smile),
  'profLunch': _EventFaces(opening: _Face.talk, completed: _Face.happySmile),
  'arcadeDate':
      _EventFaces(opening: _Face.blushSmile, completed: _Face.blushHappySmile),
  'lakePicnic': _EventFaces(opening: _Face.talk, completed: _Face.happyLaugh),
  'friendTea': _EventFaces(opening: _Face.talk, completed: _Face.smile),
  'friendProject':
      _EventFaces(opening: _Face.talk, completed: _Face.happySmile),
  'clubWelcome':
      _EventFaces(opening: _Face.flustered, completed: _Face.blushSmile),
  'clubShowcase':
      _EventFaces(opening: _Face.flusteredTalk, completed: _Face.happyLaugh),
  'dateInvite':
      _EventFaces(opening: _Face.blush, completed: _Face.blushHappySmile),
  'dateWalk':
      _EventFaces(opening: _Face.blushSmile, completed: _Face.happySmile),
  'demoLab': _EventFaces(opening: _Face.neutral, completed: _Face.smile),
  'peer': _EventFaces(opening: _Face.talk),
  'expo': _EventFaces(opening: _Face.talk, completed: _Face.blushSmile),
  'shuttle': _EventFaces(
      opening: _Face.sweat,
      completed: _Face.happySmile,
      declined: _Face.sadSmile,
      missed: _Face.sad),
  'fair': _EventFaces(opening: _Face.blushTalk),
  'data': _EventFaces(opening: _Face.surprised),
  'baseline': _EventFaces(completed: _Face.sweatSmile),
  'lab': _EventFaces(opening: _Face.talk),
  'travel': _EventFaces(completed: _Face.happyLaugh),
  'mock':
      _EventFaces(opening: _Face.flustered, completed: _Face.flusteredSmile),
  'band': _EventFaces(opening: _Face.blush, completed: _Face.blushHappyLaugh),
  'farewell': _EventFaces(opening: _Face.talk, completed: _Face.happyLaugh),
  'seminar': _EventFaces(opening: _Face.talk),
  'cat': _EventFaces(opening: _Face.surprisedLaugh),
  'work': _EventFaces(opening: _Face.scared, completed: _Face.scaredLaugh),
  'music': _EventFaces(opening: _Face.talk, completed: _Face.blushHappySmile),
  'canteen': _EventFaces(opening: _Face.scaredTalk),
  'ac': _EventFaces(opening: _Face.angry),
  'innovation':
      _EventFaces(opening: _Face.sweatTalk, completed: _Face.sweatSmile),
  'teammate': _EventFaces(opening: _Face.surprisedSmile),
  'group': _EventFaces(opening: _Face.angryTalk),
  'lessonOffline':
      _EventFaces(opening: _Face.flusteredTalk, completed: _Face.resignedSmile),
  'cloudHold': _EventFaces(
      opening: _Face.sweatTalk,
      completed: _Face.smile,
      missed: _Face.worriedSweatTalk),
  'cultureAfterparty':
      _EventFaces(opening: _Face.surprisedSmile, completed: _Face.happySmile),
  'hackSprint': _EventFaces(
      opening: _Face.sweat,
      completed: _Face.challengingSmile,
      declined: _Face.resignedSmile,
      missed: _Face.worriedSweat),
  'makeupReview': _EventFaces(
      opening: _Face.talk,
      completed: _Face.resignedSmile,
      missed: _Face.sadTalk),
  'boardLost':
      _EventFaces(opening: _Face.worriedSweat, missed: _Face.sadTalk),
  'washer': _EventFaces(opening: _Face.angryTalk),
  'dryer': _EventFaces(opening: _Face.sweat),
  'dinner':
      _EventFaces(opening: _Face.flusteredTalk, completed: _Face.blushLaugh),
  'online': _EventFaces(completed: _Face.challengingLaugh),
  'diceThesis':
      _EventFaces(opening: _Face.challengingSmile, completed: _Face.happyLaugh),
  'posterBlank':
      _EventFaces(opening: _Face.surprised, completed: _Face.flusteredLaugh),
  'washerUnion': _EventFaces(opening: _Face.angry, completed: _Face.sweatLaugh),
  'gpuAuction': _EventFaces(
      opening: _Face.challengingSmile, completed: _Face.scaredSmile),
  'dumplingAlibi': _EventFaces(
      opening: _Face.surprisedLaugh,
      completed: _Face.laugh,
      declined: _Face.resignedLaugh),
  'help': _EventFaces(opening: _Face.worriedSweatTalk),
  'takeout': _EventFaces(
      opening: _Face.surprisedTalk, completed: _Face.resignedSmile),
  'paperDecision': _EventFaces(
      opening: _Face.happySmile, completed: _Face.happyLaugh),
  'halloween': _EventFaces(
      opening: _Face.scared, completed: _Face.scaredLaugh),
  'dateTogether': _EventFaces(
      opening: _Face.blush, completed: _Face.blushHappySmile),
  'relationship:zhou:dating': _EventFaces(
      opening: _Face.blushTalk, completed: _Face.blushHappyLaugh),
  'courseShowcase': _EventFaces(completed: _Face.happySmile),
  'nyuChallenge': _EventFaces(opening: _Face.sweatTalk),
};

const _surprise = {
  _Face.surprised,
  _Face.surprisedTalk,
  _Face.surprisedSmile,
  _Face.surprisedLaugh
};
const _sweat = {
  _Face.sweat,
  _Face.sweatTalk,
  _Face.sweatSmile,
  _Face.sweatLaugh
};
const _missingFaces = <CampusCharacter, Set<CampusExpression>>{
  _Cast.blond: _sweat,
  _Cast.black: {..._surprise, ..._sweat},
  _Cast.bubblegum: {..._surprise, _Face.sweatSmile, _Face.sweatLaugh},
  _Cast.tan: {
    _Face.resignedSmile,
    _Face.resignedLaugh,
    _Face.challengingSmile,
    _Face.challengingLaugh,
    _Face.scaredSmile,
    _Face.scaredLaugh,
    _Face.sweat,
    _Face.sweatTalk,
  },
};

const _intenseReactions = {
  'work': _EventFaces(missed: _Face.furious),
  'group': _EventFaces(opening: _Face.furiousTalk),
};
const _closedEyeReactions = {
  'fair': _EventFaces(completed: _Face.embarrassedSmileClosed),
  'peer': _EventFaces(completed: _Face.embarrassedLaughClosed),
};
const _castScenes = <CampusCharacter, Map<String, _EventFaces>>{
  _Cast.blond: {
    ..._intenseReactions,
    'washer': _EventFaces(missed: _Face.furiousPoliteLaugh),
    'ac': _EventFaces(missed: _Face.furiousPoliteSmile),
  },
  _Cast.black: {
    ..._intenseReactions,
    ..._closedEyeReactions,
    'washer': _EventFaces(missed: _Face.furiousLaugh),
    'posterBlank': _EventFaces(missed: _Face.furiousLaughClosed),
    'takeout': _EventFaces(missed: _Face.furiousSmile),
    'ac': _EventFaces(missed: _Face.furiousSmileClosed),
  },
  _Cast.bubblegum: {
    ..._intenseReactions,
    ..._closedEyeReactions,
    'boardLost': _EventFaces(opening: _Face.worriedSweat),
    'help': _EventFaces(opening: _Face.worriedSweatTalk),
  },
  _Cast.tan: {
    ..._intenseReactions,
    ..._closedEyeReactions,
    'online': _EventFaces(completed: _Face.seriousLaugh),
    'diceThesis': _EventFaces(opening: _Face.seriousSmile),
    'travel': _EventFaces(missed: _Face.sadLaugh),
    'farewell': _EventFaces(missed: _Face.sadSmile),
  },
};

final _facesByCast = {
  for (final cast in _Cast.values)
    cast: Set<CampusExpression>.unmodifiable({
      for (final face in _Face.values.take(_Face.embarrassedLaughClosed.index))
        if (!(_missingFaces[cast]?.contains(face) ?? false)) face,
      for (final scene in (_castScenes[cast] ?? {}).values)
        for (final moment in _Moment.values)
          if (scene.at(moment) case final face?) face,
    }),
};

Set<CampusExpression> campusExpressionsFor(CampusCharacter cast) =>
    _facesByCast[cast]!;

const campusReactionFaces = [
  _Face.triumphant,
  _Face.focused,
  _Face.refreshed,
  _Face.tired,
  _Face.dismayed,
  _Face.moved,
];

CampusExpression campusPortraitFace(
        CampusCharacter character, CampusExpression expression) =>
    campusReactionFaces.contains(expression)
        ? expression
        : _supportedFace(character, expression);

/// Uses signed changes on their own scales. A tiring week can still be a win
/// as long as energy and sanity have not fallen into their low bands.
CampusExpression campusDeltaExpression(
  Map<String, int> changes, {
  int? energyAfter,
  bool lowSanity = false,
  CampusExpression fallback = _Face.neutral,
}) {
  final academic = changes['academic'] ?? 0;
  final research = changes['research'] ?? 0;
  final social = changes['life'] ?? 0;
  final romance = changes['romance'] ?? 0;
  final energy = changes['energy'] ?? 0;
  final sanity = changes['sanity'] ?? 0;
  if (lowSanity && sanity < 0 ||
      energyAfter != null && energyAfter <= 4 && energy < 0) {
    return _Face.tired;
  }
  if (academic <= -6 || research <= -6 || social <= -6 || romance <= -4) {
    return _Face.dismayed;
  }
  if (social >= 7 || romance >= 4) return _Face.moved;
  if (academic >= 9 || research >= 9) return _Face.triumphant;
  if (energy >= 3 || sanity >= 3) return _Face.refreshed;
  if (academic > 0 || research > 0) return _Face.focused;
  if (social > 0 || romance > 0) return _Face.smile;
  if (academic < 0 || research < 0 || social < 0 || romance < 0) {
    return _Face.sad;
  }
  if (energy <= -2) return _Face.tired;
  if (energy > 0) return _Face.resignedSmile;
  return fallback;
}

CampusExpression campusWeekReaction(CampusRun run,
    {required CampusCharacter character}) {
  final changes = run.settledChanges;
  // Routine attendance points should not hide an actual missed deadline.
  final missed = run.ledger
      .where((row) => row.$1.startsWith('late:'))
      .fold(0, (total, row) => total + row.$3);
  return campusDeltaExpression(
    {...changes, if (missed <= -6) 'academic': missed},
    energyAfter: run.energy,
    lowSanity: run.sanity <= (run.dailyLife == null ? 2 : run.lowSanity),
    fallback: campusReceiptExpression(run, character: character),
  );
}

CampusExpression _supportedFace(CampusCharacter cast, CampusExpression face) {
  final available = campusExpressionsFor(cast);
  if (available.contains(face)) return face;
  final substitute = switch (face) {
    _Face.surprised => _Face.neutral,
    _Face.surprisedSmile => _Face.smile,
    _Face.surprisedTalk => _Face.talk,
    _Face.surprisedLaugh || _Face.resignedLaugh => _Face.laugh,
    _Face.sweat => _Face.flustered,
    _Face.sweatTalk => _Face.flusteredTalk,
    _Face.sweatLaugh => _Face.flusteredLaugh,
    _Face.sweatSmile => _Face.flusteredSmile,
    _Face.scaredLaugh => _Face.sweatLaugh,
    _Face.scaredSmile => _Face.sweatSmile,
    _Face.sadSmile => _Face.resignedSmile,
    _Face.challengingSmile => _Face.seriousSmile,
    _Face.challengingLaugh => _Face.seriousLaugh,
    _ => _Face.neutral,
  };
  return available.contains(substitute) ? substitute : _Face.neutral;
}

CampusExpression? _eventFace(CampusCharacter cast, String id, _Moment moment) {
  final expression =
      _castScenes[cast]?[id]?.at(moment) ?? _eventFaces[id]?.at(moment);
  return expression == null ? null : _supportedFace(cast, expression);
}

CampusExpression campusOpeningExpression(String eventId,
        {CampusCharacter character = _Cast.brunet}) =>
    _eventFace(character, eventId, _Moment.opening) ?? _Face.neutral;

CampusExpression campusActionExpression(String id, String metric,
    {required CampusCharacter character}) {
  final tagged = _eventFace(character, id, _Moment.completed);
  if (tagged != null) return tagged;
  final fallback = switch ((id, metric)) {
    ('clubMusical' || 'soundCheck' || 'theatreNight' || 'micEncore', _) =>
      _Face.happyLaugh,
    ('hangPrints' || 'friendPhoto' || 'speakerQuestion', _) =>
      _Face.surprisedSmile,
    ('demoRehearsal' || 'hackTeam', _) => _Face.resignedSmile,
    (final key, _) when key.startsWith('peerMeal:') => _Face.happySmile,
    (final key, _) when key.startsWith('peerInvite:') => _Face.laugh,
    ('pilot' || 'visit' || 'share', 'research') => _Face.surprisedSmile,
    (_, 'research') => _Face.challengingSmile,
    _ => _Face.smile,
  };
  return _supportedFace(character, fallback);
}

CampusExpression campusReceiptExpression(CampusRun run,
    {CampusCharacter character = _Cast.brunet}) {
  final id = run.messageId;
  if (id != null) {
    final row = run.ledger.where((r) => r.$1 == id && r.$3 > 0).firstOrNull;
    if (row != null) {
      return campusActionExpression(id, row.$2, character: character);
    }
    if (run.reply == 'skip') {
      if (_eventFace(character, id, _Moment.declined) case final face?) {
        return face;
      }
    } else if (run.reply != null) {
      if (_eventFace(character, id, _Moment.missed) case final face?) {
        return face;
      }
    }
  }
  if (run.ledger.any((row) => row.$1.startsWith('late:'))) {
    return _supportedFace(character, _Face.resignedSmile);
  }
  if (run.sanity <= (run.dailyLife == null ? 2 : run.lowSanity) &&
      (run.settledChanges['sanity'] ?? 0) < 0) {
    return _supportedFace(character, _Face.worriedSweat);
  }
  for (final action in run.schedule.reversed) {
    if (action == 'rest') continue;
    final row = run.ledger.where((r) => r.$1 == action && r.$3 > 0).firstOrNull;
    if (row != null) {
      return campusActionExpression(action, row.$2, character: character);
    }
  }
  if (run.ledger.any((row) => row.$2 == 'life' && row.$3 > 0)) {
    return _Face.smile;
  }
  return _Face.neutral;
}

CampusExpression campusFinaleExpression(
        {required bool reached, bool recovering = false}) =>
    recovering
        ? _Face.resignedSmile
        : (reached ? _Face.happySmile : _Face.neutral);

List<CampusCopy> campusExpressionContexts(CampusExpression face,
        {CampusCharacter character = _Cast.brunet}) =>
    [
      if (face == _Face.triumphant)
        ('Course or research progress rises by 9 or more', '学业或科研进度增加 9 点及以上'),
      if (face == _Face.focused)
        ('A smaller gain in course or research progress', '学业或科研进度小幅增加'),
      if (face == _Face.refreshed)
        ('Energy or morale rises by 3 or more', '精力或心态恢复 3 点及以上'),
      if (face == _Face.tired)
        (
          'Energy falls to 4 or below, or low morale falls further',
          '精力降到 4 或以下，或心态偏低时继续下降'
        ),
      if (face == _Face.dismayed)
        (
          'A major setback, such as losing 6 academic points',
          '遇到明显损失，例如学业扣 6 点'
        ),
      if (face == _Face.moved)
        (
          'Social support rises by 7 or affection rises by 4',
          '校园经历或同伴支持增加 7 点，或好感增加 4 点'
        ),
      if (face == _Face.neutral)
        (
          'Ordinary weeks, the wardrobe and routine interruptions',
          '日常周、换装预览和普通插单'
        ),
      if (face == _Face.smile)
        ('A routine task or activity paid off', '普通任务做成了，或赶上了本周活动'),
      if (face == _supportedFace(character, _Face.resignedSmile))
        ('A routine deadline slipped', '一般作业逾期'),
      if (face == _Face.happySmile)
        ('I reached my campus goal and opened the scrapbook', '达成生涯目标后打开纪念册'),
      for (final id in campusEventTitles.keys)
        for (final moment in _Moment.values)
          if (_eventFace(character, id, moment) == face)
            (
              '${campusEventTitle(id).$1} · ${moment.label.$1}',
              '${campusEventTitle(id).$2} · ${moment.label.$2}'
            ),
    ];
