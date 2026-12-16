import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/engine/campus_activity_tab_map.dart';
import '../domain/engine/campus_requirements.dart'
    show campusUnlockedClassmateIds;
import '../domain/engine/major_catalog.dart';
import '../domain/models/campus_run.dart';
import 'campus_audio.dart';
import 'campus_dashboard_action_option.dart';
import 'campus_dashboard_nav_fx.dart';
import 'campus_dashboard_session.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_dashboard_people_crush_picker.dart';
import 'widgets/campus_friend_activity_picker.dart';
import 'widgets/campus_faculty_picker.dart';
import 'widgets/campus_dashboard_people_invite_sheet.dart';
import 'widgets/campus_dashboard_people_invite_rows.dart'
    show CampusInviteClassmate, CampusInviteProfessor;
import 'widgets/campus_role_badge.dart' show CampusInviteBadge;

class CampusDashboardPeople {
  const CampusDashboardPeople({
    required ValueGetter<bool> busy,
    required CampusDashboardChromeSession chromeSession,
    required ValueChanged<int> selectTab,
    required this.context,
    required ValueGetter<CampusContactCustomizeCallback?> customizeDispatch,
    required String? Function(CampusDashboardActionOption)
        invitedActivityMoneyLock,
    required ValueGetter<CampusRun> run,
    required Future<void> Function(CampusDashboardActionOption selected,
            {int? taskCardId, String? targetContactId})
        startAction,
    required void Function(VoidCallback) updateDashboard,
    required CampusDashboardWeekSession weekSession,
  })  : _getBusy = busy,
        _chromeSession = chromeSession,
        _selectTab = selectTab,
        _getCustomizeDispatch = customizeDispatch,
        _invitedActivityMoneyLock = invitedActivityMoneyLock,
        _getRun = run,
        _startAction = startAction,
        _updateDashboard = updateDashboard,
        _weekSession = weekSession;

  final ValueGetter<bool> _getBusy;
  final BuildContext context;
  final CampusDashboardChromeSession _chromeSession;
  final ValueChanged<int> _selectTab;
  final ValueGetter<CampusContactCustomizeCallback?> _getCustomizeDispatch;
  final String? Function(CampusDashboardActionOption) _invitedActivityMoneyLock;
  final ValueGetter<CampusRun> _getRun;
  final Future<void> Function(CampusDashboardActionOption selected,
      {int? taskCardId, String? targetContactId}) _startAction;
  final void Function(VoidCallback) _updateDashboard;
  final CampusDashboardWeekSession _weekSession;

  bool get _busy => _getBusy();
  CampusContactCustomizeCallback? get _customizeDispatch =>
      _getCustomizeDispatch();
  CampusRun get run => _getRun();

  Future<bool> customizeContact(String id, CampusContactPatch patch) async {
    final persist = _customizeDispatch;
    final changed = persist == null || await persist(id, patch);
    if (changed && context.mounted) {
      _updateDashboard(() {
        if (persist == null) {
          run.applyContactPatch(id, patch);
        }
      });
    }
    return changed;
  }

  Future<void> pickProfessorForResearch(
      CampusDashboardActionOption option) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    if (run.knownProfessors().length <= 1) {
      await _startAction(option);
      return;
    }
    final picked = await showCampusPickProfessorSheet(context, run: run);
    if (!context.mounted ||
        picked == null ||
        _busy ||
        _weekSession.weekendPromptScheduled) {
      return;
    }
    await _startAction(option, targetContactId: picked);
  }

  void invitePersonDirectly({
    required String targetId,
    required String displayName,
    required bool isProfessor,
    required bool isCrush,
  }) {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final profKey = isProfessor && targetId.startsWith('professor:')
        ? targetId.substring(10)
        : targetId;
    if (isProfessor && !run.canEmailProfessor(profKey)) return;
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
      moneyLockLabel: _invitedActivityMoneyLock,
      displayName: displayName,
      isProfessor: isProfessor,
      isCrush: isCrush,
    );
    if (!context.mounted ||
        chosen == null ||
        _busy ||
        _weekSession.weekendPromptScheduled) {
      return;
    }
    final resolvedTarget = isProfessor
        ? (targetId.startsWith('professor:') ? targetId : 'professor:$targetId')
        : targetId;
    await _startAction(chosen, targetContactId: resolvedTarget);
  }

  bool get hasUnlockedClassmates => campusUnlockedClassmateIds(run).isNotEmpty;

  Future<void> pickFriendForActivity(CampusDashboardActionOption option) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    final classmates = _unlockedClassmates(context);
    if (classmates.isEmpty) {
      if (option.sceneSource == 'dormCoop' ||
          (option.actionId == 'social' && option.sceneSource == 'peerMeal')) {
        return;
      }
      await _startAction(option);
      return;
    }
    final pickedId = await showCampusBringFriendPicker(
      context,
      run: run,
      friends: [
        for (final c in classmates) (id: c.id, name: c.name, isCrush: c.isCrush),
      ],
    );
    if (!context.mounted ||
        pickedId == null ||
        _busy ||
        _weekSession.weekendPromptScheduled) {
      return;
    }
    await _startAction(option, targetContactId: pickedId);
  }

  List<CampusInviteClassmate> _mealFriends() {
    final unlocked = _unlockedClassmates(context);
    final nonCrush = unlocked.where((person) => !person.isCrush).toList();
    return nonCrush.isNotEmpty ? nonCrush : unlocked;
  }

  void openFriendMeal(CampusDashboardActionOption option, {int? taskCardId}) {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    _updateDashboard(() {
      _chromeSession.friendMeal = (
        option: option, taskCardId: taskCardId,
        week: run.totalWeekPlayed,
      );
      _chromeSession.peopleOpenRequest++;
    });
    _selectTab(CampusTab.collection.index);
  }

  Set<String>? friendMealContacts() {
    final request = _chromeSession.friendMeal;
    if (request == null || request.week != run.totalWeekPlayed) return null;
    return {for (final friend in _mealFriends()) friend.id};
  }

  void openRoommatePicker(
    Set<String> eligibleIds,
    ValueChanged<String> onSelected,
  ) {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    _updateDashboard(() {
      _chromeSession.friendMeal = null;
      _chromeSession.roommatePick = (
        eligibleIds: eligibleIds,
        onSelected: onSelected,
      );
      _chromeSession.peopleOpenRequest++;
    });
    _selectTab(CampusTab.collection.index);
  }

  Set<String>? roommatePickContacts() =>
      _chromeSession.roommatePick?.eligibleIds;

  void selectRoommateFromCollection(String contactId) {
    final request = _chromeSession.roommatePick;
    if (_busy ||
        _weekSession.weekendPromptScheduled ||
        request == null ||
        !request.eligibleIds.contains(contactId)) {
      return;
    }
    _updateDashboard(() => _chromeSession.roommatePick = null);
    request.onSelected(contactId);
    _selectTab(CampusTab.courses.index);
  }

  void selectFriendForMeal(String contactId) {
    final request = _chromeSession.friendMeal;
    if (_busy ||
        _weekSession.weekendPromptScheduled ||
        request == null ||
        friendMealContacts()?.contains(contactId) != true) {
      return;
    }
    _updateDashboard(() => _chromeSession.friendMeal = null);
    _selectTab(CampusTab.campus.index);
    unawaited(_startAction(
      request.option,
      taskCardId: request.taskCardId,
      targetContactId: contactId,
    ));
  }

  Future<void> _openPeopleInviteSheet(
    BuildContext context, {
    String? title,
    bool showClassmates = true,
    bool showProfessors = true,
  }) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
    if (showProfessors && !showClassmates) {
      final result = await showCampusFacultyPicker(context, run: run);
      final key = result?.name;
      if (!context.mounted || key == null) return;
      final id = 'professor:$key';
      final name = run.professorDisplayName(id);
      invitePersonDirectly(
        targetId: id,
        displayName: context.choose(name.$1, name.$2),
        isProfessor: true,
        isCrush: false,
      );
      return;
    }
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
    final classmateOnly = areaId == CampusActivityTab.social;
    final classmates = professorOnly
        ? const <CampusInviteClassmate>[]
        : _unlockedClassmates(context);
    final professors = classmateOnly
        ? const <CampusInviteProfessor>[]
        : _unlockedProfessors(context);
    if (!professorOnly && classmates.isEmpty && professors.isEmpty) {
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
      heading = context.choose('Email a professor', '写邮件给教授');
      sheetTitle = heading;
    } else if (classmateOnly) {
      leadingIcon = Icons.chat_bubble_outline_rounded;
      leadingColor = alert;
      heading = inviter != null
          ? context.choose(
              'Message a friend ($totalCount)',
              '给朋友发消息（$totalCount）',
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
              'People you know ($totalCount)',
              '认识的人（$totalCount）',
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
      await _startAction(option);
      return;
    }
    final selectedId = await showCampusCrushInvitePicker(
      context,
      candidateIds: candidateIds,
      readRun: _getRun,
      isCrushContact: _isCrushContact,
    );
    if (!context.mounted ||
        selectedId == null ||
        _busy ||
        _weekSession.weekendPromptScheduled) {
      return;
    }
    final displayName =
        run.displayNameFor(selectedId, chinese: context.isChinese);
    await _startAction(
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

  bool _isCrushContact(String id) => run.person(id).isCrush;

  List<({String id, String name, String role, bool isCrush, bool hasInvite})>
      _unlockedClassmates(BuildContext context) {
    final result = <({
      String id,
      String name,
      String role,
      bool isCrush,
      bool hasInvite
    })>[];
    for (final id in campusUnlockedClassmateIds(run)) {
      final person = run.person(id);
      final node = run.socialNetwork[person.id];
      final hasInvite = (node?.pendingMilestoneLevels.isNotEmpty ?? false);
      result.add((
        id: person.id,
        name: person.displayName(chinese: context.isChinese),
        role: person.customRole ??
            (person.isCrush
                ? 'Crush'
                : run.isCurrentRoommate(person.id)
                    ? 'Roommate'
                    : 'Classmate'),
        isCrush: person.isCrush,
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
    final known = run.metProfessors();
    final entries = known.entries.toList()
      ..sort((a, b) {
        final aMentor = run.isResearchMentor(a.key);
        final bMentor = run.isResearchMentor(b.key);
        if (aMentor != bMentor) return aMentor ? -1 : 1;
        return 0;
      });
    return [
      for (final entry in entries)
        () {
          final person = run.person('professor:${entry.key}');
          return (
            id: entry.key,
            name: person.displayName(chinese: context.isChinese),
            role: person.customRole ??
                (person.isResearchMentor
                    ? 'Mentor'
                    : entry.value.courses.isNotEmpty
                        ? courseCode(entry.value.courses.first)
                        : 'Professor'),
            canEmail: run.canEmailProfessor(entry.key),
          );
        }(),
    ];
  }
}
