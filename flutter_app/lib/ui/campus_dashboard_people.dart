import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../domain/engine/campus_activity_tab_map.dart';
import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_copy_config.dart' show CampusClassmateRoster;
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_relationship.dart';
import '../domain/models/campus_run.dart';
import 'campus_audio.dart';
import 'campus_dashboard_action_option.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_session.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_dashboard_people_crush_picker.dart';
import 'widgets/campus_friend_activity_picker.dart';
import 'widgets/campus_dashboard_people_invite_sheet.dart';
import 'widgets/campus_dashboard_people_invite_rows.dart'
    show CampusInviteClassmate, CampusInviteProfessor;
import 'widgets/campus_event_contact.dart';
import 'widgets/campus_role_badge.dart' show CampusInviteBadge;

class CampusDashboardPeople {
  const CampusDashboardPeople({
    required ValueGetter<CampusAppearance> appearance,
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required ValueChanged<int> selectTab,
    required this.context,
    required ValueGetter<
            Future<bool> Function(String id,
                {String? name,
                String? role,
                String? lookName,
                bool? isCrush,
                CampusContactSpriteOverride? sprite})?>
        customizeDispatch,
    required ValueGetter<CampusRun> run,
    required Future<void> Function(CampusDashboardActionOption selected,
            {int? taskCardId, String? targetContactId})
        startAction,
    required void Function(VoidCallback) updateDashboard,
    required CampusDashboardWeekSession weekSession,
  })  : _getAppearance = appearance,
        _getBusy = busy,
        _chromeSession = chromeSession,
        _selectTab = selectTab,
        _getCustomizeDispatch = customizeDispatch,
        _getRun = run,
        _startAction = startAction,
        _updateDashboard = updateDashboard,
        _weekSession = weekSession;

  final ValueGetter<CampusAppearance> _getAppearance;
  final ValueGetter<bool> _getBusy;
  final BuildContext context;
  final CampusDashboardChromeSession _chromeSession;
  final ValueChanged<int> _selectTab;
  final ValueGetter<
      Future<bool> Function(String id,
          {String? name,
          String? role,
          String? lookName,
          bool? isCrush,
          CampusContactSpriteOverride? sprite})?> _getCustomizeDispatch;
  final ValueGetter<CampusRun> _getRun;
  final Future<void> Function(CampusDashboardActionOption selected,
      {int? taskCardId, String? targetContactId}) _startAction;
  final void Function(VoidCallback) _updateDashboard;
  final CampusDashboardWeekSession _weekSession;

  bool get _busy => _getBusy();
  Future<bool> Function(String id,
      {String? name,
      String? role,
      String? lookName,
      bool? isCrush,
      CampusContactSpriteOverride? sprite})? get _customizeDispatch => _getCustomizeDispatch();
  CampusRun get run => _getRun();

  Future<bool> customizeContact(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
    CampusContactSpriteOverride? sprite,
  }) async {
    final persist = _customizeDispatch;
    final changed = persist == null ||
        await persist(
          id,
          name: name,
          role: role,
          lookName: lookName,
          isCrush: isCrush,
          sprite: sprite,
        );
    if (changed && context.mounted) {
      _updateDashboard(() {
        if (persist == null) {
          run.applyContactCustomization(
            id,
            name: name,
            role: role,
            lookName: lookName,
            isCrush: isCrush,
            sprite: sprite,
          );
        }
      });
    }
    return changed;
  }

  void invitePersonDirectly({
    required String targetId,
    required String displayName,
    required bool isProfessor,
    required bool isCrush,
  }) {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    if (isProfessor && !run.canEmailProfessor(targetId)) return;
    unawaited(_invitePersonWithActivityChoice(
      targetId: targetId,
      displayName: displayName,
      isProfessor: isProfessor,
      isCrush: isCrush,
    ));
  }

  Future<void> _invitePersonWithActivityChoice({
    required String targetId,
    required String displayName,
    required bool isProfessor,
    required bool isCrush,
  }) async {
    final chosen = await showCampusFriendActivityPicker(
      context,
      run: run,
      displayName: displayName,
      isProfessor: isProfessor,
      isCrush: isCrush,
    );
    if (!context.mounted || chosen == null) return;
    final resolvedTarget = isProfessor
        ? (targetId.startsWith('professor:') ? targetId : 'professor:$targetId')
        : targetId;
    await _startAction(chosen, targetContactId: resolvedTarget);
  }

  bool get hasUnlockedClassmates => {
        ...campusRecurringContacts.keys,
        for (final id in campusPeers.keys)
          if (!CampusClassmateRoster.legacyPeerToCore.containsKey(id)) id,
        ...run.crushIds,
      }.any(run.hasMetClassmate);

  Future<void> pickFriendForActivity(CampusDashboardActionOption option) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final classmates = _unlockedClassmates(context);
    if (classmates.isEmpty) {
      if (option.sceneSource == 'dormCoop') return;
      await _startAction(option);
      return;
    }
    final pickedId = await showCampusBringFriendPicker(
      context,
      run: run,
      appearance: _getAppearance(),
      activityTitle: option.title,
      friends: [
        for (final c in classmates) (id: c.id, name: c.name, isCrush: c.isCrush),
      ],
    );
    if (!context.mounted || pickedId == null) return;
    await _startAction(option, targetContactId: pickedId);
  }

  List<CampusInviteClassmate> _mealFriends() {
    final unlocked = _unlockedClassmates(context);
    final nonCrush = unlocked.where((person) => !person.isCrush).toList();
    return nonCrush.isNotEmpty ? nonCrush : unlocked;
  }

  void openFriendMeal(CampusDashboardActionOption option, {int? taskCardId}) {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final friends = _mealFriends();
    final contactId = friends.isEmpty
        ? null
        : friends[Random().nextInt(friends.length)].id;
    _updateDashboard(() {
      _chromeSession.friendMeal = (
        option: option, taskCardId: taskCardId,
        week: run.totalWeekPlayed, contactId: contactId,
      );
      _chromeSession.peopleOpenRequest++;
    });
    _selectTab(CampusTab.collection.index);
  }

  Widget? friendMealPicker() {
    final request = _chromeSession.friendMeal;
    if (request == null || request.week != run.totalWeekPlayed) return null;
    final friends = _mealFriends();
    final selected = friends.where((p) => p.id == request.contactId).firstOrNull ?? friends.firstOrNull;
    final canInvite = !_busy && !_weekSession.weekendPromptScheduled;
    void close() => _updateDashboard(() => _chromeSession.friendMeal = null);
    return Panel(
      key: const ValueKey('campus-friend-meal-picker'),
      color: panelInk,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(request.option.title, style: campusAction),
          if (friends.isNotEmpty)
            DropdownButton<String>(
              key: const ValueKey('campus-friend-meal-contact'),
              isExpanded: true,
              value: selected?.id,
              items: [
                for (final friend in friends)
                  DropdownMenuItem(value: friend.id, child: Text(friend.name)),
              ],
              onChanged: (id) => _updateDashboard(() {
                _chromeSession.friendMeal = (
                  option: request.option, taskCardId: request.taskCardId,
                  week: request.week, contactId: id,
                );
              }),
            ),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: close,
                child: Text(context.choose('Cancel', '取消')),
              ),
              FilledButton(
                  key: const ValueKey('campus-friend-meal-confirm'),
                  onPressed: !canInvite ? null : () {
                    if (_busy || _weekSession.weekendPromptScheduled) return;
                    if (friends.isEmpty) {
                      close();
                      _selectTab(CampusTab.campus.index);
                      return;
                    }
                    if (_busy || _weekSession.weekendPromptScheduled) return;
                    close();
                    _selectTab(CampusTab.campus.index);
                    unawaited(_startAction(
                      request.option,
                      taskCardId: request.taskCardId,
                      targetContactId: selected?.id,
                    ));
                  },
                  child: Text(friends.isEmpty ? context.choose('Join activities', '去参加活动') : context.choose('Invite', '发出邀请')),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openPeopleInviteSheet(
    BuildContext context, {
    String? title,
    bool showClassmates = true,
    bool showProfessors = true,
  }) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final classmates = showClassmates
        ? _unlockedClassmates(context)
        : const <CampusInviteClassmate>[];
    final professors = showProfessors
        ? _unlockedProfessors(context)
        : const <CampusInviteProfessor>[];
    if (classmates.isEmpty && professors.isEmpty) return;
    await showCampusPeopleInviteSheet(
      context,
      readClassmates: _unlockedClassmates,
      readProfessors: _unlockedProfessors,
      readRun: _getRun,
      readAppearance: _getAppearance,
      onInvite: invitePersonDirectly,
      onCustomize: customizeContact,
      title: title,
      showClassmates: showClassmates,
      showProfessors: showProfessors,
    );
  }

  Widget campusPeopleInvitePanel(BuildContext context, {String? areaId}) {
    final professorOnly =
        areaId == CampusActivityTab.study || areaId == CampusActivityTab.research;
    final classmateOnly = areaId == CampusActivityTab.friends;
    final classmates = professorOnly
        ? const <CampusInviteClassmate>[]
        : _unlockedClassmates(context);
    final professors = classmateOnly
        ? const <CampusInviteProfessor>[]
        : _unlockedProfessors(context);
    if (classmates.isEmpty && professors.isEmpty) {
      return const SizedBox.shrink();
    }
    final totalCount = classmates.length + professors.length;
    final inviter = classmates.where((p) => p.hasInvite).firstOrNull;
    final IconData leadingIcon;
    final Color leadingColor;
    final String heading;
    final String? sheetTitle;
    if (professorOnly) {
      leadingIcon = Icons.mail_outline_rounded;
      leadingColor = sky;
      heading = run.hasStartedResearch
          ? context.choose('Email research mentor', '写邮件给导师')
          : context.choose('Email a professor', '写邮件给教授');
      sheetTitle = heading;
    } else if (classmateOnly) {
      leadingIcon = Icons.chat_bubble_outline_rounded;
      leadingColor = alert;
      heading = inviter != null
          ? context.choose(
              '${inviter.name} · Message a friend ($totalCount)',
              '${inviter.name} · 给朋友发消息（$totalCount）',
            )
          : context.choose(
              'Message a friend ($totalCount)',
              '给朋友发消息（$totalCount）',
            );
      sheetTitle = context.choose('Message a friend', '给朋友发消息');
    } else {
      leadingIcon = Icons.people_outline_rounded;
      leadingColor = alert;
      heading = inviter != null
          ? context.choose(
              '${inviter.name} · People you know ($totalCount)',
              '${inviter.name} · 认识的人（$totalCount）',
            )
          : context.choose(
              'People you know ($totalCount)',
              '认识的人（$totalCount）',
            );
      sheetTitle = null;
    }
    final professorLockedThisWeek =
        professorOnly && run.hasVisitedProfessorThisWeek;
    return Panel(
      key: const ValueKey('campus-people-invite-panel'),
      color: professorLockedThisWeek ? surfaceCardMuted : panelInk,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const ValueKey('campus-people-invite-toggle'),
            borderRadius: BorderRadius.circular(8),
            onTap: professorLockedThisWeek
                ? null
                : () {
                    CampusAudio.feedbackForTabSwitch();
                    unawaited(_openPeopleInviteSheet(
                      context,
                      title: sheetTitle,
                      showClassmates: !professorOnly,
                      showProfessors: !classmateOnly,
                    ));
                  },
            child: Opacity(
              opacity: professorLockedThisWeek ? 0.62 : 1.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      leadingIcon,
                      size: 18,
                      color: professorLockedThisWeek ? softInk : leadingColor,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (inviter != null) const CampusInviteBadge(),
                          Text(
                            heading,
                            style: campusHeading.copyWith(fontSize: 14),
                          ),
                          if (professorLockedThisWeek)
                            Container(
                              key: const ValueKey(
                                  'campus-professor-visited-this-week-badge'),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: cardLine.withValues(alpha: .45),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                context.choose('Visited this week', '本周已拜访'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: softInk,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (professorLockedThisWeek)
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: softInk,
                      )
                    else
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: softInk,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> pickCrushInviteTarget(CampusDashboardActionOption option) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final candidateIds = run.crushIds.toList();
    if (candidateIds.isEmpty) {
      _startAction(option);
      return;
    }
    final selectedId = await showCampusCrushInvitePicker(
      context,
      candidateIds: candidateIds,
      readRun: _getRun,
      readAppearance: _getAppearance,
      isCrushContact: _isCrushContact,
    );
    if (!context.mounted || selectedId == null) return;
    final contact = campusContactById(run, selectedId);
    final displayName =
        campusContactDisplayName(contact.name, context.isChinese);
    _startAction(
      (
        actionId: option.actionId,
        title: context.choose('Meet $displayName', '约 $displayName 单独出来'),
        detail: option.detail,
        icon: option.icon,
        sceneSource: option.sceneSource,
        color: option.color,
        eventId: option.eventId,
        entryKind: option.entryKind,
      ),
      targetContactId: selectedId,
    );
  }

  bool _isCrushContact(String id) =>
      run.crushIds.contains(id) ||
      CampusClassmateRoster.crushSlots.contains(id);

  List<({String id, String name, String role, bool isCrush, bool hasInvite})>
      _unlockedClassmates(BuildContext context) {
    final peerIds = <String>{
      ...campusRecurringContacts.keys,
      for (final id in campusPeers.keys)
        if (!CampusClassmateRoster.legacyPeerToCore.containsKey(id)) id,
      ...run.crushIds,
    };
    final result = <({
      String id,
      String name,
      String role,
      bool isCrush,
      bool hasInvite
    })>[];
    for (final id in peerIds) {
      if (!run.hasMetClassmate(id)) continue;
      final pair = run.classmateName(id);
      final customRole = run.contactRoles[id];
      final isCrush = _isCrushContact(id);
      final node = run.socialNetwork[id];
      final hasInvite = (node?.pendingMilestoneLevels.isNotEmpty ?? false);
      result.add((
        id: id,
        name: campusContactDisplayName(pair, context.isChinese),
        role: (customRole != null && customRole.trim().isNotEmpty)
            ? customRole.trim()
            : isCrush
                ? 'Crush'
                : id == 'roommate'
                    ? 'Roommate'
                    : 'Classmate',
        isCrush: isCrush,
        hasInvite: hasInvite,
      ));
    }
    result.sort((a, b) {
      if (a.hasInvite != b.hasInvite) return a.hasInvite ? -1 : 1;
      final scoreA = run.socialNetwork[a.id]?.familiarityPoints ?? 0;
      final scoreB = run.socialNetwork[b.id]?.familiarityPoints ?? 0;
      if (scoreA != scoreB) return scoreB.compareTo(scoreA);
      final histA = run.studentHistory[a.id]?.length ?? 0;
      final histB = run.studentHistory[b.id]?.length ?? 0;
      return histB.compareTo(histA);
    });
    return result;
  }

  List<({String id, String name, String role, bool canEmail})>
      _unlockedProfessors(BuildContext context) {
    final known = run.knownProfessors();
    final mentorKey = run.researchMentorKey;
    final entries = known.entries.toList();
    if (run.hasStartedResearch && mentorKey != null) {
      entries.sort((a, b) {
        final aMentor = a.key == mentorKey;
        final bMentor = b.key == mentorKey;
        if (aMentor != bMentor) return aMentor ? -1 : 1;
        return 0;
      });
    }
    return [
      for (final entry in entries)
        (
          id: entry.key,
          name: run.contactNames['professor:${entry.key}'] ??
              campusContactDisplayName(entry.value.name, context.isChinese),
          role: (run.hasStartedResearch && entry.key == mentorKey) ||
                  (run.hasResearchMentor &&
                      entry.key == run.contact(CampusBond.mentor).$2)
              ? 'Mentor'
              : entry.value.courses.isNotEmpty
                  ? courseCode(entry.value.courses.first)
                  : 'Professor',
          canEmail: run.canEmailProfessor(entry.key),
        ),
    ];
  }
}
