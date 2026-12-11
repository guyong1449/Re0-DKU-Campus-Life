import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_expression.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/models/campus_appearance.dart';

import '../domain/models/campus_run.dart';
import 'game_controller.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_ending_export.dart';
import 'widgets/campus_relationship_panel.dart';
import 'widgets/campus_item_icon.dart';

import 'campus_page_contract.dart';

import 'campus_keepsake_copy.dart';

String _campusMark(int score) => '${campusGrade(score).letter} · $score/100';

String _say(BuildContext context, CampusCopy copy) =>
    context.choose(copy.$1, copy.$2);

const _mint = Color(0xffe2edda);
const _peach = Color(0xfff6e1d5);
const _butter = Color(0xfff7ebca);
const _lilac = Color(0xffebe4f3);
const _mist = Color(0xffe4edf4);

const _metrics = {
  'romance': (('Romance', '恋爱'), Icons.favorite_outline, Color(0xff92445b)),
  'research': (('Research', '科研'), Icons.science_outlined, sky),
  'life': (('Life', '生活'), Icons.celebration_outlined, Color(0xff79527b)),
  'academic': (('Study', '学业'), Icons.school_outlined, seafoam),
  'energy': (('Energy', '精力'), Icons.bolt_rounded, energyAccent),
  'sanity': (('Sanity', '理智'), Icons.psychology_outlined, Color(0xff5d4b80)),
};
const _metricColors = {
  'romance': _peach,
  'research': _mist,
  'life': _peach,
  'academic': _mint,
  'energy': _butter,
  'sanity': _lilac,
};

class _CampusVitals extends StatelessWidget {
  const _CampusVitals(this.run);

  final CampusRun run;

  @override
  Widget build(BuildContext context) {
    final values = run.metrics;
    final visible = run.visibleMetrics;
    if (visible.isEmpty) return const SizedBox.shrink();
    final entries =
        _metrics.entries.where((entry) => visible.contains(entry.key));
    return Padding(
        padding: const EdgeInsets.fromLTRB(12, 3, 12, 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, entry) in entries.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
                child: Semantics(
                    container: true,
                    child: Container(
                        key: ValueKey('vital:${entry.key}'),
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 2),
                        decoration: BoxDecoration(
                            color: _metricColors[entry.key]!,
                            borderRadius: BorderRadius.circular(9)),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(entry.value.$2,
                                        size: 13, color: entry.value.$3),
                                    const SizedBox(width: 3),
                                    Text(_say(context, entry.value.$1),
                                        style: TextStyle(
                                            color: entry.value.$3,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11))
                                  ])),
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('${values[entry.key]!}',
                                  style: const TextStyle(
                                      color: gameInk,
                                      fontSize: 22,
                                      height: 1.2,
                                      fontWeight: FontWeight.w800)))
                        ])))),
          ]
        ]));
  }
}

const _goals = {
  'open': ('No starting goal', '不设目标'),
  'balanced': ('Balanced campus', '平和校园'),
  'gpa': ('Chase GPA', '冲 GPA'),
  'research': ('Chase research', '冲科研'),
  'romance': ('Fall in love', '谈一场恋爱'),
  'life': ('Free-spirited life', '随性生活'),
};

String _when(BuildContext context, CampusRun run) {
  if (run.demo) return context.choose('CS-306', 'CS-306');
  const cnYears = ['大一', '大二', '大三', '大四'];
  final yearIndex = run.year - 1;
  final cnYear = yearIndex >= 0 && yearIndex < cnYears.length
      ? cnYears[yearIndex]
      : '第 ${run.year} 学年';
  return context.choose(
    'Year ${run.year} · ${run.session % 4 < 2 ? 'Fall' : 'Spring'} · S${run.session % 4 + 1}',
    '$cnYear${run.session % 4 < 2 ? '上' : '下'} · S${run.session % 4 + 1}',
  );
}

class CampusStatus extends StatelessWidget {
  const CampusStatus(
      {super.key,
      required this.controller,
      this.run,
      this.inline = false});
  final GameController controller;
  final CampusRun? run;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final state = run ?? controller.save?.campus;
    if (state == null) {
      return Center(
          child: Text(context.choose(
              'Start a campus run to see your records.', '开始校园生涯后查看记录')));
    }
    final keepsakes = [
      for (final id in state.memories)
        if (campusKeepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];
    if (state.phase == CampusPhase.finale && !state.demo) {
      final activeRoguelike = state.enrolledCourseIds.isNotEmpty
          ? evaluateRoguelikeEnding(state)
          : null;
      final endingTitle = activeRoguelike != null
          ? context.choose(activeRoguelike.titleEn, activeRoguelike.titleZh)
          : _say(context, campusEnding(controller.catalog, state).titleFor(state));
      final report = CampusEndingExportView(
          title: endingTitle,
          builder: (cardEnd) => CampusCareerReport(
                  run: state,
                  catalog: controller.catalog,
                  cardEndKey: cardEnd,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  keepsakes: [
                    for (final keepsake in keepsakes) keepsake.label
                  ],
                  keepsakeIcons: {
                    for (final keepsake in keepsakes)
                      keepsake.label: keepsake.item,
                  }));
      return inline
          ? report
          : ListView(padding: semesterPadding, children: [report]);
    }
    final transcript = state.transcript;
    final summary = campusRouteSummary(controller.catalog, state);
    final finalMilestones =
        summary.milestones.where((item) => item.id != 'balance');
    final ending = state.phase == CampusPhase.finale
        ? campusEnding(controller.catalog, state)
        : null;
    final gpa = summary.gpa;
    final progress = [
      if (!inline) _CampusVitals(state),
      if (!inline) ...[
        const SizedBox(height: 10),
        CampusRelationshipPanel(
            run: state, controller: controller),
        const SizedBox(height: 10),
      ],
      Panel(
          color: panelLift,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          state.studentName.isEmpty
                              ? _when(context, state)
                              : state.studentName,
                          style: sectionStyle(context)),
                      if (state.studentName.isNotEmpty)
                        Text(_when(context, state)),
                      const SizedBox(height: 6),
                      Text(_say(context, _goals[state.goal] ?? _goals['open']!),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('GPA ${gpa == null ? '—' : gpa.toStringAsFixed(2)}'),
                    ]),
              ),
              const SizedBox(width: 8),
              CampusPortrait(
                  size: 68,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  expression: ending == null
                      ? CampusExpression.neutral
                      : campusFinaleExpression(
                          reached: ending != CampusEnding.open)),
            ],
          )),
      if (ending != null) ...[
        const SizedBox(height: 10),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_say(context, ending.titleFor(state)),
                  style: sectionStyle(context)),
              if (finalMilestones.isNotEmpty) ...[
                const SizedBox(height: 9),
                Text(
                  summary.reached
                      ? context.choose('Starting goal reached', '开局目标已达成')
                      : context.choose('Starting goal progress', '开局目标完成进度'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
              ],
              for (final item in finalMilestones)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: item.done
                            ? Semantics(
                                label: context.choose('Completed', '已达成'),
                                child: CampusItemIcon(
                                    CampusItemArt.milestone(item.id),
                                    size: 20))
                            : Semantics(
                                label: context.choose('Incomplete', '未达成'),
                                child: const Icon(
                                    Icons.radio_button_unchecked_rounded,
                                    size: 20,
                                    color: softInk)),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_say(context, item.label),
                                style: campusHeading.copyWith(fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(_say(context, item.detail),
                                style: const TextStyle(color: softInk)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (summary.bonus.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final extra in summary.bonus)
                      Chip(
                        avatar: const Icon(Icons.star_rounded, size: 16),
                        label: Text(_say(context, extra)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
      const SizedBox(height: 10),
      ExpansionTile(
        title: Text(context.choose('Campus routes & endings', '校园路线与结局')),
        children: [
          ListTile(
              title: Text(context.choose(
                  'Each week, balance classes, research, campus life, and rest to keep your energy steady. Focus on what matters most to unlock a dedicated route, or keep a healthy balance for ${CampusEnding.balanced.titleFor(state).$1}.',
                  '每周在课业、科研、社交与休息间安排好节奏，保持精力在线。专注投入某个方向会走向对应专线，均衡发展则会迎来“${CampusEnding.balanced.titleFor(state).$2}”。'))),
          for (final result
              in CampusEnding.values.where((item) => item != CampusEnding.open))
            ListTile(
                title: Text(_say(context, result.titleFor(state))),
                subtitle: Text(_say(context, result.detail))),
        ],
      ),
      Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.choose('Milestones', '阶段进度'),
            style: sectionStyle(context)),
        const SizedBox(height: 7),
        Wrap(spacing: 14, runSpacing: 6, children: [
          for (final (item, label) in [
            (
              CampusItemArt.books,
              'EAP ${transcript.entries.where((entry) => entry.key.startsWith('EAP') && entry.value >= 60).length}/4'
            ),
            (
              CampusItemArt.degree,
              'Common Core ${transcript.entries.where((entry) => entry.key.startsWith('CCORE') && entry.value >= 60).length}/3'
            ),
            (CampusItemArt.medal, 'PE ${state.pe}/8'),
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [
              CampusItemIcon(item, size: 21),
              const SizedBox(width: 5),
              Text(label),
            ]),
        ]),
      ])),
      if (keepsakes.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Panel(
                child: Wrap(spacing: 7, runSpacing: 4, children: [
              for (final keepsake in keepsakes)
                Chip(
                  avatar: CampusItemIcon(keepsake.item),
                  label: Text(_say(context, keepsake.label)),
                ),
            ]))),
      const SizedBox(height: 12),
      Text(context.choose('Course record', '课程记录'),
          style: sectionStyle(context)),
      for (final row in transcript.entries)
        ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(campusCode(controller.catalog, row.key)),
            subtitle: Text(_campusMark(row.value))),
    ];
    return inline
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: progress)
        : ListView(padding: semesterPadding, children: progress);
  }
}
