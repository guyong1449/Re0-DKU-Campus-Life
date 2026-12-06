import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/engine/campus_catalog.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';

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

  static const _labels = <String, (String, String)>{
    'roommate': ('Roommate / gaming buddy', '室友 / 游戏搭子'),
    'study_partner': ('Major study partner', '同专业学习伙伴'),
    'crush': ('Crush', '心动对象'),
    'senior': ('Senior student', '耀眼的学长 / 学姐'),
    'rival': ('Class rival', '同届天花板 / 竞争者'),
    'mentor_club': (
      'Professors, mentors, TAs, and club friends',
      '教授 / 导师 / 助教与社团熟人'
    ),
  };

  @override
  Widget build(BuildContext context) {
    final peerIds = <String>{...run.studentHistory.keys, ...campusPeers.keys};
    final instructors =
        <String, ({(String, String) name, Set<String> courses})>{};
    for (final course in <String>{...run.enrolledCourseIds, ...run.courses}) {
      final name = run.instructor(course);
      instructors
          .putIfAbsent(name.$2, () => (name: name, courses: {}))
          .courses
          .add(course);
    }
    for (final name in run.professorEncounters.values) {
      instructors.putIfAbsent(name.$2, () => (name: name, courses: {}));
    }
    if (run.hasResearchMentor) {
      final name = run.contact(CampusBond.mentor);
      instructors.putIfAbsent(name.$2, () => (name: name, courses: {}));
    }
    String local((String, String) name) => context.choose(name.$1, name.$2);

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
        ),
      const SizedBox(height: 10),
      ExpansionTile(
        key: const ValueKey('campus-relationship-progress'),
        title: Text(context.choose('Relationship progress', '关系进度')),
        children: [
          for (final entry in _labels.entries)
            _NetworkCard(
              id: entry.key,
              label: context.choose(entry.value.$1, entry.value.$2),
              node: run.socialNetwork[entry.key] ?? CampusNetworkNode(),
              crushTargets: entry.key == 'crush' ? run.crushTargets : const {},
            ),
        ],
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
  });

  final Widget avatar;
  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) => Card(
        color: panelInk,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(children: [
            avatar,
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: campusHeading.copyWith(fontSize: 16)),
                  if (detail.isNotEmpty)
                    Text(detail, style: const TextStyle(color: softInk)),
                ],
              ),
            ),
          ]),
        ),
      );
}

class _NetworkCard extends StatelessWidget {
  const _NetworkCard({
    required this.id,
    required this.label,
    required this.node,
    required this.crushTargets,
  });

  final String id;
  final String label;
  final CampusNetworkNode node;
  final Map<String, CampusNetworkNode> crushTargets;

  @override
  Widget build(BuildContext context) => Card(
        key: ValueKey('network-$id'),
        color: panelInk,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(label, style: campusHeading)),
              Text('Lv${node.level}/6',
                  style: const TextStyle(
                      color: seafoam, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 7),
            LinearProgressIndicator(
              value: node.level == 6 ? 1 : (node.familiarityPoints % 20) / 20,
              minHeight: 7,
              color: seafoam,
              backgroundColor: panelLift,
              borderRadius: BorderRadius.circular(20),
            ),
            if (node.recentInteractions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                  '${context.choose('Recent', '最近')}：'
                  '${node.recentInteractions.reversed.take(3).map((id) => _interactionName(context, id)).join(' · ')}',
                  style: const TextStyle(color: softInk)),
            ],
            if (crushTargets.isNotEmpty) ...[
              const Divider(height: 20),
              for (final target in crushTargets.entries)
                Text(
                    '${_crushName(context, target.key)} · Lv${target.value.level} · '
                    '${target.value.familiarityPoints} ${context.choose('points', '点')}'),
            ],
          ]),
        ),
      );

  String _crushName(BuildContext context, String id) {
    final match = RegExp(r'^crush_(\d+)$').firstMatch(id);
    final label = context.choose('Crush', '心动对象');
    return match == null ? label : '$label ${match.group(1)}';
  }

  String _interactionName(BuildContext context, String id) => context.isChinese
      ? campusNetworkInteractionLabel(id, isChinese: true)
      : campusNetworkInteractionLabel(id, isChinese: false);
}
