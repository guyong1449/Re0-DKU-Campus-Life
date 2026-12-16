import 'package:flutter/material.dart';

import '../../domain/engine/campus_character_rosters.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_faculty_directory.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';

typedef CampusFacultyChoice = ({
  bool clear,
  String? name,
  CampusCustomPortrait? pack,
});

bool _explainedPortraits = false;

Future<void> explainFacultyPortraits(BuildContext context,
    {bool once = false}) async {
  if (once && _explainedPortraits) return;
  _explainedPortraits = true;
  await showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('faculty-portrait-about'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      backgroundColor: surfacePanel,
      scrollable: true,
      title: Row(
        children: [
          const Icon(Icons.school_outlined, color: seafoam),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.choose('Meet the faculty', '认识授课教授'),
              style: campusHeading.copyWith(fontSize: 20),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.choose(
              'Tap a name on a course to choose an instructor. Search by name or subject.',
              '点课程下的教授名或“指定教授”，就能按姓名或学科找老师。',
            )),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: slotSelectedFill,
                border: Border.all(color: panelLift),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                context.choose(
                  'Computer vision reads features from faculty photos. The game draws each character from its own hairstyles, outfits and colors. No generative AI is used to draw them.',
                  '计算机视觉算法从照片中识别发型、衣着和配色。游戏用现有素材绘制教授小人，没有使用生成式 AI 绘图。',
                ),
                style: const TextStyle(color: gameInk, height: 1.5),
              ),
            ),
            const SizedBox(height: 14),
            Text(context.choose(
              'Something look off? After meeting a professor or attending class, fine-tune their look under People → Faculty.',
              '觉得哪里不像？认识教授或上过课后，可以在「人物 → 教授」里微调形象。',
            )),
          ],
        ),
      ),
      actions: [
        FilledButton(
          key: const ValueKey('faculty-portrait-ok'),
          onPressed: () => Navigator.of(dialog).pop(),
          child: Text(context.choose('Got it', '知道了')),
        ),
      ],
    ),
  );
}

/// With no course code the directory opens in the in-game email flow.
/// A search or a dismissed dialog never edits the player's list of contacts.
Future<CampusFacultyChoice?> showCampusFacultyPicker(
  BuildContext context, {
  required CampusRun run,
  String? course,
}) async {
  final items = <CampusCustomPortrait>[];
  if (course != null) {
    await explainFacultyPortraits(context, once: true);
    if (!context.mounted) return null;
    final library = await CampusCustomPortraitService.loadPortraitLibrary();
    items.addAll(library.where(
      (item) => item.isValid && (item.label?.trim().isNotEmpty ?? false),
    ));
  }
  if (!context.mounted) return null;
  return showDialog<CampusFacultyChoice>(
    context: context,
    builder: (_) => _FacultyPicker(run: run, course: course, library: items),
  );
}

class _FacultyPicker extends StatefulWidget {
  const _FacultyPicker(
      {required this.run, required this.course, required this.library});
  final CampusRun run;
  final String? course;
  final List<CampusCustomPortrait> library;

  @override
  State<_FacultyPicker> createState() => _FacultyPickerState();
}

enum _Group { all, known, library, game }

class _FacultyPickerState extends State<_FacultyPicker> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  _Group _filter = _Group.all;
  late final _known = widget.run.metProfessors();
  late final _instructors = {
    for (final course in widget.run.enrolledCourseIds)
      widget.run.instructor(course).$2,
  };
  bool get _assigning => widget.course != null;
  late final _builtIn = <(String, String)>[
    for (final sur in CampusFacultyRoster.chineseSurnames)
      for (final giv in CampusFacultyRoster.chineseGivenNames)
        CampusFacultyRoster.bilingualName('$sur$giv'),
    for (final giv in CampusFacultyRoster.internationalGivenGender.keys)
      for (final sur in CampusFacultyRoster.internationalSurnames)
        CampusFacultyRoster.bilingualName('$giv $sur'),
  ];

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _refresh([_Group? group]) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _filter = group ?? _filter);
  }

  void _pick(String? name, [CampusCustomPortrait? pack]) =>
      Navigator.pop<CampusFacultyChoice>(
          context, (clear: name == null, name: name, pack: pack));

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
        child: Text(text,
            style: const TextStyle(
                color: seafoam, fontWeight: FontWeight.w800, fontSize: 12)),
      );

  Widget _randomAssignment() => TextButton.icon(
        key: const ValueKey('course-prof-default'),
        icon: const Icon(Icons.shuffle_rounded, size: 16),
        label: Text(context.choose('Restore random assignment', '恢复随机分配')),
        onPressed: () => _pick(null),
      );

  Widget _person(String key, {CampusDirectoryFaculty? faculty}) {
    final id = 'professor:$key';
    final known = _known.containsKey(key);
    final (en, zh) = widget.run.professorDisplayName(id);
    final primary = context.choose(en, zh);
    final secondary = context.choose(zh, en);
    final canEmail = widget.run.canEmailProfessor(key) &&
        widget.run.phase == CampusPhase.plan;
    final enabled = _assigning || canEmail;
    final detail = [
      if (en != zh && faculty != null) secondary,
      if (faculty != null)
        context.choose(faculty.disciplineEn, faculty.disciplineZh),
      if (known) context.choose('Met', '已认识'),
    ];
    return ListTile(
      key: ValueKey('faculty-result-${faculty?.id ?? key}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 2),
      minVerticalPadding: 7,
      horizontalTitleGap: 10,
      leading: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: slotSelectedFill,
        ),
        child: CampusContactPortraitView(
          CampusBond.mentor,
          size: 46,
          showBag: false,
          npc: campusPersonStyle(widget.run, id),
        ),
      ),
      title: Text(primary,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: detail.isEmpty
          ? null
          : Text(
              detail.join(' · '),
              style: const TextStyle(fontSize: 12, color: softInk),
            ),
      trailing: Icon(
        _assigning ? Icons.chevron_right_rounded : Icons.mail_outline_rounded,
        size: 19,
        color: enabled ? seafoam : softInk,
      ),
      onTap: enabled ? () => _pick(key) : null,
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final compact = MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        400;
    final all = _filter == _Group.all;
    final directory = all || _filter == _Group.known
        ? CampusFacultyDirectory.search(q)
            .where((p) => all || _known.containsKey(p.nameZh))
            .toList()
        : const <CampusDirectoryFaculty>[];
    bool matches(String text) => text.toLowerCase().contains(q);
    bool matchesName(String key) {
      final name = widget.run.professorDisplayName('professor:$key');
      return matches(key) || matches(name.$1) || matches(name.$2);
    }

    final courseFaculty = !_assigning && all
        ? _instructors.where(matchesName).toList()
        : const <String>[];
    if (courseFaculty.isNotEmpty) {
      directory.removeWhere((p) => courseFaculty.contains(p.nameZh));
    }
    final shown = {...courseFaculty, ...directory.map((p) => p.nameZh)};
    final known = all || _filter == _Group.known
        ? _known.keys
            .where((key) => !shown.contains(key) && matchesName(key))
            .toList()
        : const <String>[];
    final packs = _assigning && (all || _filter == _Group.library)
        ? widget.library
            .where((p) => matches(p.label!) || matches(p.packName ?? ''))
            .toList()
        : const <CampusCustomPortrait>[];
    final game = (_assigning || q.isNotEmpty || _filter == _Group.game) &&
            (all || _filter == _Group.game)
        ? _builtIn
            .where((n) =>
                (!_known.containsKey(n.$2) || _filter == _Group.game) &&
                !shown.contains(n.$2) &&
                CampusFacultyDirectory.find(n.$2) == null &&
                (matches(n.$1) || matches(n.$2)))
            .toList()
        : const <(String, String)>[];
    final choices = {
      _Group.all: context.choose('All', '全部'),
      if (_known.isNotEmpty) _Group.known: context.choose('Met', '已认识'),
      if (widget.library.isNotEmpty)
        _Group.library: context.choose('Packs', '角色包'),
      _Group.game: context.choose('Game', '游戏角色'),
    };
    final count = courseFaculty.length +
        directory.length +
        known.length +
        packs.length +
        game.length;
    final content = <Widget>[];
    void section<T>(String title, List<T> rows, Widget Function(T) builder) {
      if (rows.isEmpty) return;
      content.add(SliverToBoxAdapter(child: _label('$title · ${rows.length}')));
      content.add(SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (_, index) => builder(rows[index]),
      ));
    }

    section(context.choose('Your instructors', '本期任课教授'), courseFaculty,
        (key) => _person(key, faculty: CampusFacultyDirectory.find(key)));
    section(context.choose('Faculty directory', '教授名录'), directory,
        (p) => _person(p.nameZh, faculty: p));
    section(context.choose('People you know', '已认识的教授'), known,
        (key) => _person(key, faculty: CampusFacultyDirectory.find(key)));
    section(context.choose('Portrait library', '已导入角色包'), packs, (item) {
      final name = preferredProfessorPackName(item.label) ?? item.label!.trim();
      return ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.badge_outlined),
        title: Text(name),
        subtitle: item.packName == null ? null : Text(item.packName!),
        onTap: () => _pick(name, item),
      );
    });
    section(context.choose('Game faculty', '游戏角色'), game,
        (name) => _person(name.$2));
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      backgroundColor: surfacePanel,
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: cardLine),
          borderRadius: BorderRadius.circular(22)),
      child: SizedBox(
        width: 442,
        height: 594,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                      child: Text(
                    _assigning
                        ? context.choose('Instructor · ${widget.course}',
                            '指定教授 · ${widget.course}')
                        : context.choose('Email a professor', '给教授发邮件'),
                    style: campusHeading.copyWith(fontSize: 17),
                  )),
                  IconButton(
                    tooltip:
                        context.choose('About faculty portraits', '教授形象说明'),
                    onPressed: () => explainFacultyPortraits(context),
                    icon: const Icon(Icons.info_outline_rounded,
                        size: 20, color: seafoam),
                  ),
                  IconButton(
                    tooltip: context.choose('Close', '关闭'),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              TextField(
                key: ValueKey(
                    _assigning ? 'course-prof-search' : 'faculty-email-search'),
                controller: _search,
                onChanged: (_) => _refresh(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  hintText: context.choose('Name or subject', '搜索中文名、英文名或学科'),
                  hintStyle: const TextStyle(fontSize: 13, color: softInk),
                  suffixIcon: q.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.choose('Clear', '清空'),
                          icon: const Icon(Icons.close_rounded, size: 17),
                          onPressed: () {
                            _search.clear();
                            _refresh();
                          },
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: CustomScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                        child: Wrap(
                      spacing: 5,
                      children: [
                        for (final choice in choices.entries)
                          ChoiceChip(
                            label: Text(choice.value),
                            showCheckmark: false,
                            labelStyle: const TextStyle(fontSize: 12),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            selected: _filter == choice.key,
                            onSelected: (_) => _refresh(choice.key),
                          ),
                      ],
                    )),
                    if (!_assigning)
                      SliverToBoxAdapter(
                          child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          widget.run.hasVisitedProfessorThisWeek
                              ? context.choose(
                                  'You already visited a professor this week.',
                                  '本周已约过教授，下周再发邮件吧。')
                              : context.choose(
                                  'Choose a professor, then pick an activity in the game.',
                                  '选择教授后再选活动。邮件只在游戏内发送。'),
                          style: const TextStyle(fontSize: 12, color: softInk),
                        ),
                      )),
                    if (count == 0)
                      SliverToBoxAdapter(
                          child: Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Text(
                            context.choose(
                                'No matches. Try another name or subject.',
                                '没找到匹配的教授，换个名字或学科试试。'),
                            textAlign: TextAlign.center),
                      )),
                    if (_assigning && compact && q.isEmpty)
                      SliverToBoxAdapter(child: _randomAssignment()),
                    ...content,
                  ],
                ),
              ),
              if (_assigning && !compact) ...[
                const Divider(height: 1),
                _randomAssignment(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
