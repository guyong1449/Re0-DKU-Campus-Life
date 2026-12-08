import 'package:flutter/material.dart';

import '../../domain/engine/game_engine.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_run.dart';
import 'campus_event_scene.dart';
import '../game_controller.dart';
import '../language.dart';
import '../theme.dart';

const _contactColors = {
  CampusBond.friendship: Color(0xffdfeddc),
  CampusBond.club: Color(0xffece4f4),
  CampusBond.romance: Color(0xffffe5dc),
  CampusBond.mentor: Color(0xffe0edf1),
};

String _role(BuildContext context, CampusBond bond) => switch (bond) {
      CampusBond.friendship => context.choose('Classmate', '同班同学'),
      CampusBond.club => context.choose('Club friend', '社团伙伴'),
      CampusBond.romance => context.choose('Crush', '心动对象'),
      CampusBond.mentor => context.choose('Research mentor', '科研导师'),
    };

class PeerRelationshipChoice extends StatelessWidget {
  const PeerRelationshipChoice(
      {super.key, required this.run, required this.person, required this.onChoice});
  final CampusRun run;
  final String person;
  final ValueChanged<String> onChoice;
  @override
  Widget build(BuildContext context) {
    final personName = campusPeerName(run, person);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.choose('${personName.$1}: “I like you. How do you feel?”',
          ' ${personName.$2} 说：“我挺喜欢跟你待在一起的。你想和我交往吗？”')),
      Wrap(spacing: 8, children: [
        TextButton(
            onPressed: () => onChoice('dating'),
            child: Text(context.choose('I like you too', '我也喜欢你'))),
        TextButton(
            onPressed: () => onChoice('friends'),
            child: Text(context.choose('I’d like to stay friends', '我想继续当朋友')))
      ])
    ]);
  }
}

class CampusRelationshipPanel extends StatefulWidget {
  const CampusRelationshipPanel(
      {super.key,
      required this.run,
      required this.controller,
      this.onOpenWeek});
  final VoidCallback? onOpenWeek;
  final CampusRun run;
  final GameController controller;
  @override
  State<CampusRelationshipPanel> createState() => _DirectoryState();
}

class _DirectoryState extends State<CampusRelationshipPanel> {
  final _classPreviews = <String, int>{};
  bool? _faculty;
  CampusRun get run => widget.run;
  GameController get controller => widget.controller;
  VoidCallback? get onOpenWeek => widget.onOpenWeek;
  bool _met(CampusBond bond) =>
      run.memories.contains('bond:${bond.name}') ||
      campusSharedEpisodes(run, bond).isNotEmpty;

  Widget _hearts(BuildContext context, int points) {
    return Semantics(
        label: context.choose('Affinity $points', '好感度 $points'),
        child: ExcludeSemantics(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.favorite_rounded,
              size: 16, color: Color(0xff376b68)),
          const SizedBox(width: 3),
          Text('$points'),
        ])));
  }

  Future<void> _settings(BuildContext context, bool faculty) async {
    final settings = await showModalBottomSheet<Map<String, Object?>>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _RelationshipEditor(
            relationships: run.relationships, faculty: faculty));
    if (settings != null && context.mounted) {
      await controller.dispatch(
          GameAction.campus, {'action': 'relationships', 'settings': settings});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bonds =
        CampusBond.values.where((b) => b != CampusBond.mentor && _met(b));
    final professors = <RelationshipCopy, String?>{};
    final courseIds = {
      if (run.hasResearchMentor && run.mentorCourse != null) run.mentorCourse!,
      ...run.courses,
      ...run.transcript.keys
    };
    for (final course in courseIds) {
      professors[run.instructor(course)] = course;
    }
    if (run.hasResearchMentor && run.mentorCourse == null) {
      professors[run.contact(CampusBond.mentor)] = null;
    }
    for (final contact in run.professorEncounters.values) {
      professors.putIfAbsent(contact, () => null);
    }
    final faculty = _faculty ??
        (professors.isNotEmpty && bonds.isEmpty && run.studentHistory.isEmpty);
    final meetings = campusSharedEpisodes(run, CampusBond.mentor).toList();
    return Panel(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: Text(context.choose('Campus friends', '校园人物簿'),
                    style: sectionStyle(context))),
            IconButton(
                tooltip: context.choose('Set up relationship events', '设置关系事件'),
                icon: const Icon(Icons.tune_rounded),
                onPressed:
                    controller.busy ? null : () => _settings(context, faculty))
          ]),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false,
                    label: Text(context.choose('Students', '同学'))),
                ButtonSegment(
                    value: true, label: Text(context.choose('Faculty', '教授'))),
              ],
              selected: {faculty},
              onSelectionChanged: (v) => setState(() => _faculty = v.single)),
          const SizedBox(height: 14),
          if (faculty) ...[
            if (run.facultyRequest case final booking?) ...[
              Text(context.choose(
                  'Booked · ${booking.title.$1}', '已预约 · ${booking.title.$2}')),
              if (onOpenWeek != null)
                TextButton(
                    onPressed: onOpenWeek,
                    child: Text(context.choose('Open this week', '进入本周安排'))),
              if (run.messageId != booking.id)
                TextButton(
                    onPressed: controller.busy
                        ? null
                        : () => controller.dispatch(
                            GameAction.campus, {'action': 'cancelFaculty'}),
                    child: Text(context.choose('Cancel booking', '取消预约'))),
            ] else if (run.phase == CampusPhase.plan ||
                run.phase == CampusPhase.enroll)
              Wrap(spacing: 6, children: [
                for (final visit in campusFacultyVisits(run))
                  TextButton(
                      onPressed: controller.busy
                          ? null
                          : () => controller.dispatch(GameAction.campus,
                              {'action': 'bookFaculty', 'id': visit.id}),
                      child: Text(context.choose('Book · ${visit.title.$1}',
                          '预约 · ${visit.title.$2}')))
              ]),
          ],
          if (!faculty && bonds.isEmpty && run.studentHistory.values.every((e) => e.isEmpty))
            Text(context.choose('No classmates met yet', '还没认识新同学')),
          LayoutBuilder(builder: (context, space) {
            final wide = space.maxWidth >= 520 &&
                MediaQuery.textScalerOf(context).scale(12) < 19;
            final width = wide ? (space.maxWidth - 12) / 2 : space.maxWidth;
            return Wrap(spacing: 12, runSpacing: 12, children: [
              if (faculty)
                for (final (i, prof) in professors.entries.indexed)
                  SizedBox(
                      width: width,
                      child: _professorTile(
                          context, prof.key, prof.value, meetings, i)),
              if (!faculty)
                for (final student in run.studentHistory.entries)
                  if (student.value.isNotEmpty)
                    SizedBox(
                        width: width,
                        child: _tile(
                            context,
                            campusPeerRelationship(run, student.key) ==
                                    PeerRelationship.dating
                                ? CampusBond.romance
                                : CampusBond.club,
                            campusPeers.containsKey(student.key) ||
                                    campusRecurringContacts.containsKey(student.key) ||
                                    student.key == 'crush' ||
                                    student.key.startsWith('crush_')
                                ? run.classmateName(student.key)
                                : student.value.first.contact,
                            switch (campusPeerRelationship(run, student.key)) {
                              PeerRelationship.dating =>
                                context.choose('Dating', '交往中'),
                              PeerRelationship.friends =>
                                context.choose('Friend', '朋友'),
                              _ => _sayTitle(context, student.value.first.title)
                            },
                            student.value
                                .fold<int>(0, (sum, e) => sum + e.affinity),
                            student.value.reversed.toList(),
                            student.key == 'crush' || student.key.startsWith('crush_')
                                ? 'contact-crush'
                                : campusRecurringContacts.containsKey(student.key)
                                    ? 'contact-${student.key}'
                                    : 'peer:${student.key}')),
              if (!faculty)
                for (final bond in bonds)
                  SizedBox(
                      width: width,
                      child: _tile(
                          context,
                          bond,
                          run.contact(bond),
                          _role(context, bond),
                          run.relationships.points(bond),
                          campusSharedEpisodes(run, bond).toList(),
                          'contact-${bond.name}')),
            ]);
          }),
        ]));
  }

  String _sayTitle(BuildContext c, CampusCopy text) =>
      c.choose(text.$1, text.$2);

  Widget _professorTile(BuildContext context, RelationshipCopy contact,
      String? course, List<CampusRelationshipEpisode> meetings, int index) {
    final episodes = meetings.where((e) => e.contact == contact).toList();
    final points =
        episodes.reversed.fold<int>(0, (n, e) => (n + e.affinity).clamp(0, 99));
    final mentor =
        run.hasResearchMentor && contact == run.contact(CampusBond.mentor);
    final role = mentor
        ? _role(context, CampusBond.mentor)
        : course == null
            ? context.choose('Professor', '教授')
            : context.choose('Course instructor', '任课老师');
    return _tile(
        context,
        CampusBond.mentor,
        contact,
        course == null ? role : '$course · $role',
        points,
        episodes,
        'professor:${contact.$2}', teachingNote: campusCoursework[course]?.classroom,
        color: const [Color(0xfff3e9d6), Color(0xffe4eddc), Color(0xffeee5f2), Color(0xfff6e3dd), Color(0xffe0edf1)][index % 5]);
  }

  Widget _tile(
      BuildContext context,
      CampusBond bond,
      RelationshipCopy contact,
      String? role,
      int points,
      List<CampusRelationshipEpisode> episodes,
      String key, {RelationshipCopy? teachingNote, Color? color}) {
    final name = context.choose(contact.$1, contact.$2);
    return Material(
        color: color ?? _contactColors[bond],
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            key: ValueKey(key),
            onTap: () =>
                _details(context, bond, name, role, points, episodes, key, teachingNote, color ?? _contactColors[bond]!),
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(children: [
                  CampusContactAvatar(bond, size: 54,npc:campusPersonStyle(run,key),
                      character: key.startsWith('peer:') ? campusPeerCharacter(key.substring(5)) : null),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: campusHeading.copyWith(fontSize: 18)),
                    if (role != null) ...[
                      const SizedBox(height: 4),
                      Text(role, style: const TextStyle(fontSize: 14, color: gameInk)),
                    ],
                    const SizedBox(height: 4),
                    _hearts(context, points),
                    if (teachingNote != null) ...[
                      const SizedBox(height: 6),
                      Text(_sayTitle(context, teachingNote), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ])),
                ]))));
  }

  void _visitClass(BuildContext context, String course) {
    final instructor = run.instructor(course);
    final title = context.choose('$course with ${instructor.$1}', '$course · ${instructor.$2}上课');
    final task = campusClassTask(course);
    final previews = _classPreviews.update(course, (count) => count + 1, ifAbsent: () => 1);
    final occurrence = run.sceneOccurrence(task.id) + previews - 1;
    showDialog<void>(context: context, builder: (dialog) {
      void close() {
        if (ModalRoute.of(dialog)?.isCurrent == true) Navigator.of(dialog).pop();
      }
      return Dialog(child: CampusEventScene(
          occurrence: occurrence,
          task: task, title: title, reward: context.choose('Class dismissed', '下课啦'),
          appearance: controller.save!.appearance, npc: campusPersonStyle(run, 'professor:${instructor.$2}'),
          index: 0,total: 1, reduced: MediaQuery.disableAnimationsOf(dialog),
          onEnd: close,onSkip: close));
    });
  }

  void _details(BuildContext context, CampusBond bond, String name, String? role,
      int points, List<CampusRelationshipEpisode> episodes, String personKey, RelationshipCopy? teachingNote, Color color) {
    showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
            top: false,
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          CampusContactAvatar(bond, size: 60, npc: campusPersonStyle(run, personKey),
                              character: personKey.startsWith('peer:') ? campusPeerCharacter(personKey.substring(5)) : null),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(name, style: sectionStyle(sheet)),
                            if (role != null) ...[const SizedBox(height: 4), Text(role)],
                            _hearts(sheet, points),
                            if (teachingNote != null) ...[
                              const SizedBox(height: 10),
                              Text(_sayTitle(sheet, teachingNote), style: Theme.of(sheet).textTheme.bodyLarge),
                            ],
                          ])),
                        ]),
                      ),
                      if (personKey.startsWith('professor:'))
                        for (final course in run.courses)
                          if ('professor:${run.instructor(course).$2}' == personKey)
                            TextButton.icon(
                              icon: const Icon(Icons.co_present_outlined),
                              label: Text(sheet.choose('Visit $course class', '去听 $course 的课')),
                              onPressed: () => _visitClass(sheet, course),
                            ),
                      if (personKey.startsWith('peer:') &&
                          onOpenWeek != null &&
                          (run.phase == CampusPhase.plan ||
                              run.phase == CampusPhase.message))
                        for (final task in campusPeerPlans(run).where((t) =>
                            t.id.startsWith(
                                'peerMeal:${run.round}:${personKey.substring(5)}:')))
                          TextButton.icon(
                              icon: const Icon(Icons.restaurant_outlined),
                              label: Text(_sayTitle(sheet, task.title)),
                              onPressed: () {
                                controller.requestedMeal = task.id;
                                Navigator.pop(sheet);
                                onOpenWeek!();
                              }),
                      if (personKey.startsWith('peer:') &&
                          campusCanChooseRelationship(
                              run, personKey.substring(5)))
                        PeerRelationshipChoice(
                            run: run,
                            person: personKey.substring(5),
                            onChoice: (choice) {
                              Navigator.pop(sheet);
                              controller.dispatch(GameAction.campus, {
                                'action': 'peerRelationship',
                                'person': personKey.substring(5),
                                'choice': choice
                              });
                            }),
                      if (episodes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(sheet.choose('Together', '共同经历'),
                            style:
                                campusHeading.copyWith(fontSize: 18)),
                        for (final episode in episodes)
                          Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(sheet.choose(
                                        episode.title.$1, episode.title.$2)),
                                    if (episode.id.startsWith('outing:') ||
                                        personKey.startsWith('peer:'))
                                      Text(sheet.choose(episode.success.$1,
                                          episode.success.$2)),
                                  ]))
                      ],
                    ]))));
  }
}

class _RelationshipEditor extends StatefulWidget {
  const _RelationshipEditor(
      {required this.relationships, required this.faculty});
  final bool faculty;
  final CampusRelationships relationships;

  @override
  State<_RelationshipEditor> createState() => _RelationshipEditorState();
}

class _RelationshipEditorState extends State<_RelationshipEditor> {
  final _form = GlobalKey<FormState>();
  late final _enabled = Set<CampusBond>.of(widget.relationships.enabled);
  late final _contacts =
      Map<CampusBond, String>.of(widget.relationships.contacts);
  CustomCampusRelationshipEvent? get _initialCustom => widget.faculty
      ? widget.relationships.facultyCustom
      : widget.relationships.custom;
  Iterable<CampusBond> get _bonds => CampusBond.values
      .where((b) => (b == CampusBond.mentor) == widget.faculty);
  late bool _useCustom = _initialCustom != null;
  late CampusBond _bond = _initialCustom?.bond ??
      (widget.faculty ? CampusBond.mentor : CampusBond.friendship);
  late int _affinity = _initialCustom?.affinity ?? 2;
  late String _title = _initialCustom?.title ?? '';
  late String _story = _initialCustom?.message ?? '';
  late String _action = _initialCustom?.action ?? '';

  String? _validate(String? value, int limit, {bool optional = false}) {
    if (optional && (value ?? '').trim().isEmpty) return null;
    return relationshipText(value, limit) == null
        ? context.choose('Enter 1–$limit characters.', '请输入 1 到 $limit 个字符')
        : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final settings = <String, Object?>{
      'enabled': _enabled.map((bond) => bond.name).toList(),
      'contacts': {
        for (final entry in _contacts.entries)
          entry.key.name: entry.value.trim()
      },
      if (widget.faculty)
        'custom': widget.relationships.custom?.toJson()
      else
        'facultyCustom': widget.relationships.facultyCustom?.toJson(),
      (widget.faculty ? 'facultyCustom' : 'custom'): _useCustom
          ? CustomCampusRelationshipEvent(
                  bond: _bond,
                  title: _title.trim(),
                  message: _story.trim(),
                  action: _action.trim(),
                  affinity: _affinity)
              .toJson()
          : null,
    };
    Navigator.pop(context, settings);
  }

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
        heightFactor: .92,
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Column(children: [
            ListTile(
                title: Text(
                    widget.faculty
                        ? context.choose('Faculty settings', '教授设置')
                        : context.choose('Student settings', '同学设置'),
                    style: sectionStyle(context))),
            Expanded(
                child: Form(
                    key: _form,
                    child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final bond in _bonds) ...[
                            SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(context.choose(
                                    bond.label.$1, bond.label.$2)),
                                value: _enabled.contains(bond),
                                onChanged: (on) => setState(() {
                                      if (on) {
                                        _enabled.add(bond);
                                      } else {
                                        _enabled.remove(bond);
                                      }
                                    })),
                            TextFormField(
                                initialValue: _contacts[bond],
                                maxLength: 24,
                                decoration: InputDecoration(
                                    labelText: widget.faculty
                                        ? context.choose(
                                            'Professor’s name', '教授姓名')
                                        : context.choose(
                                            'Contact name', '对方的名字'),
                                    hintText: widget.faculty ? null : context.choose(
                                        bond.defaultContact.$1,
                                        bond.defaultContact.$2)),
                                onChanged: (text) => _contacts[bond] = text,
                                validator: (text) =>
                                    _validate(text, 24, optional: true)),
                          ],
                          const Divider(),
                          SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(widget.faculty
                                  ? context.choose(
                                      'Custom meeting topic', '自定请教主题')
                                  : context.choose(
                                      'Add a custom event', '自定义一条事件')),
                              value: _useCustom,
                              onChanged: (on) =>
                                  setState(() => _useCustom = on)),
                          if (_useCustom) ...[
                            if (!widget.faculty)
                              DropdownButtonFormField<CampusBond>(
                                  value: _bond,
                                  decoration: InputDecoration(
                                      labelText: context.choose(
                                          'Relationship type', '事件类型')),
                                  items: [
                                    for (final bond in _bonds)
                                      DropdownMenuItem(
                                          value: bond,
                                          child: Text(context.choose(
                                              bond.label.$1, bond.label.$2)))
                                  ],
                                  onChanged: (bond) =>
                                      setState(() => _bond = bond!)),
                            _customField(context.choose('Event title', '事件标题'),
                                _title, 32, (text) => _title = text),
                            _customField(
                                context.choose('What happens', '发生了什么'),
                                _story,
                                140,
                                (text) => _story = text),
                            _customField(
                                context.choose('Action on the card', '卡片上的行动'),
                                _action,
                                30,
                                (text) => _action = text),
                            DropdownButtonFormField<int>(
                                value: _affinity,
                                decoration: InputDecoration(
                                    labelText: widget.faculty
                                        ? context.choose(
                                            'Mentoring progress', '指导进度变化')
                                        : context.choose(
                                            'Affinity after completion',
                                            '完成后好感度变化')),
                                items: [
                                  for (var value = -3; value <= 3; value++)
                                    DropdownMenuItem(
                                        value: value,
                                        child: Text(
                                            value > 0 ? '+$value' : '$value'))
                                ],
                                onChanged: (value) =>
                                    setState(() => _affinity = value!)),
                          ],
                        ]))),
            SafeArea(
                top: false,
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: FilledButton(
                        onPressed: _save,
                        child: Text(
                            context.choose('Save event settings', '保存事件设置'))))),
          ]),
        ),
      );

  Widget _customField(String label, String value, int length,
          ValueChanged<String> onChanged) =>
      TextFormField(
          initialValue: value,
          maxLength: length,
          decoration: InputDecoration(labelText: label),
          onChanged: onChanged,
          validator: (text) => _validate(text, length));
}
