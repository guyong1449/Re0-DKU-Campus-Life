import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/engine/campus_catalog.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';
import 'campus_event_contact.dart';

const campusNetworkInteractionLabels = <String, (String, String)>{
  'dormCoop': ('Dorm co-op game', '寝室联机'),
  'studyRoomCoop': ('Study-room co-op', '学习室联机'),
  'noodlePickup': ('Canteen meal', '食堂简餐'),
  'gcc': ('Group project', '小组讨论'),
  'peer': ('Study together', '一起学习'),
  'libraryCheckNotes': ('Compare library notes', '在图书馆对笔记'),
  'swapNotes': ('Swap class notes', '交换课堂笔记'),
  'dateMeet': ('Meet on campus', '在校园见面'),
  'peerMeal': ('Dinner together', '一起吃饭'),
  'peerInvite': ('Campus invitation', '校园邀约'),
  'outing': ('Campus outing', '一起出门逛逛'),
  'majorMixer': ('Major mixer', '专业交流会'),
  'gradPhoto': ('Graduation photo', '一起拍毕业照'),
  'officeMap': ('Office-hour visit', '一起去办公时间'),
  'courseShowcase': ('Course showcase', '课程展示'),
  'srsPoster': ('Research poster session', '科研海报交流'),
  'algoRelay': ('Algorithm contest', '算法竞赛'),
  'help': ('Helped each other', '互相帮了个忙'),
  'expo': ('Campus expo', '校园展会'),
  'fair': ('Student Worker shift', 'Student Worker 值班'),
};

String campusNetworkInteractionLabel(String id, {required bool isChinese}) {
  final milestone = RegExp(r'^network_milestone:[^:]+:(\d+)$').firstMatch(id);
  if (milestone != null) {
    final level = milestone.group(1)!;
    return isChinese ? '熟络度升至 Lv$level' : 'Reached Lv$level';
  }
  if (id.startsWith('peerMeal:')) {
    return isChinese ? '和同学一起吃饭' : 'Dinner with a classmate';
  }
  if (id.startsWith('peerInvite:')) {
    return isChinese ? '回应同学邀约' : 'Accepted a classmate invitation';
  }
  if (id.startsWith('regular:')) {
    return campusNetworkInteractionLabel(
      id.substring('regular:'.length),
      isChinese: isChinese,
    );
  }
  final label = campusNetworkInteractionLabels[id];
  if (label != null) return isChinese ? label.$2 : label.$1;
  return isChinese ? '一起经历校园日常' : 'Shared a campus moment';
}

class CampusNetworkSheet extends StatelessWidget {
  const CampusNetworkSheet({
    super.key,
    required this.run,
    this.embedded = false,
    this.onRename,
  });

  final CampusRun run;
  final bool embedded;
  final Future<bool> Function(String id, String name)? onRename;

  VoidCallback? _edit(BuildContext context, String id, String name) {
    final save = onRename;
    if (save == null) return null;
    return () => showDialog<void>(
          context: context,
          builder: (_) => _RenameContactDialog(
            name: name,
            onSave: (value) => save(id, value),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final peerIds = <String>{
      ...run.studentHistory.keys.where((id) => !id.startsWith('professor:')),
      ...campusPeers.keys,
      ...campusRecurringContacts.keys,
    };
    final professorHistory = {
      for (final entry in run.studentHistory.entries)
        if (entry.key.startsWith('professor:') && entry.value.isNotEmpty)
          entry.key.substring('professor:'.length): entry.value,
    };
    final instructors =
        <String, ({(String, String) name, Set<String> courses})>{};
    for (final course in <String>{...run.enrolledCourseIds, ...run.courses}) {
      final name = run.instructor(course);
      instructors
          .putIfAbsent(name.$2, () => (name: name, courses: {}))
          .courses
          .add(course);
    }
    for (final entry in professorHistory.entries) {
      final name = entry.value.last.contact;
      instructors.putIfAbsent(entry.key, () => (name: name, courses: {}));
    }
    for (final name in run.professorEncounters.values) {
      instructors.putIfAbsent(name.$2, () => (name: name, courses: {}));
    }
    if (run.hasResearchMentor) {
      final name = run.contact(CampusBond.mentor);
      instructors.putIfAbsent(name.$2, () => (name: name, courses: {}));
    }
    String local((String, String) name) =>
        campusContactDisplayName(name, context.isChinese);

    final children = <Widget>[
      if (!embedded) ...[
        Text(context.choose('People', '校园人物簿'), style: campusHeading),
        const SizedBox(height: 12),
      ],
      Text(context.choose('Classmates', '同学'), style: campusHeading),
      const SizedBox(height: 7),
      for (final id in peerIds)
        if (campusPeers[id]?.name ??
                campusRecurringContacts[id] ??
                run.studentHistory[id]?.firstOrNull?.contact
            case final rawName?)
          Builder(builder: (context) {
            final safeName =
                rawName.$1.trim().toLowerCase() == 'student from another major'
                    ? const ('Xiao Zhou', '小周')
                    : rawName;
            final displayName = local(run.contactDisplayName(id, safeName));
            final profile = campusClassmateProfileFor(id);
            final history = run.studentHistory[id] ?? const [];
            final attr = profile == null
                ? ''
                : context.choose(
                    '${profile.major.$1} · ${profile.club.$1}',
                    '${profile.major.$2} · ${profile.club.$2}',
                  );
            final count = context.choose(
                '${history.length} encounters', '${history.length} 条互动记录');
            final subtitleDetail = attr.isEmpty ? count : '$attr · $count';
            return _PersonRow(
              key: ValueKey('campus-classmate-$id'),
              id: id,
              avatar: CampusContactAvatar(
                CampusBond.friendship,
                size: 46,
                npc: campusPersonStyle(
                    run,
                    campusRecurringContacts.containsKey(id)
                        ? 'contact-$id'
                        : 'peer:$id'),
                character: campusPeerCharacter(id),
              ),
              name: displayName,
              detail: subtitleDetail,
              onEdit: _edit(context, id, displayName),
              history: history,
              classmate: true,
            );
          }),
      const SizedBox(height: 12),
      Text(context.choose('Professors', '教授'), style: campusHeading),
      const SizedBox(height: 7),
      if (instructors.isEmpty)
        Text(context.choose('No professors met yet', '还没有认识教授')),
      for (final entry in instructors.entries)
        _PersonRow(
          key: ValueKey('campus-professor-${entry.key}'),
          id: 'professor:${entry.key}',
          avatar: CampusContactAvatar(
            CampusBond.mentor,
            size: 46,
            npc: campusPersonStyle(run, 'professor:${entry.key}'),
          ),
          name: local(run.contactDisplayName(
              'professor:${entry.key}', entry.value.name)),
          onEdit: _edit(
              context,
              'professor:${entry.key}',
              local(run.contactDisplayName(
                  'professor:${entry.key}', entry.value.name))),
          detail: entry.value.courses.join(' · '),
          history: professorHistory[entry.key] ?? const [],
        ),
    ];
    if (embedded) {
      return Column(
        key: const ValueKey('embedded-campus-network'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .78,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: children,
        ),
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    super.key,
    required this.avatar,
    required this.id,
    this.onEdit,
    required this.name,
    this.detail = '',
    this.history = const [],
    this.classmate = false,
  });

  final Widget avatar;
  final String id;
  final VoidCallback? onEdit;
  final String name;
  final String detail;
  final List<CampusRelationshipEpisode> history;
  final bool classmate;

  @override
  Widget build(BuildContext context) {
    final title = Row(children: [
      Expanded(child: Text(name, style: campusHeading.copyWith(fontSize: 16))),
      if (onEdit != null)
        IconButton(
          key: ValueKey('campus-rename-$id'),
          tooltip: context.choose('Edit name', '编辑名字'),
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, size: 17),
        ),
    ]);
    final affinity =
        history.fold<int>(0, (total, event) => total + event.affinity);
    final dates = history
        .where((event) =>
            event.romanticOutcome == 'date' ||
            (event.bond == CampusBond.romance &&
                (event.id.startsWith('peerMeal:') ||
                    event.id.startsWith('peerInvite:'))))
        .length;
    final detailText = detail.isNotEmpty
        ? detail
        : classmate || history.isNotEmpty
            ? context.choose(
                '${history.length} encounters', '${history.length} 条互动记录')
            : null;
    final subtitle = (detailText == null && !classmate)
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (detailText != null)
                Text(detailText, style: const TextStyle(color: softInk)),
              if (classmate) ...[
                if (detailText != null) const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite_rounded, size: 13, color: alert),
                    const SizedBox(width: 4),
                    Text(
                      context.choose('Affinity $affinity', '好感度 $affinity'),
                      style: const TextStyle(
                        color: alert,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
    final recent = history.reversed.take(3).toList(growable: false);
    return Card(
      color: panelInk,
      child: classmate || history.isNotEmpty
          ? ExpansionTile(
              key: ValueKey('contact-history-$id'),
              leading: avatar,
              title: title,
              subtitle: subtitle,
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              children: [
                if (classmate)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Text(context.choose('Dates $dates', '约会 $dates 次')),
                      ],
                    ),
                  ),
                for (final record in recent)
                  ListTile(
                    key: ValueKey('contact-episode-${record.id}'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      _episodeSummary(context, record),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (history.length > recent.length)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        context.choose(
                          '${history.length} encounters total · showing latest ${recent.length}',
                          '共 ${history.length} 条互动 · 显示最近 ${recent.length} 条',
                        ),
                        style: const TextStyle(
                          color: softInk,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : ListTile(leading: avatar, title: title, subtitle: subtitle),
    );
  }

  String _episodeSummary(
    BuildContext context,
    CampusRelationshipEpisode record,
  ) {
    if (context.isChinese) {
      return '${record.title.$2} · ${record.action.$2}';
    }
    final fallback = campusNetworkInteractionLabel(
      record.id,
      isChinese: false,
    );
    final title = _englishOnly(record.title.$1, fallback);
    final action = _englishOnly(record.action.$1, fallback);
    return title == action ? title : '$title · $action';
  }

  String _englishOnly(String value, String fallback) =>
      RegExp(r'[\u3400-\u9fff]').hasMatch(value) ? fallback : value;
}

class _RenameContactDialog extends StatefulWidget {
  const _RenameContactDialog({required this.name, required this.onSave});

  final String name;
  final Future<bool> Function(String name) onSave;

  @override
  State<_RenameContactDialog> createState() => _RenameContactDialogState();
}

class _RenameContactDialogState extends State<_RenameContactDialog> {
  late final _name = TextEditingController(text: widget.name);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = relationshipText(_name.text, 24);
    if (name == null) {
      setState(() => _error = context.choose(
          'Enter a name with 1–24 characters.', '请输入 1–24 个字符的名字'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final saved = await widget.onSave(name);
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = context.choose('Name could not be saved.', '名字保存失败');
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(context.choose('Edit name', '编辑名字')),
        content: TextField(
          key: const ValueKey('campus-contact-name-field'),
          controller: _name,
          enabled: !_saving,
          maxLength: 24,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            labelText: context.choose('Name', '名字'),
            errorText: _error,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            key: const ValueKey('campus-contact-name-save'),
            onPressed: _saving ? null : _save,
            child: Text(context.choose('Save', '保存')),
          ),
        ],
      );
}
