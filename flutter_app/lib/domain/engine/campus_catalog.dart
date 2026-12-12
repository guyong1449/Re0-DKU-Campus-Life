import 'dart:convert';

import '../models/campus_action_error.dart';
import '../models/campus_relationship.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'amcs_courses.dart';
import 'campus_catalog_content.dart';
import 'campus_fallback_policy.dart';
import 'campus_local_outings.dart' show campusFieldTripOutings, campusFixedRouteTaskValues, campusLocalOutings, campusRouteTasks;
import 'campus_metadata.g.dart';
import 'campus_seasons.dart' show campusProgrammes, festivalTasks;
import 'campus_social.dart' show campusDinnerPlaces, campusPeerHangouts;
import 'campus_workshops.dart' show campusWorkshopEditions;

export 'campus_catalog_content.dart' show CampusCopy, CampusTask, PeerMeeting;
export 'campus_social.dart' hide campusDinnerPlaces, campusPeerHangouts;
export 'campus_seasons.dart';
export 'campus_workshops.dart' hide campusWorkshopEncounter;
export 'campus_local_outings.dart' hide campusFixedRouteTaskValues;

final Map<String, dynamic> _coreCoursesData =
    jsonDecode(campusCoreCoursesJson) as Map<String, dynamic>;

final campusCore = Map<String, (String, CampusCopy, int)>.unmodifiable({
  for (final entry
      in (_coreCoursesData['core'] as Map<String, dynamic>).entries)
    entry.key: (
      (entry.value as Map)['code'] as String,
      decodeCampusCopy((entry.value as Map)['title']),
      (entry.value as Map)['credits'] as int,
    ),
});

String campusCode(GameCatalog catalog, String id) =>
    campusCore[id]?.$1 ??
    catalog.courses[id]?.code ??
    id.replaceFirstMapped(RegExp(r'^([A-Z]+)(?=\d)'), (m) => '${m[1]} ');

int campusCredits(GameCatalog catalog, String id) =>
    amcsCourses[id]?.credits ??
    campusCore[id]?.$3 ??
    catalog.courses[id]?.credits ??
    CampusFallbackPolicy.failMissingConfig(
      'catalog.courseCredits',
      'Unknown course "$id" in campusCredits',
    );

int campusLoad(GameCatalog catalog, Iterable<String> courses) => courses
    .where((id) => id != 'PE')
    .fold(0, (sum, id) => sum + campusCredits(catalog, id));

final campusCoursework = Map<String,
    ({CampusCopy first, CampusCopy second, CampusCopy classroom})>.unmodifiable({
  for (final entry in ((jsonDecode(campusCourseworkJson)
          as Map<String, dynamic>)['courses'] as Map<String, dynamic>)
      .entries)
    entry.key: (
      first: decodeCampusCopy((entry.value as Map)['first']),
      second: decodeCampusCopy((entry.value as Map)['second']),
      classroom: decodeCampusCopy((entry.value as Map)['classroom']),
    ),
});

CampusCopy campusAssignment(String course, int round) {
  final work = campusCoursework[course];
  if (work == null) return ('Revisit a class example', '重做一道课堂例题');
  return round.isOdd ? work.first : work.second;
}

CampusTask campusClassTask(String course) => CampusTask(
    'classroom:$course', ('Attend $course', '上 $course'),
    campusCoursework[course]?.classroom ?? ('Attend class', '去上课'),
    'academic', 0, 0, course: course);

class CampusMessage {
  const CampusMessage(this.id, this.title, this.message, this.task,
      {this.relationship});
  final String id;
  final CampusCopy title;
  final CampusCopy message;
  final CampusTask task;
  final CampusRelationshipEpisode? relationship;
}

final _demoMessage = () {
  final data = decodeCampusContentObject(campusDemoInvitationJson);
  return CampusMessage(data['id'] as String, decodeCampusCopy(data['title']),
      decodeCampusCopy(data['message']), decodeCampusTask(
          (data['task'] as Map).cast<String, dynamic>()));
}();

final _firstMeetingData = decodeCampusContentList(campusFirstMeetingsJson, 'meetings');

final _firstMeetings = List<(CampusCopy, CampusCopy, CampusCopy)>.unmodifiable([
  for (final meeting in _firstMeetingData)
    (decodeCampusCopy(meeting['title']), decodeCampusCopy(meeting['message']),
      decodeCampusCopy(meeting['action'])),
]);

final _relationshipStories = Map<String,
    (CampusBond, CampusCopy, CampusCopy, CampusCopy, CampusCopy, bool)>.unmodifiable({
  for (final entry in decodeCampusContentMap(campusRelationshipStoriesJson, 'stories').entries)
    entry.key: (
      CampusBond.values.byName(entry.value['bond'] as String),
      decodeCampusCopy(entry.value['title']), decodeCampusCopy(entry.value['message']),
      decodeCampusCopy(entry.value['action']), decodeCampusCopy(entry.value['success']),
      entry.value['romantic'] as bool,
    ),
});

CampusRelationshipEpisode? _relationshipEpisode(CampusRun run, String id) {
  final story = _relationshipStories[id];
  final custom = id == 'facultyCustom:${run.relationships.facultyRevision}'
      ? run.relationships.facultyCustom
      : id == 'relationCustom:${run.relationships.customRevision}'
          ? run.relationships.custom
          : null;
  if (story == null && custom != null) {
    return CampusRelationshipEpisode(
        id: id,
        bond: custom.bond,
        contact: custom.bond == CampusBond.mentor ? run.visitingProfessor : run.contact(custom.bond),
        title: (custom.title, custom.title),
        message: (custom.message, custom.message),
        action: (custom.action, custom.action),
        success: ('I followed through on “${custom.title}”.', '我们按约定见了面'),
        affinity: custom.affinity);
  }
  if (story == null) return null;
  final (bond, defaultTitle, defaultMessage, defaultAction, success, _) = story;
  final (title, message, action) = id == 'dateMeet'
      ? _firstMeetings[run.seed % _firstMeetings.length]
      : switch ((id, (run.seed ~/ 8) % 2)) {
          ('dateInvite', 1) => (
              ('Coffee by the library', '图书馆外的咖啡车'),
              ("By the coffee cart outside the library, {name} waved me over: “Just got to the front, what are you having?”", "{name}从图书馆门口的咖啡车旁招手：“我刚排到，你喝什么？”"),
              defaultAction
            ),
          ('dateWalk', 1) => (
              ('The long way by the lake', '沿湖绕一圈'),
              ("Once our coffee was gone, {name} said: “The sunset's really pretty today. Want to take the lakeside path back?”", "喝完咖啡，{name}问：“今天晚霞挺好看的，要不沿湖走回去？”"),
              defaultAction
            ),
          ('dateTogether', 1) => (
              ('Before we go upstairs', '宿舍楼下的那句话'),
              ("Near the dorm entrance, {name} stopped and asked: “So when I introduce you from now on, can I call you my partner?”", "快到宿舍门口，{name}停下来问：“那以后介绍你的时候，我可以说你是我对象吗？”"),
              defaultAction
            ),
          _ => (defaultTitle, defaultMessage, defaultAction),
        };
  final contact = bond == CampusBond.mentor ? run.visitingProfessor : run.contact(bond);
  return CampusRelationshipEpisode(
      id: id,
      bond: bond,
      contact: contact,
      title: title,
      message: (
        message.$1.replaceAll('{name}', contact.$1),
        message.$2.replaceAll('{name}', contact.$2)
      ),
      action: action,
      success: success,
      affinity: 2);
}

Iterable<CampusRelationshipEpisode> campusSharedEpisodes(
    CampusRun run, CampusBond bond) sync* {
  for (final memory in run.memories.reversed) {
    if (!memory.startsWith('met:')) continue;
    final id = memory.substring(4);
    if (id == 'studyBuddy' && bond == CampusBond.friendship) {
      final task = campusRouteTasks[id]!;
      yield CampusRelationshipEpisode(
          id: id,
          bond: bond,
          contact: run.contact(bond),
          title: task.title,
          action: task.title,
          message: task.detail,
          success: task.detail,
          affinity: 0);
      continue;
    }
    final episode = run.completedCustomInvites[id] ??
        _relationshipEpisode(run, id);
    if (episode != null && episode.bond == bond) yield episode;
  }
}

final campusDateSteps = Map<String, CampusCopy>.unmodifiable({
  for (final entry
      in (decodeCampusContentObject(campusDateStepsJson)['steps'] as Map<String, dynamic>).entries)
    entry.key: decodeCampusCopy(entry.value),
});

bool campusRelationshipFollowUp(String id) =>
    _relationshipStories[id]?.$6 ?? false;

final campusEventTitles = Map<String, CampusCopy>.unmodifiable({
  _demoMessage.id: _demoMessage.title,
  for (final (id, title, _, _) in campusMessageSeeds) id: title,
  for (final entry in _relationshipStories.entries) entry.key: entry.value.$2,
});

CampusCopy campusEventTitle(String id) => campusEventTitles[id]!;

bool campusLabMember(CampusRun run) => run.memories.contains('lab:joined');

List<String> campusMentorCourses(CampusRun run) => {
      if (run.mentorCourse != null) run.mentorCourse!,
      ...run.courses,
      ...run.transcript.keys,
    }.toList();

const campusPaperStages = [
  'paperDraft',
  'paperSubmit',
  'paperReply',
  'paperDecision',
  'conference',
  'mentorJunior'
];

final _outingScenes = List<(CampusCopy, CampusCopy, int, String)>.unmodifiable([
  for (final outing in decodeCampusContentList(campusRelationshipOutingsJson, 'outings'))
    (decodeCampusCopy(outing['title']), decodeCampusCopy(outing['success']),
      outing['slots'] as int, outing['sceneKey'] as String),
]);

int _outingDinnerIndex(int seed, int round, CampusBond bond) =>
    (seed + round ~/ 2 + bond.index) % campusDinnerPlaces.length;

String? campusLegacyOutingSceneKey(int seed, String id) {
  if (id.split(':') case ['outing', final roundKey, final bondKey, final indexKey]) {
    final index = int.tryParse(indexKey);
    if (index == null || index < 0 || index >= _outingScenes.length) return null;
    final round = int.tryParse(roundKey);
    final bond = CampusBond.values.asNameMap()[bondKey];
    if (index == 1 && round != null && bond != null) {
      final venue = campusDinnerPlaces.keys.elementAt(
          _outingDinnerIndex(seed, round, bond));
      return 'outing:dinner:$venue';
    }
    return _outingScenes[index].$4;
  }
  return null;
}

CampusRelationshipEpisode campusOutingMemory(
    CampusRun run, CampusTask task, int spent, int gained) {
  final bond = task.contactBond!;
  final scene = _outingScenes[int.parse(task.id.split(':').last)];
  final dinner = task.id.endsWith(':1')
      ? campusDinnerPlaces.values.elementAt(
          _outingDinnerIndex(run.seed, run.round, bond))
      : null;
  final detail = spent == task.ap
      ? dinner?.$2 ?? scene.$2
      : ("I had something else to do afterward, so we only hung out for a little while.", "后来我还有点事，我们就只一起待了一小会儿。");
  return CampusRelationshipEpisode(
      id: task.id,
      bond: bond,
      contact: run.contact(bond),
      title: task.title,
      action: task.title,
      message: task.detail,
      success: (
        '${detail.$1} $spent slots together · ♡ +$gained.',
        '${detail.$2}\n相处 $spent 格 · ♡ +$gained'
      ),
      affinity: gained);
}

final campusDiningTasks = List<CampusTask>.unmodifiable(
  decodeCampusContentList(campusDiningTasksJson, 'tasks').map(decodeCampusTask),
);

final _weeklyTasks = decodeCampusContentTasks(campusWeeklyTasksJson);

final restTask = _weeklyTasks['rest']!;

final socialTask = _weeklyTasks['social']!;

final plannedLabTask = _weeklyTasks['plannedLab']!;

final conTask = _weeklyTasks['artExhibition']!;

final sortTask = _weeklyTasks['sortRush']!;

final cultureTask = _weeklyTasks['cultureBooth']!;

final musicTask = _weeklyTasks['micEncore']!;

CampusTask campusWeeklyActivity(CampusRun run) {
  if (run.demo) return conTask;
  return switch (run.round) {
    2 || 8 || 14 => _weeklyTasks['commonsMaze']!,
    5 || 10 || 19 => _weeklyTasks['arcadeSnake']!,
    4 || 16 => sortTask,
    7 => cultureTask,
    11 || 17 => musicTask,
    final round
        when round % 3 == 0 && campusLabMember(run) =>
      plannedLabTask,
    _ => socialTask,
  };
}

class CampusMiniGame {

  const CampusMiniGame(this.id, this.title, {this.snake = false});

  final String id;

  final CampusCopy title;

  final bool snake;



  // Directions are up, right, down and left. The UI and settlement replay

  // the same moves, including wall collisions and snake growth.

  ArcadeBoard play(List<int> moves, int variant) {

    if (moves.length > 160 || moves.any((d) => d < 0 || d > 3)) {

      throw const CampusActionError("Invalid move record", "无效的移动记录");

    }

    int mirror(int cell) =>

        variant.isEven ? cell : cell ~/ 5 * 5 + 4 - cell % 5;

    final walls = snake ? <int>{} : {1, 6, 8, 11, 13, 16}.map(mirror).toSet();

    final goals = (snake ? [13, 18, 17] : [10, 22, 4]).map(mirror).toList();

    final body = [mirror(snake ? 12 : 0)];

    var points = 0;

    var over = false;

    for (final move in moves) {

      if (over || points == goals.length) break;

      final x = body.first % 5 + const [0, 1, 0, -1][move];

      final y = body.first ~/ 5 + const [-1, 0, 1, 0][move];

      final next = y * 5 + x;

      final eating = next == goals[points];

      if (x < 0 ||

          y < 0 ||

          x >= 5 ||

          y >= 5 ||

          walls.contains(next) ||

          snake &&

              body

                  .take(eating ? body.length : body.length - 1)

                  .contains(next)) {

        if (snake) over = true;

        continue;

      }

      body.insert(0, next);

      if (!snake || !eating) body.removeLast();

      if (eating) points++;

    }

    return (

      body: body,

      walls: walls,

      target: points < 3 ? goals[points] : null,

      points: points,

      over: over || points == 3 || moves.length == 160

    );

  }

}

typedef ArcadeBoard = ({

  List<int> body,

  Set<int> walls,

  int? target,

  int points,

  bool over

});

const campusMiniGames = {

  'sortRush': CampusMiniGame('sortRush', ('Find the lost items', '花园迷宫寻物')),

  'commonsMaze':

      CampusMiniGame('commonsMaze', ('Find the garden keys', '在花园里找钥匙')),

};

final _indexSupplement = <String, CampusCopy>{
  for (final entry in decodeCampusContentMap(campusActivityIndexCopyJson, 'descriptions').entries)
    entry.key: decodeCampusCopy(entry.value['detail']),
};

Iterable<(CampusCopy, CampusTask)> campusActivityIndex() sync* {
  const offers = ('Campus invitations', '校园邀约'),
      plans = ('Weekly activities', '每周行动'),
      relationships = ('People and outings', '相识与出游'),
      seasons = ('Festivals', '节日');
  CampusTask entry(String id, CampusCopy title,
          {String metric = 'life', String? source, String? sceneKey,
          CampusCopy? detail}) =>
      CampusTask(
          id,
          title,
          detail ??
              _indexSupplement[sceneKey ?? id] ??
              CampusFallbackPolicy.failMissingConfig(
                'catalog.activityIndex',
                'Missing activity index copy for "${sceneKey ?? id}"',
              ),
          metric,
          1,
          0,
          sceneSource: source, sceneKey: sceneKey);
  for (final (id, title, message, metric) in campusMessageSeeds) {
    yield (offers, entry(id, title, detail: message, metric: metric));
  }
  yield (offers, _demoMessage.task);
  for (final e in _relationshipStories.entries) {
    yield (relationships, entry(e.key, e.value.$2, detail: e.value.$3));
  }
  for (final t in campusFixedRouteTaskValues) {
    yield (campusProgrammes.containsKey(t.id) ? ('Campus programmes', '校园活动与讲座') : festivalTasks.containsKey(t.id) ? seasons : plans, t);
  }
  for (final course in {
    ...campusCoursework.keys,
    ...(jsonDecode(campusClassroomScenesJson)['courses']
        as Map<String, dynamic>).keys,
  }) {
    yield (('Class sessions','课程课堂'), campusClassTask(course));
  }
  final weekly = <String, CampusTask>{};
  for (var i = 0; i < 20; i++) {
    final r = CampusRun(0)
      ..session = i ~/ 2
      ..week = i % 2;
    final t = campusWeeklyActivity(r);
    weekly[t.id] = t;
  }
  for (final t in [restTask, ...weekly.values, plannedLabTask, conTask]) {
    yield (plans, t);
  }
  for (final (i, (activity, outcome, _, binding)) in _outingScenes.indexed) {
    yield (relationships, entry('outing:1:friendship:$i', activity,
        sceneKey: binding, detail: outcome));
    if (binding == 'outing:bistroDinner') {
      for (final venue in campusDinnerPlaces.keys) {
        yield (relationships, entry('outing:1:friendship:$i', activity,
            source: venue, sceneKey: 'outing:dinner:$venue',
            detail: campusDinnerPlaces[venue]!.$2));
      }
    }
  }
  yield (relationships, entry('peerMeal', ('Dinner at Dayu Bay', '大渔湾西餐厅'), metric: 'social'));
  for (final (place, info)
      in campusDinnerPlaces.entries.map((e) => (e.key, e.value))) {
    yield (
      relationships,
      entry('peerMeal:1:rival:$place',
          ('Dinner at ${info.$1.$1}', '约人去${info.$1.$2}吃饭'),
          sceneKey: 'peerMeal:$place', detail: info.$2)
    );
  }
  for (final (place, activity, line) in campusPeerHangouts) {
    yield (
      relationships,
      entry('peerInvite:1:rival:$place',
          ('A friend invites me for ${activity.$1}', '同学约我${activity.$2}'),
          source: place, sceneKey: 'peerInvite:$place', detail: line)
    );
  }
  for (final (i, (title, message, _)) in _firstMeetings.indexed) {
    yield (
      relationships,
      entry('dateMeet', title, sceneKey: _firstMeetingData[i]['sceneKey'] as String,
          detail: (message.$1.replaceAll('{name}', 'A classmate'),
            message.$2.replaceAll('{name}', '同学')))
    );
  }
  for (final (id, title, metric, scene) in const [
    ('peerChat', ('Exchange contacts', '聊两句，加个微信'), 'life', 'peerChat'),
    (
      'peerStudy:1:rival:academic',
      ('Study with a friend', '和朋友讨论功课'),
      'academic', 'peerStudy:academic'
    ),
    (
      'peerStudy:1:rival:research',
      ('Try a research idea together', '和朋友一起试个想法'),
      'research', 'peerStudy:research'
    ),
    ('relationCustom:1', ('Custom invitation', '自定义同学邀约'), 'life', 'relationCustom'),
    ('facultyCustom:1', ('Custom faculty meeting', '自定义教授邀约'), 'life', 'facultyCustom'),
    ('relationship:rival:dating', ('Start dating', '我们在一起了'), 'romance', 'relationship:rival:dating'),
    ('relationship:rival:friends', ('Stay friends', '我们约好继续当朋友'), 'life', 'relationship:rival:friends'),
    ('course:example', ('After-class practice', '课后加练'), 'academic', 'course:practice'),
    ('course:midterm', ('Midterm review', '期中备考'), 'academic', 'course:midterm'),
    ('makeup:1', ('Makeup submission', '补交作业'), 'academic', 'course:makeup')
  ]) {
    yield (
      id.startsWith('course:') || id.startsWith('makeup:')
          ? plans
          : relationships,
      entry(id, title, metric: metric, sceneKey: scene)
    );
  }
  for (final (id, title) in const [
    ('srs', ('Summer research', '暑期科研项目')),
    ('intern', ('Summer internship', '暑期实习')),
    ('personal', ('A summer of my own', '自主暑假'))
  ]) {
    yield (plans, entry(id, title));
  }
  for (final g in campusMiniGames.values) {
    yield (
      ('Minigames', '小游戏'),
      entry(g.id, g.title)
    );
  }
  yield (('Registration','选课'),entry('registration:seats',('Registration queue','抢课排队')));
  for (final task in campusFieldTripOutings.values) {
    yield (('Course field trips', '课程校外实践'), task);
  }
  for (final t in campusDiningTasks) {
    yield (('Dining hall','食堂吃饭'),t);
  }
  for (final t in campusWorkshopEditions.values) {
    yield (('Campus workshops', '随机工作坊'), t);
  }
  for (final t in campusLocalOutings.values) { yield (('Around campus', '校园内外'),t); }
}
