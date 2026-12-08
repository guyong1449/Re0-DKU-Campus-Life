part of '../campus_pages.dart';

extension _DashboardSceneStage on _CampusRoguelikeDashboardState {
  ApprovedCampusEvent? _pickWeeklyPreEvent({bool allowFallback = false}) {
    bool usable(ApprovedCampusEvent? event) =>
        event != null &&
        event
            .dialogueFor(run)
            .choices
            .any((choice) => choiceMeetsStatRequirements(run, choice));

    final scheduled = autoFestivalForWeek(run);
    if (usable(scheduled)) return scheduled;
    if (!allowFallback ||
        run.demo ||
        run.phase == CampusPhase.finale ||
        run.roguelikeCounters['autoFestivalShownWeek'] == run.totalWeekPlayed) {
      return null;
    }
    for (final family in const ['life', 'social']) {
      final candidate = selectApprovedCampusEvent(run, family);
      if (usable(candidate)) return candidate;
    }
    return null;
  }

  void _applyWeeklyPreEventState(ApprovedCampusEvent festival) {
    final sceneKey = festival.sceneKeyFor(run);
    final dialogue = festival.dialogueFor(run);
    run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
    recordApprovedCampusVisit(run, festival, 'life', sceneKey);
    _busy = true;
    _showingRoutineIntro = false;
    _inWeeklyPreEvent = true;
    _activeWeeklyClass = null;
    _eventSettlement = null;
    _settledEventRun = null;
    _pendingActionId = 'life';
    _pendingEventId = null;
    _pendingTaskCardId = null;
    _pendingStoryEffect = null;
    _activeSceneOccurrence = run.sceneSeenCount(festival.id).clamp(1, 1 << 30);
    _dialogue = dialogue;
    _activeTask = CampusTask(
      sceneKey,
      festival.title,
      festival.body,
      'life',
      1,
      1,
      sceneSource: sceneKey,
    );
  }

  void _enterWeeklyRoutineFromIntro() {
    _routineIntroTimer?.cancel();
    if (!mounted) return;
    if (CampusWeeklyClassEngine.needsClass(run)) {
      _updateDashboard(() {
        _showingRoutineIntro = false;
        _inWeeklyPreEvent = false;
        _eventSettlement = null;
        _settledEventRun = null;
        _applyWeeklyClassState();
      });
      return;
    }
    final preEvent = _pickWeeklyPreEvent(allowFallback: true);
    if (preEvent != null) {
      _updateDashboard(() => _applyWeeklyPreEventState(preEvent));
      return;
    }
    _updateDashboard(() => _showingRoutineIntro = false);
  }

  void _openWeeklyRoutineIntroOrClass() {
    if (_showingRoutineIntro) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced || _routineIntroShownWeek == run.totalWeekPlayed) {
      _updateDashboard(() {
        _showingRoutineIntro = false;
        _inWeeklyPreEvent = false;
        _eventSettlement = null;
        _settledEventRun = null;
        _applyWeeklyClassState();
      });
      return;
    }
    _routineIntroTimer?.cancel();
    _updateDashboard(() {
      _routineIntroShownWeek = run.totalWeekPlayed;
      _showingRoutineIntro = true;
    });
  }

  bool _chainNextWeeklyRoutine() {
    if (CampusWeeklyClassEngine.needsClass(run)) {
      _updateDashboard(() {
        _afterEvent = null;
        _eventSettlement = null;
        _settledEventRun = null;
        _inWeeklyPreEvent = false;
        _applyWeeklyClassState();
      });
      return true;
    }
    final preEvent = _pickWeeklyPreEvent(allowFallback: true);
    if (preEvent != null) {
      _updateDashboard(() {
        _afterEvent = null;
        _applyWeeklyPreEventState(preEvent);
      });
      return true;
    }
    return false;
  }

  Widget _buildWeeklyRoutineIntro() {
    final courses =
        CampusWeeklyClassEngine.majorCourses(run).map(courseCode).join(' · ');
    final preEvent = _pickWeeklyPreEvent(allowFallback: true);
    return CampusWeeklyRoutineIntroCard(
      week: run.totalWeekPlayed,
      courseCodes: courses,
      preEventTitle: preEvent == null
          ? null
          : context.choose(preEvent.title.$1, preEvent.title.$2),
      onEnter: _enterWeeklyRoutineFromIntro,
    );
  }

  Future<void> _quickSkipWeeklyClasses() async {
    if (_activeWeeklyClass == null || _settlingChoice || _eventSettled) return;
    _updateDashboard(() => _settlingChoice = true);
    var latest = run;
    while (CampusWeeklyClassEngine.needsClass(latest)) {
      final notesCost =
          CampusWeeklyClassEngine.energyCost(latest, WeeklyClassBuff.notes);
      final buff = latest.energy >= notesCost
          ? WeeklyClassBuff.notes
          : WeeklyClassBuff.skip;
      final draft = CampusRun.fromJson(latest.toJson());
      final saved = await _commitActionDraft(buff.choiceId, draft);
      if (!mounted) return;
      if (saved == null) {
        _updateDashboard(() => _settlingChoice = false);
        return;
      }
      latest = widget.readSettledRun?.call() ?? draft;
    }
    _updateDashboard(() {
      _settlingChoice = false;
      _activeWeeklyClass = null;
      _activeTask = null;
      _dialogue = null;
      _eventSettlement = null;
      _settledEventRun = null;
      _busy = false;
    });
  }

  bool get _weekendBlocksEntry =>
      _weekendPromptScheduled ||
      (run.roguelikeCounters['weekendShopPromptPending'] == 1 &&
          _failedWeekend != (run.totalWeekPlayed, run.phase));

  bool get _canOpenWeeklyClass =>
      _selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _activeTask == null &&
      !_showingRoutineIntro &&
      CampusWeeklyClassEngine.needsClass(run);

  ApprovedCampusEvent? get _availableFestival {
    final event = autoFestivalForWeek(run);
    if (event == null) return null;
    return event
            .dialogueFor(run)
            .choices
            .any((choice) => choiceMeetsStatRequirements(run, choice))
        ? event
        : null;
  }

  bool get _canOpenWeeklyFestival =>
      _selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _activeTask == null &&
      !CampusWeeklyClassEngine.needsClass(run) &&
      !_courseSelectionRequired &&
      _availableFestival != null;

  void _scheduleWeeklyFestival() {
    if (_weeklyFestivalScheduled || !_canOpenWeeklyFestival) return;
    _weeklyFestivalScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weeklyFestivalScheduled = false;
      if (!mounted || !_canOpenWeeklyFestival) return;
      final festival = _availableFestival;
      if (festival == null) return;
      final sceneKey = festival.sceneKeyFor(run);
      final dialogue = festival.dialogueFor(run);
      run.roguelikeCounters['autoFestivalShownWeek'] = run.totalWeekPlayed;
      _inWeeklyPreEvent = true;
      recordApprovedCampusVisit(run, festival, 'life', sceneKey);
      _updateDashboard(() {
        _busy = true;
        _pendingActionId = 'life';
        _pendingEventId = null;
        _pendingTaskCardId = null;
        _pendingStoryEffect = null;
        _activeSceneOccurrence =
            run.sceneSeenCount(festival.id).clamp(1, 1 << 30);
        _dialogue = dialogue;
        _activeTask = CampusTask(
          sceneKey,
          festival.title,
          festival.body,
          'life',
          1,
          1,
          sceneSource: sceneKey,
        );
      });
    });
  }

  void _applyWeeklyClassState() {
    final session = CampusWeeklyClassEngine.buildSession(run);
    _busy = true;
    _activeWeeklyClass = session;
    _dialogue = session.dialogue;
    _activeSceneOccurrence =
        run.sceneSeenCount(CampusWeeklyClassEngine.sceneKey(session.courseId)) +
            1;
    _activeTask = CampusTask(
      session.dialogue.sceneId,
      session.title,
      ('', ''),
      'academic',
      1,
      1,
      course: session.courseId,
    );
  }

  void _scheduleWeeklyClass() {
    if (_weeklyClassScheduled || !_canOpenWeeklyClass) return;
    _weeklyClassScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weeklyClassScheduled = false;
      if (!mounted || !_canOpenWeeklyClass) return;
      _openWeeklyRoutineIntroOrClass();
    });
  }

  void _startTaskCard(CampusTaskCard card) {
    if (card.requiresUnlock && !card.unlocked) return;
    if (card.actionId == 'meal') {
      if (_busy || _weekendPromptScheduled) return;
      final meals = _socialActions(context)
          .where((o) => o.sceneSource != 'dateMeet')
          .toList();
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: panelInk,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: cardLine),
          ),
          title: Text(
            dialog.choose('Choose a meal', '选择一顿饭'),
            style: campusHeading.copyWith(fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final meal in meals)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: Icon(meal.icon, color: const Color(0xffc38627)),
                      title: Text(meal.title, style: campusAction),
                      subtitle: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _mealPrice(meal.actionId, meal.sceneSource) > 0
                                ? '−¥${_mealPrice(meal.actionId, meal.sceneSource)} · '
                                : dialog.choose('No recovery · ', '不回精力 · '),
                            style:
                                const TextStyle(color: softInk, fontSize: 12),
                          ),
                          const Icon(Icons.bolt_rounded,
                              size: 13.5, color: energyAccent),
                          Text(
                            _mealPrice(meal.actionId, meal.sceneSource) > 0
                                ? '+$_mealRecoveryPreview'
                                : '−${CampusRoguelikeEngine.actionEnergyCost(run, meal.actionId, meal: CampusRecoveryMeal.forSource(meal.sceneSource))}',
                            style: const TextStyle(
                                color: energyAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      enabled: run.money >=
                          _mealPrice(meal.actionId, meal.sceneSource),
                      onTap: () {
                        Navigator.of(dialog).pop();
                        _startAction(meal, taskCardId: card.id);
                      },
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(),
              child: Text(dialog.choose('Cancel', '取消')),
            ),
          ],
        ),
      );
      return;
    }
    final option = _taskBoardAction(card.actionId);
    if (option != null) _startAction(option, taskCardId: card.id);
  }

  DialogueScene _resolveOptionScene(_RoguelikeActionOption selected,
      {void Function(CampusStoryEffect effect)? onStoryEffect}) {
    final extra = campusExtraEventsById[selected.eventId];
    final previewRun = CampusRun.fromJson(run.toJson());
    return extra?.dialogueFor(previewRun) ??
        resolvePostAnimationDialogue(
          previewRun,
          selected.actionId,
          sceneSource: selected.sceneSource,
          forceIfOpportunity: selected.forceDialogue,
          suppressStoryMilestone: !selected.forceDialogue,
          inlineStageOne: !selected.forceDialogue,
          includeStageOne: !selected.forceDialogue,
          onStoryEffect: onStoryEffect,
          allowApproved: selected.eventId == null &&
              _mealPrice(selected.actionId, selected.sceneSource) == 0,
        );
  }

  Future<void> _startAction(
    _RoguelikeActionOption selected, {
    int? taskCardId,
    String? targetContactId,
  }) async {
    if (_busy || _weekendPromptScheduled) return;
    // Resolving a scene can update route progress. Use a copy until confirmed.
    CampusStoryEffect? storyEffect;
    final rawScene = _resolveOptionScene(selected,
        onStoryEffect: (effect) => storyEffect = effect);
    final scene = targetContactId == null
        ? rawScene
        : () {
            final target = campusContactById(run, targetContactId);
            return DialogueScene(
              sceneId: rawScene.sceneId,
              contactId: targetContactId,
              speakerNameEn: target.name.$1,
              speakerNameZh: target.name.$2,
              expressionTag: rawScene.expressionTag,
              linesEn: rawScene.linesEn,
              linesZh: rawScene.linesZh,
              choices: rawScene.choices,
            );
          }();
    final approved = approvedCampusEventsById[scene.sceneId];
    final sceneKey = approved?.sceneKeyFor(run);
    if (approved != null && sceneKey != null) {
      if (run.roguelikeCounters['approvedOpenedWeek:${approved.id}'] !=
          run.totalWeekPlayed) {
        final persist = widget.onDiscoverScene;
        if (persist == null) {
          recordApprovedCampusVisit(run, approved, selected.actionId, sceneKey);
        } else {
          _updateDashboard(() => _busy = true);
          final saved = await persist(selected.actionId, selected.sceneSource,
              approved.id, sceneKey, run.totalWeekPlayed);
          if (!mounted) return;
          if (!saved) {
            _updateDashboard(() => _busy = false);
            return;
          }
        }
      }
    }
    final seenRun = widget.readSettledRun?.call() ?? run;
    _updateDashboard(() {
      _busy = true;
      _armedOptionKey = null;
      _pendingActionId = selected.actionId;
      _pendingEventId = selected.eventId;
      _pendingTaskCardId = taskCardId;
      _pendingTargetContactId = targetContactId;
      _choosingMealForTask = null;
      _pendingStoryEffect = storyEffect;
      _activeSceneOccurrence = approved == null
          ? run.sceneSeenCount(selected.eventId ?? selected.sceneSource) + 1
          : seenRun.sceneSeenCount(approved.id).clamp(1, 1 << 30);
      final displayScene = scene;
      _dialogue = displayScene;
      _activeTask = CampusTask(
        sceneKey ?? selected.eventId ?? selected.sceneSource,
        approved?.title ?? (selected.title, selected.title),
        approved?.bodyFor(run) ??
            (
              displayScene.linesEn.firstOrNull ?? selected.detail,
              displayScene.linesZh.firstOrNull ?? selected.detail
            ),
        switch (selected.actionId) {
          'class' => 'academic',
          'research' => 'research',
          _ => 'life',
        },
        1,
        1,
        sceneSource: sceneKey ?? selected.sceneSource,
      );
    });
  }

  CampusChoicePreview _choicePreview(DialogueChoice choice) {
    final buff = _activeWeeklyClass != null
        ? CampusWeeklyClassEngine.choiceFor(choice.choiceId)
        : null;
    final scene = _dialogue;
    if (scene == null) return const CampusChoicePreview();
    return CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      choice,
      actionId: _pendingActionId,
      sceneSource: _activeTask?.sceneSource,
      includeBaseAction: true,
      weeklyClassBuff: buff,
    );
  }

  void _closeEvent() {
    if (_settlingChoice || !_eventSettled) return;
    final after = _afterEvent;
    final completed = _eventSettled;
    final wasWeeklyClass = _activeWeeklyClass != null;
    final wasWeeklyPreEvent = _inWeeklyPreEvent;
    if (completed &&
        wasWeeklyClass &&
        !_courseSelectionRequired &&
        _chainNextWeeklyRoutine()) {
      after?.call();
      return;
    }
    _updateDashboard(() {
      _activeTask = null;
      _activeWeeklyClass = null;
      _dialogue = null;
      _inWeeklyPreEvent = false;
      _pendingActionId = null;
      _pendingEventId = null;
      _pendingTaskCardId = null;
      _pendingStoryEffect = null;
      _busy = false;
      _eventSettlement = null;
      _settledEventRun = null;
      _afterEvent = null;
      if (completed && _courseSelectionRequired) {
        _selectedTab = CampusTab.courses;
      }
    });
    after?.call();
    if ((wasWeeklyClass || wasWeeklyPreEvent) &&
        completed &&
        !CampusWeeklyClassEngine.needsClass(run)) {
      unawaited(_weekNotices.dailyEventsPhase(context, run.totalWeekPlayed));
    }
    _scheduleWeekendShopPrompt();
  }

  Future<CampusDialogueSettlement?> _applyChoice(
    DialogueChoice choice,
  ) async {
    if (_activeWeeklyClass != null) return _applyWeeklyClassChoice(choice);
    final scene = _dialogue;
    final actionId = _pendingActionId;
    final source = _activeTask?.sceneSource;
    if (scene == null ||
        actionId == null ||
        source == null ||
        _settlingChoice ||
        _eventSettled ||
        !_canAffordMealChoice(choice)) {
      return null;
    }
    _updateDashboard(() => _settlingChoice = true);
    final previousRun = run;
    final readSettledRun = widget.readSettledRun;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final task = _activeTask;
    final contact =
        task == null ? null : _eventPresentation(task, scene).contact;
    final prepared = CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: previousRun,
      actionId: actionId,
      scene: scene,
      choice: choice,
      sceneSource: source,
      pendingEventId: _pendingEventId,
      pendingTaskCardId: _pendingTaskCardId,
      pendingTargetContactId: _pendingTargetContactId,
      contact: contact == null
          ? null
          : CampusEncounterContact(
              id: contact.id,
              bond: contact.bond,
              name: contact.name,
            ),
      storyEffect: _pendingStoryEffect,
    ));
    if (prepared == null) {
      _updateDashboard(() => _settlingChoice = false);
      return null;
    }
    final contactName = contact == null
        ? null
        : campusContactDisplayName(contact.name, context.isChinese);
    final saved =
        await _commitActionDraft(actionId, prepared.draft, prepared.settlement);
    if (!mounted) return null;
    if (saved == null) {
      _updateDashboard(() => _settlingChoice = false);
      return null;
    }
    final settled = readSettledRun?.call() ?? prepared.draft;
    final receipt = CampusActionCoordinator.summarizeSettlement(
        prepared, settled,
        actionEnergyCost: saved.actionEnergyCost, actionGain: saved.actionGain);
    final drops = receipt.drops;
    final risk = receipt.risk;
    final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
    final settlement = CampusDialogueSettlement(
      expression: campusReactionFace(
        scene.sceneId,
        scene.expressionTag,
        switch (risk?.outcome) {
          DialogueRiskOutcome.nearMiss => CampusFaceBeat.nearMiss,
          DialogueRiskOutcome.miss => CampusFaceBeat.miss,
          _ => CampusFaceBeat.success,
        },
        previousRun.seed + prepared.previousWeek * 17 + _activeSceneOccurrence,
      ),
      choiceChanges: receipt.choiceChanges,
      choiceRecovery: receipt.choiceRecovery,
      actionChanges: receipt.actionChanges,
      weekChanges: receipt.weekChanges,
      drops: drops,
      risk: risk,
      spark: receipt.sparkLabel,
      sparkBreakdown: receipt.sparkBreakdown,
      sparkGains: receipt.sparkGains,
      wellRestedBuff: receipt.wellRestedBuff,
      showSparkTip: receipt.showSparkTip,
      surprise: receipt.surprise,
      achievements: unlocks,
      affinityChange: receipt.affinityChange,
      giftItemId: receipt.giftItemId,
      rewardsRun: settled,
    );
    if (drops.isNotEmpty && mounted) {
      // Pin top HUD to pre-settlement stats while the item drop dialog is open,
      // then apply stat gains & reveal animations right after the player closes it.
      _updateDashboard(() => _settledEventRun = previousRun);
      final hasEpic =
          drops.any((d) => campusItemsById[d.$1]?.rarity.name == 'epic');
      final hasRare = receipt.surprise ||
          drops.any((d) {
            final r = campusItemsById[d.$1]?.rarity;
            return r != null && r.name != 'common';
          });
      CampusAudio.playItemDrop(rare: hasRare, epic: hasEpic);
      await showCampusDroppedItemsDialog(
        context,
        drops,
        contact: contact,
      );
      if (!mounted) return null;
    }
    if (risk != null) {
      CampusAudio.playCheckResult(
        success: risk.outcome == DialogueRiskOutcome.success,
      );
    } else if (drops.isEmpty) {
      if (receipt.inspired) {
        CampusAudio.feedbackForSparkBurst();
      } else {
        CampusAudio.feedbackForChoiceSettlement(
          affinity: receipt.affinityChange,
          recovery: actionId == 'meal' || actionId == 'rest',
        );
      }
    }
    _updateDashboard(() {
      _settlingChoice = false;
      _eventSettlement = settlement;
      _settledEventRun = settled;
      _afterEvent = () {
        final weekendPending =
            settled.roguelikeCounters['weekendShopPromptPending'] == 1;
        final met =
            prepared.addedEpisode && prepared.firstMeeting ? contactName : null;
        if (weekendPending) {
          _justMet = met;
        } else if (unlocks.isNotEmpty) {
          unawaited(_weekNotices.achievements(context, unlocks,
              met: met, run: settled));
        } else if (met != null) {
          unawaited(_weekNotices.meet(context, met));
        }
      };
    });
    return settlement;
  }

  List<int> _actionStats(CampusRun run) =>
      [run.academic, run.tech, run.social, run.energy, run.money];

  Future<CampusDialogueSettlement?> _applyWeeklyClassChoice(
      DialogueChoice choice) async {
    final session = _activeWeeklyClass;
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (session == null || buff == null || _settlingChoice || _eventSettled) {
      return null;
    }
    final before = _actionStats(run);
    final owned = run.ownedItemIds.toSet();
    final stacks = Map<String, int>.of(run.consumables);
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final draft = CampusRun.fromJson(run.toJson());
    _updateDashboard(() => _settlingChoice = true);
    final saved = await _commitActionDraft(choice.choiceId, draft);
    if (!mounted) return null;
    if (saved == null) {
      _updateDashboard(() => _settlingChoice = false);
      return null;
    }
    final settled = widget.readSettledRun?.call() ?? draft;
    final unlocks = _settledAchievementUnlocks(achievementsBefore, settled);
    final settlement = CampusDialogueSettlement(
      expression: campusReactionFace(session.dialogue.sceneId,
          session.dialogue.expressionTag, CampusFaceBeat.success, settled.seed),
      choiceChanges: _statChanges(before, _actionStats(settled)),
      drops: [
        for (final id in settled.ownedItemIds)
          if (!owned.contains(id)) (id, 1),
        for (final item in settled.consumables.entries)
          if (item.value > (stacks[item.key] ?? 0))
            (item.key, item.value - (stacks[item.key] ?? 0)),
      ],
      weeklyClassBuff: buff.label(settled),
      dropSourceDomain: ('Core class drop', '主课掉落'),
      achievements: unlocks,
      affinityChange: choice.contactDelta,
      rewardsRun: settled,
    );
    CampusAudio.feedbackForChoiceSettlement(affinity: choice.contactDelta);
    _updateDashboard(() {
      _settlingChoice = false;
      _settledEventRun = settled;
      _eventSettlement = settlement;
      if (unlocks.isNotEmpty) {
        _afterEvent = () {
          unawaited(_weekNotices.achievements(context, unlocks, run: settled));
        };
      } else {
        _afterEvent = () => _maybeShowLowEnergyNotice(settled);
      }
    });
    return settlement;
  }

  Map<String, int> _statChanges(List<int> before, List<int> after) {
    const stats = ['academic', 'tech', 'social', 'energy', 'money'];
    return {
      for (var i = 0; i < stats.length; i++)
        if (after[i] != before[i]) stats[i]: after[i] - before[i],
    };
  }

  CampusBgmScene _musicForPage(bool showingFinale) {
    if (showingFinale) return CampusBgmScene.finale;
    if (_showingWeekRecap) return CampusBgmScene.recap;
    final task = _activeTask;
    final scene = _dialogue;
    if (task == null || scene == null || _activeWeeklyClass != null) {
      return CampusBgmScene.daily;
    }
    final (sceneTask, _) = _eventSceneTask(task, scene);
    return CampusBgmScene.forEvent(scene.sceneId,
        cafeVenue: sceneTask.id != 'campusBreakfast' &&
            campusSceneSpec(sceneTask).setting == CampusSetting.cafe);
  }

  (CampusTask, String?) _eventSceneTask(CampusTask task, DialogueScene scene) {
    final course = !scene.isSpecialStoryScene &&
            _pendingActionId == 'class' &&
            task.id == 'gcc'
        ? run.enrolledCourseIds.firstOrNull ??
            majorPack(run.majorId).coreCourseIds.first
        : null;
    final selectedVisualTask = course == null
        ? task
        : CampusTask(
            'classroom:$course', task.title, task.detail, 'academic', 1, 1,
            course: course);
    final sceneTask = _activeWeeklyClass == null && course == null
        ? campusVisualTaskForDialogue(selectedVisualTask, scene.sceneId)
        : selectedVisualTask;
    return (sceneTask, course);
  }

  CampusEventContact? _activeEventContact(CampusRun activeRun,
      DialogueScene scene, CampusSceneSpec spec, String? course) {
    if (scene.isIfScene) return null;
    final instructor = _activeWeeklyClass?.professor ??
        (course == null ? null : activeRun.instructor(course));
    if (instructor != null) {
      return campusContactById(activeRun, 'professor:${instructor.$2}',
          fallbackName: instructor);
    }
    final target = _pendingTargetContactId;
    if (!scene.isSpecialStoryScene &&
        !spec.isSolo &&
        target != null &&
        (target.startsWith('professor:') ||
            campusPeers.containsKey(target) ||
            campusRecurringContacts.containsKey(target) ||
            activeRun.crushIds.contains(target) ||
            CampusClassmateRoster.crushSlots.contains(target) ||
            target == 'crush')) {
      return campusContactById(activeRun, target);
    }
    final approved = approvedCampusEventsById[scene.sceneId];
    if (approved != null) {
      if (approved.faculty) {
        final name = (scene.speakerNameEn, scene.speakerNameZh);
        final id = 'professor:${name.$2}';
        return (
          id: id,
          styleKey: id,
          name: activeRun.contactDisplayName(id, name),
          bond: CampusBond.mentor
        );
      }
      return campusEventContact(activeRun, scene) ??
          campusAuthoredEventContact(
              activeRun, scene, approved.role ?? spec.speaker);
    }
    if (scene.isMilestoneScene) {
      return campusEventContact(activeRun, scene);
    }
    if (spec.isSolo) return null;
    return campusEventContact(activeRun, scene) ??
        campusAuthoredEventContact(activeRun, scene, spec.speaker);
  }

  ({CampusTask visualTask, CampusSceneSpec spec, CampusEventContact? contact})
      _eventPresentation(CampusTask entry, DialogueScene scene) {
    final cached = _presentation;
    if (cached != null &&
        identical(cached.entry, entry) &&
        identical(cached.dialogue, scene)) {
      return (
        visualTask: cached.visualTask,
        spec: cached.spec,
        contact: cached.contact
      );
    }
    final (visualTask, course) = _eventSceneTask(entry, scene);
    final weekly = _activeWeeklyClass;
    final spec = weekly == null
        ? campusSceneSpec(visualTask)
        : campusWeeklyClassSceneSpec(weekly);
    final contact = _activeEventContact(run, scene, spec, course);
    _presentation = (
      entry: entry,
      dialogue: scene,
      visualTask: visualTask,
      spec: spec,
      contact: contact,
    );
    return (visualTask: visualTask, spec: spec, contact: contact);
  }

  Widget _activeEventPage(CampusTask task) {
    final weekly = _activeWeeklyClass;
    final scene = _dialogue!;
    final presentation = _eventPresentation(task, scene);
    final sceneTask = presentation.visualTask;
    final sceneSpec = presentation.spec;
    final eventContact = presentation.contact;
    final resolvedNpc = eventContact == null
        ? null
        : campusPersonStyle(run, eventContact.styleKey,
            playerLook: widget.appearance.look);
    return ListView(
      key: const ValueKey('campus-active-event'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        Row(children: [
          if (weekly != null)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(Icons.school_rounded, color: seafoam, size: 22),
            ),
          Expanded(
              child: Text(
                  scene.isIfScene && scene.speakerNameZh.trim().isNotEmpty
                      ? context.choose(scene.speakerNameEn, scene.speakerNameZh)
                      : context.choose(task.title.$1, task.title.$2),
                  style: campusHeading.copyWith(color: eventInk))),
          if (approvedCampusEventsById[scene.sceneId]?.location
              case final location?)
            Flexible(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 2),
                child: Text(
                  context.choose(location.$1, location.$2),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: softInk),
                ),
              ),
            ),
          if (weekly != null &&
              run.totalWeekPlayed >= 3 &&
              !_eventSettled &&
              !_settlingChoice)
            IconButton(
              key: const ValueKey('weekly-class-quick-skip'),
              tooltip: context.choose(
                'Quick finish classes',
                '快速上完本周主课',
              ),
              onPressed: _quickSkipWeeklyClasses,
              icon: const Icon(
                Icons.keyboard_double_arrow_right_rounded,
                color: seafoam,
              ),
            ),
        ]),
        const SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.only(bottom: weekly == null ? 10 : 18),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: weekly != null
                  ? Color.lerp(eventPaper, seafoam, .04)
                  : eventPaper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: weekly != null
                      ? seafoam.withValues(alpha: .32)
                      : cardLine),
            ),
            child: Stack(
              children: [
                if (weekly != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _WeeklyRoutinePatternPainter(
                          courseCode: weekly.courseId,
                          accent: seafoam,
                        ),
                      ),
                    ),
                  ),
                CampusLiveEventViewport(
                  key: ValueKey('roguelike-scene-${task.id}'),
                  task: sceneTask,
                  spec: sceneSpec,
                  active: _selectedTab == CampusTab.campus,
                  resultExpression: _eventSettlement?.expression,
                  resultBeat: switch (_eventSettlement) {
                    null => null,
                    CampusDialogueSettlement(
                      risk: DialogueRiskResolution(
                        outcome: DialogueRiskOutcome.nearMiss
                      )
                    ) =>
                      CampusFaceBeat.nearMiss,
                    CampusDialogueSettlement(
                      risk: DialogueRiskResolution(
                        outcome: DialogueRiskOutcome.miss
                      )
                    ) =>
                      CampusFaceBeat.miss,
                    _ => CampusFaceBeat.success,
                  },
                  appearance: widget.appearance,
                  npc: sceneSpec.isSolo ? null : resolvedNpc,
                  requirePairedCast: !sceneSpec.isSolo && resolvedNpc != null,
                  occurrence: _activeSceneOccurrence,
                  reduced: MediaQuery.disableAnimationsOf(context),
                ),
              ],
            ),
          ),
        ),
        CampusDialogueOverlay(
          key: ValueKey(scene.sceneId),
          scene: scene,
          contact: eventContact,
          contactStyle: resolvedNpc,
          castResolved: true,
          run: _settledEventRun ?? run,
          appearance: widget.appearance,
          title: context.choose(task.title.$1, task.title.$2),
          intro: context.choose(task.detail.$1, task.detail.$2),
          previewForChoice: _choicePreview,
          canChoose: _canAffordMealChoice,
          onUseItem: (id) =>
              _shopAction('roguelikeUseItem', id, itemFeedback: false),
          onChoice: _applyChoice,
          settlement: _eventSettlement,
          onContinue: _closeEvent,
        ),
      ],
    );
  }
}

class _WeeklyRoutinePatternPainter extends CustomPainter {
  const _WeeklyRoutinePatternPainter({
    required this.courseCode,
    required this.accent,
  });

  final String courseCode;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = accent.withValues(alpha: .065)
      ..strokeWidth = 1.0;
    const step = 22.0;
    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * .45, size.height),
        gridPaint,
      );
    }
    final dotPaint = Paint()..color = accent.withValues(alpha: .08);
    for (var x = 14.0; x < size.width; x += 36) {
      for (var y = 14.0; y < size.height; y += 32) {
        canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
      }
    }
    final tp = TextPainter(
      text: TextSpan(
        text: courseCode.toUpperCase(),
        style: TextStyle(
          color: accent.withValues(alpha: .085),
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 3.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 14, 10));
  }

  @override
  bool shouldRepaint(_WeeklyRoutinePatternPainter oldDelegate) =>
      oldDelegate.courseCode != courseCode || oldDelegate.accent != accent;
}
