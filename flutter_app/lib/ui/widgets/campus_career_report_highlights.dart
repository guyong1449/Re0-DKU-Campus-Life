import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import 'campus_career_report_entries.dart' show careerReportFunEventPriority;
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';

export 'campus_career_report_entries.dart' show CampusCareerReportEntries;

extension CampusCareerReportHighlights on CampusCareerReportData {
  String _liveContactName(
    BuildContext context,
    String? contactId, {
    required CampusCopy fallback,
  }) {
    if (contactId != null && contactId.trim().isNotEmpty) {
      final resolved =
          run.displayNameFor(contactId, chinese: context.isChinese).trim();
      if (resolved.isNotEmpty) return resolved;
    }
    return context.choose(fallback.$1, fallback.$2);
  }

  (String, String) buildOpeningNarrative(
    BuildContext context, {
    required String focus,
    required CampusRouteSummary summary,
    required List<CampusCareerWeek> weeks,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final selectedGoal = run.goal != 'open';
    final targetName = courseName(context, summary.targetCourse);
    final targetCode = campusCode(catalog, summary.targetCourse)
        .replaceFirst('COMPSCI ', 'CS ');
    final targetScore = run.transcript[summary.targetCourse];
    final storyKinds = campusDistinctLifeStories(run).length;
    final datingPeers = run.studentHistory.entries
        .where((p) =>
            p.value.isNotEmpty &&
            campusPeerRelationship(run, p.key) == PeerRelationship.dating)
        .toList();
    final researchStage = summary.milestones
        .where((m) =>
            m.done &&
            (m.id == 'lab:baseline' ||
                m.id == 'lab:compared' ||
                m.id == 'topic' ||
                campusPaperStages.contains(m.id)))
        .lastOrNull;

    final String quote;
    final body = <String>[];

    switch (focus) {
      case 'gpa':
        quote = selectedGoal
            ? tr(
                'I set out to finish $targetCode and keep my GPA steady.',
                '开局想修完 $targetCode，也想把绩点保持在目标线以上。',
              )
            : tr(
                'Without a preset goal, coursework became the steadying thread of this run.',
                '没提前定死方向，最后还是课业占了大头。',
              );
        if (targetScore != null) {
          body.add(tr(
            '$targetName ($targetCode) finished at $targetScore/100.',
            '$targetName（$targetCode）最终拿到了 $targetScore 分。',
          ));
        }
      case 'research':
        quote = selectedGoal
            ? tr(
                'I came in wanting to try research for myself.',
                '开局想亲手做一项研究。',
              )
            : tr(
                'Without a fixed plan at the start, lab work and experiments gradually took center stage.',
                '没给自己设限，结果实验室和对照实验成了这局的主线。',
              );
        if (run.researchTopic case final topic?) {
          body.add(tr('I chose “$topic” as my topic.', '我选的课题是「$topic」。'));
        }
        if (researchStage != null) {
          body.add(tr(
            'I pushed the work through “${label(researchStage.label)}”.',
            '研究一路推进到了「${label(researchStage.label)}」。',
          ));
        } else if (run.research > 0) {
          body.add(tr(
            'By the end I had built up ${run.research} research points.',
            '到结局时科研累计达到了 ${run.research} 点。',
          ));
        }
      case 'romance':
        final partner = datingPeers.isNotEmpty
            ? _liveContactName(
                context,
                datingPeers.first.key,
                fallback: datingPeers.first.value.last.contact,
              )
            : null;
        quote = selectedGoal
            ? (partner != null
                ? tr(
                    'Between classes and lakeside walks, $partner and I ended up together.',
                    '在课表与湖边散步之间，我和$partner走在了一起。',
                  )
                : tr(
                    'I entered campus hoping to meet someone special.',
                    '开局时想在校园里谈一场恋爱。',
                  ))
            : (partner != null
                ? tr(
                    'I began with no set route, yet meeting $partner became the heart of these years.',
                    '原本只是顺着校历慢慢过日子。和$partner的相遇却成了最难忘的主线。',
                  )
                : tr(
                    'I started without a preset target, and shared moments slowly took over the story.',
                    '最初没有设定目标。一路上珍贵的相处却成了这段时光的中心。',
                  ));
        if (partner == null && run.romanceScore > 0) {
          body.add(tr(
            'Romance finished at ${run.romanceScore} points.',
            '到结局时恋爱值停在了 ${run.romanceScore}。',
          ));
        }
      case 'life':
        quote = selectedGoal
            ? tr(
                'I wanted to see what campus offered outside class and filled the calendar with it.',
                '开局就想看看课表之外的校园。',
              )
            : tr(
                'With no goal locked in at the start, clubs, festivals and outings wrote the brightest chapters.',
                '没按既定轨道走，课外活动倒成了最深的记忆。',
              );
        if (storyKinds > 0) {
          body.add(tr(
            'Across the run I explored $storyKinds distinct kinds of campus activities.',
            '整段历程体验了 $storyKinds 类不同的校园活动。',
          ));
        }
      default:
        quote = selectedGoal
            ? tr(
                'I wanted room for both coursework and campus life, with space left to breathe.',
                '开局想兼顾功课和课外生活，也给自己留一点休息时间。',
              )
            : tr(
                'My campus years took shape one week and one decision at a time.',
                '没提前定方向，日子在一周周的选择里自然展开。',
              );
        final quietWeeks = weeks
            .where((w) => w.actions.isEmpty && w.rest > 0 && w.reply != 'take')
            .length;
        if (quietWeeks > 0) {
          body.add(tr(
            'In $quietWeeks weeks I kept my schedule clear for rest.',
            '其中有 $quietWeeks 周把空闲时间完整留给了休息。',
          ));
        }
    }

    final summers = run.summerPaths.keys.toList()..sort();
    if (summers.isNotEmpty) {
      final summerText = summers.map((year) {
        final s = run.summerPaths[year]!;
        final tag = tr('Year $year summer', year == 1 ? '大一暑假' : '大二暑假');
        final act = switch (s.path) {
          'srs' => s.showcase
              ? tr('SRS research with a poster', '参加暑期科研并展示了海报')
              : tr('SRS research', '参加了暑期科研'),
          'intern' => s.showcase
              ? tr('an internship with a portfolio piece', '去实习并留下了作品集案例')
              : tr('an internship', '去实习了一整个夏天'),
          _ => s.showcase
              ? tr('a personal project', '完成了一个个人小项目')
              : tr('time for my own plans', '把时间留给了休整与自学'),
        };
        return tr('$tag went to $act', '$tag$act');
      }).join(tr('. ', '。'));
      body.add('$summerText${tr(".", "。")}');
    }

    return (quote, body.join(tr(' ', '')));
  }

  List<CareerReportHighlightMoment> buildHighlights(
    BuildContext context, {
    required String focus,
    required CampusRouteSummary summary,
    required List<CampusCareerWeek> weeks,
    required List<CareerReportCourseRecord> weekGradeRecords,
    required List<MapEntry<String, int>> bestGrades,
    required List<CampusCareerWeek> miniGameWeeks,
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final candidates = <CareerReportHighlightMoment>[];
    final seenKeys = <String>{};

    void addMoment(CareerReportHighlightMoment m) {
      if (seenKeys.add(m.dedupKey)) candidates.add(m);
    }

    // 1. Best course mark (dated if recorded in weekly grades).
    if (bestGrades.isNotEmpty) {
      final top = bestGrades.first;
      final dated = weekGradeRecords
          .where((g) => g.courseId == top.key && g.score == top.value)
          .firstOrNull;
      final round = dated?.round;
      addMoment(CareerReportHighlightMoment(
        order: round == null ? 900 : round * 10 + 7,
        timeLabel: round == null ? null : shortTermWeekTag(context, round),
        tag: tr('Top mark', '单科最高'),
        text: tr(
          '${courseName(context, top.key)} reached ${top.value}/100 (${campusGrade(top.value).letter}).',
          '${courseName(context, top.key)}拿到了 ${top.value} 分（${campusGrade(top.value).letter}）',
        ),
        dedupKey: 'grade:${top.key}',
      ));
    }

    // 2. Fun or memorable unexpected event (not limited to characters).
    CampusCareerWeek? funWeek;
    for (final w in weeks) {
      if (w.eventId != null &&
          careerReportFunEventPriority.contains(w.eventId) &&
          w.reply == 'take') {
        funWeek = w;
        break;
      }
    }
    funWeek ??=
        weeks.where((w) => w.eventId != null && w.reply == 'take').firstOrNull;
    if (funWeek != null) {
      final eventName = tr(funWeek.eventEn ?? funWeek.eventId!,
          funWeek.eventZh ?? funWeek.eventId!);
      final punchline = campusPunchlines[funWeek.eventId];
      addMoment(CareerReportHighlightMoment(
        order: funWeek.round * 10 + 3,
        timeLabel: shortTermWeekTag(context, funWeek.round),
        tag: tr('Episode', '趣事'),
        text: punchline != null
            ? tr(
                '“$eventName”, came away with “${label(punchline.keepsake)}”.',
                '遇到「$eventName」并留下了「${label(punchline.keepsake)}」',
              )
            : tr('Took on “$eventName”.', '接下了「$eventName」'),
        dedupKey: 'event:${funWeek.eventId}',
      ));
    }

    // 3. First perfect mini-game score.
    final firstPerfect =
        miniGameWeeks.where((w) => w.interactionScore == 3).firstOrNull;
    final firstPerfectGame = firstPerfect == null
        ? null
        : campusMiniGames[firstPerfect.interactionId];
    if (firstPerfect != null && firstPerfectGame != null) {
      final game = firstPerfectGame;
      addMoment(CareerReportHighlightMoment(
        order: firstPerfect.round * 10 + 5,
        timeLabel: shortTermWeekTag(context, firstPerfect.round),
        tag: tr('Perfect score', '满分互动'),
        text: tr(
          'Scored 3/3 in “${label(game.title)}”.',
          '在「${label(game.title)}」打出了 3/3 满分',
        ),
        dedupKey: 'game:${game.id}',
      ));
    }

    // 4. Route-aligned milestone or memorable activity.
    if (focus == 'gpa') {
      final targetScore = run.transcript[summary.targetCourse];
      if (targetScore != null) {
        final targetRecord = weekGradeRecords
            .where((g) => g.courseId == summary.targetCourse)
            .lastOrNull;
        final round = targetRecord?.round;
        addMoment(CareerReportHighlightMoment(
          order: round == null ? 910 : round * 10 + 6,
          timeLabel: round == null ? null : shortTermWeekTag(context, round),
          tag: tr('Target course', '专业课'),
          text: tr(
            'Completed ${courseName(context, summary.targetCourse)} with $targetScore/100.',
            '修完${courseName(context, summary.targetCourse)}并拿到 $targetScore 分',
          ),
          dedupKey: 'grade:${summary.targetCourse}',
        ));
      }
    } else if (focus == 'research') {
      for (final w in weeks.reversed) {
        final stage = w.actions
            .where((a) =>
                campusPaperStages.contains(a.id) ||
                a.id == 'topicExperiment' ||
                a.id == 'share' ||
                a.id == 'compare')
            .lastOrNull;
        if (stage != null) {
          addMoment(CareerReportHighlightMoment(
            order: w.round * 10 + 4,
            timeLabel: shortTermWeekTag(context, w.round),
            tag: tr('Research', '科研'),
            text: actionTitle(context, stage),
            dedupKey: 'action:${campusRecurringEventKey(stage.id)}',
          ));
          break;
        }
      }
    } else if (focus == 'romance') {
      final datingPeer = peers
          .where((p) =>
              p.value.isNotEmpty &&
              campusPeerRelationship(run, p.key) == PeerRelationship.dating)
          .firstOrNull;
      if (datingPeer != null) {
        final firstMeet =
            datingPeer.value.where((e) => e.id.startsWith('meet:')).firstOrNull;
        final meetRound = firstMeet == null
            ? null
            : int.tryParse(firstMeet.id.split(':').elementAtOrNull(1) ?? '');
        final partnerName = _liveContactName(
          context,
          datingPeer.key,
          fallback: datingPeer.value.last.contact,
        );
        addMoment(CareerReportHighlightMoment(
          order: meetRound == null ? 920 : meetRound * 10 + 6,
          timeLabel:
              meetRound == null ? null : shortTermWeekTag(context, meetRound),
          tag: tr('Turning point', '心动'),
          text: tr(
            'Met $partnerName and later started dating.',
            '与$partnerName相识并最终走到了一起',
          ),
          dedupKey: 'peer:${datingPeer.key}',
        ));
      }
    }

    // Memorable seasonal / off-campus / club activity.
    for (final w in weeks) {
      final notable = w.actions
          .where((a) =>
              _memorableActivityPriority.contains(a.id) ||
              (focus == 'life' &&
                  campusActivityStory(a.id) != null &&
                  campusActivityStory(a.id) != 'relationships'))
          .firstOrNull;
      if (notable != null) {
        final date = campusFestivals(run, round: w.round)
            .where((festival) => festival.$1 == notable.id)
            .firstOrNull
            ?.$2;
        final exactDate =
            date == null ? null : festivalDateLabel(context, date);
        addMoment(CareerReportHighlightMoment(
          order: w.round * 10 + 2,
          timeLabel: exactDate != null
              ? '${shortTermWeekTag(context, w.round)} · $exactDate'
              : shortTermWeekTag(context, w.round),
          tag: tr('Highlight', '经历'),
          text: actionTitle(context, notable),
          dedupKey: 'action:${campusRecurringEventKey(notable.id)}',
        ));
        break;
      }
    }

    // 5. Summer highlight (prefer showcased summer).
    final summerKeys = run.summerPaths.keys.toList()..sort();
    final featuredSummer =
        summerKeys.where((y) => run.summerPaths[y]!.showcase).firstOrNull ??
            summerKeys.firstOrNull;
    if (featuredSummer != null) {
      final s = run.summerPaths[featuredSummer]!;
      final text = switch (s.path) {
        'srs' => s.showcase
            ? tr('Presented summer research on a poster.', '完成暑期科研并展出研究海报')
            : tr('Spent the summer in SRS research.', '在暑期科研项目度过一整个夏天'),
        'intern' => s.showcase
            ? tr('Turned summer internship work into a portfolio case.',
                '把暑期实习做过的项目收进作品集')
            : tr('Completed a summer internship.', '完成了一段暑期实习'),
        _ => s.showcase
            ? tr('Built and finished a personal summer project.',
                '趁暑假独立做完了一个小项目')
            : tr('Kept the summer open for personal plans.', '把暑假留给了自己的节奏与休整'),
      };
      addMoment(CareerReportHighlightMoment(
        order: featuredSummer == 1 ? 89 : 169,
        timeLabel: tr(
          'Summer after Year $featuredSummer',
          featuredSummer == 1 ? '大一暑假' : '大二暑假',
        ),
        tag: tr('Summer', '暑期'),
        text: text,
        dedupKey: 'summer:$featuredSummer',
      ));
    }

    candidates.sort((a, b) => a.order.compareTo(b.order));
    return candidates.take(5).toList();
  }

  (int, CampusWeekAction)? pickCoverAction(
    String focus,
    String metric,
    List<CampusCareerWeek> weeks,
    List<(int, CampusWeekAction)> allActions,
  ) {
    final mainActions = [
      for (final w in weeks)
        if (w.actions.isNotEmpty) (w.round, w.actions.first),
    ];
    final routeScene = focus == 'life'
        ? allActions
            .where((e) =>
                e.$2.metric == 'life' &&
                campusActivityStory(e.$2.id) != null &&
                campusActivityStory(e.$2.id) != 'relationships')
            .lastOrNull
        : null;
    return routeScene ??
        mainActions.where((e) => e.$2.metric == metric).lastOrNull ??
        allActions.where((e) => e.$2.metric == metric).lastOrNull ??
        mainActions.lastOrNull;
  }
}

const _memorableActivityPriority = <String>{
  'wuhanVisit',
  'hangzhouDay',
  'shanghaiDay',
  'nyuChallenge',
  'xjtluCup',
  'algoRelay',
  'mathModel',
  'clubMusical',
  'theatreNight',
  'hackTeam',
  'cultureBooth',
  'micEncore',
  'midAutumn',
  'halloween',
  'friendsgiving',
  'newYearTable',
  'countdown',
  'dragonBoat',
  'gradPhoto',
};
