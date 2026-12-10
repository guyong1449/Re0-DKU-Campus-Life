import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_gameplay.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import '../theme.dart' show CampusTag, CampusTagStyle, campusAvatarPastels;
import 'campus_career_report_colors.dart';
import 'campus_career_report_labels.dart';
import 'campus_career_report_models.dart';
import 'campus_career_report_style.dart';
import 'campus_career_report_timeline_rows.dart' show CampusCareerReportTimelineRows;
import 'campus_event_contact.dart';
import 'campus_event_scene.dart';
import 'campus_stat_value.dart';

export 'campus_career_report_overview.dart' show CampusCareerReportOverview;

const _peopleForest = careerReportForest;
const _peopleCrimson = careerReportCrimson;

class _CuratedPersonEntry {
  const _CuratedPersonEntry({
    required this.id,
    required this.name,
    required this.affinity,
    required this.level,
    required this.encounters,
    required this.isRoommate,
    required this.isDating,
    required this.isCrush,
    required this.isCloseFriend,
  });

  final String id;
  final String name;
  final int affinity;
  final int level;
  final int encounters;
  final bool isRoommate;
  final bool isDating;
  final bool isCrush;
  final bool isCloseFriend;
}

extension CampusCareerReportSections on CampusCareerReportData {
  Widget buildCuratedPeopleCard(
    BuildContext context, {
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
    required Map<RelationshipCopy, int> allProfessors,
    required List<RelationshipCopy> undatedProfessors,
  }) {
    final peerMap = <String, List<CampusRelationshipEpisode>>{
      for (final entry in peers) entry.key: entry.value,
    };

    bool isClassmateId(String id) =>
        !id.startsWith('professor:') &&
        (campusRecurringContacts.containsKey(id) ||
            (campusPeers.containsKey(id) &&
                !CampusClassmateRoster.legacyPeerToCore.containsKey(id)) ||
            id == 'crush' ||
            id.startsWith('crush_') ||
            run.crushIds.contains(id));

    final candidateIds = <String>{
      for (final id in peerMap.keys)
        if (isClassmateId(id)) id,
      for (final entry in run.socialNetwork.entries)
        if (isClassmateId(entry.key) &&
            (entry.value.familiarityPoints > 0 || entry.value.level > 0))
          entry.key,
      for (final id in run.romancePartnerIds)
        if (isClassmateId(id)) id,
    };

    int levelForScore(int score) {
      var lv = 0;
      const thresholds = CampusNetworkBalance.levelThresholds;
      for (var i = 1; i < thresholds.length; i++) {
        if (score >= thresholds[i]) lv = i;
      }
      return lv;
    }

    String resolveName(String id) {
      final custom = run.contactNames[id];
      if (custom != null && custom.trim().isNotEmpty) return custom.trim();
      final history = peerMap[id];
      if (campusPeers.containsKey(id) ||
          campusRecurringContacts.containsKey(id) ||
          id == 'crush' ||
          id.startsWith('crush_')) {
        return campusContactDisplayName(
          run.classmateName(id),
          context.isChinese,
        );
      }
      if (history != null && history.isNotEmpty) {
        return campusContactDisplayName(
          history.last.contact,
          context.isChinese,
        );
      }
      return campusContactDisplayName(run.classmateName(id), context.isChinese);
    }

    final entries = <_CuratedPersonEntry>[];
    for (final id in candidateIds) {
      final history = peerMap[id] ?? const [];
      final histAffinity = history.fold<int>(0, (s, e) => s + e.affinity);
      final node = run.socialNetwork[id];
      final nodePoints = node?.familiarityPoints ?? 0;
      final affinity = math.max(histAffinity, nodePoints);
      final computedLevel = levelForScore(affinity);
      final level = math.max(node?.level ?? 0, computedLevel);
      final rel = campusPeerRelationship(run, id);
      final isDating =
          rel == PeerRelationship.dating || run.romancePartnerIds.contains(id);
      final isCrush = isDating || run.crushIds.contains(id);
      final isRoommate = id == 'roommate';
      final isCloseFriend = !isCrush &&
          (rel == PeerRelationship.friends || level >= 3 || affinity >= 30);

      entries.add(_CuratedPersonEntry(
        id: id,
        name: resolveName(id),
        affinity: affinity,
        level: level,
        encounters: history.length,
        isRoommate: isRoommate,
        isDating: isDating,
        isCrush: isCrush,
        isCloseFriend: isCloseFriend,
      ));
    }

    entries.sort((a, b) {
      final byAffinity = b.affinity.compareTo(a.affinity);
      if (byAffinity != 0) return byAffinity;
      final aPriority = (a.isDating ? 3 : 0) +
          (a.isCrush ? 2 : 0) +
          (a.isRoommate ? 1 : 0);
      final bPriority = (b.isDating ? 3 : 0) +
          (b.isCrush ? 2 : 0) +
          (b.isRoommate ? 1 : 0);
      if (bPriority != aPriority) return bPriority.compareTo(aPriority);
      return b.encounters.compareTo(a.encounters);
    });

    final summaryText = context.isChinese
        ? '交集 ${entries.length} 位同学 | ${allProfessors.length} 位教授'
        : '${entries.length} ${entries.length == 1 ? 'classmate' : 'classmates'} | '
            '${allProfessors.length} ${allProfessors.length == 1 ? 'professor' : 'professors'}';

    final featured = entries.where((e) => e.level >= 3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          summaryText,
          style: careerReportBodyStyle.copyWith(
            color: careerReportMuted,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        if (featured.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final (idx, person) in featured.indexed) ...[
            if (idx > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: careerReportRule,
                ),
              ),
            _curatedPersonRow(context, person, idx),
          ],
        ],
      ],
    );
  }

  Widget _curatedPersonRow(
    BuildContext context,
    _CuratedPersonEntry person,
    int index,
  ) {
    final tr = context.choose;
    const thresholds = CampusNetworkBalance.levelThresholds;
    final maxLevel = thresholds.length - 1;
    final clampedLevel = person.level.clamp(0, maxLevel);
    final isMax = clampedLevel >= maxLevel;

    final isWarmHighlight =
        person.isDating || person.isCrush || person.level >= 3 || person.affinity >= 30;
    final accent = isWarmHighlight ? _peopleCrimson : _peopleForest;

    final String? roleLabel = person.isDating
        ? tr('Dating', '交往中')
        : person.isCrush
            ? tr('Crush', '心动')
            : person.isRoommate
                ? tr('Roommate', '室友')
                : person.isCloseFriend
                    ? tr('Close friend', '挚友')
                    : person.level >= 2
                        ? tr('Friend', '好友')
                        : null;

    final avatarBg = Color.lerp(
      careerReportPaper,
      campusAvatarPastels[
          (person.id.hashCode.abs() + index) % campusAvatarPastels.length],
      0.42,
    )!;
    final styleKey = CampusMilestoneCopyCatalog.roleForNode(person.id) == 'crush' ||
            campusRecurringContacts.containsKey(person.id)
        ? 'contact-${person.id}'
        : 'peer:${person.id}';
    final npcStyle = campusPersonStyle(
      run,
      styleKey,
      roommateIsWoman: appearance.look.isWoman,
    );

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: avatarBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: accent.withValues(alpha: 0.18),
              width: 0.65,
            ),
          ),
          alignment: Alignment.center,
          child: CampusContactAvatar(
            person.isCrush ? CampusBond.romance : CampusBond.friendship,
            size: 31,
            npc: npcStyle,
            character: campusPeerCharacter(person.id),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: careerReportTitleStyle.copyWith(
                    color: careerReportInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              if (roleLabel != null) ...[
                const SizedBox(width: 7),
                Text(
                  roleLabel,
                  style: careerReportLabelStyle.copyWith(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
              const Spacer(),
              Text(
                isMax ? 'Lv.$clampedLevel MAX' : 'Lv.$clampedLevel',
                style: careerReportLabelStyle.copyWith(
                  color: careerReportMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildRoguelikeEventFallback(
    BuildContext context, {
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final entries = <CareerReportTimelineEntry>[];
    for (final entry in run.ifProgress.entries) {
      if (entry.value.stage <= 0) continue;
      final ending = roguelikeEndingCatalog['if_${entry.key}'] ??
          roguelikeEndingCatalog[entry.key];
      final title = ending == null
          ? entry.key
          : tr(ending.titleEn, ending.titleZh);
      entries.add(CareerReportTimelineEntry(
        kind: CareerReportEntryKind.event,
        title: title,
        subtitle: entry.value.declinedStage3
            ? tr('Reached stage ${entry.value.stage}/3 (declined)',
                '推进至阶段 ${entry.value.stage}/3（已婉拒）')
            : tr('IF route stage ${entry.value.stage}/3',
                '隐藏支线推进至 ${entry.value.stage}/3'),
        badge: 'IF ${entry.value.stage}/3',
        accent: charSecondary,
        icon: Icons.auto_awesome_rounded,
        highlight: entry.value.stage >= 3 && !entry.value.declinedStage3,
      ));
    }
    int peerAffinity(MapEntry<String, List<CampusRelationshipEpisode>> peer) {
      final hist = peer.value.fold<int>(0, (s, e) => s + e.affinity);
      final node = run.socialNetwork[peer.key]?.familiarityPoints ?? 0;
      return math.max(hist, node);
    }

    final rankedPeers = peers.toList()
      ..sort((a, b) {
        final byAffinity = peerAffinity(b).compareTo(peerAffinity(a));
        if (byAffinity != 0) return byAffinity;
        return b.value.length.compareTo(a.value.length);
      });
    for (final peer in rankedPeers.take(4)) {
      final latest = peer.value.last;
      entries.add(CareerReportTimelineEntry(
        kind: CareerReportEntryKind.peerMeet,
        title: '${label(latest.contact)} · ${label(latest.title)}',
        subtitle: label(latest.action),
        badge: tr('${peer.value.length} encounters', '${peer.value.length} 次交集'),
        accent: charPrimary,
        icon: Icons.people_outline_rounded,
      ));
    }
    if (entries.isEmpty) {
      return emptyNotice(tr(
        'Completed ${run.totalWeekPlayed} weeks at DKU.',
        '在 DKU 度过了完整的 ${run.totalWeekPlayed} 周校园历程。',
      ));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: buildTimelineRow(context, entry),
          ),
      ],
    );
  }

  Widget buildHighlightRow(CareerReportHighlightMoment item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, right: 10),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: SizedBox.square(
                dimension: 5.5,
                child: ColoredBox(
                  color: careerReportForest.withValues(alpha: 0.72),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.tag,
                      style: careerReportLabelStyle.copyWith(
                        color: careerReportForestDeep,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (item.timeLabel != null)
                      Text(
                        item.timeLabel!,
                        style: careerReportLabelStyle.copyWith(
                          color: careerReportMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.text,
                  style: careerReportBodyStyle.copyWith(
                    fontSize: 13.8,
                    height: 1.62,
                    color: careerReportInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAcademicCard(
    BuildContext context, {
    required CampusRouteSummary summary,
    required int earnedCredits,
    required int passedCount,
    required int transcriptCount,
    required List<MapEntry<String, int>> bestGrades,
    required bool currentRun,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    final eapPassed = run.transcript.entries
        .where((e) => e.key.startsWith('EAP') && e.value >= 60)
        .length;
    final corePassed = run.transcript.entries
        .where((e) => e.key.startsWith('CCORE') && e.value >= 60)
        .length;
    final targetScore = run.transcript[summary.targetCourse];

    return paperCard(
      child: Column(
        key: const ValueKey('campus-report-academic-record'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              statTile(
                currentRun
                    ? CampusRoguelikeEngine.gpaForAcademic(run.academic)
                        .toStringAsFixed(2)
                    : summary.gpa?.toStringAsFixed(2) ?? '—',
                currentRun ? tr('Estimated GPA', '折算 GPA') : 'GPA',
                accent: careerReportInk,
              ),
              statTile(
                '$earnedCredits',
                tr('Credits', '已修学分'),
                accent: careerReportTeal,
              ),
              statTile(
                '$passedCount',
                currentRun
                    ? tr('Courses completed', '已修完课程')
                    : transcriptCount > passedCount
                        ? tr('Passed / $transcriptCount',
                            '通过 / 共 $transcriptCount 门')
                        : tr('Courses passed', '通过课程'),
                accent: careerReportStudyBlue,
              ),
            ],
          ),
          if (bestGrades.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: careerReportRule),
            const SizedBox(height: 10),
            Text(
              tr('Highest course mark', '单科最高成绩'),
              style: careerReportLabelStyle.copyWith(
                color: careerReportAmber,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bestCoursesLine(context, bestGrades),
              style: careerReportTitleStyle.copyWith(
                  fontSize: 16, color: careerReportInk),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  bestGrades
                      .take(2)
                      .map((e) => campusCode(catalog, e.key))
                      .join(' / '),
                  style:
                      const TextStyle(color: careerReportMuted, fontSize: 13),
                ),
                gradePill(context, bestGrades.first.value, highlighted: true),
              ],
            ),
          ],
          if (run.goal == 'gpa' && targetScore != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: careerReportRule),
            const SizedBox(height: 8),
            Text(
              tr('Target course', '目标专业课'),
              style: careerReportLabelStyle.copyWith(
                color: careerReportTeal,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              courseName(context, summary.targetCourse),
              style: careerReportTitleStyle.copyWith(
                  fontSize: 15, color: careerReportInk),
            ),
            const SizedBox(height: 3),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${campusCode(catalog, summary.targetCourse)} · ${reportCourseCredits(summary.targetCourse)} ${tr("credits", "学分")}',
                  style:
                      const TextStyle(color: careerReportMuted, fontSize: 13),
                ),
                gradePill(context, targetScore),
              ],
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: careerReportRule),
          const SizedBox(height: 8),
          Text(
            tr(
              'EAP $eapPassed/4 · Common Core $corePassed/3 · PE ${run.pe}/8',
              'EAP $eapPassed/4 · 通识课 $corePassed/3 · 体育章 ${run.pe}/8',
            ),
            style: careerReportLabelStyle.copyWith(
              color: careerReportMuted,
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (summary.bonus.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final extra in summary.bonus)
                  CampusTag(
                    style: CampusTagStyle.fromColors(
                      ink: careerReportAmber,
                      mist: careerReportTint,
                      fillAlpha: 1.0,
                      outlineAlpha: 120 / 255,
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    radius: 8,
                    child: Text(
                      label(extra),
                      style: careerReportLabelStyle.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: careerReportAmber,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget buildScoreStrip(BuildContext context) {
    final tr = context.choose;
    final labelStyle = careerReportLabelStyle.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: careerReportInk,
    );
    final items = <(Color, Widget)> [
      (
        careerReportStudyBlue,
        CampusScopeBadge(
          scope: CampusScopeMark.study,
          style: labelStyle,
          iconSize: 13.5,
          iconColor: careerReportStudyBlue,
          suffix: '  ${run.study}',
        ),
      ),
      (
        careerReportTeal,
        CampusScopeBadge(
          scope: CampusScopeMark.research,
          style: labelStyle,
          iconSize: 13.5,
          iconColor: careerReportTeal,
          suffix: '  ${run.research}',
        ),
      ),
      (
        careerReportLifeTerra,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CampusActionMark.life.icon,
              size: 13.5,
              color: careerReportLifeTerra,
            ),
            const SizedBox(width: 3),
            Text('${tr('Campus life', '校园活动')}  ${run.life}', style: labelStyle),
          ],
        ),
      ),
      (
        careerReportRomanceRose,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CampusStatMark.affinity.icon,
              size: 13.5,
              color: careerReportRomanceRose,
            ),
            const SizedBox(width: 3),
            Text('${tr('Romance', '恋爱')}  ${run.romanceScore}', style: labelStyle),
          ],
        ),
      ),
    ];
    return paperCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: cardTint,
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          for (final (color, content) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                content,
              ],
            ),
        ],
      ),
    );
  }
}
