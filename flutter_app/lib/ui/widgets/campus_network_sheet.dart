import 'package:flutter/material.dart';

import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_catalog.dart';
import '../campus_audio.dart';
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

class CampusNetworkSheet extends StatefulWidget {
  const CampusNetworkSheet({
    super.key,
    required this.run,
    this.embedded = false,
    this.onRename,
    this.onInvite,
  });

  final CampusRun run;
  final bool embedded;
  final Future<bool> Function(String id, String name)? onRename;
  final void Function(String targetId, String displayName, bool isProfessor)?
      onInvite;

  @override
  State<CampusNetworkSheet> createState() => _CampusNetworkSheetState();
}

class _CampusNetworkSheetState extends State<CampusNetworkSheet> {
  bool _showProfessors = false;
  bool _showUnmetPeers = false;
  String _classmateTag = 'all';
  final Set<String> _invitedIds = {};

  CampusRun get run => widget.run;
  bool get embedded => widget.embedded;

  VoidCallback? _edit(BuildContext context, String id, String name) {
    final save = widget.onRename;
    if (save == null) return null;
    return () => showDialog<void>(
          context: context,
          builder: (_) => _RenameContactDialog(
            name: name,
            onSave: (value) => save(id, value),
          ),
        );
  }

  void _sendInvite(BuildContext context, String id, String name,
      {required bool isProfessor}) {
    CampusAudio.playSoftTap();
    setState(() => _invitedIds.add(id));
    widget.onInvite?.call(id, name, isProfessor);
    final msg = isProfessor
        ? context.choose(
            'Email invitation sent to $name · Visit Campus to meet',
            '已向 $name 发送邮件邀约 · 可前往校园安排见面',
          )
        : context.choose(
            'Invitation sent to $name · Available in Campus activities',
            '已向 $name 发起邀约 · 可在校园活动中响应',
          );
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    bool isNamedClassmate(String id) =>
        campusPeers.containsKey(id) ||
        campusRecurringContacts.containsKey(id) ||
        id == 'crush' ||
        run.crushTargets.containsKey(id);
    bool hasMetPeer(String id) =>
        (run.studentHistory[id]?.isNotEmpty ?? false) ||
        ((run.socialNetwork[id]?.familiarityPoints ?? 0) > 0) ||
        run.crushTargets.containsKey(id) ||
        run.contactNames.containsKey(id);
    final metPeerIds = <String>{
      for (final id in {
        ...run.studentHistory.keys.where(isNamedClassmate),
        ...campusPeers.keys,
        ...campusRecurringContacts.keys,
      })
        if (hasMetPeer(id)) id,
    };
    final unmetPeerIds = <String>{
      for (final id in {...campusPeers.keys, ...campusRecurringContacts.keys})
        if (!metPeerIds.contains(id)) id,
    };
    final peerIds = _showUnmetPeers
        ? {...metPeerIds, ...unmetPeerIds}
        : metPeerIds;
    final professorHistory = {
      for (final entry in run.studentHistory.entries)
        if (entry.key.startsWith('professor:') && entry.value.isNotEmpty)
          entry.key.substring('professor:'.length): entry.value,
    };
    final instructors =
        <String, ({(String, String) name, Set<String> courses})>{};
    for (final course in run.enrolledCourseIds) {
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

    int peerScore(String id) {
      final hist = run.studentHistory[id] ?? const [];
      final histAffinity = hist.fold<int>(0, (s, e) => s + e.affinity);
      final nodePoints =
          (run.socialNetwork[id] ?? run.crushTargets[id])?.familiarityPoints ?? 0;
      return histAffinity > nodePoints ? histAffinity : nodePoints;
    }

    final sortedPeerIds = peerIds.toList()
      ..sort((a, b) {
        final scoreDiff = peerScore(b).compareTo(peerScore(a));
        if (scoreDiff != 0) return scoreDiff;
        final lenA = (run.studentHistory[a] ?? const []).length;
        final lenB = (run.studentHistory[b] ?? const []).length;
        return lenB.compareTo(lenA);
      });

    const avatarPastels = <Color>[
      Color(0xffe0efe6),
      Color(0xffe2ecf7),
      Color(0xfff7e6ea),
      Color(0xffeee6f6),
      Color(0xfff5ecda),
    ];

    bool matchesTag(String id) {
      if (_classmateTag == 'all') return true;
      final profile = campusClassmateProfileFor(id);
      final rel = campusPeerRelationship(run, id);
      return switch (_classmateTag) {
        'roommate' => id == 'roommate',
        'club' =>
          profile != null || id.contains('club') || id.contains('board'),
        'dating' => rel == PeerRelationship.dating ||
            run.crushTargets.containsKey(id),
        'classmate' => id != 'roommate' && rel != PeerRelationship.dating,
        _ => true,
      };
    }

    final filteredPeerIds = sortedPeerIds.where(matchesTag).toList();
    final tags = <(String, String, String)>[
      ('all', 'All', '全部'),
      ('roommate', 'Roommate', '室友'),
      ('club', 'Club', '社团'),
      ('classmate', 'Classmate', '同学'),
      ('dating', 'Dating', '心动'),
    ];

    final children = <Widget>[
      if (!embedded) ...[
        Text(context.choose('People', '校园人物簿'), style: campusHeading),
        const SizedBox(height: 10),
      ],
      SegmentedButton<bool>(
        key: const ValueKey('campus-network-section-toggle'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: false,
            icon: const Icon(Icons.people_outline_rounded, size: 16),
            label: Text(context.choose('Classmates', '同学')),
          ),
          ButtonSegment(
            value: true,
            icon: const Icon(Icons.school_outlined, size: 16),
            label: Text(context.choose('Professors', '教授')),
          ),
        ],
        selected: {_showProfessors},
        onSelectionChanged: (v) {
          CampusAudio.playTabSwitch();
          setState(() => _showProfessors = v.single);
        },
      ),
      const SizedBox(height: 10),
      if (!_showProfessors) ...[
        Wrap(
          key: const ValueKey('campus-network-tag-filter'),
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (tagId, en, zh) in tags)
              ChoiceChip(
                label: Text(context.choose(en, zh),
                    style: const TextStyle(fontSize: 11.5)),
                selected: _classmateTag == tagId,
                visualDensity: VisualDensity.compact,
                onSelected: (_) {
                  CampusAudio.playSoftTap();
                  setState(() => _classmateTag = tagId);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (filteredPeerIds.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              metPeerIds.isEmpty
                  ? context.choose(
                      'No classmates met yet · Meet people through campus events',
                      '暂时还没有结识同学 · 在校园活动中互动后会出现在这里',
                    )
                  : context.choose('No classmates in this view', '这一分类下暂时没有同学'),
              style: const TextStyle(color: softInk, fontSize: 12.5),
            ),
          ),
        if (unmetPeerIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('campus-network-toggle-unmet'),
                onPressed: () =>
                    setState(() => _showUnmetPeers = !_showUnmetPeers),
                icon: Icon(
                  _showUnmetPeers
                      ? Icons.visibility_off_outlined
                      : Icons.people_outline_rounded,
                  size: 16,
                ),
                label: Text(
                  _showUnmetPeers
                      ? context.choose(
                          'Hide unmet classmates', '收起未结识同学')
                      : context.choose(
                          'Show unmet classmates (${unmetPeerIds.length})',
                          '查看未结识同学（${unmetPeerIds.length}）'),
                ),
              ),
            ),
          ),
        for (final (idx, id) in filteredPeerIds.indexed)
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
              final rel = campusPeerRelationship(run, id);
              final roleBadge = switch (rel) {
                PeerRelationship.dating => context.choose('Dating', '交往中'),
                PeerRelationship.friends => context.choose('Friend', '朋友'),
                _ when id == 'roommate' => context.choose('Roommate', '室友'),
                _ => context.choose('Classmate', '同学'),
              };
              final attr = profile == null
                  ? ''
                  : context.choose(
                      '${profile.major.$1} · ${profile.club.$1}',
                      '${profile.major.$2} · ${profile.club.$2}',
                    );
              final count = context.choose(
                  '${history.length} encounters', '${history.length} 条互动记录');
              final subtitleDetail = attr.isEmpty ? count : '$attr · $count';
              final avatarBg = avatarPastels[(id.hashCode.abs() + idx) %
                  avatarPastels.length];
              final npcStyle = campusPersonStyle(
                run,
                campusRecurringContacts.containsKey(id)
                    ? 'contact-$id'
                    : 'peer:$id',
              );
              return _PersonRow(
                key: ValueKey('campus-classmate-$id'),
                id: id,
                roleBadge: roleBadge,
                isWoman: npcStyle.isWoman,
                avatar: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: avatarBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardLine.withValues(alpha: .7)),
                  ),
                  alignment: Alignment.center,
                  child: CampusContactAvatar(
                    CampusBond.friendship,
                    size: 42,
                    npc: npcStyle,
                    character: campusPeerCharacter(id),
                  ),
                ),
                name: displayName,
                detail: subtitleDetail,
                onEdit: _edit(context, id, displayName),
                invited: _invitedIds.contains(id),
                onInvite: () =>
                    _sendInvite(context, id, displayName, isProfessor: false),
                history: history,
                networkNode: run.socialNetwork[id] ?? run.crushTargets[id],
                classmate: true,
              );
            }),
      ] else ...[
        if (instructors.isEmpty)
          Text(context.choose('No professors met yet', '还没有认识教授')),
        for (final (idx, entry) in instructors.entries.indexed)
          Builder(builder: (context) {
            final profId = 'professor:${entry.key}';
            final displayName =
                local(run.contactDisplayName(profId, entry.value.name));
            final avatarBg = avatarPastels[(profId.hashCode.abs() + idx) %
                avatarPastels.length];
            final profStyle = campusPersonStyle(run, profId);
            return _PersonRow(
              key: ValueKey('campus-professor-${entry.key}'),
              id: profId,
              roleBadge: context.choose('Professor', '教授'),
              isWoman: profStyle.isWoman,
              avatar: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: avatarBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardLine.withValues(alpha: .7)),
                ),
                alignment: Alignment.center,
                child: CampusContactAvatar(
                  CampusBond.mentor,
                  size: 42,
                  npc: campusPersonStyle(run, profId),
                ),
              ),
              name: displayName,
              onEdit: _edit(context, profId, displayName),
              invited: _invitedIds.contains(profId),
              onInvite: () =>
                  _sendInvite(context, profId, displayName, isProfessor: true),
              detail: entry.value.courses.isEmpty
                  ? context.choose('Academic mentor', '学术导师')
                  : entry.value.courses.join(' · '),
              history: professorHistory[entry.key] ?? const [],
              expandable: true,
            );
          }),
      ],
    ];
    if (embedded) {
      return Material(
        type: MaterialType.transparency,
        child: Column(
          key: const ValueKey('embedded-campus-network'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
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
    this.roleBadge,
    this.isWoman,
    this.onEdit,
    this.onInvite,
    this.invited = false,
    this.expandable = false,
    required this.name,
    this.detail = '',
    this.history = const [],
    this.networkNode,
    this.classmate = false,
  });

  final Widget avatar;
  final String id;
  final String? roleBadge;
  final bool? isWoman;
  final VoidCallback? onEdit;
  final VoidCallback? onInvite;
  final bool invited;
  final bool expandable;
  final String name;
  final String detail;
  final List<CampusRelationshipEpisode> history;
  final CampusNetworkNode? networkNode;
  final bool classmate;

  static const _levelThresholds = CampusNetworkBalance.levelThresholds;

  int _levelFor(int score) {
    var lv = 0;
    for (var i = 1; i < _levelThresholds.length; i++) {
      if (score >= _levelThresholds[i]) lv = i;
    }
    return lv;
  }

  @override
  Widget build(BuildContext context) {
    final titleRow = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        if (isWoman != null)
          Tooltip(
            message: isWoman!
                ? context.choose('Female', '女')
                : context.choose('Male', '男'),
            child: Container(
              key: ValueKey('campus-gender-$id'),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isWoman!
                    ? const Color(0xffc96b84)
                    : const Color(0xff4a80b5),
              ),
            ),
          ),
        Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: campusHeading.copyWith(fontSize: 16)),
        if (roleBadge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
            decoration: BoxDecoration(
              color: panelLift,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: seafoam.withValues(alpha: .3)),
            ),
            child: Text(
              roleBadge!,
              style: const TextStyle(
                color: seafoam,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
    final title = onEdit == null
        ? titleRow
        : Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 30),
                child: titleRow,
              ),
              PositionedDirectional(
                top: -4,
                end: -4,
                child: IconButton(
                  key: ValueKey('campus-rename-$id'),
                  tooltip: context.choose('Edit name', '编辑名字'),
                  constraints:
                      const BoxConstraints.tightFor(width: 28, height: 28),
                  padding: EdgeInsets.zero,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                ),
              ),
            ],
          );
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
                if (detailText != null) const SizedBox(height: 4),
                Builder(builder: (context) {
                  final rawPoints = networkNode?.familiarityPoints ?? 0;
                  final effectiveScore =
                      rawPoints > affinity ? rawPoints : affinity;
                  final level = (networkNode?.level ?? 0) > _levelFor(effectiveScore)
                      ? networkNode!.level
                      : _levelFor(effectiveScore);
                  final isMax = level >= _levelThresholds.length - 1;
                  final floor = _levelThresholds[level];
                  final ceil =
                      isMax ? _levelThresholds.last : _levelThresholds[level + 1];
                  final progress = isMax
                      ? 1.0
                      : ((effectiveScore - floor) / (ceil - floor))
                          .clamp(0.0, 1.0);
                  final lvColor = level >= 4
                      ? moneyAccent
                      : level >= 1
                          ? alert
                          : softInk;
                  return Row(
                    children: [
                      Tooltip(
                        message: context.choose(
                            'Affinity $affinity', '好感度 $affinity'),
                        child: Row(
                          key: ValueKey('contact-affinity-$id'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.favorite_rounded,
                                size: 13, color: alert),
                            const SizedBox(width: 3),
                            Text(
                              '$affinity',
                              style: const TextStyle(
                                color: alert,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        key: ValueKey('contact-level-$id'),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: lvColor.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: lvColor.withValues(alpha: .42)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              level >= 4
                                  ? Icons.auto_awesome_rounded
                                  : Icons.star_rounded,
                              size: 11,
                              color: lvColor,
                            ),
                            const SizedBox(width: 2.5),
                            Text(
                              'Lv.$level',
                              style: TextStyle(
                                color: lvColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            backgroundColor: cardLine.withValues(alpha: .55),
                            valueColor: AlwaysStoppedAnimation<Color>(lvColor),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ],
          );
    final coreHistory = history.where((e) =>
        e.affinity != 0 ||
        e.romanticOutcome != null ||
        e.id.startsWith('peerInvite:') ||
        e.id.startsWith('peerMeal:') ||
        e.id.startsWith('prof') ||
        e.id.startsWith('extra:'));
    final recent = (coreHistory.isNotEmpty ? coreHistory : history)
        .toList(growable: false)
        .reversed
        .take(3)
        .toList(growable: false);
    final actionAccent = classmate ? seafoam : sky;
    return Card(
      color: panelInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: cardLine, width: .9),
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: classmate || expandable || history.isNotEmpty
          ? Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: ValueKey('contact-history-$id'),
                leading: avatar,
                title: title,
                subtitle: subtitle,
                tilePadding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                children: [
                  const Divider(height: 1, color: borderSubtle),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (classmate)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Color.lerp(surfaceCard, alert, .08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: alert.withValues(alpha: .28),
                              width: .9,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.favorite_border_rounded,
                                  size: 13, color: alert),
                              const SizedBox(width: 4),
                              Text(
                                context.choose('Dates $dates', '约会 $dates 次'),
                                style: const TextStyle(
                                  color: alert,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!classmate && history.isEmpty)
                        Text(
                          context.choose(
                              'No office-hour events yet', '暂无互动事件'),
                          style: const TextStyle(color: softInk, fontSize: 12),
                        ),
                      const Spacer(),
                      if (onInvite != null)
                        OutlinedButton.icon(
                          key: ValueKey('campus-invite-$id'),
                          onPressed: invited ? null : onInvite,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: actionAccent,
                            backgroundColor: invited
                                ? surfaceCardMuted
                                : Color.lerp(surfaceCard, actionAccent, .09),
                            minimumSize: const Size(0, 32),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            side: BorderSide(
                              color: invited
                                  ? cardLine
                                  : actionAccent.withValues(alpha: .46),
                            ),
                          ),
                          icon: Icon(
                            classmate
                                ? (invited
                                    ? Icons.mark_chat_read_outlined
                                    : Icons.chat_bubble_outline_rounded)
                                : (invited
                                    ? Icons.mark_email_read_outlined
                                    : Icons.mail_outline_rounded),
                            size: 14.5,
                          ),
                          label: Text(
                            invited
                                ? (classmate
                                    ? context.choose('Messaged', '已发消息')
                                    : context.choose('Emailed', '已发邮件'))
                                : (classmate
                                    ? context.choose('Message', '发消息')
                                    : context.choose('Email', '发邮件')),
                            style: const TextStyle(
                                fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                    ],
                  ),
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (final record in recent)
                      Container(
                        key: ValueKey('contact-episode-${record.id}'),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: surfaceCard,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderSubtle, width: .9),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: actionAccent.withValues(alpha: .72),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _episodeTitle(context, record),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: gameInk,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (record.affinity != 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                record.affinity > 0
                                    ? '+${record.affinity}'
                                    : '${record.affinity}',
                                style: const TextStyle(
                                  color: alert,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                  if (history.length > recent.length)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          context.choose(
                            '${history.length} encounters · showing ${recent.length} key moments',
                            '共 ${history.length} 次互动 · 仅展示最近 ${recent.length} 条核心事件',
                          ),
                          style: const TextStyle(
                            color: softInk,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            )
          : ListTile(leading: avatar, title: title, subtitle: subtitle),
    );
  }

  String _episodeTitle(
    BuildContext context,
    CampusRelationshipEpisode record,
  ) {
    if (context.isChinese) {
      return record.title.$2.trim().isNotEmpty
          ? record.title.$2
          : record.action.$2;
    }
    final fallback = campusNetworkInteractionLabel(
      record.id,
      isChinese: false,
    );
    return _englishOnly(record.title.$1, fallback);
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
