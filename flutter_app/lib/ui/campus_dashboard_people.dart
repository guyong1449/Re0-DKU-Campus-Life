part of 'campus_pages.dart';

extension _CampusDashboardPeople on _CampusRoguelikeDashboardState {
  Future<bool> _customizeContact(
    String id, {
    String? name,
    String? role,
    String? lookName,
    bool? isCrush,
  }) async {
    final persist = widget.onCustomizeContact;
    final changed = persist == null ||
        await persist(
          id,
          name: name,
          role: role,
          lookName: lookName,
          isCrush: isCrush,
        );
    if (changed && mounted) {
      _updateDashboard(() {
        if (persist == null) {
          run.applyContactCustomization(
            id,
            name: name,
            role: role,
            lookName: lookName,
            isCrush: isCrush,
          );
        }
      });
    }
    return changed;
  }

  void _invitePersonDirectly({
    required String targetId,
    required String displayName,
    required bool isProfessor,
    required bool isCrush,
  }) {
    if (isProfessor) {
      final cleanId =
          targetId.startsWith('professor:') ? targetId : 'professor:$targetId';
      _startAction(
        (
          actionId: 'class',
          title: context.choose(
            'Office hours with $displayName',
            '约 $displayName 聊聊（Office Hours）',
          ),
          detail: context.choose(
            'Email $displayName for office hours or coffee chat',
            '给 $displayName 发邮件约 Office Hours 或咖啡聊聊',
          ),
          icon: Icons.mail_outline_rounded,
          sceneSource: 'officeMap',
          color: sky,
          eventId: null,
          forceDialogue: false,
        ),
        targetContactId: cleanId,
      );
      return;
    }
    _startAction(
      (
        actionId: isCrush ? 'meal' : 'social',
        title: isCrush
            ? context.choose('Meet $displayName', '约 $displayName 单独散步')
            : context.choose('Hang out with $displayName', '约 $displayName 一起活动'),
        detail: isCrush
            ? context.choose(
                'Invite $displayName for a walk or drink',
                '约 $displayName 一起散步 / 喝杯东西',
              )
            : context.choose(
                'Message $displayName to catch up on campus',
                '约 $displayName 在校园里一起活动',
              ),
        icon: isCrush
            ? Icons.favorite_outline_rounded
            : Icons.chat_bubble_outline_rounded,
        sceneSource: isCrush ? 'dateMeet' : 'peerMeal',
        color: isCrush ? const Color(0xff943d42) : alert,
        eventId: null,
        forceDialogue: false,
      ),
      targetContactId: targetId,
    );
  }

  Future<void> _openPeopleInviteSheet(BuildContext context) async {
    if (_busy || _weekendPromptScheduled) return;
    final classmates = _unlockedClassmates(context);
    final professors = _unlockedProfessors(context);
    if (classmates.isEmpty && professors.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: panelInk,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final currentClassmates = _unlockedClassmates(sheetContext);
          final currentProfessors = _unlockedProfessors(sheetContext);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        sheetContext.choose(
                            'Invite someone directly', '直接约认识的人'),
                        style: campusHeading.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      for (final person in currentClassmates)
                        Builder(builder: (context) {
                          final contact = campusContactById(run, person.id);
                          final pts = run.socialNetwork[person.id]?.familiarityPoints ??
                              0;
                          final style = campusPersonStyle(run, contact.styleKey,
                              playerLook: widget.appearance.look);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Material(
                              color: surfaceCard,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                                side: BorderSide(
                                  color: person.hasInvite
                                      ? alert
                                      : person.isCrush
                                          ? const Color(0xff943d42)
                                              .withValues(alpha: .42)
                                          : cardLine,
                                  width: person.hasInvite ? 1.4 : 1.0,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _invitePersonDirectly(
                                    targetId: person.id,
                                    displayName: person.name,
                                    isProfessor: false,
                                    isCrush: person.isCrush,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  child: Row(
                                    children: [
                                      CampusContactAvatar(
                                        person.isCrush
                                            ? CampusBond.romance
                                            : CampusBond.friendship,
                                        size: 38,
                                        npc: style,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    person.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: gameInk,
                                                    ),
                                                  ),
                                                ),
                                                if (person.hasInvite) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 1.5),
                                                    decoration: BoxDecoration(
                                                      color: socialClayMist,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              999),
                                                    ),
                                                    child: Text(
                                                      sheetContext.choose(
                                                          'Invited you',
                                                          '发来邀请'),
                                                      style: const TextStyle(
                                                        color: alert,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            Text(
                                              '${person.role} · ${sheetContext.choose('Affinity $pts', '好感 $pts')}',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: person.isCrush
                                                    ? const Color(0xff943d42)
                                                    : softInk,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: sheetContext.choose(
                                            'Customize identity', '自定义身份'),
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 17,
                                        color: softInk,
                                        onPressed: () async {
                                          await showCampusContactEditor(
                                            sheetContext,
                                            name: person.name,
                                            isClassmate: true,
                                            initialRole:
                                                run.contactRoles[person.id] ??
                                                    '',
                                            initialLook: style.namedPortrait,
                                            initialIsCrush: person.isCrush,
                                            onSave: ({
                                              required String name,
                                              String? role,
                                              String? lookName,
                                              bool? isCrush,
                                            }) async {
                                              final changed =
                                                  await _customizeContact(
                                                person.id,
                                                name: name,
                                                role: role,
                                                lookName: lookName,
                                                isCrush: isCrush,
                                              );
                                              if (changed &&
                                                  sheetContext.mounted) {
                                                setSheetState(() {});
                                              }
                                              return changed;
                                            },
                                          );
                                        },
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      Icon(
                                        person.isCrush
                                            ? Icons.favorite_rounded
                                            : Icons.chevron_right_rounded,
                                        size: 18,
                                        color: person.isCrush
                                            ? const Color(0xff943d42)
                                            : softInk,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      for (final prof in currentProfessors)
                        Builder(builder: (context) {
                          final style =
                              campusPersonStyle(run, 'professor:${prof.id}');
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Material(
                              color: surfaceCard,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                                side: const BorderSide(color: cardLine),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _invitePersonDirectly(
                                    targetId: prof.id,
                                    displayName: prof.name,
                                    isProfessor: true,
                                    isCrush: false,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  child: Row(
                                    children: [
                                      CampusContactAvatar(
                                        CampusBond.mentor,
                                        size: 38,
                                        npc: style,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              prof.name,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                                color: gameInk,
                                              ),
                                            ),
                                            Text(
                                              prof.role,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: softInk,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.mail_outline_rounded,
                                          size: 17, color: sky),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _campusPeopleInvitePanel(BuildContext context) {
    final classmates = _unlockedClassmates(context);
    final professors = _unlockedProfessors(context);
    if (classmates.isEmpty && professors.isEmpty) {
      return const SizedBox.shrink();
    }
    final totalCount = classmates.length + professors.length;
    final inviter = classmates.where((p) => p.hasInvite).firstOrNull;
    return Panel(
      key: const ValueKey('campus-people-invite-panel'),
      color: panelInk,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const ValueKey('campus-people-invite-toggle'),
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              CampusAudio.feedbackForTabSwitch();
              unawaited(_openPeopleInviteSheet(context));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.people_outline_rounded,
                      size: 18, color: alert),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      inviter != null
                          ? context.choose(
                              'Invite from ${inviter.name} · Contact ($totalCount)',
                              '来自 ${inviter.name} 的邀请 · 联系认识的人（$totalCount）',
                            )
                          : context.choose(
                              'Hang out / Contact someone ($totalCount)',
                              '找人一起 / 联系认识的人（$totalCount）',
                            ),
                      style: campusHeading.copyWith(fontSize: 14),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: softInk,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCrushInviteTarget(_RoguelikeActionOption option) async {
    if (_busy || _weekendPromptScheduled) return;
    final candidateIds = run.crushIds.toList();
    if (candidateIds.isEmpty) {
      _startAction(option);
      return;
    }
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panelInk,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheetContext.choose('Who to invite?', '想约谁？'),
                style: campusHeading.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 10),
              for (final id in candidateIds)
                Builder(builder: (context) {
                  final contact = campusContactById(run, id);
                  final displayName = campusContactDisplayName(
                      contact.name, sheetContext.isChinese);
                  final isCrush = run.crushIds.contains(id) ||
                      CampusClassmateRoster.crushSlots.contains(id);
                  final pts = run.socialNetwork[id]?.familiarityPoints ??
                      0;
                  final style = campusPersonStyle(run, contact.styleKey,
                      playerLook: widget.appearance.look);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Material(
                      color: surfaceCard,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isCrush
                              ? const Color(0xff943d42).withValues(alpha: .45)
                              : cardLine,
                        ),
                      ),
                      child: InkWell(
                        key: ValueKey('crush-picker-$id'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Navigator.of(sheetContext).pop(id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          child: Row(
                            children: [
                              CampusContactAvatar(
                                contact.bond,
                                size: 36,
                                npc: style,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      style: const TextStyle(
                                        color: gameInk,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      isCrush
                                          ? sheetContext.choose(
                                              'Crush · Affinity $pts',
                                              '心动对象 · 好感 $pts',
                                            )
                                          : sheetContext.choose(
                                              'Classmate · Affinity $pts',
                                              '已结识同学 · 好感 $pts',
                                            ),
                                      style: const TextStyle(
                                        color: softInk,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isCrush
                                    ? Icons.favorite_rounded
                                    : Icons.chevron_right_rounded,
                                size: 18,
                                color:
                                    isCrush ? const Color(0xff943d42) : softInk,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selectedId == null) return;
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
        forceDialogue: option.forceDialogue,
      ),
      targetContactId: selectedId,
    );
  }
}
