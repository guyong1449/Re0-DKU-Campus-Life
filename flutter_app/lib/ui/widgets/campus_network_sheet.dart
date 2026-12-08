import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';
import 'campus_event_contact.dart';
import 'campus_portrait.dart';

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
  final sceneId = id.replaceFirst(RegExp(r'^encounter:\d+:\d+:'), '');
  final milestone = CampusMilestoneCopyCatalog.parseSceneId(sceneId);
  if (milestone != null) {
    final level = milestone.level;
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

String _interactionCount(BuildContext context, int count) => context.choose(
      count == 1 ? '1 interaction' : '$count interactions',
      '$count 次互动',
    );

/// Shared contact customization dialog reused by both the People tab and the
/// direct Campus invite sheet.
Future<void> showCampusContactEditor(
  BuildContext context, {
  required String name,
  required bool isClassmate,
  String initialRole = '',
  CampusPortraitLook? initialLook,
  bool initialIsCrush = false,
  required Future<bool> Function({
    required String name,
    String? role,
    String? lookName,
    bool? isCrush,
  }) onSave,
}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _CustomizeContactDialog(
        name: name,
        isClassmate: isClassmate,
        initialRole: initialRole,
        initialLook: initialLook ?? CampusPortraitLook.f01,
        initialIsCrush: initialIsCrush,
        onSave: onSave,
      ),
    );

class CampusNetworkSheet extends StatefulWidget {
  const CampusNetworkSheet({
    super.key,
    required this.run,
    this.embedded = false,
    this.onRename,
    this.onCustomize,
    this.onInvite,
  });

  final CampusRun run;
  final bool embedded;
  final Future<bool> Function(String id, String name)? onRename;
  final Future<bool> Function(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
  })? onCustomize;
  final void Function(String targetId, String displayName, bool isProfessor)?
      onInvite;

  @override
  State<CampusNetworkSheet> createState() => _CampusNetworkSheetState();
}

class _CampusNetworkSheetState extends State<CampusNetworkSheet> {
  bool _showProfessors = false;
  String _classmateTag = 'all';
  final Set<String> _invitedIds = {};

  CampusRun get run => widget.run;
  bool get embedded => widget.embedded;

  VoidCallback? _edit(
    BuildContext context,
    String id,
    String name, {
    bool isClassmate = false,
    String? currentRole,
    CampusPortraitLook? currentLook,
    bool isCrush = false,
  }) {
    final saveCustomize = widget.onCustomize;
    final saveRename = widget.onRename;
    if (saveCustomize == null && saveRename == null) return null;
    return () => showCampusContactEditor(
          context,
          name: name,
          isClassmate: isClassmate && saveCustomize != null,
          initialRole: currentRole ?? '',
          initialLook: currentLook,
          initialIsCrush: isCrush,
          onSave: ({
            required String name,
            String? role,
            String? lookName,
            bool? isCrush,
          }) {
            if (saveCustomize != null) {
              return saveCustomize(
                id,
                name: name,
                role: role,
                lookName: lookName,
                isCrush: isCrush,
              );
            }
            return saveRename!(id, name);
          },
        );
  }

  void _sendInvite(BuildContext context, String id, String name,
      {required bool isProfessor}) {
    CampusAudio.playSoftTap();
    setState(() => _invitedIds.add(id));
    widget.onInvite?.call(id, name, isProfessor);
    final msg = isProfessor
        ? context.choose(
            'Emailed $name · See Campus',
            '已邮件邀约 $name · 见校园活动',
          )
        : context.choose(
            'Invited $name · See Campus',
            '已邀约 $name · 见校园活动',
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
        run.crushIds.contains(id);
    bool hasMetPeer(String id) =>
        (run.studentHistory[id]?.isNotEmpty ?? false) ||
        ((run.socialNetwork[id]?.familiarityPoints ?? 0) > 0) ||
        run.crushIds.contains(id) ||
        run.contactNames.containsKey(id);
    final metPeerIds = <String>{
      for (final id in {
        ...run.studentHistory.keys.where(isNamedClassmate),
        ...campusPeers.keys,
        ...campusRecurringContacts.keys,
        ...run.crushIds,
      })
        if (hasMetPeer(id)) id,
    };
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
    String displayContact(String id, RelationshipCopy name) =>
        run.contactNames[id] ??
        campusContactDisplayName(name, context.isChinese);

    int peerScore(String id) {
      final hist = run.studentHistory[id] ?? const [];
      final histAffinity = hist.fold<int>(0, (s, e) => s + e.affinity);
      final nodePoints =
          run.socialNetwork[id]?.familiarityPoints ??
              0;
      return histAffinity > nodePoints ? histAffinity : nodePoints;
    }

    final sortedPeerIds = metPeerIds.toList()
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
        'dating' =>
          rel == PeerRelationship.dating || run.crushIds.contains(id),
        'classmate' => id != 'roommate' && rel != PeerRelationship.dating,
        _ => true,
      };
    }

    final filteredPeerIds = sortedPeerIds.where(matchesTag).toList();
    const tags = [
      ('all', 'All'),
      ('roommate', 'Roommate'),
      ('club', 'Club'),
      ('classmate', 'Peers'),
      ('dating', 'Crush'),
    ];

    final children = <Widget>[
      if (!embedded) ...[
        const Text('People', style: campusHeading),
        const SizedBox(height: 10),
      ],
      SegmentedButton<bool>(
        key: const ValueKey('campus-network-section-toggle'),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: false,
            icon: Icon(Icons.people_outline_rounded, size: 16),
            label: Text('Classmates'),
          ),
          ButtonSegment(
            value: true,
            icon: Icon(Icons.school_outlined, size: 16),
            label: Text('Faculty'),
          ),
        ],
        selected: {_showProfessors},
        onSelectionChanged: (v) {
          CampusAudio.feedbackForTabSwitch();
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
            for (final (tagId, label) in tags)
              ChoiceChip(
                label: Text(label, style: const TextStyle(fontSize: 11.5)),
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
                  ? context.choose('No classmate records yet', '暂无同学记录')
                  : context.choose('No classmates here', '此分类暂无同学'),
              style: const TextStyle(color: softInk, fontSize: 12.5),
            ),
          ),
        for (final (idx, id) in filteredPeerIds.indexed)
          if (campusPeers[id]?.name ??
                  campusRecurringContacts[id] ??
                  (isNamedClassmate(id) ? run.classmateName(id) : null) ??
                  run.studentHistory[id]?.firstOrNull?.contact
              case final rawName?)
            Builder(builder: (context) {
              final safeName = campusPeers.containsKey(id) ||
                      campusRecurringContacts.containsKey(id) ||
                      id == 'crush' ||
                      id.startsWith('crush_')
                  ? run.classmateName(id)
                  : rawName.$1.trim().toLowerCase() ==
                          'student from another major'
                      ? run.classmateName('zhou')
                      : rawName;
              final displayName = displayContact(id, safeName);
              final profile = campusClassmateProfileFor(id);
              final history = run.studentHistory[id] ?? const [];
              final rel = campusPeerRelationship(run, id);
              final roleBadge = switch (rel) {
                PeerRelationship.dating => 'Dating',
                PeerRelationship.friends => 'Friend',
                _ when id == 'roommate' => 'Roommate',
                _ => 'Classmate',
              };
              final attr = profile == null
                  ? ''
                  : context.choose(
                      '${profile.major.$1} · ${profile.club.$1}',
                      '${profile.major.$2} · ${profile.club.$2}',
                    );
              final count = _interactionCount(context, history.length);
              final subtitleDetail = attr.isEmpty ? count : '$attr · $count';
              final avatarBg = avatarPastels[
                  (id.hashCode.abs() + idx) % avatarPastels.length];
              final npcStyle = campusPersonStyle(
                run,
                CampusMilestoneCopyCatalog.roleForNode(id) == 'crush'
                    ? 'contact-$id'
                    : campusRecurringContacts.containsKey(id)
                        ? 'contact-$id'
                        : 'peer:$id',
              );
              final customRole = run.contactRoles[id];
              final shownRole = (customRole != null && customRole.trim().isNotEmpty)
                  ? customRole.trim()
                  : roleBadge;
              final isCrush =
                  rel == PeerRelationship.dating || run.crushIds.contains(id);
              return _PersonRow(
                key: ValueKey('campus-classmate-$id'),
                id: id,
                roleBadge: shownRole,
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
                onEdit: _edit(
                  context,
                  id,
                  displayName,
                  isClassmate: true,
                  currentRole: customRole ?? '',
                  currentLook: npcStyle.namedPortrait,
                  isCrush: isCrush,
                ),
                invited: _invitedIds.contains(id),
                onInvite: () =>
                    _sendInvite(context, id, displayName, isProfessor: false),
                history: history,
                networkNode: run.socialNetwork[id],
                classmate: true,
              );
            }),
      ] else ...[
        if (instructors.isEmpty)
          Text(context.choose('No faculty records yet', '暂无教授记录')),
        for (final (idx, entry) in instructors.entries.indexed)
          Builder(builder: (context) {
            final profId = 'professor:${entry.key}';
            final displayName = displayContact(profId, entry.value.name);
            final avatarBg = avatarPastels[
                (profId.hashCode.abs() + idx) % avatarPastels.length];
            final profStyle = campusPersonStyle(run, profId);
            return _PersonRow(
              key: ValueKey('campus-professor-${entry.key}'),
              id: profId,
              roleBadge: 'Professor',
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
              networkNode: run.socialNetwork[profId],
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
  static const _cardPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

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
      runSpacing: 5,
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: campusHeading.copyWith(fontSize: 16, height: 1.42)),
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
                fontSize: 10.5,
                height: 1.3,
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
                top: 0,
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
            ? _interactionCount(context, history.length)
            : null;
    final subtitle = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (detailText != null) ...[
          const SizedBox(height: 3),
          Text(detailText,
              style:
                  const TextStyle(color: softInk, fontSize: 14, height: 1.55)),
          const SizedBox(height: 6),
        ],
        Builder(builder: (context) {
          final rawPoints = networkNode?.familiarityPoints ?? 0;
          final effectiveScore = rawPoints > affinity ? rawPoints : affinity;
          final level = (networkNode?.level ?? 0) > _levelFor(effectiveScore)
              ? networkNode!.level
              : _levelFor(effectiveScore);
          final isMax = level >= _levelThresholds.length - 1;
          final floor = _levelThresholds[level];
          final ceil =
              isMax ? _levelThresholds.last : _levelThresholds[level + 1];
          final progress = isMax
              ? 1.0
              : ((effectiveScore - floor) / (ceil - floor)).clamp(0.0, 1.0);
          final lvColor = level >= 4
              ? moneyAccent
              : level >= 1
                  ? alert
                  : softInk;
          return Row(
            children: [
              Tooltip(
                message: isMax
                    ? context.choose('Affinity $effectiveScore (Max Lv.$level)',
                        '好感度 $effectiveScore · Lv.$level 已满')
                    : context.choose(
                        'Affinity $effectiveScore / $ceil (Lv.$level → Lv.${level + 1})',
                        '好感度 $effectiveScore/$ceil · Lv.$level → Lv.${level + 1}'),
                child: Row(
                  key: ValueKey('contact-affinity-$id'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite_rounded, size: 13, color: alert),
                    const SizedBox(width: 3),
                    Text(
                      '$effectiveScore',
                      style: const TextStyle(
                        color: alert,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      isMax ? ' MAX' : '/$ceil',
                      style: const TextStyle(
                        color: softInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: ValueKey('contact-level-$id'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: lvColor.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: lvColor.withValues(alpha: .42)),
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
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: ValueKey('contact-history-$id'),
                leading: avatar,
                title: title,
                subtitle: subtitle,
                tilePadding: _cardPadding,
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
                          context.choose('No interactions yet', '暂无互动'),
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
                            '${_interactionCount(context, history.length)} · ${recent.length} highlights',
                            '${_interactionCount(context, history.length)} · 精选 ${recent.length} 条',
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
          : ListTile(
              contentPadding: _cardPadding,
              leading: avatar,
              title: title,
              subtitle: subtitle,
            ),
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

class _CustomizeContactDialog extends StatefulWidget {
  const _CustomizeContactDialog({
    required this.name,
    required this.isClassmate,
    required this.initialRole,
    required this.initialLook,
    required this.initialIsCrush,
    required this.onSave,
  });

  final String name;
  final bool isClassmate;
  final String initialRole;
  final CampusPortraitLook initialLook;
  final bool initialIsCrush;
  final Future<bool> Function({
    required String name,
    String? role,
    String? lookName,
    bool? isCrush,
  }) onSave;

  @override
  State<_CustomizeContactDialog> createState() =>
      _CustomizeContactDialogState();
}

class _CustomizeContactDialogState extends State<_CustomizeContactDialog> {
  late final _name = TextEditingController(text: widget.name);
  late final _role = TextEditingController(text: widget.initialRole);
  late CampusPortraitLook _look = widget.initialLook;
  late bool _isCrush = widget.initialIsCrush;
  bool _lookChanged = false;
  bool _saving = false;
  String? _error;

  static final _selectableLooks = CampusPortraitLook.values
      .where((l) => !campusReservedPortraitLooks.contains(l))
      .toList(growable: false);

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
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
    final saved = await widget.onSave(
      name: name,
      role: widget.isClassmate ? _role.text.trim() : null,
      lookName: widget.isClassmate && _lookChanged ? _look.name : null,
      isCrush: widget.isClassmate ? _isCrush : null,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = context.choose('Could not save changes.', '保存失败');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rolePresets = context.isChinese
        ? const ['室友', '学习搭子', '科研搭档', '社团同学', '同班同学', '学长/学姐']
        : const [
            'Roommate',
            'Study partner',
            'Research partner',
            'Club mate',
            'Classmate',
            'Senior',
          ];
    return AlertDialog(
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Text(
        widget.isClassmate
            ? context.choose('Customize classmate', '自定义同学身份')
            : context.choose('Edit name', '编辑名字'),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const ValueKey('campus-contact-name-field'),
                controller: _name,
                enabled: !_saving,
                maxLength: 24,
                autofocus: !widget.isClassmate,
                textInputAction: TextInputAction.done,
                onSubmitted: widget.isClassmate ? null : (_) => _save(),
                decoration: InputDecoration(
                  labelText: context.choose('Name', '名字'),
                  errorText: _error,
                ),
              ),
              if (widget.isClassmate) ...[
                const SizedBox(height: 8),
                Text(
                  context.choose('Identity / Tag', '身份标签'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: softInk,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final preset in rolePresets)
                      ChoiceChip(
                        label: Text(preset, style: const TextStyle(fontSize: 11.5)),
                        selected: _role.text.trim() == preset,
                        onSelected: _saving
                            ? null
                            : (_) => setState(() => _role.text = preset),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _role,
                  enabled: !_saving,
                  maxLength: 20,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: context.choose('Custom role', '自定义身份'),
                    hintText: context.choose('e.g. Lab partner', '例如：实验室搭子'),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    context.choose('Set as Crush', '设为心动对象'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: gameInk,
                    ),
                  ),
                  subtitle: Text(
                    context.choose(
                      'Unlocks 1-on-1 walks & romance progression',
                      '可直接在校园约Ta单独散步并推进心动阶段',
                    ),
                    style: const TextStyle(fontSize: 11.5, color: softInk),
                  ),
                  value: _isCrush,
                  activeColor: alert,
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _isCrush = v),
                ),
                const SizedBox(height: 6),
                Text(
                  context.choose('Portrait look', '立绘形象'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: softInk,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectableLooks.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final look = _selectableLooks[index];
                      final selected = look == _look;
                      return GestureDetector(
                        onTap: _saving
                            ? null
                            : () => setState(() {
                                  _look = look;
                                  _lookChanged = true;
                                }),
                        child: Container(
                          width: 58,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: selected ? socialClayMist : surfaceCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? alert : borderDefault,
                              width: selected ? 2.0 : 1.0,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: CampusPortrait(
                              size: 54,
                              appearance: CampusAppearance(portraitLook: look),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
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
}
