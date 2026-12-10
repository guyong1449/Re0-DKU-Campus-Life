import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/engine/campus_balance_config.dart';
import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/events/event_registry.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart';
import 'campus_event_contact.dart';
import 'campus_character_studio.dart';
import 'campus_relationship_panel.dart' show PeerRelationshipChoice;
import 'campus_role_badge.dart';

part 'campus_network_person_row.dart';
part 'campus_network_contact_dialog.dart';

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
  CampusNpcStyle? initialNpcStyle,
  CampusContactSpriteOverride? initialSprite,
  bool initialIsCrush = false,
  required Future<bool> Function({
    required String name,
    String? role,
    String? lookName,
    bool? isCrush,
    CampusContactSpriteOverride? sprite,
  }) onSave,
}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _buildCampusContactStudio(
          name: name,
          isClassmate: isClassmate,
          initialRole: initialRole,
          initialLook: initialLook ?? CampusPortraitLook.f01,
          initialNpcStyle: initialNpcStyle,
          initialSprite: initialSprite,
          initialIsCrush: initialIsCrush,
          onSave: onSave,
        ),
      ),
    );

class CampusNetworkSheet extends StatefulWidget {
  const CampusNetworkSheet({
    super.key,
    required this.run,
    this.roommateIsWoman,
    this.embedded = false,
    this.onRename,
    this.onSocialAction,
    this.onCustomize,
    this.onInvite,
  });

  final CampusRun run;
  final bool? roommateIsWoman;
  final bool embedded;
  final Future<bool> Function(String id, String name)? onRename;
  final Future<bool> Function(String, Map<String, dynamic>)? onSocialAction;
  final Future<bool> Function(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
    CampusContactSpriteOverride? sprite,
  })? onCustomize;
  final void Function(String targetId, String displayName, bool isProfessor)?
      onInvite;

  @override
  State<CampusNetworkSheet> createState() => _CampusNetworkSheetState();
}

class _CampusNetworkSheetState extends State<CampusNetworkSheet> {
  bool _showProfessors = false;
  String _classmateTag = 'all';
  bool _savingRelationship = false;

  Future<void> _socialAction(String action, Map<String, dynamic> args) async {
    if (_savingRelationship || widget.onSocialAction == null) return;
    setState(() => _savingRelationship = true);
    try {
      await widget.onSocialAction!(action, args);
    } finally {
      if (mounted) setState(() => _savingRelationship = false);
    }
  }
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
    CampusNpcStyle? currentNpcStyle,
    CampusContactSpriteOverride? currentSprite,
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
          initialNpcStyle: currentNpcStyle,
          initialSprite: currentSprite,
          initialIsCrush: isCrush,
          onSave: ({
            required String name,
            String? role,
            String? lookName,
            bool? isCrush,
            CampusContactSpriteOverride? sprite,
          }) {
            if (saveCustomize != null) {
              return saveCustomize(
                id,
                name: name,
                role: role,
                lookName: lookName,
                isCrush: isCrush,
                sprite: sprite,
              );
            }
            return saveRename!(id, name);
          },
        );
  }

  void _sendInvite(BuildContext context, String id, String name,
      {required bool isProfessor}) {
    if (isProfessor && !run.canEmailProfessor(id)) return;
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
        campusRecurringContacts.containsKey(id) ||
        (campusPeers.containsKey(id) &&
            !CampusClassmateRoster.legacyPeerToCore.containsKey(id)) ||
        id == 'crush' ||
        id.startsWith('crush_') ||
        run.crushIds.contains(id);
    final metPeerIds = <String>{
      for (final id in {
        ...run.studentHistory.keys.where(isNamedClassmate),
        ...campusRecurringContacts.keys,
        for (final id in campusPeers.keys)
          if (!CampusClassmateRoster.legacyPeerToCore.containsKey(id)) id,
        ...run.crushIds,
      })
        if (run.hasMetClassmate(id)) id,
    };
    final professorHistory = {
      for (final entry in run.studentHistory.entries)
        if (entry.key.startsWith('professor:') && entry.value.isNotEmpty)
          entry.key.substring('professor:'.length): entry.value,
    };
    final instructors = run.knownProfessors();
    final mentorKey = run.researchMentorKey;
    final sortedInstructors = instructors.entries.toList();
    if (run.hasStartedResearch && mentorKey != null) {
      sortedInstructors.sort((a, b) {
        final aMentor = a.key == mentorKey;
        final bMentor = b.key == mentorKey;
        if (aMentor != bMentor) return aMentor ? -1 : 1;
        return 0;
      });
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

    bool matchesTag(String id) {
      if (_classmateTag == 'all') return true;
      final rel = campusPeerRelationship(run, id);
      final customRole = (run.contactRoles[id] ?? '').toLowerCase();
      return switch (_classmateTag) {
        'roommate' => id == 'roommate',
        'club' => id == 'mentor_club' ||
            (campusPeers.containsKey(id) &&
                !CampusClassmateRoster.legacyPeerToCore.containsKey(id)) ||
            customRole.contains('社') ||
            customRole.contains('club'),
        'dating' =>
          rel == PeerRelationship.dating || run.crushIds.contains(id),
        'classmate' => id != 'roommate' &&
            rel != PeerRelationship.dating &&
            !run.crushIds.contains(id),
        _ => true,
      };
    }

    final filteredPeerIds = sortedPeerIds.where(matchesTag).toList();
    final partnerCount = run.romancePartnerIds.length;
    final limitStyle = Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: softInk,
    );
    final tags = [
      ('all', 'All', seafoam, academicMist),
      (
        'roommate',
        CampusRoleKind.roommate.defaultLabel,
        CampusRoleKind.roommate.ink,
        CampusRoleKind.roommate.mist,
      ),
      (
        'club',
        CampusRoleKind.club.defaultLabel,
        CampusRoleKind.club.ink,
        CampusRoleKind.club.mist,
      ),
      (
        'classmate',
        'Peers',
        CampusRoleKind.classmate.ink,
        CampusRoleKind.classmate.mist,
      ),
      (
        'dating',
        CampusRoleKind.crush.defaultLabel,
        CampusRoleKind.crush.ink,
        CampusRoleKind.crush.mist,
      ),
    ];

    final children = <Widget>[
      if (!embedded) ...[
        Text(context.choose('People', '人际'), style: campusHeading),
        const SizedBox(height: 10),
      ],
      SegmentedButton<bool>(
        key: const ValueKey('campus-network-section-toggle'),
        showSelectedIcon: false,
        style: campusSegmentedButtonStyle(),
        segments: [
          ButtonSegment(
            value: false,
            icon: const Icon(Icons.people_outline_rounded, size: 16),
            label: Text(context.choose('Classmates', '同学')),
          ),
          ButtonSegment(
            value: true,
            icon: const Icon(Icons.school_outlined, size: 16),
            label: Text(context.choose('Faculty', '教授')),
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
            for (final (tagId, label, accent, selectedFill) in tags)
              CampusChoiceChip(
                label: label,
                selected: _classmateTag == tagId,
                accent: accent,
                selectedFill: selectedFill,
                fontWeight: FontWeight.w500,
                selectedFontWeight: FontWeight.w500,
                onSelected: (_) {
                  CampusAudio.playSoftTap();
                  setState(() => _classmateTag = tagId);
                },
              ),
          ],
        ),
        if (_classmateTag == 'dating' &&
            widget.onSocialAction != null &&
            run.phase == CampusPhase.plan)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                context.choose('Partner limit', '人数上限'),
                style: limitStyle,
              ),
              DropdownButton<int>(
                key: const ValueKey('campus-romance-limit'),
                value: run.romancePartnerLimit,
                style: limitStyle,
                iconSize: 18,
                iconEnabledColor: softInk,
                underline: const SizedBox.shrink(),
                items: [
                  for (var limit = 1;
                      limit <= CampusNetworkBalance.maxRomancePartnerLimit;
                      limit++)
                    DropdownMenuItem(
                      value: limit,
                      enabled: limit >= partnerCount,
                      child: Text(limit.toString()),
                    ),
                ],
                onChanged: _savingRelationship || partnerCount > CampusNetworkBalance.maxRomancePartnerLimit
                    ? null
                    : (limit) {
                        if (limit != null && limit != run.romancePartnerLimit) {
                          _socialAction('setRomancePartnerLimit', {'limit': limit});
                        }
                      },
              ),
            ],
          ),
        const SizedBox(height: 8),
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
                      ? run.classmateName('roommate')
                      : rawName;
              final displayName = displayContact(id, safeName);
              final profile = campusClassmateProfileFor(id);
              final history = run.studentHistory[id] ?? const [];
              final rel = campusPeerRelationship(run, id);
              final isCrush =
                  rel == PeerRelationship.dating || run.crushIds.contains(id);
              final roleKind = switch (rel) {
                PeerRelationship.dating => CampusRoleKind.dating,
                PeerRelationship.friends => CampusRoleKind.friend,
                _ when isCrush => CampusRoleKind.crush,
                _ when id == 'roommate' => CampusRoleKind.roommate,
                _ => CampusRoleKind.classmate,
              };
              final roleBadge = roleKind.defaultLabel;
              final attr = profile == null
                  ? ''
                  : context.choose(
                      '${profile.major.$1} · ${profile.club.$1}',
                      '${profile.major.$2} · ${profile.club.$2}',
                    );
              final count = _interactionCount(context, history.length);
              final subtitleDetail = attr.isEmpty ? count : '$attr · $count';
              final avatarBg = campusAvatarPastels[
                  (id.hashCode.abs() + idx) % campusAvatarPastels.length];
              final npcStyle = campusPersonStyle(
                run,
                CampusMilestoneCopyCatalog.roleForNode(id) == 'crush'
                    ? 'contact-$id'
                    : campusRecurringContacts.containsKey(id)
                        ? 'contact-$id'
                        : 'peer:$id',
                roommateIsWoman: widget.roommateIsWoman,
              );
              final customRole = run.contactRoles[id];
              final hasCustomRole =
                  customRole != null && customRole.trim().isNotEmpty;
              final shownRole = hasCustomRole ? customRole.trim() : roleBadge;
              return _PersonRow(
                key: ValueKey('campus-classmate-$id'),
                id: id,
                roleBadge: shownRole,
                roleKind: hasCustomRole ? CampusRoleKind.custom : roleKind,
                roleAccent: hasCustomRole ? roleKind.ink : null,
                roleMist: hasCustomRole ? roleKind.mist : null,
                roleIcon: hasCustomRole
                    ? (isCrush ? Icons.favorite_border_rounded : roleKind.icon)
                    : null,
                relationshipChoice: widget.onSocialAction != null &&
                        campusCanChooseRelationship(run, id)
                    ? PeerRelationshipChoice(
                        run: run,
                        person: id,
                        enabled: !_savingRelationship,
                        onChoice: (choice) => _socialAction('peerRelationship', {
                          'person': id,
                          'choice': choice,
                        }),
                      )
                    : null,
                isWoman: npcStyle.isWoman,
                avatar: _NetworkAvatarFrame(
                  backgroundColor: avatarBg,
                  bond: CampusBond.friendship,
                  npc: npcStyle,
                  character: campusPeerCharacter(id),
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
                  currentNpcStyle: npcStyle,
                  currentSprite: run.customSpriteFor(id),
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
        for (final (idx, entry) in sortedInstructors.indexed)
          Builder(builder: (context) {
            final profId = 'professor:${entry.key}';
            final displayName = displayContact(profId, entry.value.name);
            final avatarBg = campusAvatarPastels[
                (profId.hashCode.abs() + idx) % campusAvatarPastels.length];
            final profStyle = campusPersonStyle(run, profId);
            final isMentor =
                (run.hasStartedResearch && entry.key == mentorKey) ||
                    (run.hasResearchMentor &&
                        entry.key == run.contact(CampusBond.mentor).$2);
            final canEmail = run.canEmailProfessor(entry.key);
            final inviteLockTooltip = canEmail
                ? null
                : run.hasVisitedProfessorThisWeek
                    ? context.choose(
                        'Visited a professor this week',
                        '本周已找过教授',
                      )
                    : run.isProfessorMentorLocked(entry.key)
                        ? context.choose('Research mentor only', '仅限科研导师')
                        : null;
            final profRoleKind =
                isMentor ? CampusRoleKind.mentor : CampusRoleKind.professor;
            return _PersonRow(
              key: ValueKey('campus-professor-${entry.key}'),
              id: profId,
              roleBadge: profRoleKind.defaultLabel,
              roleKind: profRoleKind,
              isWoman: profStyle.isWoman,
              avatar: _NetworkAvatarFrame(
                backgroundColor: avatarBg,
                bond: CampusBond.mentor,
                npc: profStyle,
              ),
              name: displayName,
              onEdit: _edit(context, profId, displayName),
              invited: _invitedIds.contains(profId),
              onInvite: canEmail
                  ? () => _sendInvite(context, profId, displayName,
                      isProfessor: true)
                  : null,
              inviteLocked: !canEmail,
              inviteLockTooltip: inviteLockTooltip,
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

class _NetworkAvatarFrame extends StatelessWidget {
  const _NetworkAvatarFrame({
    required this.backgroundColor,
    required this.bond,
    required this.npc,
    this.character,
  });

  final Color backgroundColor;
  final CampusBond bond;
  final CampusNpcStyle npc;
  final CampusCharacter? character;

  @override
  Widget build(BuildContext context) => Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardLine.withValues(alpha: .7)),
        ),
        alignment: Alignment.center,
        child: CampusContactAvatar(
          bond,
          size: 42,
          npc: npc,
          character: character,
        ),
      );
}
