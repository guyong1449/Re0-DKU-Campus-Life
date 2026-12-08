import 'dart:math';

import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import '../models/campus_relationship.dart';
import 'campus_balance_config.dart';
import 'campus_catalog.dart';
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
  skipWork('classSkippedWorkWeek', 0),
  skipSocial('classSkippedSocialWeek', 0),
  skip('classSkippedWeek', 0);

  const WeeklyClassBuff(this.key, this.uses);
  final String key;
  final int uses;
  String get choiceId => 'weekly_class:$name';
  bool get isSkip => this == skip || this == skipWork || this == skipSocial;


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
            'Study / Research · Gains +${((notesMultiplier - 1) * 100).round()}% · ${remaining(run)} left',
            '学习、科研收益 +${((notesMultiplier - 1) * 100).round()}%（剩 ${remaining(run)} 次）'
          ),
        practice => (
            'Research · Energy −$labEnergyDiscount · Success +${(labRiskBonus * 100).round()}%',
            '科研：精力 −$labEnergyDiscount · 成功率 +${(labRiskBonus * 100).round()} 个百分点'
          ),
        ask => (
            'Study / Research · Success +${(facultyRiskBonus * 100).round()}%',
            '学习、科研成功率 +${(facultyRiskBonus * 100).round()} 个百分点'
          ),
        skipWork => (
            'Skipped class · earned extra cash',
            '已翘课代班 · 赚了笔外快'
          ),
        skipSocial => (
            'Skipped class · built campus connections',
            '已翘课社交 · 攒了波人脉'
          ),
        skip => (
            'Skipped class · saved energy',
            '已翘课补觉 · 保留了精力'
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
              'Drops: Coffee Stamp / Mint Tin / Oden (+${CampusBalanceConfig.weeklyClassAskAffinityGain} Prof affinity)',
              '必掉：咖啡印章 / 薄荷糖 / 关东煮（教授好感 +${CampusBalanceConfig.weeklyClassAskAffinityGain}）'
            )
          : (
              '60% drop: Coffee Stamp / Mint Tin / Oden (+${CampusBalanceConfig.weeklyClassAskAffinityGain} Prof affinity)',
              '60% 掉落：咖啡印章 / 薄荷糖 / 关东煮（教授好感 +${CampusBalanceConfig.weeklyClassAskAffinityGain}）'
            ),
      WeeklyClassBuff.skipWork => (
          '+¥${CampusBalanceConfig.weeklyClassSkipWorkMoneyGain} · −${CampusBalanceConfig.weeklyClassSkipAcademicPenalty.abs()} Academic',
          '赚取 ¥${CampusBalanceConfig.weeklyClassSkipWorkMoneyGain} · 学业 −${CampusBalanceConfig.weeklyClassSkipAcademicPenalty.abs()}'
        ),
      WeeklyClassBuff.skipSocial => (
          '+${CampusBalanceConfig.weeklyClassSkipSocialGain} Social · +${CampusBalanceConfig.weeklyClassSkipSocialAffinityGain} Affinity · −${CampusBalanceConfig.weeklyClassSkipAcademicPenalty.abs()} Academic',
          '人际 +${CampusBalanceConfig.weeklyClassSkipSocialGain} · 好感 +${CampusBalanceConfig.weeklyClassSkipSocialAffinityGain} · 学业 −${CampusBalanceConfig.weeklyClassSkipAcademicPenalty.abs()}'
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
    final slotTag = majors.length > 1 ? ' (${slot + 1}/${majors.length})' : '';
    final title = (
      'Week $week · $code$slotTag',
      'Week $week · $code$slotTag'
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
    final isQuant = prefix == 'MATH' ||
        prefix == 'STAT' ||
        prefix == 'STATS' ||
        prefix == 'ECON' ||
        prefix == 'FIN';
    final copy = switch (week) {
      1 => isQuant
          ? (
              'After walking through the syllabus and grading breakdown, the professor runs through a quick warm-up problem on the board.',
              '过完 syllabus 和评分占比，教授顺手在白板上带大家热身了一道例题'
            )
          : (venue == WeeklyClassVenue.computer || venue == WeeklyClassVenue.lab)
              ? (
                  'After going over the syllabus and grading breakdown, everyone pairs up for labs and group work.',
                  '过完 syllabus 和评分占比，大家顺手把 lab 和小组分工先敲定了'
                )
              : (
                  'After going over the syllabus and reading list, everyone splits into discussion groups.',
                  '过完 syllabus 和阅读清单，大家顺手分好了讨论小组'
                ),
      2 => (
          'The professor walks through the first core idea on the board, one example at a time.',
          '教授从一道具体例子讲起，把这门课最核心的思路在白板上串了一遍'
        ),
      3 => (
          'Everyone splits up to work through the first practice case, then compares solutions.',
          '大家分组上手做第一道案例，做完把各自的解法拉出来对了一遍'
        ),
      4 => (
          'The midterm quiz covers the first three weeks—right after handing it in, everyone compares notes.',
          '期中随堂测验考了前三周的内容，交完卷大家立刻凑一起对思路'
        ),
      5 => (
          'Midway through the project, the professor checks in with each group and points out the main bottleneck.',
          '项目进到中段，教授挨组看进度，一针见血点出了每组最卡的地方'
        ),
      6 => (
          'We do a quick run-through in class and jot down the tricky parts to bring to Office Hours.',
          '先在课上预演了一遍，没讲顺的地方记下来，回头去 Office Hours 找老师问'
        ),
      _ => (
          'Final class of the session—everyone takes turns presenting or turning in the last assessment.',
          '结课前最后一节，大家轮流上台做 presentation 或交上最后一份测验'
        ),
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
        linesEn: [copy.$1],
        linesZh: [copy.$2],
        choices: [
          _choice(run, WeeklyClassBuff.notes),
          _choice(run, WeeklyClassBuff.practice),
          _choice(run, WeeklyClassBuff.ask),
          _choice(run, WeeklyClassBuff.skipWork),
          _choice(run, WeeklyClassBuff.skipSocial),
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

  static int energyCost(CampusRun run, WeeklyClassBuff buff) => switch (buff) {
        WeeklyClassBuff.skip => 0,
        WeeklyClassBuff.skipWork => CampusRoguelikeEngine.discountedEnergyCost(
              run,
              CampusBalanceConfig.weeklyClassSkipWorkEnergyCost,
            ).clamp(0, run.energy),
        WeeklyClassBuff.skipSocial => CampusRoguelikeEngine.discountedEnergyCost(
              run,
              CampusBalanceConfig.weeklyClassSkipSocialEnergyCost,
            ).clamp(0, run.energy),
        _ => CampusRoguelikeEngine.discountedEnergyCost(
              run,
              run.energy < CampusBalanceConfig.weeklyClassLowEnergyThreshold
                  ? (buff == WeeklyClassBuff.ask
                      ? CampusBalanceConfig.weeklyClassAskLowEnergyCost
                      : CampusBalanceConfig.weeklyClassLowEnergyCost)
                  : (buff == WeeklyClassBuff.ask
                      ? CampusBalanceConfig.weeklyClassAskEnergyCost
                      : CampusBalanceConfig.weeklyClassEnergyCost),
            ).clamp(0, run.energy),
      };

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
      WeeklyClassBuff.skipWork => {
          'academic': CampusBalanceConfig.weeklyClassSkipAcademicPenalty,
        },
      WeeklyClassBuff.skipSocial => {
          'academic': CampusBalanceConfig.weeklyClassSkipAcademicPenalty,
          'social': CampusBalanceConfig.weeklyClassSkipSocialGain,
        },
      WeeklyClassBuff.skip => {
          'academic': CampusBalanceConfig.weeklyClassSkipAcademicPenalty,
        },
    };
  }

  static DialogueChoice _choice(CampusRun run, WeeklyClassBuff buff) {
    final copy = switch (buff) {
      WeeklyClassBuff.notes => (
          'Take notes in class',
          '听课记笔记',
          'Wrapped up this week’s class with a full page of clean notes',
          '顺利上完本周主课，记了满满一页笔记'
        ),
      WeeklyClassBuff.practice => (
          'Follow along with the exercise',
          '边听边实操',
          'Worked through the in-class example step by step',
          '跟着把课上的例子从头到尾跑了一遍'
        ),
      WeeklyClassBuff.ask => (
          'Ask the professor a question',
          '课后提问',
          'The professor stayed a few minutes after class and cleared up your question',
          '课后多留了几分钟，教授把卡住的地方讲透了'
        ),
      WeeklyClassBuff.skipWork => (
          'Skip class · cover a paid shift',
          '翘课代班赚外快',
          'You skipped class to cover a last-minute shift on campus—extra cash in hand, though you’ll need someone’s slides later.',
          '翘掉这节课去顶了个临时兼职，顺手赚了笔外快，只是笔记得回头找同学借'
        ),
      WeeklyClassBuff.skipSocial => (
          'Skip class · grab coffee & network',
          '翘课约人攒人脉',
          'You skipped class to grab coffee in AB with friends and club contacts—great connections, though you’ll have to catch up on the lecture.',
          '翘掉这节课去 AB 咖啡角和社团、跨专业的朋友聊了一上午，攒下不少人脉，课上内容回头再补'
        ),
      WeeklyClassBuff.skip => (
          'Skip class · rest & save energy',
          '翘课回寝补觉',
          'Skipped class to catch up on sleep back in the dorm and save energy for later',
          '翘掉这节课回寝室补了一觉，把精力留给后面的安排'
        ),
    };
    return DialogueChoice(
        choiceId: buff.choiceId,
        labelEn: copy.$1,
        labelZh: copy.$2,
        resultTextEn: copy.$3,
        resultTextZh: copy.$4,
        statDeltas: _gains(run, buff),
        moneyDelta: buff == WeeklyClassBuff.skipWork
            ? CampusBalanceConfig.weeklyClassSkipWorkMoneyGain
            : 0,
        contactDelta: switch (buff) {
          WeeklyClassBuff.ask => CampusBalanceConfig.weeklyClassAskAffinityGain,
          WeeklyClassBuff.skipSocial =>
            CampusBalanceConfig.weeklyClassSkipSocialAffinityGain,
          _ => 0,
        },
        requiredContactId: buff == WeeklyClassBuff.skipSocial
            ? 'mentor_club'
            : null,
        fixedEffects: true);
  }

  static bool settle(CampusRun run, WeeklyClassBuff buff, {Random? rng}) {
    if (!needsClass(run)) return false;
    final slot = completedCount(run);
    final session = buildSession(run);
    final counters = run.roguelikeCounters;
    if (buff.isSkip) {
      final cost = energyCost(run, buff);
      run.energy -= cost;
      run.academic = max(
          0, run.academic + CampusBalanceConfig.weeklyClassSkipAcademicPenalty);
      if (buff == WeeklyClassBuff.skipWork) {
        CampusRoguelikeEngine.applyMoneyDelta(
          run,
          CampusBalanceConfig.weeklyClassSkipWorkMoneyGain,
        );
      } else if (buff == WeeklyClassBuff.skipSocial) {
        run.social += CampusBalanceConfig.weeklyClassSkipSocialGain;
        final choice = _choice(run, WeeklyClassBuff.skipSocial);
        recordCampusContactInteraction(
          run.socialNetwork,
          'mentor_club',
          session.dialogue.sceneId,
          choice.contactDelta,
        );
        run.studentHistory.putIfAbsent('mentor_club', () => []).add(
              CampusRelationshipEpisode(
                id: '${session.dialogue.sceneId}:skipSocial',
                bond: CampusBond.club,
                contact: run.classmateName('mentor_club'),
                title: session.title,
                message: (
                  'Skipped ${courseCode(session.courseId)} for coffee & networking in AB.',
                  '翘掉 ${courseCode(session.courseId)} 去 AB 咖啡角约人攒人脉。',
                ),
                action: (choice.labelEn, choice.labelZh),
                success: (choice.resultTextEn, choice.resultTextZh),
                affinity: choice.contactDelta,
              ),
            );
      }
      counters
        ..[doneKey] = run.totalWeekPlayed
        ..[doneCountKey] = slot + 1
        ..['lastActionEnergyCost'] = cost;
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
        WeeklyClassBuff.skip ||
        WeeklyClassBuff.skipWork ||
        WeeklyClassBuff.skipSocial =>
          const <String>[],
      };
      if (pool.isNotEmpty) {
        CampusShopEngine.grantItem(run, pool[random.nextInt(pool.length)]);
      }
    }
    return true;
  }
}
