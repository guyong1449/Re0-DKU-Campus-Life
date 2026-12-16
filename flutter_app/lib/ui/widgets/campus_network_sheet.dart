import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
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
import 'campus_faculty_picker.dart';
import 'campus_event_contact.dart';
import 'campus_character_studio.dart';
import 'campus_network_clear_dialog.dart';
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
  String? initialGender,
  CampusNpcStyle? initialNpcStyle,
  CampusContactSpriteOverride? initialSprite,
  CampusCustomPortrait? initialPortrait,
  bool initialIsCrush = false,
  required Future<bool> Function(CampusContactPatch patch) onSave,
  Future<bool> Function()? onReset,
}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _buildCampusContactStudio(
          name: name,
          isClassmate: isClassmate,
          initialRole: initialRole,
          initialLook: initialLook ?? CampusPortraitLook.f01,
          initialGender: initialGender,
          initialNpcStyle: initialNpcStyle,
          initialSprite: initialSprite,
          initialPortrait: initialPortrait,
          initialIsCrush: initialIsCrush,
          onSave: onSave,
          onReset: onReset,
        ),
      ),
    );

class CampusNetworkSheet extends StatefulWidget {
  const CampusNetworkSheet({
    super.key,
    required this.run,
    this.embedded = false,
    this.onRename,
    this.onSocialAction,
    this.onCustomize,
    this.onInvite,
    this.selectableContactIds,
    this.onSelectContact,
  });

  final CampusRun run;
  final bool embedded;
  final Future<bool> Function(String id, String name)? onRename;
  final Future<bool> Function(String, Map<String, dynamic>)? onSocialAction;
  final CampusContactCustomizeCallback? onCustomize;
  final void Function(String targetId, String displayName, bool isProfessor)?
      onInvite;
  final Set<String>? selectableContactIds;
  final ValueChanged<String>? onSelectContact;

  @override
  State<CampusNetworkSheet> createState() => _CampusNetworkSheetState();
}

class _CampusNetworkSheetState extends State<CampusNetworkSheet> {
  bool _showProfessors = false;
  String _classmateTag = 'all';
  bool _savingRelationship = false;

  Future<void> _mapProfessorsFromPack() async {
    if (_savingRelationship || widget.onSocialAction == null) return;
    CampusAudio.playSoftTap();
    final library = await CampusCustomPortraitService.loadPortraitLibrary();
    if (!mounted) return;
    final packs = <String, List<CampusCustomPortrait>>{};
    for (final item in library) {
      final pack = item.packName?.trim();
      if (pack == null || pack.isEmpty || !item.isValid) continue;
      packs.putIfAbsent(pack, () => <CampusCustomPortrait>[]).add(item);
    }
    if (packs.isEmpty) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.choose(
                'No portrait packs found. Import a .campuspack in Portrait Library first.',
                '尚未导入角色包，请先在立绘图库导入 .campuspack。',
              ),
            ),
          ),
        );
      return;
    }
    var selectedPack = packs.keys.first;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final items = packs[selectedPack] ?? const <CampusCustomPortrait>[];
          final planned = planProfessorPackMapping(run, items);
          return AlertDialog(
            title: Text(context.choose('Map Professors from Pack', '按专业包映射教授')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    key: const ValueKey('campus-map-pack-dropdown'),
                    value: selectedPack,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.choose('Portrait Pack', '选择专业包 / 角色包'),
                    ),
                    items: [
                      for (final entry in packs.entries)
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text(
                            '${entry.key} (${entry.value.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedPack = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.choose(
                      'Will map ${planned.length} professor slot(s) in this run (name & chibi sprite only; portraits and role badges stay unchanged).',
                      '将把该包中的姓名与小人外观映射到当前存档的 ${planned.length} 位教授槽位（不覆盖立绘与原有简洁身份标签，立绘可按需单独替换）。',
                    ),
                    style: const TextStyle(fontSize: 12.5, color: softInk),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.choose('Cancel', '取消')),
              ),
              FilledButton(
                key: const ValueKey('campus-map-pack-confirm'),
                onPressed: planned.isEmpty
                    ? null
                    : () => Navigator.of(dialogContext).pop(true),
                child: Text(context.choose('Apply Mapping', '确认映射')),
              ),
            ],
          );
        },
      ),
    );
    if (confirmed != true || !mounted) return;
    final items = packs[selectedPack] ?? const <CampusCustomPortrait>[];
    final planned = planProfessorPackMapping(run, items);
    if (planned.isEmpty) return;
    final mappings = <Map<String, dynamic>>[];
    for (final entry in planned.entries) {
      final portrait = entry.value;
      final clippedName = preferredProfessorPackName(portrait.label);
      final sprite = spriteOverrideFromCustomPortrait(portrait);
      final isWoman = portrait.generatedSprite?.isWoman;
      final patch = CampusContactPatch(
        name: clippedName,
        gender: isWoman == null ? null : (isWoman ? 'woman' : 'man'),
        sprite: sprite,
      );
      mappings.add({
        'contactId': entry.key,
        ...patch.toJson(),
      });
    }
    await _socialAction('batchMapProfessors', {'mappings': mappings});
  }

  bool _isNamedClassmate(String id) =>
      campusRecurringContacts.containsKey(id) ||
      run.isCurrentRoommate(id) ||
      CampusClassmateRoster.isDynamicRoommateSlot(id) ||
      campusPeers.containsKey(id) ||
      id == 'crush' ||
      id.startsWith('crush_') ||
      run.crushIds.contains(id);

  String _displayContactName(
    BuildContext context,
    String id,
    RelationshipCopy fallbackName,
  ) {
    final person = run.person(id);
    if (person.isCustomName || person.isProfessor) {
      return person.displayName(chinese: context.isChinese);
    }
    return campusContactDisplayName(fallbackName, context.isChinese);
  }

  int _peerScore(String id) {
    final hist = run.studentHistory[id] ?? const [];
    final histAffinity = hist.fold<int>(0, (s, e) => s + e.affinity);
    final nodePoints = run.socialNetwork[id]?.familiarityPoints ?? 0;
    return histAffinity > nodePoints ? histAffinity : nodePoints;
  }

  List<String> _sortedMetClassmateIds() {
    final metPeerIds = <String>{
      for (final id in {
        ...run.studentHistory.keys.where(_isNamedClassmate),
        ...campusRecurringContacts.keys,
        run.activeRoommateId,
        ...run.roommateBySession.values,
        ...campusPeers.keys,
        ...run.crushIds,
      })
        if (run.hasMetClassmate(id)) id,
    };
    return metPeerIds.toList()
      ..sort((a, b) {
        final scoreDiff = _peerScore(b).compareTo(_peerScore(a));
        if (scoreDiff != 0) return scoreDiff;
        final lenA = (run.studentHistory[a] ?? const []).length;
        final lenB = (run.studentHistory[b] ?? const []).length;
        return lenB.compareTo(lenA);
      });
  }

  List<MapEntry<String, ({RelationshipCopy name, Set<String> courses})>>
      _sortedKnownInstructors() {
    final instructors = run.metProfessors();
    return instructors.entries.toList()
      ..sort((a, b) {
        final aMentor = run.isResearchMentor(a.key);
        final bMentor = run.isResearchMentor(b.key);
        if (aMentor != bMentor) return aMentor ? -1 : 1;
        return 0;
      });
  }

  String _customizationSummary(BuildContext context, CampusPerson person) {
    final parts = <String>[
      if (person.isCustomName) context.choose('Name', '名字'),
      if (person.customRole != null) context.choose('Role', '身份'),
      if (person.genderOverride != null) context.choose('Gender', '性别'),
      if (person.customLook != null ||
          (person.customSprite != null && !person.customSprite!.isEmpty))
        context.choose('Chibi', '小人'),
      if (person.customPortrait != null && person.customPortrait!.isValid)
        context.choose('Portrait', '立绘'),
    ];
    return parts.join(' · ');
  }

  List<CampusClearableContact> _collectClearableContacts(
    BuildContext context,
  ) {
    final registry = CampusPersonRegistry(run);
    final classmates = <CampusClearableContact>[];
    final seenClassmateIds = <String>{};

    void addClassmate(CampusPerson? person) {
      if (person == null ||
          !person.hasCustomizations ||
          !seenClassmateIds.add(person.id)) {
        return;
      }
      final fallbackName = campusPeers[person.id]?.name ??
          campusRecurringContacts[person.id] ??
          run.classmateName(person.id);
      classmates.add(
        CampusClearableContact(
          id: person.id,
          displayName: _displayContactName(context, person.id, fallbackName),
          isProfessor: false,
          summary: _customizationSummary(context, person),
          bond: CampusBond.friendship,
          npcStyle: campusPersonStyle(run, person.styleKey),
          character: campusPeerCharacter(person.id),
        ),
      );
    }

    for (final id in _sortedMetClassmateIds()) {
      addClassmate(registry.byId(id));
    }
    for (final person in registry.allClassmates()) {
      addClassmate(person);
    }

    final professors = <CampusClearableContact>[];
    final seenProfIds = <String>{};
    for (final entry in _sortedKnownInstructors()) {
      final profId = 'professor:${entry.key}';
      final person = registry.byId(profId);
      if (person == null ||
          !person.hasCustomizations ||
          !seenProfIds.add(person.id)) {
        continue;
      }
      professors.add(
        CampusClearableContact(
          id: person.id,
          displayName: _displayContactName(context, profId, entry.value.name),
          isProfessor: true,
          summary: _customizationSummary(context, person),
          bond: CampusBond.mentor,
          npcStyle: campusPersonStyle(run, profId),
        ),
      );
    }

    return _showProfessors
        ? [...professors, ...classmates]
        : [...classmates, ...professors];
  }

  Future<void> _openSelectiveClearDialog() async {
    if (_savingRelationship || widget.onSocialAction == null) return;
    CampusAudio.playSoftTap();
    final library = await CampusCustomPortraitService.loadPortraitLibrary();
    if (!mounted) return;
    final targets = _collectClearableContacts(context);
    if (targets.isEmpty && library.isEmpty) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.choose(
                'No custom edits to clear',
                '暂无可删除的自定义内容',
              ),
            ),
          ),
        );
      return;
    }
    final result = await showCampusSelectiveClearDialog(
      context,
      targets: targets,
      initialScope: _showProfessors
          ? CampusClearContactScope.professors
          : CampusClearContactScope.classmates,
      portraitLibraryCount: library.length,
    );
    if (result == null || !mounted) return;
    if (result.contactIds.isNotEmpty) {
      final ok = await _socialAction(
        'clearSelectedCampusContactCustomizations',
        {'contactIds': result.contactIds},
      );
      if (!ok || !mounted) return;
    }
    if (result.clearLibrary) {
      await CampusCustomPortraitService.clearPortraitLibrary();
    }
  }

  Future<bool> _socialAction(String action, Map<String, dynamic> args) async {
    if (_savingRelationship || widget.onSocialAction == null) return false;
    setState(() => _savingRelationship = true);
    try {
      return await widget.onSocialAction!(action, args);
    } finally {
      if (mounted) setState(() => _savingRelationship = false);
    }
  }
  final Set<String> _invitedIds = {};

  @override
  void didUpdateWidget(covariant CampusNetworkSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.run.seed != widget.run.seed ||
        oldWidget.run.totalWeekPlayed != widget.run.totalWeekPlayed) {
      _invitedIds.clear();
    }
  }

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
    CampusCustomPortrait? currentPortrait,
    Future<bool> Function()? onReset,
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
          initialGender: run.contactGenderOverride(id),
          initialNpcStyle: currentNpcStyle,
          initialSprite: currentSprite,
          initialPortrait: currentPortrait,
          initialIsCrush: isCrush,
          onSave: (patch) {
            if (saveCustomize != null) {
              return saveCustomize(id, patch);
            }
            return saveRename!(id, patch.name ?? name);
          },
          onReset: onReset,
        );
  }

  Future<void> _confirmAddCrush(String id, String name) async {
    final save = widget.onCustomize;
    if (_savingRelationship || save == null) return;
    const limit = CampusNetworkBalance.maxCrushTargets;
    final isFull = run.crushIds.length >= limit;

    CampusAudio.playSoftTap();
    setState(() => _savingRelationship = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(isFull
              ? context.choose('Crush list is full', '心动对象已满')
              : context.choose('Add a crush', '添加心动对象')),
          content: Text(isFull
              ? context.choose(
                  'You can mark up to $limit people as crushes.',
                  '最多可添加 $limit 位心动对象。',
                )
              : context.choose(
                  'Add $name as a crush?',
                  '将 $name 设为心动对象？',
                )),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(isFull
                  ? context.choose('OK', '知道了')
                  : context.choose('Cancel', '取消')),
            ),
            if (!isFull)
              FilledButton(
                key: const ValueKey('campus-add-crush-confirm'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(context.choose('Add', '添加')),
              ),
          ],
        ),
      );
      if (confirmed == true && mounted && run.crushIds.length < limit) {
        await save(id, const CampusContactPatch(isCrush: true));
      }
    } finally {
      if (mounted) setState(() => _savingRelationship = false);
    }
  }

  Future<void> _findProfessor() async {
    final result = await showCampusFacultyPicker(context, run: run);
    final key = result?.name;
    if (!mounted || key == null || !run.canEmailProfessor(key)) return;
    final id = 'professor:$key';
    final name = run.professorDisplayName(id);
    _sendInvite(context, id, context.choose(name.$1, name.$2), isProfessor: true);
  }

  void _sendInvite(BuildContext context, String id, String name,
      {required bool isProfessor}) {
    if (isProfessor && !run.canEmailProfessor(id)) return;
    CampusAudio.playSoftTap();
    widget.onInvite?.call(id, name, isProfessor);
    // Faculty mail is committed only after an activity has been selected.
    if (isProfessor) return;
    setState(() => _invitedIds.add(id));
    final msg = context.choose(
      'Invited $name · See Campus',
      '已邀约 $name · 见校园活动',
    );
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final professorHistory = {
      for (final entry in run.studentHistory.entries)
        if (entry.key.startsWith('professor:') && entry.value.isNotEmpty)
          entry.key.substring('professor:'.length): entry.value,
    };
    final sortedInstructors = _sortedKnownInstructors();
    String displayContact(String id, RelationshipCopy name) =>
        _displayContactName(context, id, name);
    final sortedPeerIds = _sortedMetClassmateIds();

    bool matchesTag(String id) {
      if (_classmateTag == 'all') return true;
      final person = run.person(id);
      final rel = campusPeerRelationship(run, id);
      final customRole = (person.customRole ?? '').toLowerCase();
      return switch (_classmateTag) {
        'roommate' => run.isCurrentRoommate(id),
        'club' => id == 'mentor_club' ||
            campusPeers.containsKey(id) ||
            customRole.contains('社') ||
            customRole.contains('club'),
        'dating' => rel == PeerRelationship.dating || person.isCrush,
        'classmate' => !run.isCurrentRoommate(id) &&
            rel != PeerRelationship.dating &&
            !person.isCrush,
        _ => true,
      };
    }

    final selectableIds = widget.selectableContactIds;
    final selecting = selectableIds != null;
    final crushTargets = run.crushIds.map(CampusRun.canonicalContactId).toSet();
    final canEditCrush = !selecting && widget.onCustomize != null;
    final filteredPeerIds =
        sortedPeerIds.where(selectableIds?.contains ?? matchesTag).toList();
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
      if (!selecting) SegmentedButton<bool>(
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
      if (!selecting) const SizedBox(height: 10),
      if (selecting || !_showProfessors) ...[
        if (!selecting) Wrap(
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
        if (!selecting && _classmateTag == 'dating' &&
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
        if (selecting && filteredPeerIds.isEmpty)
          Text(
            context.choose('Meet friends through activities first.', '先参加活动认识朋友。'),
            style: limitStyle,
          ),
        for (final (idx, id) in filteredPeerIds.indexed)
          if (campusPeers[id]?.name ??
                  campusRecurringContacts[id] ??
                  (_isNamedClassmate(id) ? run.classmateName(id) : null) ??
                  run.studentHistory[id]?.firstOrNull?.contact
              case final rawName?)
            Builder(builder: (context) {
              final safeName = campusPeers.containsKey(id) ||
                      campusRecurringContacts.containsKey(id) ||
                      run.isCurrentRoommate(id) ||
                      CampusClassmateRoster.isDynamicRoommateSlot(id) ||
                      id == 'crush' ||
                      id.startsWith('crush_')
                  ? run.classmateName(id)
                  : rawName.$1.trim().toLowerCase() ==
                          'student from another major'
                      ? run.classmateName(run.activeRoommateId)
                      : rawName;
              final displayName = displayContact(id, safeName);
              final profile = campusClassmateProfileFor(id);
              final history = run.studentHistory[id] ?? const [];
              final rel = campusPeerRelationship(run, id);
              final markedCrush =
                  crushTargets.contains(CampusRun.canonicalContactId(id));
              final isCrush = rel == PeerRelationship.dating || markedCrush;
              final roleKind = switch (rel) {
                PeerRelationship.dating => CampusRoleKind.dating,
                PeerRelationship.friends => CampusRoleKind.friend,
                _ when isCrush => CampusRoleKind.crush,
                _ when run.isCurrentRoommate(id) => CampusRoleKind.roommate,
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
              final person = run.person(id);
              final npcStyle = campusPersonStyle(run, person.styleKey);
              final customRole = person.customRole;
              final hasCustomRole = customRole != null;
              final shownRole = hasCustomRole ? customRole : roleBadge;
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
                onEdit: selecting ? null : _edit(
                  context,
                  id,
                  displayName,
                  isClassmate: true,
                  currentRole: customRole ?? '',
                  currentLook: npcStyle.namedPortrait,
                  currentNpcStyle: npcStyle,
                  currentSprite: run.customSpriteFor(id),
                  currentPortrait: run.customPortraitFor(id),
                  onReset: widget.onSocialAction != null
                      ? () => widget.onSocialAction!(
                            'resetCampusContact',
                            {'contactId': id},
                          )
                      : null,
                  isCrush: isCrush,
                ),
                crushSelected: canEditCrush ? markedCrush : null,
                onAddCrush: canEditCrush && !markedCrush && !_savingRelationship
                    ? () => _confirmAddCrush(id, displayName)
                    : null,
                invited: _invitedIds.contains(id),
                onInvite: selecting ? null : () =>
                    _sendInvite(context, id, displayName, isProfessor: false),
                onSelect: selecting ? () => widget.onSelectContact?.call(id) : null,
                history: history,
                networkNode: run.socialNetwork[id],
                classmate: true,
              );
            }),
        if (!selecting && widget.onSocialAction != null) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              key: const ValueKey('campus-clear-all-contacts-classmates-btn'),
              onPressed:
                  _savingRelationship ? null : _openSelectiveClearDialog,
              icon: const Icon(Icons.delete_sweep_outlined, size: 16),
              label: Text(
                context.choose('Select to Clear', '自选删除'),
              ),
            ),
          ),
        ],
      ] else ...[
        if (!selecting && widget.onInvite != null) ...[
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            key: const ValueKey('campus-find-professor'),
            onPressed: _savingRelationship ? null : _findProfessor,
            icon: const Icon(Icons.person_search_outlined, size: 19),
            label: Text(context.choose('Find faculty & email', '查找教授并发邮件')),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              context.choose(
                'Professors appear here after you meet them or attend their class.',
                '这里会列出你认识的教授和教过你的老师。',
              ),
              style: const TextStyle(fontSize: 12, color: softInk),
            ),
          ),
        ],
        if (!selecting && widget.onSocialAction != null) ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('campus-map-professors-pack-btn'),
                onPressed: _savingRelationship ? null : _mapProfessorsFromPack,
                icon: const Icon(Icons.auto_fix_high_outlined, size: 16),
                label: Text(
                  context.choose('Map from Pack', '按专业包映射教授'),
                ),
              ),
              if (sortedInstructors.isNotEmpty)
                OutlinedButton.icon(
                  key: const ValueKey('campus-clear-all-contacts-btn'),
                  onPressed:
                      _savingRelationship ? null : _openSelectiveClearDialog,
                  icon: const Icon(Icons.delete_sweep_outlined, size: 16),
                  label: Text(
                    context.choose('Select to Clear', '自选删除'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        for (final (idx, entry) in sortedInstructors.indexed)
          Builder(builder: (context) {
            final profId = 'professor:${entry.key}';
            final displayName = displayContact(profId, entry.value.name);
            final avatarBg = campusAvatarPastels[
                (profId.hashCode.abs() + idx) % campusAvatarPastels.length];
            final profStyle = campusPersonStyle(run, profId);
            final isMentor = run.isResearchMentor(entry.key);
            final canEmail = run.canEmailProfessor(entry.key);
            final inviteLockTooltip = canEmail
                ? null
                : run.hasVisitedProfessorThisWeek
                    ? context.choose(
                        'Visited a professor this week',
                        '本周已找过教授',
                      )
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
              onEdit: _edit(
                context,
                profId,
                displayName,
                currentLook: profStyle.namedPortrait,
                currentNpcStyle: profStyle,
                currentSprite: profStyle.spriteOverride ?? run.customSpriteFor(profId),
                currentPortrait: run.customPortraitFor(profId),
                onReset: widget.onSocialAction != null
                    ? () => widget.onSocialAction!(
                          'resetCampusContact',
                          {'contactId': profId},
                        )
                    : null,
              ),
              invited: _invitedIds.contains(profId),
              onInvite: canEmail
                  ? () => _sendInvite(context, profId, displayName,
                      isProfessor: true)
                  : null,
              inviteLocked: !canEmail,
              inviteLockTooltip: inviteLockTooltip,
              detail: entry.value.courses.isNotEmpty
                  ? entry.value.courses.join(' · ')
                  : isMentor
                      ? context.choose('Academic mentor', '学术导师')
                      : _interactionCount(context, professorHistory[entry.key]?.length ?? 0),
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
        child: CampusContactPortraitView(
          bond,
          size: 42,
          borderRadius: 10,
          npc: npc,
          character: character,
        ),
      );
}
