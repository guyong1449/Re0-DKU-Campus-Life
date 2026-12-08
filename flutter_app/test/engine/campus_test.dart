import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_career.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_expression.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dku_amcs_os_simulator/domain/engine/amcs_courses.dart';

void main() {
  final catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync());
  final engine = GameEngine(catalog, 42);
  GameSave send(GameSave save, String action, [Json args = const {}]) =>
      engine.apply(save, GameAction.campus, {'action': action, ...args});

  GameSave replay(GameSave state) =>
      GameSave.fromJson(jsonDecode(jsonEncode(state.toJson())) as Json);

  test('session grading caps shortfall deductions at two points', () {
    final run = CampusRun(5)
      ..courses = ['CS306', 'CS101']
      ..progress = {'CS306': 74, 'CS101': 84}
      ..grading = 'projects';

    expect(CampusEngine.sessionGrades(run), {'CS306': 96, 'CS101': 92});
    run.progress['CS306'] = 75;
    expect(CampusEngine.sessionGrades(run)['CS306'], 100);

    run
      ..grading = 'exam'
      ..energy = 4;
    expect(CampusEngine.sessionGrades(run)['CS306'], 96);
    run.energy = 5;
    expect(CampusEngine.sessionGrades(run)['CS306'], 100);
    run.progress['CS306'] = 69;
    expect(CampusEngine.sessionGrades(run)['CS306'], 95);
  });

  test('typical marks follow course tiers and use the transcript grade scale',
      () {
    const tiers = {
      'B': ['CCORE101', 'CS203', 'CS308'],
      'B+': [
        'PHYS121',
        'CCORE201',
        'CS201',
        'CS309',
        'CS310',
        'CS311',
        'CS320',
        'CS401',
        'CS403',
        'CS404',
        'CS405',
        'CS406',
        'MATH202',
        'MATH413',
      ],
      'A−': [
        'CS101',
        'CS204',
        'MATH105',
        'IS205',
        'EAP101A',
        'EAP101B',
        'EAP102A',
        'EAP102B',
        'CCORE202',
        'WOC',
        'WOC211',
        'WOC201',
        'WOC202',
        'STAT301',
        'ECON101',
      ],
      'A': ['CS205', 'CS306'],
      'A+': ['MATH101'],
    };
    for (final tier in tiers.entries) {
      for (final id in tier.value) {
        expect(campusGrade(campusBaselineMark(id)).letter, tier.key,
            reason: id);
      }
    }
    final run = CampusRun(5)
      ..transcript = {'MATH202': 89, 'CS101': 90, 'CS306': 93};
    expect(campusGpa(catalog, run), closeTo((3.3 + 3.7 + 4.0) / 3, 0.0001));
  });

  test('extra practice raises a B+ course through A− and A after reload', () {
    String playSession(int practiceSlots) {
      var save = send(GameSave(), 'start', {'seed': 43});
      save.campus!
        ..session = 1
        ..transcript = {'MATH105': 92};
      send(save, 'enroll', {'main': 'PHYS121', 'backup': 'CS101'});
      expect(save.campus!.courses.first, 'PHYS121');

      for (var week = 0; week < 2; week++) {
        final run = save.campus!;
        send(save, 'run', {
          'strategy': 'fcfs',
          'draft': List.filled(week == 1 ? practiceSlots : 0, 'course:PHYS121'),
        });
        if (run.phase == CampusPhase.message) {
          send(save, 'reply', {
            'reply': 'skip',
            'draft': CampusEngine.suggested(run, 'skip'),
          });
        }
        save = replay(save);
        send(save, 'next');
      }
      final run = save.campus!;
      final score = run.transcript['PHYS121']!;
      expect(run.transcript['MATH105'], 92);
      expect(run.careerWeeks[run.round]!.grades['PHYS121'], score);
      return campusGrade(score).letter;
    }

    expect(playSession(0), 'B+');
    expect(playSession(1), 'A−');
    expect(playSession(2), 'A');
  });

  test(
      'all enrolled courses can be practiced without spreading overdue penalties',
      () {
    final run = CampusRun.fresh(5)
      ..session = 1
      ..week = 1
      ..courses = ['CS306', 'PHYS121', 'MATH202', 'EAP101A']
      ..memories.add('lab:joined');
    final tasks = CampusEngine.tasks(run);
    expect(
        tasks.where((task) => task.course != null).map((task) => task.course),
        unorderedEquals(run.courses));
    final outcome = CampusEngine.outcome(run, tasks, const ['rest']);
    expect(outcome, contains(('late:course:MATH202', 'academic', -2)));
    expect(outcome, isNot(contains(('late:course:PHYS121', 'academic', -2))));
  });

  test('an open start has no route milestones and seeded ordinary invitations',
      () {
    final fresh = send(GameSave(), 'start', {'seed': 41});
    final open = send(GameSave(), 'start', {'seed': 41, 'goal': 'open'});
    expect(fresh.campus!.goal, 'open');
    expect(open.campus!.goal, 'open');
    expect(campusRouteSummary(catalog, open.campus!).reached, isFalse);
    final secondWeek = <String>{};
    for (var seed = 0; seed < 6; seed++) {
      final run = CampusRun.fresh(seed)..week = 1;
      secondWeek.add(campusMessage(run).id);
      expect(campusStoryTasks(run).where((task) => task.metric == 'research'),
          isEmpty);
      run
        ..session = 1
        ..week = 0;
      expect(campusStoryTasks(run).where((task) => task.metric == 'research'),
          isNotEmpty);
    }
    expect(secondWeek, {'expo', 'club', 'group'});
    expect(campusRouteSummary(catalog, fresh.campus!).milestones, isEmpty);

    final first = fresh.campus!..phase = CampusPhase.message;
    final restored = replay(fresh).campus!..phase = CampusPhase.message;
    expect(campusMessage(first).id, campusMessage(restored).id);
    first.week = 1;
    expect(campusMessage(first).id, 'group');
    first.goal = 'research';
    expect(campusMessage(first).id, 'gpuAuction');
    final restoredOldSave = CampusRun.fromJson({
      ...CampusRun(41).toJson(),
      'goal': null,
    });
    expect(restoredOldSave.goal, 'balanced');
  });

  test(
      'official courses are searchable across tracks, and PE uses no regular credits',
      () {
    expect(amcsCourses.length, 51);
    expect(amcsCourses.values.every((c) => c.credits == 4), isTrue);
    expect(amcsCourses['MATH413']!.codes, contains('COMPSCI 413'));
    final run = CampusRun(3);
    expect(campusOffer(run).locked, contains('MATH413'));
    expect(campusSessionLimit(run), 8);
    expect(campusLoad(catalog, ['CS101', 'EAP101A', 'WRIT', 'PE']), 8);
    run.session = 1;
    expect(campusSessionLimit(run), 10);
    expect(campusLoad(catalog, ['CS201', 'MATH105', 'EAP101B', 'PE']), 10);
  });

  test(
      'homework takes care of itself; course pressure builds when midterms and lab overlap',
      () {
    final run = CampusRun(5)
      ..courses = ['CS306', 'CS101']
      ..session = 1;
    final rest = List.filled(8, 'rest');
    final normal = CampusEngine.tasks(run);
    expect(
        normal.where((t) => t.course != null).every((t) => t.ap == 1), isTrue);
    expect(CampusEngine.outcome(run, normal, rest),
        contains(('routine:course:CS306', 'academic', 2)));
    expect(
        CampusEngine.outcome(run, normal, rest)
            .any((r) => r.$1.startsWith('late:')),
        isFalse);
    run.week = 1;
    expect(campusPeak(run), isFalse);
    run.memories.add('lab:joined');
    expect(campusPeak(run), isTrue);
    run.memories.add('lab:shared');
    final peak = CampusEngine.tasks(run);
    expect(peak.map((t) => t.id), contains('labUpdate'));
    expect(peak.firstWhere((t) => t.course == 'CS306').ap,
        greaterThan(peak.firstWhere((t) => t.course == 'CS101').ap));
    expect(CampusEngine.outcome(run, peak, rest),
        contains(('late:course:CS306', 'academic', -2)));
    run.courses = ['CS306'];
    expect(campusPeak(run), isFalse);
  });

  test(
      'all EAP courses keep optional practice during midterms and do not advance review',
      () {
    for (final eap in ['EAP101A', 'EAP101B', 'EAP102A', 'EAP102B']) {
      final run = CampusRun(7)
        ..courses = ['CS306', 'MATH105', eap]
        ..session = 1
        ..week = 1
        ..memories = ['lab:joined']
        ..requiredProgress = 0;
      expect(campusPeak(run), isTrue);
      final tasks = CampusEngine.tasks(run);
      final practice = tasks.singleWhere((t) => t.course == eap);
      expect(practice.title.$2, '课后加练');
      expect(practice.ap, 1);
      expect(tasks.singleWhere((t) => t.course == 'CS306').title.$2, '期中备考');
      expect(CampusEngine.projectedDeadline(run, [practice.id, 'course:CS306']),
          1);
      expect(
          CampusEngine.outcome(run, tasks, [])
              .any((row) => row.$1 == 'late:${practice.id}'),
          isFalse);
    }
  });

  test(
      'the research chain is played in order; a declined invitation stays available',
      () {
    final save = GameSave();
    final run = save.campus = CampusRun(3)
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    for (final (id, flag) in [
      ('contact', 'lab:contact'),
      ('visit', 'lab:joined'),
      ('pilot', 'lab:baseline'),
      ('compare', 'lab:compared'),
      ('share', 'lab:shared')
    ]) {
      run.phase = CampusPhase.plan;
      run.messageId = null;
      run.schedule = [];
      final t = CampusEngine.tasks(run).singleWhere((t) => t.id == id);
      final picked = CampusEngine.fitSelections(run, {id: t.ap})!;
      send(save, 'run', {'strategy': 'fcfs', 'draft': picked.draft});
      if (run.phase == CampusPhase.message) {
        send(save, 'reply',
            {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
      }
      expect(replay(save).campus!.memories, contains(flag));
      if (id == 'visit') expect(run.hasResearchMentor, isFalse);
      if (id == 'pilot') expect(replay(save).campus!.hasResearchMentor, isTrue);
    }
    expect(run.memories, containsAll(['labEvidence', 'researchShared']));
    expect(
        campusStoryTasks(run).map((t) => t.id), isNot(contains('paperDraft')));
  });

  test('a full primary course requires another pick or a backup', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!;
    send(save, 'enroll', {'main': 'CS101'});
    expect(run.phase, CampusPhase.enroll);
    expect(replay(save).campus!.fullCourse, 'CS101');
    expect(run.courses, isEmpty);
    send(save, 'enroll', {'main': 'CS101', 'backup': 'MATH105'});
    expect(run.courses.first, 'MATH105');
    expect(run.waitlist, 'CS101');
    send(save, 'swap', {'swap': true});
    expect(run.courses.first, 'CS101');
    expect(run.waitlist, isNull);
  });

  test('only seats actually captured in open windows can be enrolled', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final args = {
      'main': 'CS101',
      'requests': ['CS101', 'MATH105'],
      'captures': {'CS101': 3, 'MATH105': 0}
    };
    expect(
        () => send(save, 'enroll', {
              ...args,
              'captures': {'CS101': 0}
            }),
        throwsFormatException);
    expect(() => send(save, 'enroll', {...args, 'main': 'STAT102'}),
        throwsFormatException);
    expect(() => send(save, 'enroll', {...args, 'companion': 'MATH105'}),
        throwsFormatException);
    expect(save.campus!.phase, CampusPhase.enroll);
    send(save, 'enroll', args);
    expect(replay(save).campus!.courses, ['CS101', 'EAP101A', 'WRIT']);
    expect(save.campus!.waitlist, isNull);
  });

  test(
      'where a second major seat fits, a compatible captured course replaces the suggested pairing',
      () {
    final save = GameSave();
    final run = save.campus = CampusRun(43)
      ..session = 2
      ..transcript = {
        'CCORE101': 85,
        'MATH105': 85,
        'EAP101A': 80,
        'EAP101B': 85
      };
    final offer = campusOffer(run);
    const major = 'MATH201';
    expect(campusSeatPlan(run, offer, major), [major, 'EAP102A', 'ELECTIVE']);
    final peer = offer.choices.firstWhere((id) =>
        id != offer.plans[major]!.last &&
        campusSeatPlan(run, offer, major, companion: id) != null);
    final crowded = CampusEngine.fullSection(run, offer);
    final requests = [major, peer];
    send(save, 'enroll', {
      'main': major,
      'companion': peer,
      'requests': requests,
      'captures': {
        for (final (i, id) in requests.indexed)
          id: List.generate(campusSeatSeconds, (i) => i)
              .firstWhere((t) => campusSeatOpen(i, t, crowded: id == crowded))
      }
    });
    expect(run.courses, [major, 'EAP102A', peer]);
  });

  test('faculty names are distinct, mixed and retained with old meetings', () {
    final run = CampusRun.fresh(35)..courses = ['MATH105', 'EAP101A', 'WRIT'];
    final names = run.courses.map(run.instructor).toList();
    expect(names.toSet(), hasLength(3));
    expect(names.any((n) => CampusFacultyRoster.heritageFor(n.$1) != null),
        isTrue);
    expect(names.any((n) => CampusFacultyRoster.heritageFor(n.$1) == null),
        isTrue);
    expect(names.every((n) => !RegExp('[A-Za-z]').hasMatch(n.$2)), isTrue);
    final old = run.toJson()
      ..['professorEncounters'] = {
        'legacy/profCoffee': ['MATH105 instructor', 'MATH105 任课老师']
      };
    final restored = CampusRun.fromJson(old);
    expect(restored.professorEncounters.values.single, names.first);
    expect(restored.courses.reversed.map(restored.instructor), names.reversed);
    expect(CampusRun.fresh(36).instructor('MATH105'), isNot(names.first));
  });

  test('study spends sanity even in a week with no deadline', () {
    final run = CampusRun.fresh(1)..courses = ['MATH105', 'EAP101A'];
    final tasks = CampusEngine.tasks(run);
    int change(List<String> work) {
      final plan = [...work, ...List.filled(8 - work.length, 'rest')];
      final rows = CampusEngine.outcome(run, tasks, plan);
      return CampusEngine.metricChanges(run, rows)['sanity']!;
    }

    expect(change([]), 4);
    expect(change(['course:MATH105']), 2);
    expect(change(['course:MATH105', 'course:EAP101A']), 0);
  });

  test(
      'routine assignments cover each enrolled subject once and survive reload',
      () {
    final run = CampusRun.fresh(17)
      ..courses = ['MATH105', 'CS306', 'WRIT', 'PE']
      ..session = 1;
    for (final week in [0, 1]) {
      run.week = week;
      final plan = List.filled(run.energy, 'rest');
      final rows = CampusEngine.outcome(run, CampusEngine.tasks(run), plan);
      expect(rows.where((r) => r.$1.startsWith('homework:')), [
        ('homework:MATH105', 'sanity', -1),
        ('homework:CS306', 'sanity', week == 0 ? -1 : -2),
        ('homework:WRIT', 'sanity', -1),
      ]);
      final loaded = CampusRun.fromJson(run.toJson());
      expect(
          CampusEngine.outcome(loaded, CampusEngine.tasks(loaded), plan), rows);
      expect(rows, isNot(contains(('routine:course:PE', 'academic', 2))));
      expect(campusAssignment('CS306', run.round),
          isNot(campusAssignment('CS306', run.round + 1)));
    }
  });

  test('stacked workload costs sanity while a quiet week permits recovery', () {
    final run = CampusRun.fresh(7)
      ..courses = ['CS306', 'MATH105']
      ..session = 1
      ..week = 1
      ..memories = ['lab:joined']
      ..requiredProgress = 0;
    final tasks = CampusEngine.tasks(run);
    final packed = [
      'course:CS306',
      'course:CS306',
      'course:MATH105',
      'contact',
      'rest',
      'rest'
    ];
    final rows = CampusEngine.outcome(run, tasks, packed);
    expect(
        rows.map((r) => r.$1), containsAll(['sanity:workload', 'sanity:peak']));
    final loss = CampusEngine.metricChanges(run, rows)['sanity']!;
    final actual = rows.where((row) => row.$2 == 'sanity').fold<int>(
        0,
        (sum, row) =>
            sum + (row.$1.startsWith('homework:') ? row.$3 : row.$3 * 2));
    expect(actual, lessThan(-6));
    expect(loss, actual);
    run.week = 0;
    final quiet = CampusEngine.outcome(
        run, CampusEngine.tasks(run), List.filled(6, 'rest'));
    expect(CampusEngine.metricChanges(run, quiet)['sanity'], greaterThan(0));
  });

  test('action slots and bounded stats agree between forecast and settlement',
      () {
    final save = GameSave();
    final run = save.campus = CampusRun(43)
      ..phase = CampusPhase.plan
      ..session = 1
      ..week = 1
      ..courses = ['CS101', 'EAP101A']
      ..progress = {'CS101': 65, 'EAP101A': 80}
      ..energy = 5
      ..sanity = 0
      ..study = 99;
    final tasks = CampusEngine.tasks(run);
    final draft = [
      'course:CS101',
      'course:CS101',
      'course:CS101',
      'course:EAP101A'
    ];
    final schedule = CampusEngine.arrange(tasks, draft, capacity: run.energy);
    expect(schedule, hasLength(5));
    final preview = CampusEngine.metricChanges(
        run, CampusEngine.outcome(run, tasks, schedule));
    send(save, 'run', {'draft': draft, 'strategy': 'fcfs'});
    expect(run.phase, CampusPhase.receipt);
    expect(run.energy, 5 + preview['energy']!);
    expect(run.sanity, preview['sanity']);
    expect(run.study, 99 + preview['academic']!);
    expect(preview['academic'], lessThan(0));
    expect(replay(save).campus!.settledChanges, preview);
    final legacy = run.toJson()
      ..remove('study')
      ..remove('sanity')
      ..remove('lastMetricChange');
    final restored = CampusRun.fromJson(legacy);
    expect(restored.study, inInclusiveRange(0, 100));
    expect(restored.sanity, 5);
  });

  test('recurring invitations keep their pace across weeks and distinct venues',
      () {
    final run = CampusRun.fresh(42)..session = 3;
    for (var round = 1; round <= 5; round++) {
      final id = 'peerInvite:$round:maya:lake';
      run.careerWeeks[round] = CampusCareerWeek(
          round: round,
          eventId: id,
          reply: round.isOdd ? 'skip' : 'take',
          rest: 0,
          switches: 0,
          actions: [
            if (round.isEven)
              (id: id, en: 'Walk', zh: '散步', metric: 'life', slots: 1)
          ]);
    }
    expect(run.sceneOccurrence('peerInvite:7:zhou:lake'), 6);
    expect(run.sceneOccurrence('peerInvite:7:zhou:theatre'), 1);
    expect(
        CampusRun.fromJson(run.toJson())
            .sceneOccurrence('peerInvite:7:he:lake'),
        6);
  });

  test('a repeated activity counts once per week through restore and rewind',
      () {
    var save = send(GameSave(), 'start', {'seed': 42});
    const action = 'dining:noodles';
    while (save.campus!.round <= 6) {
      final run = save.campus!;
      switch (run.phase) {
        case CampusPhase.enroll:
          final offer = campusOffer(run);
          send(save, 'enroll', {
            'main': offer.choices.first,
            'backup': offer.choices.skip(1).firstOrNull
          });
        case CampusPhase.plan:
          expect(run.sceneOccurrence(action), run.round);
          expect(run.sceneOccurrence('dining:steak'), 1);
          send(save, 'run', {
            'strategy': 'fcfs',
            'draft': [action]
          });
        case CampusPhase.message:
          send(save, 'reply',
              {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
        case CampusPhase.receipt:
          expect(run.careerWeeks[run.round]!.actions.single.id, action);
          if (run.round == 6) {
            final branch = replay(save);
            send(branch, 'rewind');
            expect(branch.campus!.careerWeeks.keys,
                orderedEquals([1, 2, 3, 4, 5]));
            expect(branch.campus!.sceneOccurrence(action), 6);
          }
          send(save, 'next', {'quick': true});
        default:
          fail('Unexpected phase: ${run.phase}');
      }
      save = replay(save);
    }
    expect(save.campus!.careerWeeks, hasLength(6));
    final legacy = save.campus!.toJson()
      ..remove('careerWeeks')
      ..remove('summerPaths');
    expect(CampusRun.fromJson(legacy).careerWeeks, isEmpty);
  });

  test('ending titles follow the saved gender and support older saves', () {
    final run = CampusRun.fresh(42);
    for (final (gender, title) in [
      ('man', '男子大学生的日常'),
      ('woman', '女子大学生的日常'),
      ('other', '大学生的日常'),
      ('unspecified', '大学生的日常'),
    ]) {
      run.gender = gender;
      final restored = CampusRun.fromJson(run.toJson());
      expect(CampusEnding.balanced.titleFor(restored).$2, title);
      expect(CampusEnding.academic.titleFor(restored).$2, '这是我的战争');
      expect(CampusEnding.research.titleFor(restored).$2, '我很好奇');
      expect(CampusEnding.life.titleFor(restored).$2, '青春');
      expect(CampusEnding.romance.titleFor(restored).$2, '月色真美');
    }
    final legacy = CampusRun.fromJson(run.toJson()..remove('gender'));
    expect(CampusEnding.balanced.titleFor(legacy).$2, '大学生的日常');
  });

  test(
      'endings follow a clear lead without milestones, tie breaks or a starting goal bias',
      () {
    final run = CampusRun(43)..goal = 'gpa';
    expect(campusEnding(catalog, run), CampusEnding.balanced);
    run.research = 9;
    expect(campusEnding(catalog, run), CampusEnding.research);
    run.life = 10;
    expect(campusEnding(catalog, run), CampusEnding.balanced);
    run.life = 18;
    expect(campusEnding(catalog, run), CampusEnding.life);
    run.relationships.affinity[CampusBond.romance] = 7;
    expect(campusEnding(catalog, run), CampusEnding.romance);
    run.study = 100;
    expect(campusEnding(catalog, run), CampusEnding.academic);
    run.life = 100;
    run.research = 101;
    expect(campusEnding(catalog, run), CampusEnding.balanced);
    run.research = 120;
    expect(campusEnding(catalog, run), CampusEnding.research);
    run.life = 120;
    expect(campusEnding(catalog, run), CampusEnding.balanced);
    run.sanity = -1;
    expect(campusEnding(catalog, run), CampusEnding.open);
  });

  for (final topic in ['我的研究问题：Can we do better?', '组合优化']) {
    test('a full career can publish, present and mentor after $topic', () {
      var save = send(GameSave(), 'start', {'seed': 43, 'goal': 'research'});
      var weeks = 0;
      while (save.campus!.phase != CampusPhase.finale && weeks < 21) {
        final run = save.campus!;
        switch (run.phase) {
          case CampusPhase.enroll:
            final offer = campusOffer(run);
            send(save, 'enroll', {
              'main': offer.choices.first,
              'backup': offer.choices.skip(1).firstOrNull
            });
          case CampusPhase.plan:
            if (run.memories.contains('lab:contact') &&
                run.researchTopic == null) {
              send(save, 'researchSetup', {
                'topic': topic,
                'course': run.mentorCourse,
                'mentor': '许老师'
              });
            }
            final work = campusStoryTasks(run)
                .where((t) => t.metric == 'research' && t.id != 'labUpdate')
                .toList();
            if (work.isNotEmpty && campusPaperStages.contains(work.first.id)) {
              expect(work.first.title.$2, contains(topic));
            }
            final draft = work.isEmpty
                ? <String>[]
                : List.filled(work.first.ap, work.first.id);
            send(save, 'run', {'strategy': 'fcfs', 'draft': draft});
          case CampusPhase.message:
            send(save, 'reply', {
              'reply': 'skip',
              'draft': CampusEngine.suggested(run, 'skip')
            });
          case CampusPhase.receipt:
            weeks++;
            send(save, 'next', {'quick': true});
          case CampusPhase.sessionEnd:
            send(save, 'next');
          case CampusPhase.track:
            send(save, 'track', {'track': 'cs'});
          case CampusPhase.summer:
            send(save, 'summer', {'path': 'personal'});
          case CampusPhase.finale:
            break;
        }
        save = replay(save);
      }
      expect(weeks, 20);
      expect(save.campus!.researchTopic, topic);
      expect(save.campus!.contact(CampusBond.mentor).$2, '许老师');
      expect(
          save.campus!.memories,
          containsAll([
            'work:topicExperiment',
            'paper:accepted',
            for (final id in campusPaperStages) 'work:$id'
          ]));
      expect(campusEnding(catalog, save.campus!), CampusEnding.research);
    });
  }

  test(
      'balanced students can initiate outings, spend real time and keep the same diary after reload',
      () {
    final save = send(GameSave(), 'start', {'seed': 2, 'goal': 'balanced'});
    final run = save.campus!
      ..session = 3
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    // Meet the future partner through a normal interruption on the peaceful path.
    send(save, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
    expect(run.messageId, 'dateMeet');
    send(save, 'reply', {
      'reply': 'take',
      'draft': ['dateMeet', 'dateMeet']
    });
    expect(run.metrics['romance'], 2);
    send(save, 'next', {'quick': true});
    final outing = campusOutings(run)
        .lastWhere((t) => t.contactBond == CampusBond.romance);
    expect(outing.ap, greaterThan(1));
    final before = run.metrics['romance']!;
    final work = CampusEngine.tasks(run);
    final preview = CampusEngine.metricChanges(
        run, CampusEngine.outcome(run, work, [outing.id]));
    expect(preview['romance'], 1);
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': [outing.id]
    });
    if (run.phase == CampusPhase.message) {
      send(save, 'reply',
          {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
    }
    expect(run.schedule.where((s) => s == outing.id), hasLength(1));
    expect(run.metrics['romance'], before + 1);
    final saved = replay(save).campus!;
    final diary = campusSharedEpisodes(saved, CampusBond.romance).first;
    expect(diary.id, outing.id);
    expect(diary.success.$2, contains('相处 1 格 · ♡ +1'));
    expect(() => send(save, 'reply', {'reply': 'skip', 'draft': <String>[]}),
        throwsFormatException);
    expect(run.metrics['romance'], before + 1);
  });

  test(
      'chat after a club event, book a named dinner and meet a collaborator through that friend',
      () {
    final save = send(GameSave(), 'start', {'seed': 3});
    final run = save.campus!
      ..week = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    void play(String id) {
      final t = CampusEngine.tasks(run).singleWhere((t) => t.id == id);
      send(save, 'run', {'strategy': 'fcfs', 'draft': List.filled(t.ap, t.id)});
      if (run.phase == CampusPhase.message) {
        send(save, 'reply',
            {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
      }
      expect(run.phase, CampusPhase.receipt);
    }

    void next() {
      send(save, 'next', {'quick': true});
      if (run.phase == CampusPhase.enroll) {
        send(save, 'enroll', {'main': campusOffer(run).choices.first});
      }
    }

    play('hackTeam');
    expect(run.studentHistory, isEmpty);
    final encounter = campusStudentEncounters(run)
        .singleWhere((e) => e.id.endsWith(':hackTeam'));
    final ignored = replay(save);
    send(ignored, 'next', {'quick': true});
    expect(ignored.campus!.studentHistory, isEmpty);
    for (var i = 0; i < 2; i++) {
      send(save, 'talkToStudent', {'id': encounter.id});
    }
    expect(run.studentHistory[encounter.person], hasLength(1));
    next();
    final lunch =
        campusPeerPlans(run).firstWhere((t) => t.id.endsWith(':goobne'));
    expect(lunch.title.$2, contains(campusPeerName(run, encounter.person).$2));
    expect(campusPeerPlans(run).where((t) => t.id.startsWith('peerMeal:')),
        hasLength(3));
    expect(
        campusPeerPlans(run)
            .singleWhere((t) => t.id.startsWith('peerStudy:'))
            .metric,
        'academic');
    play(lunch.id);
    expect(run.studentHistory[encounter.person]!.last.id, lunch.id);
    expect(run.relationships.points(CampusBond.romance), 0);
    next();
    run.researchTopic = '声音识别';
    final invite =
        campusPeerPlans(run).singleWhere((t) => t.id.startsWith('peerStudy:'));
    expect(invite.metric, 'research');
    expect(invite.detail.$2, contains('声音识别'));
    final before = run.research;
    play(invite.id);
    expect(run.research, before + invite.points);
    final referral = campusStudentEncounters(run)
        .singleWhere((e) => e.id.contains('peerStudy'));
    expect(referral.person, isNot(encounter.person));
    send(save, 'talkToStudent', {'id': referral.id});
    final restored = replay(save).campus!;
    expect(restored.studentHistory.keys,
        unorderedEquals([referral.person, encounter.person]));
    expect(restored.studentHistory[encounter.person]!.map((e) => e.id),
        [encounter.id, lunch.id, invite.id]);
    expect(restored.studentHistory[referral.person]!.single.affinity, 1);
    send(save, 'rewind');
    expect(save.campus!.studentHistory.containsKey(referral.person), isFalse);
  });

  test(
      'a musical acquaintance can initiate an outing and remain a friend or become a partner',
      () {
    final original = send(GameSave(), 'start', {'seed': 4});
    final r = original.campus!
      ..week = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    void play(GameSave save, String id) {
      final run = save.campus!;
      final task = CampusEngine.tasks(run).firstWhere((t) => t.id == id);
      send(
          save, 'run', {'strategy': 'fcfs', 'draft': List.filled(task.ap, id)});
      if (run.phase == CampusPhase.message) {
        send(save, 'reply',
            {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
      }
      expect(run.phase, CampusPhase.receipt);
    }

    void next(GameSave save) {
      send(save, 'next', {'quick': true});
      final run = save.campus!;
      if (run.phase == CampusPhase.enroll) {
        final offer = campusOffer(run);
        final crowded = CampusEngine.fullSection(run, offer);
        send(save, 'enroll',
            {'main': offer.choices.firstWhere((id) => id != crowded)});
      }
    }

    expect(campusDistinctLifeStories(r), isEmpty);
    play(original, 'clubMusical');
    expect(campusDistinctLifeStories(r), contains('music'));
    expect(campusHasLifeFollowUp(r), isFalse);
    final encounter = campusStudentEncounters(r).single;
    send(original, 'talkToStudent', {'id': encounter.id});
    final who = encounter.person;
    next(original);
    expect(campusPeerPlans(r).where((t) => t.id.startsWith('peerInvite:')),
        isEmpty);
    play(original,
        campusPeerPlans(r).firstWhere((t) => t.id.endsWith(':goobne')).id);
    next(original);
    final invite =
        campusPeerPlans(r).firstWhere((t) => t.id.startsWith('peerInvite:'));
    expect(invite.title.$2, contains(campusPeerName(r, who).$2));
    expect(
        () => send(
            original, 'peerRelationship', {'person': who, 'choice': 'dating'}),
        throwsFormatException);
    expect(campusHasLifeFollowUp(r), isFalse);
    play(original, invite.id);
    final legacy = replay(original).campus!
      ..memories.removeWhere((id) => id.startsWith('lifeStory:'));
    expect(campusHasLifeFollowUp(legacy), isTrue);
    expect(campusDistinctLifeStories(legacy),
        unorderedEquals(['music', 'relationships']));
    expect(r.romanceScore, 0);
    expect(campusCanChooseRelationship(r, who), isTrue);
    final postponed = replay(original);
    next(postponed);
    expect(campusCanChooseRelationship(postponed.campus!, who), isTrue);
    final muted = replay(original)
      ..campus!.relationships.enabled.remove(CampusBond.romance);
    expect(campusCanChooseRelationship(muted.campus!, who), isFalse);
    for (final decision in ['friends', 'dating']) {
      final save = replay(original);
      for (var i = 0; i < 2; i++) {
        send(save, 'peerRelationship', {'person': who, 'choice': decision});
      }
      final after = replay(save);
      final run = after.campus!;
      final dating = decision == 'dating';
      run.goal = 'romance';
      expect(campusRouteSummary(catalog, run).reached, dating);
      expect(run.studentHistory[who]!.last.id, 'relationship:$who:$decision');
      expect(run.metrics['romance'], dating ? 2 : 0);
      expect(campusCanChooseRelationship(run, who), isFalse);
      expect(
          () => send(after, 'peerRelationship',
              {'person': who, 'choice': dating ? 'friends' : 'dating'}),
          throwsFormatException);
      next(after);
      final dinner =
          campusPeerPlans(run).firstWhere((t) => t.id.endsWith(':mammamia'));
      final expected =
          CampusEngine.outcome(run, CampusEngine.tasks(run), [dinner.id]);
      expect(
          expected
              .where((r) => r.$2 == 'romance')
              .fold<int>(0, (a, r) => a + r.$3),
          dating ? 1 : 0);
      play(after, dinner.id);
      expect(run.metrics['romance'], dating ? 3 : 0);
      expect(run.studentHistory[who]!.last.id, dinner.id);
      expect(campusCanChooseRelationship(run, who), isFalse);
      send(after, 'rewind');
      expect(after.campus!.romanceScore, dating ? 2 : 0);
    }
  });

  test(
      'new activities rotate onto the timetable and offer an optional introduction',
      () {
    final seen = <String>{};
    final run = CampusRun.fresh(4)..courses = ['CS101'];
    for (var i = 0; i < 20; i++) {
      run
        ..week = i % 2
        ..session = i ~/ 2
        ..phase = CampusPhase.plan;
      final clubs = CampusEngine.tasks(run)
          .where((t) => extraClubs.containsKey(t.id))
          .toList();
      for (final task in clubs) {
        seen.add(task.id);
        run
          ..phase = CampusPhase.receipt
          ..ledger = [(task.id, task.metric, task.points)];
        expect(campusStudentEncounters(run).single.title, task.title);
      }
    }
    expect(seen, extraClubs.keys.toSet());
    expect(run.studentHistory, isEmpty);
    run
      ..phase = CampusPhase.message
      ..schedule = ['gardenClub'];
    expect(
        campusStoryTasks(run).where((t) => t.id == 'gardenClub'), hasLength(1));
    final ids = campusActivityIndex().map((row) => row.$2.id).toSet();
    expect(
        ids,
        containsAll([
          ...extraClubs.keys,
          ...campusEventTitles.keys,
          ...festivalTasks.keys
        ]));
  });

  test('campus visits recur in season and can lead to a real introduction', () {
    final run = CampusRun.fresh(4)..courses = ['CS101'];
    final seen = <String>{};
    for (var turn = 0; turn < 20; turn++) {
      run
        ..session = turn ~/ 2
        ..week = turn % 2
        ..totalWeekPlayed = turn + 1
        ..phase = CampusPhase.plan;
      final visits = campusVisitPlans(run).toList();
      seen.addAll(visits.map((task) => task.id));
      final ids = visits.map((task) => task.id).toSet();
      expect(ids.contains('gradPhoto'), campusCalendarMonth(run) == 5);
      expect(ids.contains('courseShowcase'), run.week == 1);
      for (final task in visits) {
        run
          ..phase = CampusPhase.receipt
          ..ledger = [(task.id, task.metric, task.points)];
        expect(campusStudentEncounters(run).single.title, task.title);
        expect(run.studentHistory, isEmpty);
      }
    }
    expect(seen, campusVisits.keys.toSet());
    run
      ..phase = CampusPhase.message
      ..schedule = ['visitorDay'];
    expect(campusVisitPlans(run).where((task) => task.id == 'visitorDay'),
        hasLength(1));
    expect(campusVisitPlans(CampusRun(3, demo: true)), isEmpty);
  });

  test(
      'restoring the old generated Goobne dinner keeps the person and corrects the dish',
      () {
    const old = CampusRelationshipEpisode(
        id: 'peerMeal:4:maya:goobne',
        bond: CampusBond.club,
        contact: ('Maya', '玛雅'),
        title: ('Dinner', '吃饭'),
        message: ('', ''),
        action: ('', ''),
        success: (
          'We shared the chicken and stayed to talk after the plates were cleared.',
          '我们分着吃了一盘烤鸡，盘子都空了还坐着聊了好一会儿'
        ),
        affinity: 1);
    final updated = CampusRelationshipEpisode.fromJson(old.toJson())!;
    expect(updated.success.$2, contains('炸鸡'));
    expect(updated.affinity, 1);
    expect(updated.contact, ('Maya', 'Maya'));
    expect(CampusRelationshipEpisode.fromJson(updated.toJson())!.success,
        updated.success);
  });

  test(
      'festivals fall in the representative month of the real date through year three',
      () {
    final run = CampusRun(5);
    final dates = <String, List<DateTime>>{};
    for (var r = 0; r < 20; r++) {
      run.session = r ~/ 2;
      run.week = r % 2;
      for (final (id, date) in campusFestivals(run)) {
        expect(date.year, campusCalendarYear(run));
        expect(
            date.month == campusCalendarMonth(run) ||
                (date.month == 1 && campusCalendarMonth(run) == 2),
            isTrue);
        dates.putIfAbsent(id, () => []).add(date);
      }
    }
    expect(dates['midAutumn'],
        [DateTime(2026, 9, 25), DateTime(2027, 9, 15), DateTime(2028, 10, 3)]);
    expect(
        dates['newYearTable'], [DateTime(2027, 2, 6), DateTime(2028, 1, 26)]);
    expect(dates['friendsgiving'], [
      DateTime(2026, 11, 26),
      DateTime(2027, 11, 25),
      DateTime(2028, 11, 23)
    ]);
    expect(dates['dragonBoat'], [DateTime(2028, 5, 28)]);
    final summer = GameSave()
      ..campus = (CampusRun.fresh(12)
        ..session = 3
        ..week = 1
        ..phase = CampusPhase.summer);
    send(summer, 'summerFestival');
    send(summer, 'summerFestival');
    expect(replay(summer).campus!.life, 1);
    expect(campusFestivals(CampusRun(3, demo: true)), isEmpty);
  });

  test('each term has a quiet week and every new invitation fits at low energy',
      () {
    final slots = <int>{};
    for (var seed = 0; seed < 16; seed++) {
      for (var term = 0; term < 5; term++) {
        var arrivals = 0;
        for (var week = 0; week < 4; week++) {
          for (final capacity in [4, 5, 8]) {
            final run = CampusRun.fresh(seed)
              ..session = term * 2 + week ~/ 2
              ..week = week % 2
              ..energy = capacity
              ..courses = ['CS101']
              ..progress = {'CS101': 65}
              ..phase = CampusPhase.plan;
            if (!CampusEngine.hasInterruption(run)) continue;
            if (capacity == 8) arrivals++;
            final expected = CampusEngine.interruptionSlot(run);
            final save = GameSave()..campus = run;
            send(save, 'run', {
              'strategy': 'fcfs',
              'draft': ['course:CS101']
            });
            final resumed = replay(save).campus!;
            final original = resumed.schedule;
            expect(CampusEngine.locked(resumed), original.take(expected));
            expect(
                CampusEngine.replySchedule(
                    resumed,
                    'skip',
                    CampusEngine.tasks(resumed, includeMessage: true),
                    CampusEngine.suggested(resumed, 'skip')),
                original);
            final task = campusMessage(resumed).task;
            expect(CampusEngine.fitSelections(resumed, {task.id: task.ap}),
                isNotNull,
                reason: 'seed $seed round ${resumed.round} energy $capacity');
            slots.add(expected);
          }
        }
        expect(arrivals, 3);
      }
    }
    expect(slots, {1, 2, 3});
    final old = CampusRun(1)..phase = CampusPhase.message;
    final json = old.toJson()..remove('messageSlot');
    expect(CampusEngine.interruptionSlot(CampusRun.fromJson(json)), 2);
  });

  test('a saved faculty booking keeps its guest and opens even in a quiet week',
      () {
    final run = CampusRun(43)
      ..session = 1
      ..week = 1
      ..courses = ['CS306']
      ..progress = {'CS306': 65}
      ..phase = CampusPhase.plan;
    final save = GameSave()..campus = run;
    expect(CampusEngine.hasInterruption(run), isFalse);
    send(save, 'bookFaculty', {'id': 'profCoffee'});
    final resumed = replay(save);
    expect(resumed.campus!.facultyRequest!.id, 'profCoffee');
    send(resumed, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
    expect(resumed.campus!.messageId, 'profCoffee');
    send(resumed, 'reply', {
      'reply': 'take',
      'draft': ['profCoffee', 'profCoffee']
    });
    expect(resumed.campus!.facultyRequest, isNull);
    expect(resumed.campus!.professorEncounters, isNotEmpty);
  });
  test('student name survives reload and remains separate from the player', () {
    final save = send(
        GameSave()..nickname = 'Player', 'start', {'studentName': ' 林小满 '});
    expect(replay(save).campus!.studentName, '林小满');
    expect(save.nickname, 'Player');
    expect(() => send(save, 'nameStudent', {'studentName': ' '}),
        throwsFormatException);
    send(save, 'nameStudent', {'studentName': '林同学'});
    expect(replay(save).campus!.studentName, '林同学');
  });

  test('an older demo preview starts with the full budget after reload', () {
    final demo = CampusRun(43, demo: true)
      ..phase = CampusPhase.plan
      ..energy = 5
      ..courses = ['CS306'];
    expect(CampusRun.fromJson(demo.toJson()).energy, CampusRun.maxEnergy);
  });

  test('required work carries across weeks and can be replayed or made up', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!
      ..session = 1
      ..memories.add('lab:joined');
    final offer = campusOffer(run);
    send(save, 'enroll',
        {'main': offer.choices.first, 'backup': offer.choices[1]});
    final course = 'course:${run.courses.first}';
    void play(GameSave state, List<String> draft) {
      send(state, 'run', {'strategy': 'fcfs', 'draft': draft});
      final active = state.campus!;
      if (active.phase == CampusPhase.message) {
        send(state, 'reply',
            {'reply': 'skip', 'draft': CampusEngine.suggested(active, 'skip')});
      }
    }

    play(save, [course]);
    expect(run.requiredProgress, 1);
    send(save, 'next');
    play(save, []);
    expect(run.requiredProgress, 1);
    expect(run.pendingDeadlines, ['1']);
    expect(run.ledger, contains(('deadline:checkpoint', 'sanity', -1)));

    final alternate = replay(save);
    send(alternate, 'rewind');
    expect(alternate.campus!.requiredProgress, 1);
    expect(alternate.campus!.pendingDeadlines, isEmpty);
    play(alternate, [course, course, course]);
    expect(alternate.campus!.requiredProgress, 3);
    expect(alternate.campus!.pendingDeadlines, isEmpty);
    expect(alternate.campus!.ledger, contains(('sanity:peak', 'sanity', -2)));
    expect(alternate.campus!.settledChanges['sanity'], lessThan(0));

    send(save, 'next', {'quick': true});
    final nextOffer = campusOffer(run);
    send(save, 'enroll',
        {'main': nextOffer.choices.first, 'backup': nextOffer.choices[1]});
    expect(
        CampusEngine.tasks(run).map((task) => task.id), contains('makeup:1'));
    play(save, []);
    expect(run.pendingDeadlines, contains('1'));
    expect(run.ledger, contains(('pending:makeup:1', 'academic', 0)));
    send(save, 'next');
    final state = replay(save);
    final newWeek = state.campus!;
    final plan = CampusEngine.fitSelections(newWeek, {'makeup:1': 2})!;
    play(state, plan.draft);
    expect(newWeek.pendingDeadlines, isNot(contains('1')));
    expect(newWeek.memories, contains('cleared:1'));
    expect(newWeek.ledger, contains(('makeup:1', 'academic', 5)));
  });

  test('lab rolls over once, survives reload and then expires', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!
      ..session = 1
      ..memories.add('lab:joined');
    final offer = campusOffer(run);
    send(save, 'enroll',
        {'main': offer.choices.first, 'backup': offer.choices[1]});

    send(save, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
    send(save, 'reply', {'reply': 'skip', 'draft': <String>[]});
    expect(run.ledger, contains(('carry:plannedLab', 'research', 0)));
    expect(run.ledger.any((row) => row.$1.startsWith('late:course:')), isFalse);
    send(save, 'next');
    final resumed = replay(save);
    expect(resumed.campus!.deferredLab, isTrue);
    expect(CampusEngine.tasks(resumed.campus!).map((task) => task.id),
        containsAll(['plannedLab', 'sortRush']));

    final completing = replay(resumed);
    final plan =
        CampusEngine.fitSelections(completing.campus!, {'plannedLab': 2})!;
    send(completing, 'run', {'strategy': 'fcfs', 'draft': plan.draft});
    expect(completing.campus!.ledger, contains(('plannedLab', 'research', 8)));
    expect(completing.campus!.deferredLab, isFalse);

    send(resumed, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
    expect(
        resumed.campus!.ledger,
        containsAll([
          ('expired:plannedLab', 'research', 0),
          ('expired:sortRush', 'life', 0),
        ]));
    expect(resumed.campus!.deferredLab, isFalse);
  });

  test('an older pending makeup opens once and clears exactly one submission',
      () {
    final prior = CampusRun(43)
      ..courses = ['CS101']
      ..phase = CampusPhase.message
      ..memories = ['deadline:0', 'deadline:1']
      ..messageId = 'makeupReview'
      ..schedule = List.filled(8, restTask.id);
    final oldJson = prior.toJson()..remove('requiredProgress');
    final run = CampusRun.fromJson(oldJson);
    expect(run.deferredLab, isFalse);
    final work = CampusEngine.tasks(run, includeMessage: true).map((t) => t.id);
    expect(work, containsAll(['makeupReview', 'makeup:1']));
    expect(work, isNot(contains('makeup:0')));
    final plan = CampusEngine.fitSelections(run, {'makeupReview': 2})!;
    send(GameSave()..campus = run, 'reply',
        {'reply': 'take', 'draft': plan.draft});
    expect(run.pendingDeadlines, ['1']);
  });

  test('fit keeps selected tasks whole and honors fixed event times', () {
    final run = CampusRun(43, demo: true)
      ..phase = CampusPhase.plan
      ..courses = ['CS101'];
    final plan = CampusEngine.fitSelections(
        run, {'artExhibition': 2, 'course:CS101': 3})!;
    expect(plan.schedule, [
      'course:CS101',
      'course:CS101',
      'course:CS101',
      'rest',
      'switch:artExhibition',
      'artExhibition',
      'artExhibition',
      'rest',
    ]);
    run
      ..phase = CampusPhase.message
      ..messageId = 'demoLab'
      ..schedule = plan.schedule;
    expect(
        CampusEngine.fitSelections(
            run, {'artExhibition': 2, 'demoLab': 2, 'course:CS101': 3}),
        isNull);
    final sample =
        CampusEngine.fitSelections(run, {'course:CS101': 3, 'demoLab': 1})!;
    expect(sample.schedule.take(2), CampusEngine.locked(run));
    expect(sample.schedule.where((id) => id == 'demoLab'), hasLength(1));
  });

  test('completed event interactions settle with the scheduled task only', () {
    for (final (session, week, task) in [(1, 1, sortTask), (5, 0, musicTask)]) {
      for (final selected in [false, true]) {
        final run = CampusRun(43)
          ..phase = CampusPhase.plan
          ..session = session
          ..week = week
          ..courses = ['CS101']
          ..progress = {'CS101': 65};
        final save = GameSave()..campus = run;
        send(save, 'run', {
          'strategy': 'fcfs',
          'draft': [if (selected) task.id]
        });
        if (run.phase == CampusPhase.message) {
          send(save, 'reply',
              {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
        }
        expect(run.life, selected ? task.points : 0);
        expect(replay(save).campus!.memories.contains('keepsake:${task.id}'),
            selected);
        expect(() => send(save, 'activity', {'id': task.id}),
            throwsFormatException);
      }
    }
  });

  test(
      'campus activities, class problems and technical problems use different triggers',
      () {
    final study = CampusRun(43)..week = 1;
    expect(campusMessage(study).id, 'group');
    expect(campusMessage(study).task.metric, 'academic');
    final afterClass = CampusRun(43)
      ..session = 2
      ..week = 1
      ..schedule = ['course:CS201'];
    expect(campusMessage(afterClass).id, 'lessonOffline');
    afterClass.session = 4;
    afterClass.schedule = ['plannedLab'];
    expect(campusMessage(afterClass).id, 'cloudHold');
    afterClass.schedule = [];
    afterClass.memories = ['keepsake:cultureBooth'];
    expect(campusMessage(afterClass).id, 'cultureAfterparty');
    afterClass
      ..session = 6
      ..memories = ['labEvidence'];
    expect(campusMessage(afterClass).id, 'hackSprint');
  });

  test(
      'relationship settings persist and a pending custom event keeps its original terms',
      () {
    var save = send(GameSave(), 'start');
    final run = save.campus!
      ..session = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    final settings = {
      'enabled': ['friendship'],
      'contacts': {'friendship': '阿洛'},
      'custom': {
        'bond': 'friendship',
        'title': '一起拼桌',
        'message': '午饭时还有座。',
        'action': '坐过去聊天',
        'affinity': 3
      },
    };
    send(save, 'relationships', {'settings': settings});
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    final id = run.messageId!;
    expect(campusMessage(run).relationship!.title.$1, '一起拼桌');
    send(save, 'relationships', {
      'settings': {
        'enabled': [],
        'contacts': {'friendship': '新名字'}
      }
    });
    save = replay(save);
    expect(campusMessage(save.campus!).relationship!.contact.$1, '阿洛');
    send(save, 'reply', {
      'reply': 'take',
      'draft': [id, id]
    });
    final album = replay(save).campus!..pendingRelationship = null;
    expect(campusSharedEpisodes(album, CampusBond.friendship).single.title.$1,
        '一起拼桌');
    expect(campusSharedEpisodes(album, CampusBond.mentor), isEmpty);
    expect(replay(save).campus!.relationships.points(CampusBond.friendship), 3);
    expect(save.campus!.relationshipChange, 3);
    expect(
        () => send(save, 'reply', {
              'reply': 'take',
              'draft': [id, id]
            }),
        throwsFormatException);
  });

  test('campus activities rotate and Dayu Bay outings retain time and memories',
      () {
    final run = CampusRun(43)
      ..courses = ['CS101']
      ..memories = ['bond:friendship'];
    const clubs = {'clubMusical', 'guestLecture', 'friendPhoto', 'hackTeam'};
    final seen = <String>{};
    final plans = <String>{};
    for (var round = 2; round <= 14; round++) {
      run.session = (round - 1) ~/ 2;
      run.week = (round - 1) % 2;
      final events = CampusEngine.tasks(run);
      for (final task in events.where((t) => clubs.contains(t.id))) {
        seen.add(task.id);
        final schedule = List.filled(task.ap, task.id);
        expect(CampusEngine.outcome(run, events, schedule),
            contains((task.id, 'life', task.points)));
      }
      for (final task in campusOutings(run)) {
        if (!task.title.$2.contains('大渔湾')) continue;
        plans.add(task.title.$2);
        final memory = campusOutingMemory(run, task, task.ap, task.ap);
        expect(memory.affinity, task.ap);
        expect(memory.title, task.title);
        expect(memory.success.$2, contains('♡ +${task.ap}'));
      }
    }
    expect(seen, clubs);
    expect(plans.length, 3);
  });

  test(
      'a visiting professor is pinned on arrival even if the invitation is skipped',
      () {
    var save = send(GameSave(), 'start');
    final run = save.campus!
      ..session = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65}
      ..mentorCourse = 'CS101'
      ..mentorName = 'My instructor'
      ..memories = ['lab:joined'];
    send(save, 'relationships', {
      'settings': {
        'enabled': ['mentor'],
        'contacts': {'mentor': 'Guest professor'},
        'custom': {
          'bond': 'mentor',
          'title': 'Coffee',
          'message': 'Coffee today?',
          'action': 'Join',
          'affinity': 2
        },
      }
    });
    expect(run.professorEncounters, isEmpty);
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    expect(run.pendingRelationship!.contact.$1, 'Guest professor');
    expect(run.professorEncounters.values.single.$1, 'Guest professor');
    send(save, 'reply', {'reply': 'skip', 'draft': <String>[]});
    save = replay(save);
    expect(
        save.campus!.professorEncounters.values.single.$1, 'Guest professor');
    expect(save.campus!.relationships.points(CampusBond.mentor), 0);
    expect(campusSharedEpisodes(save.campus!, CampusBond.mentor), isEmpty);
  });

  test('a completed friendship event enables its follow-up invitation', () {
    final save = send(GameSave(), 'start');
    final run = save.campus!
      ..session = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    expect(run.messageId, 'friendTea');
    send(save, 'reply', {
      'reply': 'take',
      'draft': ['friendTea', 'friendTea']
    });
    expect(run.relationships.points(CampusBond.friendship), 2);
    final next = replay(save).campus!
      ..session = 2
      ..phase = CampusPhase.plan
      ..messageId = null
      ..messageAp = null
      ..pendingRelationship = null;
    expect(campusMessage(next).id, 'friendProject');
  });

  for (final character in CampusCharacter.values) {
    test(
        '${character.name}: all 36 original expressions are labeled and reachable',
        () {
      final faces = campusExpressionsFor(character);
      expect(faces, hasLength(36));
      expect(faces.map((face) => face.asset).toSet(), hasLength(36));
      for (final face in faces) {
        expect(campusExpressionContexts(face, character: character), isNotEmpty,
            reason: face.name);
      }
      final seen = {
        campusFinaleExpression(reached: true),
        campusFinaleExpression(reached: false),
      };
      for (final id in campusEventTitles.keys) {
        final demo = id == 'demoLab';
        final run = CampusRun(43, demo: demo)
          ..phase = CampusPhase.message
          ..courses = ['CS306']
          ..progress = {'CS306': 65}
          ..schedule = ['course:CS306', 'course:CS306']
          ..messageId = id;
        final pending = GameSave();
        if (demo) {
          pending.campusDemo = run;
        } else {
          pending.campus = run;
        }
        final task = campusMessage(run).task;
        expect(task.id, id);
        seen.add(campusOpeningExpression(id, character: character));
        for (final (reply, draft) in [
          ('skip', const <String>[]),
          ('take', const <String>[]),
          ('take', List.filled(task.ap, id)),
        ]) {
          final save = replay(pending);
          send(save, 'reply', {'demo': demo, 'reply': reply, 'draft': draft});
          final settled = (demo ? save.campusDemo : save.campus)!;
          expect(settled.phase, CampusPhase.receipt);
          seen.add(campusReceiptExpression(settled, character: character));
        }
      }
      expect(seen, unorderedEquals(faces));
    });
  }

  test('all 21 wataokiba portraits and result frames exist on disk', () {
    expect(CampusPortraitLook.values, hasLength(21));
    for (final look in CampusPortraitLook.values) {
      for (final frame in CampusPortraitFrame.values) {
        expect(File(look.asset(frame)).existsSync(), isTrue,
            reason: look.asset(frame));
        expect(File(look.resultAsset(frame)).existsSync(), isTrue,
            reason: look.resultAsset(frame));
      }
    }
  });

  test(
      'a normal late assignment stays mild and a missed event needs an attempt',
      () {
    final run = CampusRun(43)..ledger = [('late:course:CS306', 'academic', -6)];
    expect(campusReceiptExpression(run), CampusExpression.resignedSmile);
    run
      ..messageId = 'shuttle'
      ..reply = 'skip';
    expect(campusReceiptExpression(run), CampusExpression.resignedSmile);
    run.reply = 'take';
    expect(campusReceiptExpression(run), CampusExpression.sad);
    run.ledger.add(('shuttle', 'life', 8));
    expect(campusReceiptExpression(run), CampusExpression.happySmile);
  });

  test('worksheet CS 306 gate uses prior CS 201 and a real CS 205 slot', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!
      ..session = 6
      ..track = 'cs';
    run.transcript.addAll({
      'CCORE101': 91,
      'CCORE201': 94,
      'EAP101A': 84,
      'EAP101B': 86,
      'EAP102A': 84,
      'EAP102B': 88
    });
    expect(campusOffer(run).locked, contains('CS306'));
    expect(
        () => send(save, 'enroll', {'main': 'CS306'}), throwsFormatException);
    run.transcript['CS201'] = 60;
    expect(campusOffer(run).plans['CS306'], ['CS306', 'WOC211', 'CS205']);
    expect(campusOffer(run).locked, contains('CS311'));
    send(save, 'enroll', {'main': 'CS306', 'backup': 'CS310'});
    expect(run.courses, ['CS306', 'WOC211', 'CS205']);
    expect(
        run.courses.fold(0, (sum, id) => sum + campusCredits(catalog, id)), 10);
    final resumed = replay(save).campus!;
    expect(resumed.courses, run.courses);
  });

  test('worksheet handles OR, AND, corequisites, anti-requisites and aliases',
      () {
    final run = CampusRun(43)..session = 0;
    expect(campusOffer(run).choices, contains('CS101'));
    expect(campusOffer(run).locked, contains('PHYS121'));
    expect(campusGates(run, 'CS201'), isEmpty);
    expect(campusGates(run, 'CS203', ['MATH202']), isEmpty);
    expect(campusGates(run, 'CS308', ['CS201']), hasLength(2));
    run.transcript
        .addAll({'CS201': 90, 'MATH101': 90, 'MATH206': 90, 'STAT102': 95});
    expect(campusGates(run, 'PHYS121'), isEmpty);
    expect(campusGates(run, 'CS308'), isEmpty);
    expect(campusGates(run, 'CS101').map((gate) => gate.kind),
        everyElement(GateKind.excluded));
    expect(campusGates(run, 'MATH302'), hasLength(2));
    expect(campusGates(run, 'CCORE202').map((gate) => gate.kind),
        contains(GateKind.year));
    run.transcript.addAll({'MATH201': 88, 'MATH202': 91, 'MATH405': 88});
    expect(campusGates(run, 'MATH302'), isEmpty);
    expect(campusGates(run, 'CS309').map((gate) => gate.kind),
        [GateKind.excluded]);
  });

  for (final track in ['cs', 'math']) {
    test('$track reaches junior fall with 20 receipts, two summers and Core 3',
        () {
      var save = send(GameSave(), 'start', {'seed': 43, 'goal': 'gpa'});
      save.campus!.track = track;
      var receipts = 0;
      var holidays = 0;
      var registrations = 0;
      var actionSlots = 0;
      final eventTypes = <String>{};
      while (save.campus!.phase != CampusPhase.finale) {
        final run = save.campus!;
        switch (run.phase) {
          case CampusPhase.enroll:
            registrations++;
            final offer = campusOffer(run);
            send(save, 'enroll', {
              'main': offer.choices.first,
              'backup': offer.choices.skip(1).firstOrNull,
              'grading': 'projects'
            });
            if (run.waitlist != null) {
              send(save, 'swap', {'swap': CampusEngine.seatOpens(run)});
            }
            final credits =
                run.courses.fold(0, (n, id) => n + campusCredits(catalog, id));
            expect(credits, run.session == 0 ? 8 : 10);
            if (run.session == 4) expect(run.courses, contains('CCORE201'));
            if (run.session == 8 && !campusPassed(run, 'CCORE202')) {
              expect(run.courses, contains('CCORE202'));
            }
          case CampusPhase.plan:
            actionSlots = run.energy;
            final draft =
                CampusEngine.auto(run, CampusEngine.tasks(run), run.strategy);
            send(save, 'run', {'draft': draft, 'strategy': run.strategy.name});
          case CampusPhase.message:
            final event = campusMessage(run);
            eventTypes.add(event.id);
            final before = [...run.schedule];
            final draft = CampusEngine.suggested(run, 'skip');
            send(save, 'reply', {'draft': draft, 'reply': 'skip'});
            expect(run.schedule, orderedEquals(before));
          case CampusPhase.receipt:
            receipts++;
            expect(run.schedule, hasLength(actionSlots));
            expect(run.ledger, isNotEmpty);
            send(save, 'next', {'quick': track == 'math'});
          case CampusPhase.sessionEnd:
            send(save, 'next');
          case CampusPhase.track:
            send(save, 'track', {'track': track});
          case CampusPhase.summer:
            holidays++;
            send(save, 'summer', {'path': 'personal', 'showcase': true});
          case CampusPhase.finale:
            fail('Loop already ended');
        }
        save = replay(save);
      }
      final finished = save.campus!;
      expect(finished.careerWeeks.keys,
          orderedEquals(List.generate(20, (i) => i + 1)));
      expect(finished.careerWeeks.values.where((w) => w.eventId != null),
          hasLength(15));
      expect(finished.careerWeeks.values.where((w) => w.grades.isNotEmpty),
          hasLength(10));
      expect(finished.careerWeeks[20]!.stats, finished.metrics);
      expect(finished.summerPaths.keys, orderedEquals([1, 2]));
      for (final w in finished.careerWeeks.values) {
        final slots =
            w.actions.fold<int>(w.rest + w.switches, (n, a) => n + a.slots);
        expect(
            slots, inInclusiveRange(CampusRun.minEnergy, CampusRun.maxEnergy));
      }
      expect(receipts, 20);
      expect(holidays, 2);
      expect(registrations, 10);
      expect(finished.session, 9);
      expect(finished.track, track);
      expect(finished.pe, 8);
      expect(eventTypes.length, greaterThan(8));
      for (final id in [
        'CCORE101',
        'CCORE201',
        'CCORE202',
        'EAP101A',
        'EAP101B',
        'EAP102A',
        'EAP102B'
      ]) {
        expect(finished.transcript[id], greaterThanOrEqualTo(60), reason: id);
      }
    });
  }

  test('demo routes reproduce all totals without replacing the campus run', () {
    var save = send(GameSave(), 'start', {'goal': 'research'});
    for (final (reply, expected) in [
      ('skip', [12, 0, 8, 0, 0]),
      ('take', [12, 10, 0, 0, -2]),
    ]) {
      send(save, 'start', {'demo': true});
      var demo = save.campusDemo!;
      send(save, 'run', {
        'demo': true,
        'strategy': 'fcfs',
        'draft':
            CampusEngine.auto(demo, CampusEngine.tasks(demo), demo.strategy)
      });
      save = replay(save);
      demo = save.campusDemo!;
      send(save, 'reply', {
        'demo': true,
        'reply': reply,
        'draft': CampusEngine.suggested(demo, reply)
      });
      expect(demo.phase, CampusPhase.receipt);
      final values = [
        for (final metric in [
          'academic',
          'research',
          'life',
          'energy',
          'sanity'
        ])
          demo.ledger
              .where((row) => row.$2 == metric)
              .fold(0, (sum, row) => sum + row.$3)
      ];
      expect(values, expected);
      expect(CampusEngine.canTakeSummerPath(demo, 'srs'), reply == 'take');
      expect(CampusEngine.canTakeSummerPath(demo, 'intern'), reply != 'take');
      expect(
          () =>
              send(save, 'reply', {'demo': true, 'reply': reply, 'draft': []}),
          throwsFormatException);
      expect(save.campus!.goal, 'research');
      expect(save.campus!.phase, CampusPhase.enroll);
    }
  });

  test(
      'unfinished experiments give no research and the removed partial reply is rejected',
      () {
    final save = send(GameSave(), 'start', {'demo': true});
    final demo = save.campusDemo!;
    send(save, 'run', {
      'demo': true,
      'strategy': 'fcfs',
      'draft': ['course:CS306']
    });
    expect(
        () => send(save, 'reply', {
              'demo': true,
              'reply': 'sample',
              'draft': ['demoLab']
            }),
        throwsFormatException);
    send(save, 'reply', {
      'demo': true,
      'reply': 'take',
      'draft': ['demoLab']
    });
    expect(demo.research, 0);
    expect(demo.memories, isNot(contains('lab:baseline')));
  });

  test('the laundry event survives reload and rewards only completed choices',
      () {
    final save = send(GameSave(), 'start', {'seed': 43});
    send(save, 'enroll', {'main': 'MATH105', 'pe': false});
    final run = save.campus!;
    send(save, 'run', {
      'draft': CampusEngine.auto(run, CampusEngine.tasks(run), run.strategy),
      'strategy': run.strategy.name,
    });
    expect(run.messageId, 'washerUnion');
    expect(run.messageAp, 1);
    for (final (reply, complete) in [('take', true), ('skip', false)]) {
      final copy = replay(save);
      final pending = copy.campus!;
      expect(campusMessage(pending).title.$1, contains('took my money'));
      send(copy, 'reply',
          {'reply': reply, 'draft': CampusEngine.suggested(pending, reply)});
      expect(pending.ledger.contains(('washerUnion', 'life', 5)), complete);
      expect(pending.memories.contains('keepsake:washerUnion'), complete);
      expect(pending.memories, contains('event:washerUnion'));
    }
  });

  test(
      'romance scenes persist and only completed dates advance the four stages',
      () {
    final origins = <String>{};
    for (var seed = 0; seed < 8; seed++) {
      var save = send(GameSave(), 'start', {'seed': seed, 'goal': 'romance'});
      var session = 1;
      for (final (i, id) in campusDateSteps.keys.indexed) {
        final run = save.campus!
          ..session = session++
          ..week = 0
          ..phase = CampusPhase.plan
          ..pendingRelationship = null
          ..messageId = null
          ..courses = ['CS101']
          ..progress = {'CS101': 65};
        if (!CampusEngine.hasInterruption(run)) run.session = session++;
        send(save, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
        expect(run.phase, CampusPhase.message);
        final event = campusMessage(run);
        expect(event.id, id);
        save = replay(save);
        expect(campusMessage(save.campus!).message, event.message);
        if (i == 0) origins.add(event.message.$2);
        final decline = replay(save);
        send(decline, 'reply', {'reply': 'skip', 'draft': <String>[]});
        expect(decline.campus!.metrics['romance'], i * 2);
        expect(decline.campus!.memories, isNot(contains('met:$id')));
        send(save, 'reply',
            {'reply': 'take', 'draft': List.filled(event.task.ap, id)});
        expect(save.campus!.metrics['romance'], (i + 1) * 2);
        expect(save.campus!.research, 0);
      }
      expect(campusRouteSummary(catalog, save.campus!).reached, isTrue);
      expect(campusEnding(catalog, save.campus!), CampusEnding.romance);
    }
    expect(origins, hasLength(8));
  });

  test('staffing the expo unlocks a saved invite to the last game night', () {
    final save = send(GameSave(), 'start', {'goal': 'life', 'seed': 43});
    final run = save.campus!
      ..session = 1
      ..courses = ['CS101']
      ..progress = {'CS101': 65}
      ..phase = CampusPhase.plan
      ..memories = ['event:expo', 'keepsake:expo', 'event:gpuAuction'];
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    final resumed = replay(save).campus!;
    expect(resumed.messageId, 'farewell');
    expect(campusMessage(resumed).message.$1, contains('helped at the expo'));
    expect(campusDistinctLifeStories(resumed), ['tabletop']);
    run.memories.remove('keepsake:expo');
    run.messageId = null;
    expect(campusMessage(run).id, isNot('farewell'));
  });

  test('routes evaluate prereq gates, progress milestones and bonus', () {
    final gpaRun = CampusRun(43)
      ..goal = 'gpa'
      ..study = 90
      ..track = 'cs'
      ..session = 6
      ..transcript = {'CS101': 92, 'MATH105': 90};
    final beforeUnlock = campusRouteSummary(catalog, gpaRun);
    expect(beforeUnlock.targetCourse, 'CS306');
    expect(beforeUnlock.missingPrereqs, contains('CS 201'));
    expect(beforeUnlock.reached, isFalse);

    gpaRun.transcript.addAll({'CS201': 92, 'CS205': 90});
    expect(campusRouteSummary(catalog, gpaRun).reached, isFalse);
    gpaRun.transcript.addAll({'CS201': 92, 'CS205': 90, 'CS306': 94});
    final afterUnlock = campusRouteSummary(catalog, gpaRun);
    expect(afterUnlock.missingPrereqs, isEmpty);
    expect(afterUnlock.reached, isTrue);

    final researchRun = CampusRun(43)
      ..goal = 'research'
      ..research = 28
      ..memories = ['lab:baseline', 'lab:compared', 'summerSrs', 'poster'];
    expect(campusRouteSummary(catalog, researchRun).reached, isFalse);
    researchRun.memories.addAll([
      'work:topicExperiment',
      for (final id in campusPaperStages) 'work:$id'
    ]);
    expect(campusRouteSummary(catalog, researchRun).reached, isTrue);
    researchRun
      ..research = 35
      ..memories.remove('poster');
    expect(campusRouteSummary(catalog, researchRun).reached, isFalse);

    final lifeRun = CampusRun(43)
      ..goal = 'life'
      ..life = 26
      ..memories = [
        'roommate',
        'holiday',
        'keepsake:washerUnion',
        'lifeFollowUp'
      ];
    expect(campusRouteSummary(catalog, lifeRun).reached, isTrue);
    lifeRun
      ..life = 40
      ..memories.addAll(['board:1', 'keepsake:expo'])
      ..memories.remove('lifeFollowUp');
    expect(campusRouteSummary(catalog, lifeRun).reached, isFalse);

    final balancedRun = CampusRun(43)
      ..goal = 'balanced'
      ..track = 'math'
      ..research = 0
      ..life = 2
      ..transcript = {'MATH308': 91}
      ..memories = ['project', 'roommate', 'sample'];
    final balanced = campusRouteSummary(catalog, balancedRun);
    expect(balanced.reached, isTrue);
    expect(campusEnding(catalog, balancedRun), CampusEnding.balanced);
    expect(balanced.bonus, isNotEmpty);
    balancedRun
      ..sanity = 0
      ..life = 0
      ..study = 0;
    expect(campusRouteSummary(catalog, balancedRun).reached, isTrue);
    expect(campusEnding(catalog, balancedRun), CampusEnding.balanced);
  });

  test('GPA target course belongs to the chosen track and survives reload', () {
    final save = send(GameSave(), 'start', {'goal': 'gpa'});
    save.campus!.phase = CampusPhase.track;
    expect(
        () => send(save, 'track', {'track': 'math', 'targetCourse': 'CS306'}),
        throwsFormatException);
    send(save, 'track', {'track': 'math', 'targetCourse': 'MATH303'});
    expect(campusTargetCourse(replay(save).campus!), 'MATH303');
    final legacy = save.campus!.toJson()..remove('targetCourse');
    expect(campusTargetCourse(CampusRun.fromJson(legacy)), 'MATH308');
  });

  test('appearance is saved at start and can change without resetting campus',
      () {
    final save = send(GameSave(), 'start', {
      'goal': 'research',
      'appearance': {'hoodie': 'forest', 'scarf': 'caramel'},
    });
    final first = replay(save);
    expect(first.appearance.toJson(),
        {'character': 'brunet', 'hoodie': 'forest', 'scarf': 'caramel'});
    final before = first.campus!.toJson();
    engine.apply(first, GameAction.appearance, {
      'appearance': {
        'character': 'bubblegum',
        'hoodie': 'blue',
        'scarf': 'black'
      },
    });
    final updated = replay(first);
    expect(updated.appearance.toJson(),
        {'character': 'bubblegum', 'hoodie': 'blue', 'scarf': 'black'});
    expect(before['gender'], 'man');
    expect(updated.campus!.gender, 'woman');
    expect(updated.campus!.toJson(), {...before, 'gender': 'woman'});
    final legacy = GameSave.fromJson(updated.toJson()..remove('appearance'));
    expect(legacy.appearance.toJson(),
        {'character': 'brunet', 'hoodie': 'cocoa', 'scarf': 'none'});
  });
}
