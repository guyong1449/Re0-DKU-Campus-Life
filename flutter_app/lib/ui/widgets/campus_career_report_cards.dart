part of 'campus_career_report.dart';

extension _CareerReportCards on CampusCareerReport {
  Widget _buildStatsCard(
    BuildContext context, {
    required Map<String, int> allTimeSlots,
    required int totalSlots,
    required Map<String, (String, Color)> timePalette,
    required List<MapEntry<String, int>> frequentActions,
    required int totalEvents,
    required int eventTaken,
    required int eventSkipped,
    required List<CampusCareerWeek> miniGameWeeks,
  }) {
    final tr = context.choose;
    final perfectGames =
        miniGameWeeks.where((w) => w.interactionScore == 3).length;

    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (totalSlots > 0) ...[
            SizedBox(
              height: 12,
              child: Row(
                children: [
                  for (final entry
                      in allTimeSlots.entries.where((e) => e.value > 0))
                    Expanded(
                      flex: entry.value,
                      child: ColoredBox(
                        color: timePalette[entry.key]?.$2 ?? careerReportMuted,
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final entry
                    in allTimeSlots.entries.where((e) => e.value > 0))
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 9,
                        height: 9,
                        child: ColoredBox(
                            color: timePalette[entry.key]?.$2 ?? careerReportMuted),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${timePalette[entry.key]?.$1 ?? entry.key} ${entry.value}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr('$totalSlots action slots recorded', '共投入 $totalSlots 格行动时间'),
              style: const TextStyle(color: careerReportMuted, fontSize: 12.5),
            ),
          ],
          if (frequentActions.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: careerReportRule),
            const SizedBox(height: 8),
            Text(
              tr('Most repeated activities', '最常做的安排'),
              style: const TextStyle(
                color: _teal,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            for (final item in frequentActions.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(item.key,
                          style: _actionStyle.copyWith(fontSize: 13.5)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '×${item.value}',
                      style: const TextStyle(
                        color: careerReportMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (totalEvents > 0 || miniGameWeeks.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(height: 1, color: careerReportRule),
            const SizedBox(height: 8),
            if (totalEvents > 0)
              Text(
                tr(
                  '$totalEvents events · Accepted $eventTaken · Declined $eventSkipped',
                  '临时事件 $totalEvents 次 · 接受 $eventTaken 次 · 婉拒 $eventSkipped 次',
                ),
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            if (miniGameWeeks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  tr(
                    '${miniGameWeeks.length} interactions · $perfectGames perfect scores',
                    '互动小游戏 ${miniGameWeeks.length} 次 · 满分 $perfectGames 次',
                  ),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildPeopleCard(
    BuildContext context, {
    required List<MapEntry<String, List<CampusRelationshipEpisode>>> peers,
    required Map<RelationshipCopy, int> allProfessors,
    required List<RelationshipCopy> undatedProfessors,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in peers) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _personLine(
                name: label(p.value.last.contact),
                detail: [
                  tr('${p.value.length} encounters', '${p.value.length} 次往来'),
                  if (campusPeerRelationship(run, p.key) ==
                      PeerRelationship.dating)
                    tr('Dating', '交往中')
                  else if (campusPeerRelationship(run, p.key) ==
                      PeerRelationship.friends)
                    tr('Close friends', '约好继续当朋友'),
                ].join(' · '),
                accent: campusPeerRelationship(run, p.key) ==
                        PeerRelationship.dating
                    ? _romanceRose
                    : _teal,
              ),
            ),
          ],
          for (final prof in allProfessors.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _personLine(
                name: label(prof.key),
                detail: [
                  tr('Faculty', '教授'),
                  '×${prof.value}',
                  if (undatedProfessors.contains(prof.key) &&
                      run.careerWeeks.isEmpty)
                    tr('Archive record', '历史记录'),
                ].join(' · '),
                accent: _studyBlue,
              ),
            ),
        ],
      ),
    );
  }

  Widget _personLine({
    required String name,
    required String detail,
    required Color accent,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, right: 8),
          child: SizedBox(
            width: 6,
            height: 6,
            child: ColoredBox(color: accent),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: _actionStyle.copyWith(fontSize: 14.5)),
              Text(detail, style: const TextStyle(color: careerReportMuted, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArchiveCard(
    BuildContext context, {
    required List<String> completedPaperStages,
    required Map<String, CampusItemArt> keepsakes,
  }) {
    final tr = context.choose;
    String label(CampusCopy copy) => tr(copy.$1, copy.$2);
    return _paperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (run.researchTopic case final topic?) ...[
            Text(
              tr('Research question', '研究课题'),
              style: const TextStyle(
                color: _teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              topic,
              style: careerReportTitleStyle.copyWith(fontSize: 16, color: careerReportInk),
            ),
            if (completedPaperStages.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                completedPaperStages
                    .map((s) => label(campusRouteTasks[s]!.title))
                    .join(' → '),
                style: const TextStyle(
                  color: careerReportMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (keepsakes.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: careerReportRule),
              const SizedBox(height: 10),
            ],
          ],
          if (keepsakes.isNotEmpty) ...[
            Text(
              tr('Keepsakes', '带走的纪念品'),
              style: const TextStyle(
                color: careerReportAmber,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final item in keepsakes.entries)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: careerReportTint,
                      border: Border.all(color: careerReportRule),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      CampusItemIcon(item.value, size: 19),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          item.key,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: careerReportInk,
                          ),
                        ),
                      ),
                    ]),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooterSeal(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: careerReportInk, width: 2)),
        ),
        child: Text(
          context.choose('Duke Kunshan University · AMCS', '昆山杜克大学 · AMCS'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: careerReportMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
