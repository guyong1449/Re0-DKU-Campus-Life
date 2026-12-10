import 'dart:convert';
import 'dart:math' show Random;

import '../models/campus_run.dart';
import 'campus_catalog_content.dart';
import 'campus_metadata.g.dart';

// Each turn represents a stretch of the academic year, starting in September.
const _calendarMonths = [9, 10, 11, 12, 2, 3, 4, 5];

int campusCalendarMonth(CampusRun run, {int? round}) =>
    _calendarMonths[((round ?? run.round) - 1) % 8];

int campusCalendarYear(CampusRun run, {int? round}) {
  final year = round == null ? run.year : (round - 1) ~/ 8 + 1;
  return 2025 + year + (campusCalendarMonth(run, round: round) < 9 ? 1 : 0);
}

CampusCopy campusMonthLabel(CampusRun run, {int? round}) {
  final m = campusCalendarMonth(run, round: round);
  final y = campusCalendarYear(run, round: round);
  const months = {
    9: 'Sep',
    10: 'Oct',
    11: 'Nov',
    12: 'Dec',
    2: 'Jan–Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'May'
  };
  return ('${months[m]} $y', m == 2 ? '$y年1–2月' : '$y年$m月');
}

final campusVisits = Map<String, CampusTask>.unmodifiable({
  for (final entry in ((jsonDecode(campusSeasonalVisitsJson)
          as Map<String, dynamic>)['tasks'] as Map<String, dynamic>)
      .entries)
    entry.key: decodeCampusTask(Map<String, dynamic>.from(entry.value as Map)),
});

final festivalTasks = decodeCampusContentTasks(campusFestivalTasksJson);

// Lunar-to-Gregorian dates for the years covered by the playable career.
final _festivalDates = decodeCampusContentObject(campusFestivalCalendarDatesJson);

Map<int, (int, int)> _festivalDateTable(String holiday) => Map.unmodifiable({
  for (final entry in (_festivalDates[holiday] as Map<String, dynamic>).entries)
    int.parse(entry.key): (entry.value[0] as int, entry.value[1] as int),
});

final _midAutumn = _festivalDateTable('midAutumn');

final _springFestival = _festivalDateTable('springFestival');

final summerDragonBoat = _festivalDateTable('dragonBoat');

Iterable<(String, DateTime)> campusFestivals(CampusRun run,
    {int? round}) sync* {
  if (run.demo) return;
  final y = campusCalendarYear(run, round: round);
  final m = campusCalendarMonth(run, round: round);
  final autumn = _midAutumn[y];
  if (autumn != null && autumn.$1 == m) {
    yield ('midAutumn', DateTime(y, m, autumn.$2));
    yield ('moonCake', DateTime(y, m, autumn.$2));
  }
  switch (m) {
    case 10:
      yield ('nationalDay', DateTime(y, 10, 1));
      yield ('halloween', DateTime(y, 10, 31));
      yield ('pumpkinCarve', DateTime(y, 10, 31));
    case 11:
      final first = DateTime(y, 11, 1);
      final dinner =
          DateTime(y, 11, 1 + (DateTime.thursday - first.weekday + 7) % 7 + 21);
      yield ('friendsgiving', dinner);
      yield ('thanksKitchen', dinner);
    case 12:
      yield ('winterBreak', DateTime(y, 12, 25));
      yield ('countdown', DateTime(y, 12, 31));
    case 2:
      final date = _springFestival[y];
      if (date == null) break;
      yield ('newYearTable', DateTime(y, date.$1, date.$2));
      yield ('couplets', DateTime(y, date.$1, date.$2));
    case 3:
      yield ('springPicnic', DateTime(y, 3, 21));
    case 4:
      yield ('earthDay', DateTime(y, 4, 22));
    case 5:
      yield ('mayDay', DateTime(y, 5, 1));
      final d = summerDragonBoat[y];
      if (d != null && d.$1 == 5) yield ('dragonBoat', DateTime(y, 5, d.$2));
  }
}

Iterable<CampusTask> campusSeasonPlans(CampusRun run) sync* {
  for (final (id, date) in campusFestivals(run)) {
    final t = festivalTasks[id]!;
    final label = '${date.month}/${date.day}';
    yield CampusTask(
        t.id,
        t.title,
        (
          '$label · ${t.detail.$1}',
          '${date.month}月${date.day}日 · ${t.detail.$2}'
        ),
        t.metric,
        t.ap,
        t.points,
        sceneSource: t.sceneSource);
  }
}

const _interSchoolVisitIds = {
  'visitorDay',
  'nyuChallenge',
  'xjtluCup',
  'wuhanVisit',
};

const _offCampusPersonalVisitIds = {
  'shanghaiDay',
  'hangzhouDay',
};

Iterable<CampusTask> campusVisitPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.totalWeekPlayed;
  final interSchoolWeek = run.campaignWeeks <= 7 ? 3 : 4;
  const fullRotation = [
    'algoRelay',
    'mathModel',
    'fridayRun',
    'parkRun',
    'bayNightRun',
    'visitorDay',
    'nyuChallenge',
    'xjtluCup',
    'shanghaiDay',
    'hangzhouDay'
  ];
  final rotation = fullRotation.where((id) {
    if (week < interSchoolWeek && _interSchoolVisitIds.contains(id)) {
      return false;
    }
    if (week == 1 && _offCampusPersonalVisitIds.contains(id)) return false;
    return true;
  }).toList();
  final month = campusCalendarMonth(run);
  final ids = {
    if (rotation.isNotEmpty)
      rotation[(run.seed + run.round - 1) % rotation.length],
    if (month == 3 && week >= interSchoolWeek) 'wuhanVisit',
    if (month == 5) 'gradPhoto',
    if (run.week == 1 && run.courses.isNotEmpty) 'courseShowcase',
  };
  for (final id in ids) {
    yield campusVisits[id]!;
  }
}

// Fictional weekly programmes inspired by DKU public event formats.
final campusProgrammes = Map<String, CampusTask>.unmodifiable({
  for (final entry in ((jsonDecode(campusProgrammesJson)
          as Map<String, dynamic>)['tasks'] as Map<String, dynamic>)
      .entries)
    entry.key: decodeCampusTask(Map<String, dynamic>.from(entry.value as Map)),
});

// Shuffle by academic block so reopening a save preserves the printed programme.
// Two talks or activities rotate each week; all entries appear before a new deck.
Iterable<CampusTask> campusProgrammePlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final slots = campusProgrammes.values.toList();
  final weeksPerDeck = slots.length ~/ 2;
  slots.shuffle(Random(run.seed ^ ((week ~/ weeksPerDeck) * 7919)));
  final start = (week % weeksPerDeck) * 2;
  final offered = {
    slots[start].id,
    slots[start + 1].id,
  };
  for (final id in offered) {
    yield campusProgrammes[id]!;
  }
}
