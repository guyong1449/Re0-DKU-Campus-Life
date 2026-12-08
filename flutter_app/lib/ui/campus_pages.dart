import '../domain/engine/campus_action_coordinator.dart';
import '../domain/engine/campus_approved_events.dart';
import '../domain/engine/campus_balance_config.dart';
import '../domain/engine/campus_copy_config.dart'
    show CampusClassmateRoster, CampusTerms;
import '../domain/engine/campus_stat_preview.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_engine.dart';
import '../domain/engine/campus_achievement_engine.dart';
import '../domain/engine/campus_portrait_reactions.dart';
import '../domain/engine/campus_weekly_rewards.dart';
import '../domain/engine/campus_dialogue_engine.dart';
import '../domain/engine/campus_expression.dart';
import '../domain/engine/campus_extra_events.dart';
import '../domain/engine/campus_shop_engine.dart';
import '../domain/engine/campus_weekly_class.dart';
import '../domain/engine/campus_task_board.dart';
import '../domain/engine/major_catalog.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/game_engine.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_activity.dart';
import '../domain/models/campus_dialogue.dart';

import '../domain/models/campus_relationship.dart';
import '../domain/models/campus_item.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/campus_task_card.dart';
import '../domain/models/game.dart';
import 'campus_achievement_items_page.dart';
import 'campus_onboarding_flow.dart';
import 'game_controller.dart';
import 'campus_audio.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_item_bonuses.dart';
import 'widgets/campus_stat_value.dart';
import 'widgets/campus_home_profile.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_ending_export.dart';
import 'widgets/campus_relationship_panel.dart';
import 'widgets/campus_title_mark.dart';
import 'widgets/campus_event_scene.dart';
import '../domain/engine/campus_item_catalog.dart';
import 'widgets/campus_dialogue_overlay.dart';
import 'widgets/campus_character_fx_palette.dart'
    show campusCharacterFxTriad, drawCampusFxStar;
import 'widgets/campus_option_card.dart';
import 'widgets/campus_event_contact.dart';
import 'widgets/campus_item_icon.dart';
import 'widgets/campus_inventory_sheet.dart';
import 'widgets/campus_mini_shop_sheet.dart';
import 'widgets/campus_task_board.dart';
import 'widgets/campus_weekly_rewards_toast.dart';
import 'widgets/campus_weekly_routine_intro.dart';
import 'widgets/campus_network_sheet.dart' show showCampusContactEditor;
import 'widgets/campus_save_slots_card.dart';
import 'widgets/campus_isolate_monitor_card.dart';

part 'campus_home_page.dart';
part 'campus_roguelike_dashboard.dart';
part 'campus_dashboard_nav_fx.dart';
part 'campus_dashboard_shop_actions.dart';
part 'campus_dashboard_people.dart';
part 'campus_dashboard_backpack.dart';
part 'campus_dashboard_tabs.dart';
part 'widgets/campus_dashboard_actions_tab.dart';
part 'widgets/campus_dashboard_courses_tab.dart';
part 'widgets/campus_dashboard_notices.dart';
part 'widgets/campus_dashboard_scene_stage.dart';
part 'campus_finale_and_hud.dart';

const semesterPadding = EdgeInsets.fromLTRB(16, 8, 16, 20);

String _campusMark(int score) => '${campusGrade(score).letter} · $score/100';

String _say(BuildContext context, CampusCopy copy) =>
    context.choose(copy.$1, copy.$2);

const _mint = Color(0xffe2edda);
const _peach = Color(0xfff6e1d5);
const _butter = Color(0xfff7ebca);
const _lilac = Color(0xffebe4f3);
const _mist = Color(0xffe4edf4);
const _paperLine = Color(0xffc7caba);

class _Paper extends StatelessWidget {
  const _Paper(
      {required this.child, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: panelInk,
          border: Border.all(color: _paperLine, width: 1.2),
          borderRadius: BorderRadius.circular(17),
          boxShadow: const [
            BoxShadow(color: Color(0x28667255), offset: Offset(0, 3))
          ],
        ),
        child: child,
      );
}

class ChipSticker extends StatelessWidget {
  const ChipSticker(
      {super.key, required this.icon, required this.color, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * .29),
            border: Border.all(color: _paperLine)),
        child: Icon(icon, size: size * .59, color: gameInk),
      );
}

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
                            color: _metricColors[entry.key],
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
                              child: Text('${values[entry.key]}',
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

typedef CampusStart = ({
  String goal,
  String studentName,
  String gender,
  String pronouns,
  CampusAppearance appearance
});

typedef _CampusStudentSetup = ({
  String name,
  String gender,
  String pronouns,
  CampusAppearance appearance,
});

Future<CampusStart?> chooseCampusStart(
    BuildContext context, CampusAppearance current, String goal,
    {String studentName = ''}) async {
  final student = await _chooseStudentSetup(context, studentName, current);
  if (student == null || !context.mounted) return null;
  return (
    goal: goal,
    studentName: student.name,
    gender: student.gender,
    pronouns: student.pronouns,
    appearance: student.appearance,
  );
}

Future<_CampusStudentSetup?> _chooseStudentSetup(
        BuildContext context, String current,
        [CampusAppearance appearance = const CampusAppearance()]) =>
    showDialog<_CampusStudentSetup>(
        context: context,
        builder: (_) => _StudentNameDialog(
              initial: current,
              appearance: appearance,
              preferences: true,
            ));

class _StudentNameDialog extends StatefulWidget {
  const _StudentNameDialog({
    required this.initial,
    required this.appearance,
    this.preferences = false,
  });
  final String initial;
  final CampusAppearance appearance;
  final bool preferences;

  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.initial.trim().isEmpty ? 'Alex' : widget.initial;
  late CampusAppearance _appearance = widget.appearance;

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      name: CampusRun.validStudentName(_name)!,
      gender: 'unspecified',
      pronouns: 'name',
      appearance: _appearance,
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(widget.preferences
            ? context.choose('Your character', '你的角色')
            : context.choose('Set your name', '修改姓名')),
        content: Form(
          key: _form,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const ValueKey('campus-student-name'),
                  autofocus: true,
                  initialValue: _name,
                  textInputAction: TextInputAction.done,
                  decoration:
                      InputDecoration(labelText: context.choose('Name', '姓名')),
                  onChanged: (value) => _name = value,
                  validator: (value) =>
                      CampusRun.validStudentName(value) == null
                          ? context.choose('Enter a name of 1–24 characters.',
                              '请输入 1 到 24 个字符的名字')
                          : null,
                ),
                if (widget.preferences) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    CampusPortrait(size: 68, appearance: _appearance),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('campus-start-appearance'),
                        onPressed: () async {
                          final appearance = await chooseCampusAppearance(
                            context,
                            _appearance,
                            starting: true,
                          );
                          if (appearance != null && mounted) {
                            setState(() => _appearance = appearance);
                          }
                        },
                        child: Text(
                            context.choose('Customize appearance', '自定义造型')),
                      ),
                    ),
                  ]),
                ],
                const SizedBox(height: 8),
              ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.choose('Cancel', '取消'))),
          FilledButton(
              onPressed: _submit,
              child: Text(widget.preferences
                  ? context.choose('Start', '开始')
                  : context.choose('Confirm name', '确认名字'))),
        ],
      );
}


String _when(BuildContext context, CampusRun run) => run.demo
    ? context.choose('CS-306', 'CS-306')
    : context.choose(
        'Year ${run.year} · ${run.session % 4 < 2 ? 'Fall' : 'Spring'} · S${run.session % 4 + 1}',
        '大${const [
          '一',
          '二',
          '三'
        ][run.year - 1]}${run.session % 4 < 2 ? '上' : '下'} · S${run.session % 4 + 1}');

