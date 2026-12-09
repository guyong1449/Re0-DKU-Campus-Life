part of '../campus_roguelike_dashboard.dart';

extension _DashboardSceneStage on _CampusRoguelikeDashboardState {
  ScheduledCampusStory? _pickWeeklyPreEvent() {
    final scheduled = autoFestivalForWeek(run);
    if (scheduled == null) return null;
    return scheduled.dialogueFor(run).choices
            .any((choice) => choiceMeetsStatRequirements(run, choice))
        ? scheduled
        : null;
  }

  void _applyWeeklyPreEventState(ScheduledCampusStory festival) {
    final sceneKey = festival.sceneKeyFor(run);
    final dialogue = festival.dialogueFor(run);
    _busy = true;
    _sceneSession.showingRoutineIntro = false;
    _sceneSession.inWeeklyPreEvent = true;
    _sceneSession.activeWeeklyClass = null;
    _sceneSession.clearSettlement();
    _sceneSession.pendingActionId = 'life';
    _sceneSession.pendingEventId = null;
    _sceneSession.pendingTargetContactId = null;
    _sceneSession.pendingTaskCardId = null;
    // Mark as shown only with the committed approved-event settlement.
    // Entering a scene or using a supply must not make a dropped session skip it.
    _sceneSession.pendingStoryEffect = (draft, _, __) {
      draft.roguelikeCounters['autoFestivalShownWeek'] = draft.totalWeekPlayed;
    };
    _sceneSession.activeSceneOccurrence = (run.sceneSeenCount(festival.id) + 1).clamp(1, 1 << 30);
    _sceneSession.dialogue = dialogue;
    _sceneSession.activeTask = CampusTask(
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
    _sceneSession.routineIntroTimer?.cancel();
    if (!mounted) return;
    if (CampusWeeklyClassEngine.needsClass(run)) {
      _updateDashboard(() {
        _sceneSession.showingRoutineIntro = false;
        _sceneSession.inWeeklyPreEvent = false;
        _sceneSession.clearSettlement();
        _applyWeeklyClassState();
      });
      return;
    }
    final preEvent = _pickWeeklyPreEvent();
    if (preEvent != null) {
      _updateDashboard(() => _applyWeeklyPreEventState(preEvent));
      return;
    }
    _updateDashboard(() => _sceneSession.showingRoutineIntro = false);
  }

  void _openWeeklyRoutineIntroOrClass() {
    if (_sceneSession.showingRoutineIntro) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced || _sceneSession.routineIntroShownWeek == run.totalWeekPlayed) {
      _updateDashboard(() {
        _sceneSession.showingRoutineIntro = false;
        _sceneSession.inWeeklyPreEvent = false;
        _sceneSession.clearSettlement();
        _applyWeeklyClassState();
      });
      return;
    }
    _sceneSession.routineIntroTimer?.cancel();
    _updateDashboard(() {
      _sceneSession.routineIntroShownWeek = run.totalWeekPlayed;
      _sceneSession.showingRoutineIntro = true;
    });
  }

  bool _chainNextWeeklyRoutine() {
    if (CampusWeeklyClassEngine.needsClass(run)) {
      _updateDashboard(() {
        _sceneSession.afterEvent = null;
        _sceneSession.clearSettlement();
        _sceneSession.inWeeklyPreEvent = false;
        _applyWeeklyClassState();
      });
      return true;
    }
    final preEvent = _pickWeeklyPreEvent();
    if (preEvent != null) {
      _updateDashboard(() {
        _sceneSession.afterEvent = null;
        _applyWeeklyPreEventState(preEvent);
      });
      return true;
    }
    return false;
  }

  Widget _buildWeeklyRoutineIntro() {
    final courses =
        CampusWeeklyClassEngine.majorCourses(run).map(courseCode).join(' · ');
    final preEvent = _pickWeeklyPreEvent();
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
    if (_sceneSession.activeWeeklyClass == null || _sceneSession.settlingChoice || _eventSettled) return;
    _updateDashboard(() => _sceneSession.settlingChoice = true);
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
        _updateDashboard(() => _sceneSession.settlingChoice = false);
        return;
      }
      latest = widget.readSettledRun?.call() ?? draft;
    }
    _updateDashboard(() {
      _sceneSession.settlingChoice = false;
      _sceneSession.activeWeeklyClass = null;
      _sceneSession.activeTask = null;
      _sceneSession.dialogue = null;
      _sceneSession.clearSettlement();
      _busy = false;
    });
  }

  bool get _weekendBlocksEntry =>
      _weekSession.weekendPromptScheduled ||
      (run.roguelikeCounters['weekendShopPromptPending'] == 1 &&
          _weekSession.failedWeekend != (run.totalWeekPlayed, run.phase));

  bool get _canOpenWeeklyClass =>
      _chromeSession.selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _sceneSession.activeTask == null &&
      !_sceneSession.showingRoutineIntro &&
      CampusWeeklyClassEngine.needsClass(run);

  ScheduledCampusStory? get _availableFestival {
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
      _chromeSession.selectedTab == CampusTab.campus &&
      !_busy &&
      !_weekendBlocksEntry &&
      _sceneSession.activeTask == null &&
      !CampusWeeklyClassEngine.needsClass(run) &&
      !_courseSelectionRequired &&
      _availableFestival != null;

  void _scheduleWeeklyFestival() {
    if (_weekSession.weeklyFestivalScheduled || !_canOpenWeeklyFestival) return;
    _weekSession.weeklyFestivalScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weekSession.weeklyFestivalScheduled = false;
      if (!mounted || !_canOpenWeeklyFestival) return;
      final festival = _availableFestival;
      if (festival == null) return;
      _updateDashboard(() => _applyWeeklyPreEventState(festival));
    });
  }

  void _applyWeeklyClassState() {
    final session = CampusWeeklyClassEngine.buildSession(run);
    _busy = true;
    _sceneSession.activeWeeklyClass = session;
    _sceneSession.dialogue = session.dialogue;
    _sceneSession.activeSceneOccurrence =
        run.sceneSeenCount(CampusWeeklyClassEngine.sceneKey(session.courseId)) +
            1;
    _sceneSession.activeTask = CampusTask(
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
    if (_weekSession.weeklyClassScheduled || !_canOpenWeeklyClass) return;
    _weekSession.weeklyClassScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weekSession.weeklyClassScheduled = false;
      if (!mounted || !_canOpenWeeklyClass) return;
      _openWeeklyRoutineIntroOrClass();
    });
  }

  void _startTaskCard(CampusTaskCard card) {
    if (card.requiresUnlock && !card.unlocked) return;
    if (card.actionId == 'meal') {
      if (_busy || _weekSession.weekendPromptScheduled) return;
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

  DialogueScene _resolveOptionScene(CampusDashboardActionOption selected,
      {void Function(CampusStoryEffect effect)? onStoryEffect}) {
    final previewRun = CampusRun.fromJson(run.toJson());
    if (selected.eventId case final id?) {
      final story = campusEventRegistry.byId[id];
      if (story is! QueuedCampusStory) {
        throw StateError('No queued story is registered for $id');
      }
      return story.dialogueFor(previewRun);
    }
    final isIfCard =
        selected.forceDialogue && selected.icon == Icons.auto_stories_outlined;
    return resolvePostAnimationDialogue(
      previewRun,
      selected.actionId,
      sceneSource: selected.sceneSource,
      forceIfOpportunity: isIfCard,
      suppressStoryMilestone: !selected.forceDialogue,
      includeIfRoutes: isIfCard,
      includeMilestones: selected.forceDialogue && !isIfCard,
      includeStageOne: isIfCard,
      onStoryEffect: onStoryEffect,
      allowApproved: !selected.forceDialogue &&
          _mealPrice(selected.actionId, selected.sceneSource) == 0,
    );
  }

  Future<void> _startAction(
    CampusDashboardActionOption selected, {
    int? taskCardId,
    String? targetContactId,
  }) async {
    if (_busy || _weekSession.weekendPromptScheduled) return;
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
      _chromeSession.armedOptionKey = null;
      _sceneSession.pendingActionId = selected.actionId;
      _sceneSession.pendingEventId = selected.eventId;
      _sceneSession.pendingTaskCardId = taskCardId;
      _sceneSession.pendingTargetContactId = targetContactId;
      _sceneSession.choosingMealForTask = null;
      _sceneSession.pendingStoryEffect = storyEffect;
      _sceneSession.activeSceneOccurrence = approved == null
          ? run.sceneSeenCount(selected.eventId ?? selected.sceneSource) + 1
          : seenRun.sceneSeenCount(approved.id).clamp(1, 1 << 30);
      final displayScene = scene;
      _sceneSession.dialogue = displayScene;
      _sceneSession.activeTask = CampusTask(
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
    final buff = _sceneSession.activeWeeklyClass != null
        ? CampusWeeklyClassEngine.choiceFor(choice.choiceId)
        : null;
    final scene = _sceneSession.dialogue;
    if (scene == null) return const CampusChoicePreview();
    return CampusStatPreviewEngine.previewChoice(
      run,
      scene,
      choice,
      actionId: _sceneSession.pendingActionId,
      sceneSource: _sceneSession.activeTask?.sceneSource,
      includeBaseAction: true,
      primaryTaskCardId: _sceneSession.pendingTaskCardId,
      weeklyClassBuff: buff,
    );
  }

  void _closeEvent() {
    if (_sceneSession.settlingChoice || !_eventSettled) return;
    final after = _sceneSession.afterEvent;
    final completed = _eventSettled;
    final wasWeeklyClass = _sceneSession.activeWeeklyClass != null;
    final wasWeeklyPreEvent = _sceneSession.inWeeklyPreEvent;
    if (completed &&
        wasWeeklyClass &&
        !_courseSelectionRequired &&
        _chainNextWeeklyRoutine()) {
      after?.call();
      return;
    }
    _updateDashboard(() {
      _sceneSession.clearAction();
      _busy = false;
      if (completed && _courseSelectionRequired) {
        _chromeSession.selectedTab = CampusTab.courses;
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
    if (_sceneSession.activeWeeklyClass != null) return _applyWeeklyClassChoice(choice);
    final scene = _sceneSession.dialogue;
    final actionId = _sceneSession.pendingActionId;
    final source = _sceneSession.activeTask?.sceneSource;
    if (scene == null ||
        actionId == null ||
        source == null ||
        _sceneSession.settlingChoice ||
        _eventSettled ||
        !_canAffordMealChoice(choice)) {
      return null;
    }
    final previousRun = run;
    _updateDashboard(() {
      _sceneSession.settlingChoice = true;
      _sceneSession.settledEventRun = previousRun;
    });
    final readSettledRun = widget.readSettledRun;
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final task = _sceneSession.activeTask;
    final contact = task == null || scene.isIfScene
        ? null
        : _eventPresentation(task, scene).contact;
    final prepared = CampusActionCoordinator.prepareChoice(CampusActionRequest(
      previousRun: previousRun,
      actionId: actionId,
      scene: scene,
      choice: choice,
      sceneSource: source,
      pendingEventId: _sceneSession.pendingEventId,
      pendingTaskCardId: _sceneSession.pendingTaskCardId,
      pendingTargetContactId: _sceneSession.pendingTargetContactId,
      contact: contact == null
          ? null
          : CampusEncounterContact(
              id: contact.id,
              bond: contact.bond,
              name: contact.name,
            ),
      storyEffect: _sceneSession.pendingStoryEffect,
    ));
    if (prepared == null) {
      _updateDashboard(() {
        _sceneSession.settlingChoice = false;
        _sceneSession.settledEventRun = null;
      });
      return null;
    }
    final contactName = contact == null
        ? null
        : campusContactDisplayName(contact.name, context.isChinese);
    final saved =
        await _commitActionDraft(actionId, prepared.draft, prepared.settlement);
    if (!mounted) return null;
    if (saved == null) {
      _updateDashboard(() {
        _sceneSession.settlingChoice = false;
        _sceneSession.settledEventRun = null;
      });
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
      choiceId: prepared.exhaustedBeforeAction ? null : choice.choiceId,
      exhaustedBeforeAction: prepared.exhaustedBeforeAction,
      expression: campusReactionFace(
        scene.sceneId,
        scene.expressionTag,
        switch (risk?.outcome) {
          _ when prepared.exhaustedBeforeAction => CampusFaceBeat.miss,
          DialogueRiskOutcome.nearMiss => CampusFaceBeat.nearMiss,
          DialogueRiskOutcome.miss => CampusFaceBeat.miss,
          _ => CampusFaceBeat.success,
        },
        previousRun.seed + prepared.previousWeek * 17 + _sceneSession.activeSceneOccurrence,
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
    } else if (drops.isEmpty && !prepared.exhaustedBeforeAction) {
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
      _sceneSession.settlingChoice = false;
      _sceneSession.eventSettlement = settlement;
      _sceneSession.settledEventRun = settled;
      _sceneSession.afterEvent = () {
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
    final session = _sceneSession.activeWeeklyClass;
    final buff = CampusWeeklyClassEngine.choiceFor(choice.choiceId);
    if (session == null || buff == null || _sceneSession.settlingChoice || _eventSettled) {
      return null;
    }
    final before = _actionStats(run);
    final owned = run.ownedItemIds.toSet();
    final stacks = Map<String, int>.of(run.consumables);
    final achievementsBefore =
        AchievementState.fromJson(_achievementState.toJson());
    final draft = CampusRun.fromJson(run.toJson());
    _updateDashboard(() => _sceneSession.settlingChoice = true);
    final saved = await _commitActionDraft(choice.choiceId, draft);
    if (!mounted) return null;
    if (saved == null) {
      _updateDashboard(() => _sceneSession.settlingChoice = false);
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
      weeklyClassBuffKind: buff,
      dropSourceDomain: ('Core class drop', '主课掉落'),
      achievements: unlocks,
      affinityChange: choice.contactDelta,
      rewardsRun: settled,
    );
    CampusAudio.feedbackForChoiceSettlement(affinity: choice.contactDelta);
    _updateDashboard(() {
      _sceneSession.settlingChoice = false;
      _sceneSession.settledEventRun = settled;
      _sceneSession.eventSettlement = settlement;
      if (unlocks.isNotEmpty) {
        _sceneSession.afterEvent = () {
          unawaited(_weekNotices.achievements(context, unlocks, run: settled));
        };
      } else {
        _sceneSession.afterEvent = () => _maybeShowLowEnergyNotice(settled);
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
    if (_weekSession.showingWeekRecap) return CampusBgmScene.recap;
    final task = _sceneSession.activeTask;
    final scene = _sceneSession.dialogue;
    if (task == null || scene == null || _sceneSession.activeWeeklyClass != null) {
      return CampusBgmScene.daily;
    }
    final (sceneTask, _) = _eventSceneTask(task, scene);
    return CampusBgmScene.forEvent(scene.sceneId,
        cafeVenue: sceneTask.id != 'campusBreakfast' &&
            campusSceneSpec(sceneTask).setting == CampusSetting.cafe);
  }

  (CampusTask, String?) _eventSceneTask(CampusTask task, DialogueScene scene) {
    final course = !scene.isSpecialStoryScene &&
            !campusEventRegistry.byId.containsKey(scene.sceneId) &&
            _sceneSession.pendingActionId == 'class' &&
            task.id == 'gcc'
        ? run.enrolledCourseIds.firstOrNull ??
            majorPack(run.majorId).coreCourseIds.first
        : null;
    final selectedVisualTask = course == null
        ? task
        : CampusTask(
            'classroom:$course', task.title, task.detail, 'academic', 1, 1,
            course: course);
    final sceneTask = _sceneSession.activeWeeklyClass == null && course == null
        ? campusVisualTaskForDialogue(selectedVisualTask, scene.sceneId)
        : selectedVisualTask;
    return (sceneTask, course);
  }

  CampusEventContact? _activeEventContact(CampusRun activeRun,
      DialogueScene scene, CampusSceneSpec spec, String? course) {
    final cast = campusEventRegistry.byId[scene.sceneId]?.cast;
    if (cast != null) {
      return campusResolveStoryCast(activeRun, scene, cast, isSolo: spec.isSolo);
    }
    if (scene.isIfScene) {
      return spec.isSolo
          ? null
          : campusIfVisualContact(activeRun, scene.sceneId, spec.speaker);
    }
    final instructor = _sceneSession.activeWeeklyClass?.professor ??
        (course == null ? null : activeRun.instructor(course));
    if (instructor != null) {
      return campusContactById(activeRun, 'professor:${instructor.$2}',
          fallbackName: instructor);
    }
    final target = _sceneSession.pendingTargetContactId;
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
    if (scene.isMilestoneScene) {
      return campusEventContact(activeRun, scene);
    }
    if (spec.isSolo) return null;
    return campusEventContact(activeRun, scene) ??
        campusAuthoredEventContact(activeRun, scene, null);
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
    final weekly = _sceneSession.activeWeeklyClass;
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
    final weekly = _sceneSession.activeWeeklyClass;
    final scene = _sceneSession.dialogue!;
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
          if (campusEventRegistry.byId[scene.sceneId]?.location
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
              !_sceneSession.settlingChoice)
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
                  active: _chromeSession.selectedTab == CampusTab.campus,
                  resultExpression: _sceneSession.eventSettlement?.expression,
                  settledChoiceId: _sceneSession.eventSettlement?.choiceId,
                  resultBeat: switch (_sceneSession.eventSettlement) {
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
                  requirePairedCast: !sceneSpec.isSolo &&
                      (scene.isIfScene ||
                          campusHasAuthoredSceneDrawer(sceneTask.id) ||
                          resolvedNpc != null),
                  occurrence: _sceneSession.activeSceneOccurrence,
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
          run: _sceneSession.settledEventRun ?? run,
          appearance: widget.appearance,
          title: context.choose(task.title.$1, task.title.$2),
          intro: context.choose(task.detail.$1, task.detail.$2),
          previewForChoice: _choicePreview,
          canChoose: _canAffordMealChoice,
          sparkSuppliesAvailable: _sceneSession.activeWeeklyClass == null &&
              (_sceneSession.pendingActionId != null &&
               CampusSparkEngine.canRollSpark(_sceneSession.pendingActionId!)),
          onUseItem: (id) =>
              _shopAction('roguelikeUseItem', id, itemFeedback: false),
          onChoice: _applyChoice,
          settlement: _sceneSession.eventSettlement,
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
