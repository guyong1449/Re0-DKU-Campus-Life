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
  'noodlePickup': ('Late-night noodle pickup', '去外卖柜拿晚饭'),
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
  'algoRelay': ('Algorithm relay', '算法接力'),
  'help': ('Helped each other', '互相帮了个忙'),
  'expo': ('Campus expo', '校园展会'),
  'fair': ('Career fair', '招聘会同行'),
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
  });

  final CampusRun run;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final peerIds = <String>{
      ...run.studentHistory.keys.where((id) => !id.startsWith('professor:')),
      ...campusPeers.keys,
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
    for (final history in professorHistory.values) {
      final name = history.last.contact;
      instructors.putIfAbsent(name.$2, () => (name: name, courses: {}));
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
        if (run.studentHistory[id]?.firstOrNull?.contact ??
                campusPeers[id]?.name
            case final name?)
          _PersonRow(
            key: ValueKey('campus-classmate-$id'),
            avatar: CampusContactAvatar(
              CampusBond.friendship,
              size: 46,
              npc: campusPersonStyle(run, 'peer:$id'),
              character: campusPeerCharacter(id),
            ),
            name: local(name),
            history: run.studentHistory[id] ?? const [],
            classmate: true,
          ),
      const SizedBox(height: 12),
      Text(context.choose('Professors', '教授'), style: campusHeading),
      const SizedBox(height: 7),
      if (instructors.isEmpty)
        Text(context.choose('No professors met yet', '还没有认识教授')),
      for (final entry in instructors.entries)
        _PersonRow(
          key: ValueKey('campus-professor-${entry.key}'),
          avatar: CampusContactAvatar(
            CampusBond.mentor,
            size: 46,
            npc: campusPersonStyle(run, 'professor:${entry.key}'),
          ),
          name: local(entry.value.name),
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
    required this.name,
    this.detail = '',
    this.history = const [],
    this.classmate = false,
  });

  final Widget avatar;
  final String name;
  final String detail;
  final List<CampusRelationshipEpisode> history;
  final bool classmate;

  @override
  Widget build(BuildContext context) {
    final title = Text(name, style: campusHeading.copyWith(fontSize: 16));
    final subtitle = detail.isNotEmpty
        ? Text(detail, style: const TextStyle(color: softInk))
        : classmate || history.isNotEmpty
            ? Text(context.choose(
                '${history.length} encounters', '${history.length} 条互动记录'))
            : null;
    final affinity =
        history.fold<int>(0, (total, event) => total + event.affinity);
    final dates = history
        .where((event) =>
            event.romanticOutcome == 'date' ||
            (event.bond == CampusBond.romance &&
                (event.id.startsWith('peerMeal:') ||
                    event.id.startsWith('peerInvite:'))))
        .length;
    final rejections =
        history.where((event) => event.romanticOutcome == 'rejection').length;
    return Card(
      color: panelInk,
      child: classmate || history.isNotEmpty
          ? ExpansionTile(
              key: ValueKey('contact-history-$name'),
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
                        Text(context.choose(
                            'Affinity $affinity', '好感度 $affinity')),
                        Text(context.choose('Dates $dates', '约会 $dates 次')),
                        Text(context.choose(
                            'Rejected $rejections', '被拒 $rejections 次')),
                      ],
                    ),
                  ),
                for (final record in history.reversed)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title:
                        Text(context.choose(record.title.$1, record.title.$2)),
                    subtitle: Text(context.choose(
                      '${record.action.$1}\n${record.success.$1}',
                      '${record.action.$2}\n${record.success.$2}',
                    )),
                  ),
              ],
            )
          : ListTile(leading: avatar, title: title, subtitle: subtitle),
    );
  }
}
