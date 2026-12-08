import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import '../models/campus_relationship.dart';
import 'campus_balance_config.dart';
import 'campus_catalog.dart' show recordCampusContactInteraction;
import 'campus_engine.dart';
import 'campus_shop_engine.dart';
import 'major_catalog.dart';

enum WeeklyClassVenue { computer, seminar, lab, media, poster }

enum WeeklyClassActivity {
  listen,
  compute,
  debug,
  model,
  write,
  prototype,
  peerReview,
  ask,
  submit,
  present
}

enum WeeklyClassBuff {
  notes('classNotesBoostActions', 2),
  practice('classLabMomentumActions', 1),
  ask('classFacultyRapportWeek', 1),
  skip('classSkippedWeek', 0);

  const WeeklyClassBuff(this.key, this.uses);
  final String key;
  final int uses;
  String get choiceId => 'weekly_class:$name';
  bool get isSkip => this == WeeklyClassBuff.skip;

  static const notesMultiplier =
      CampusBalanceConfig.weeklyClassNotesMultiplier;
  static const labEnergyDiscount =
      CampusBalanceConfig.weeklyClassLabEnergyDiscount;
  static const labRiskBonus = CampusBalanceConfig.weeklyClassLabRiskBonus;
  static const facultyRiskBonus =
      CampusBalanceConfig.weeklyClassFacultyRiskBonus;

  int remaining(CampusRun run) => run.roguelikeCounters[key] ?? 0;

  void consume(CampusRun run) {
    final value = remaining(run);
    if (value <= 1) {
      run.roguelikeCounters.remove(key);
    } else {
      run.roguelikeCounters[key] = value - 1;
    }
  }

  (String, String) label(CampusRun run) => switch (this) {
        notes => (
            'Study & research gains +${((notesMultiplier - 1) * 100).round()}% (${remaining(run)} left)',
            '学习、科研收益 +${((notesMultiplier - 1) * 100).round()}%（剩 ${remaining(run)} 次）'
          ),
        practice => (
            'Research: Energy −$labEnergyDiscount · Success chance +${(labRiskBonus * 100).round()} pp',
            '科研：精力 −$labEnergyDiscount · 成功率 +${(labRiskBonus * 100).round()} 个百分点'
          ),
        ask => (
            'Study & research: Success chance +${(facultyRiskBonus * 100).round()} pp',
            '学习、科研成功率 +${(facultyRiskBonus * 100).round()} 个百分点'
          ),
        skip => (
            'Skipped class · saved energy',
            '已跳课 · 保留了精力'
          ),
      };
}

typedef CampusWeeklyClassSession = ({
  String courseId,
  (String, String) professor,
  (String, String) title,
  WeeklyClassVenue venue,
  WeeklyClassActivity activity,
  DialogueScene dialogue,
});

class CampusWeeklyClassEngine {
  static const doneKey = 'weeklyClassDoneWeek';
  static const doneCountKey = 'weeklyClassDoneCount';
  static const scenePrefix = 'weekly_class:';
  static String sceneKey(String courseId) => '$scenePrefix$courseId';

  static List<String> majorCourses(CampusRun run) {
    final major = [
      for (final id in run.enrolledCourseIds)
        if (courseCredits(id) >= 4) id,
    ];
    if (major.isNotEmpty) return major;
    return [
      run.enrolledCourseIds.firstOrNull ??
          majorPack(run.majorId).coreCourseIds.first,
    ];
  }

  static int completedCount(CampusRun run) {
    if (run.roguelikeCounters[doneKey] != run.totalWeekPlayed) return 0;
    return run.roguelikeCounters[doneCountKey] ?? majorCourses(run).length;
  }

  static bool needsClass(CampusRun run) =>
      !run.demo &&
      run.phase != CampusPhase.finale &&
      run.roguelikeCounters['campaignComplete'] != 1 &&
      !run.courseSelectionOpen &&
      completedCount(run) < majorCourses(run).length;

  static WeeklyClassBuff? choiceFor(String id) {
    for (final buff in WeeklyClassBuff.values) {
      if (buff.choiceId == id) return buff;
    }
    return null;
  }

  static (String, String) dropPreview(CampusRun run, WeeklyClassBuff buff) {
    final guaranteed = _exam(run);
    return switch (buff) {
      WeeklyClassBuff.notes => guaranteed
          ? (
              'Drops: Mint Tin / Croissant / Umbrella (+5% Timetable)',
              '必掉：薄荷糖 / 可颂 / 透明伞（5% 跨专业课表）'
            )
          : (
              '60% drop: Mint Tin / Croissant / Umbrella (+5% Timetable)',
              '60% 掉落：薄荷糖 / 可颂 / 透明伞（5% 跨专业课表）'
            ),
      WeeklyClassBuff.practice => guaranteed
          ? (
              'Drops: Lemon Tea / USB-C Adapter / Eye Mask',
              '必掉：冰柠檬茶 / 转接头 / 蒸汽眼罩'
            )
          : (
              '60% drop: Lemon Tea / USB-C Adapter / Eye Mask',
              '60% 掉落：冰柠檬茶 / 转接头 / 蒸汽眼罩'
            ),
      WeeklyClassBuff.ask => guaranteed
          ? (
              'Drops: Coffee Stamp / Mint Tin / Oden (+10 Prof affinity)',
              '必掉：咖啡印章 / 薄荷糖 / 关东煮（教授好感 +10）'
            )
          : (
              '60% drop: Coffee Stamp / Mint Tin / Oden (+10 Prof affinity)',
              '60% 掉落：咖啡印章 / 薄荷糖 / 关东煮（教授好感 +10）'
            ),
      WeeklyClassBuff.skip => (
          'No energy cost · −${CampusBalanceConfig.weeklyClassSkipAcademicPenalty.abs()} Academic',
          '不耗精力 · 学业 −${CampusBalanceConfig.weeklyClassSkipAcademicPenalty.abs()}'
        ),
    };
  }

  static CampusWeeklyClassSession buildSession(CampusRun run) {
    final majors = majorCourses(run);
    final slot = completedCount(run).clamp(0, majors.length - 1);
    final course = majors[slot];
    final code = courseCode(course);
    final prefix = code.toUpperCase().split(' ').first;
    final week = _displayedWeek(run);
    final faculty = run.instructor(course);
    final milestone = switch (week) {
      1 => ('Course kickoff', '导论与分组'),
      2 => ('Core concepts', '核心概念'),
      3 => ('In-class practice', '随堂实操'),
      4 => ('Midterm quiz', '期中测验'),
      5 => ('Project check-in', '项目中期'),
      6 => ('Rehearsal and Office Hours', '预演与 Office Hours'),
      _ => ('Final presentations', '结课展示'),
    };
    final slotTag = majors.length > 1 ? ' (${slot + 1}/${majors.length})' : '';
    final title = (
      'Week $week · Weekly routine · $code · ${milestone.$1}$slotTag',
      'Week $week · 本周例行 · $code · ${milestone.$2}$slotTag'
    );
    final venue = switch (prefix) {
      'CS' || 'COMPSCI' || 'DATA' || 'STATS' => WeeklyClassVenue.computer,
      'PHYS' ||
      'CHEM' ||
      'BIOL' ||
      'MATSCI' ||
      'ENVS' ||
      'ENVIR' ||
      'ENVIRON' =>
        WeeklyClassVenue.lab,
      'MEDIA' || 'MEDIART' || 'ARTS' || 'DES' => WeeklyClassVenue.media,
      _ => WeeklyClassVenue.seminar,
    };
    final action = switch ((week, venue, prefix)) {
      (4, _, _) => WeeklyClassActivity.submit,
      (7, _, _) => WeeklyClassActivity.present,
      (1 || 2, WeeklyClassVenue.computer, _) => WeeklyClassActivity.compute,
      (_, WeeklyClassVenue.computer, _) => WeeklyClassActivity.debug,
      (1 || 2, WeeklyClassVenue.lab, _) => WeeklyClassActivity.compute,
      (_, WeeklyClassVenue.lab || WeeklyClassVenue.media, _) =>
        WeeklyClassActivity.prototype,
      (1, _, _) => WeeklyClassActivity.listen,
      (2 || 3, _, 'MATH' || 'ECON' || 'FIN') => WeeklyClassActivity.model,
      (_, _, 'MATH' || 'ECON' || 'FIN') => WeeklyClassActivity.write,
      (6, _, _) => WeeklyClassActivity.ask,
      _ => WeeklyClassActivity.peerReview,
    };
    final copy = switch (week) {
      1 => (
          'We go through the syllabus, check what counts toward the grade, and get into groups.',
          '大家翻了翻课程大纲，确认评分占比，也敲定了实验和小组分工。'
        ),
      2 => (
          'The professor works through the first big idea on the board, one example at a time.',
          '教授在白板上从一个例子讲起，把这门课第一个核心方法串了起来。'
        ),
      3 => (
          'The class splits up to try the first case and compare what worked.',
          '大家分组做第一道案例，做完以后把各自的解法拿出来对一遍。'
        ),
      4 => (
          'The midterm quiz covers the first three weeks. We compare approaches after handing it in.',
          '期中随堂测验考了前三周的内容。交卷后，大家对了一下各自的思路。'
        ),
      5 => (
          'The professor checks in with each group and points out where the projects are getting stuck.',
          '项目进入中段，教授挨组看进度，指出了每组最卡的地方。'
        ),
      6 => (
          'We try a short rehearsal and take our last questions to office hours.',
          '大家先预演一遍，再把实验或论证里还没讲清楚的地方带去 Office Hours 问老师。'
        ),
      _ => (
          'It’s the final class: time to present the work or hand in the last assessment.',
          '这是最后一节课。大家轮流做展示，或交上最后一份测验。'
        ),
    };
    final building = switch (venue) {
      WeeklyClassVenue.computer || WeeklyClassVenue.lab || WeeklyClassVenue.poster => 'IB',
      WeeklyClassVenue.media || WeeklyClassVenue.seminar => 'AB',
    };
    return (
      courseId: course,
      professor: faculty,
      title: title,
      venue: week == 7 ? WeeklyClassVenue.poster : venue,
      activity: action,
      dialogue: DialogueScene(
        sceneId: 'weekly_class:$course:${run.totalWeekPlayed}',
        contactId: 'professor:${faculty.$2}',
        speakerNameEn: faculty.$1,
        speakerNameZh: faculty.$2,
        expressionTag: 'focused',
        linesEn: [
          '${faculty.$1} is teaching ${courseTitleEn(course)} ($code) in $building.',
          copy.$1
        ],
        linesZh: ['${faculty.$2}教授在 $building 上${courseTitleZh(course)}（$code）。', copy.$2],
        choices: [
          _choice(run, WeeklyClassBuff.notes),
          _choice(run, WeeklyClassBuff.practice),
          _choice(run, WeeklyClassBuff.ask),
          _choice(run, WeeklyClassBuff.skip),
        ],
      ),
    );
  }

  static int _displayedWeek(CampusRun run) {
    if (run.campaignWeeks == CampusRoguelikeEngine.sprintCampaignWeeks) {
      return run.weekInSession.clamp(1, 7);
    }
    final maxWeeks = CampusRoguelikeEngine.maxWeeksInSession(run.sessionIndex);
    if (run.weekInSession > maxWeeks) {
      return run.weekInSession.clamp(1, 7);
    }
    return CampusRoguelikeEngine.displayedWeek(
      run.sessionIndex,
      run.weekInSession.clamp(1, maxWeeks),
    );
  }

  static bool _exam(CampusRun run) {
    final week = _displayedWeek(run);
    return week == 4 || week == 6 || week == 7;
  }

  static int energyCost(CampusRun run, WeeklyClassBuff buff) =>
      buff == WeeklyClassBuff.skip
          ? 0
          : CampusRoguelikeEngine.discountedEnergyCost(
              run,
              run.energy < CampusBalanceConfig.weeklyClassLowEnergyThreshold
                  ? (buff == WeeklyClassBuff.ask
                      ? CampusBalanceConfig.weeklyClassAskLowEnergyCost
                      : CampusBalanceConfig.weeklyClassLowEnergyCost)
                  : (buff == WeeklyClassBuff.ask
                      ? CampusBalanceConfig.weeklyClassAskEnergyCost
                      : CampusBalanceConfig.weeklyClassEnergyCost),
            ).clamp(0, run.energy);

  static Map<String, int> _gains(CampusRun run, WeeklyClassBuff buff) {
    final sprint =
        run.campaignWeeks <= CampusBalanceConfig.sprintCampaignWeeks;
    final exam = _exam(run);
    return switch (buff) {
      WeeklyClassBuff.notes => {
          'academic': sprint
              ? (exam
                  ? CampusBalanceConfig.weeklyClassSprintNotesExamGain
                  : CampusBalanceConfig.weeklyClassSprintNotesGain)
              : (exam
                  ? CampusBalanceConfig.weeklyClassNotesExamGain
                  : CampusBalanceConfig.weeklyClassNotesGain),
        },
      WeeklyClassBuff.practice => {
          'tech': sprint
              ? (exam
                  ? CampusBalanceConfig.weeklyClassSprintPracticeExamTechGain
                  : CampusBalanceConfig.weeklyClassSprintPracticeTechGain)
              : (exam
                  ? CampusBalanceConfig.weeklyClassPracticeExamTechGain
                  : CampusBalanceConfig.weeklyClassPracticeTechGain),
          'academic': sprint
              ? CampusBalanceConfig.weeklyClassSprintPracticeAcademicGain
              : CampusBalanceConfig.weeklyClassPracticeAcademicGain,
        },
      WeeklyClassBuff.ask => {
          'academic': sprint
              ? CampusBalanceConfig.weeklyClassSprintAskAcademicGain
              : CampusBalanceConfig.weeklyClassAskAcademicGain,
          'social': sprint
              ? CampusBalanceConfig.weeklyClassSprintAskSocialGain
              : CampusBalanceConfig.weeklyClassAskSocialGain,
        },
      WeeklyClassBuff.skip => {
          'academic': CampusBalanceConfig.weeklyClassSkipAcademicPenalty,
        },
    };
  }

  static DialogueChoice _choice(CampusRun run, WeeklyClassBuff buff) {
    final copy = switch (buff) {
      WeeklyClassBuff.notes => (
          'Attend routine class',
          '完成本周例行上课',
          'You wrapped up this week’s routine class with a page of solid notes.',
          '你顺利完成了本周例行主课，记下了满满一页笔记。'
        ),
      WeeklyClassBuff.practice => (
          'Follow along with the exercise',
          '边听边实操',
          'You’ve worked through the example yourself.',
          '你跟着把课堂上的例子做了一遍。'
        ),
      WeeklyClassBuff.ask => (
          'Ask the professor a question',
          '课后问教授一个问题',
          'The professor stays a minute to talk it through with you.',
          '教授多留了一会儿，把你的问题讲清楚了。'
        ),
      WeeklyClassBuff.skip => (
          'Skip class',
          '跳课',
          'You skipped this session to save energy for the rest of the week.',
          '你跳过了这节主课，把精力留给了本周后面的安排。'
        ),
    };
    return DialogueChoice(
        choiceId: buff.choiceId,
        labelEn: copy.$1,
        labelZh: copy.$2,
        resultTextEn: copy.$3,
        resultTextZh: copy.$4,
        statDeltas: _gains(run, buff),
        contactDelta: buff == WeeklyClassBuff.ask
            ? CampusBalanceConfig.weeklyClassAskAffinityGain
            : 0,
        fixedEffects: true);
  }

  static bool settle(CampusRun run, WeeklyClassBuff buff, {Random? rng}) {
    if (!needsClass(run)) return false;
    final slot = completedCount(run);
    final session = buildSession(run);
    final counters = run.roguelikeCounters;
    if (buff == WeeklyClassBuff.skip) {
      run.academic = max(
          0, run.academic + CampusBalanceConfig.weeklyClassSkipAcademicPenalty);
      counters
        ..[doneKey] = run.totalWeekPlayed
        ..[doneCountKey] = slot + 1
        ..['lastActionEnergyCost'] = 0;
      return true;
    }
    final cost = energyCost(run, buff);
    final gains = _gains(run, buff);
    run
      ..energy -= cost
      ..academic += gains['academic'] ?? 0
      ..tech += gains['tech'] ?? 0
      ..social += gains['social'] ?? 0;
    counters
      ..[doneKey] = run.totalWeekPlayed
      ..[doneCountKey] = slot + 1
      ..['classThisWeek'] = slot + 1
      ..[buff.key] = buff.uses
      ..['lastActionEnergyCost'] = cost;
    counters.update('studyActionCount', (n) => n + 1, ifAbsent: () => 1);
    run.memories.add('roguelike:class');
    run.markSceneSeen(sceneKey(session.courseId));
    if (buff == WeeklyClassBuff.ask) {
      final teacher = 'professor:${session.professor.$2}';
      final choice = _choice(run, WeeklyClassBuff.ask);
      recordCampusContactInteraction(
        run.socialNetwork, teacher, session.dialogue.sceneId, choice.contactDelta,
      );
      run.studentHistory.putIfAbsent(teacher, () => []).add(
            CampusRelationshipEpisode(
              id: session.dialogue.sceneId,
              bond: CampusBond.mentor,
              contact: session.professor,
              title: session.title,
              message: (
                session.dialogue.linesEn.join(' '),
                session.dialogue.linesZh.join(' ')
              ),
              action: (choice.labelEn, choice.labelZh),
              success: (choice.resultTextEn, choice.resultTextZh),
              affinity: choice.contactDelta,
            ),
          );
    }
    final random =
        rng ?? Random(run.seed ^ (run.totalWeekPlayed * 131071) ^ (slot * 4099));
    final roll = random.nextDouble();
    const timetable = 'cross_major_timetable';
    if (buff == WeeklyClassBuff.notes &&
        !run.ownedItemIds.contains(timetable) &&
        roll < .05) {
      CampusShopEngine.grantItem(run, timetable);
    } else if (_exam(run) || roll < .60) {
      final pool = switch (buff) {
        WeeklyClassBuff.notes => const [
            'pocket_mint_tin',
            'butter_croissant',
            'clear_umbrella'
          ],
        WeeklyClassBuff.practice => const [
            'iced_lemon_tea',
            'usbc_adapter',
            'steam_eye_mask'
          ],
        WeeklyClassBuff.ask => const [
            'free_coffee_stamp',
            'pocket_mint_tin',
            'familymart_oden'
          ],
        WeeklyClassBuff.skip => const <String>[],
      };
      if (pool.isNotEmpty) {
        CampusShopEngine.grantItem(run, pool[random.nextInt(pool.length)]);
      }
    }
    return true;
  }
}
