part of 'campus_run.dart';

CampusRun _campusRunFromJson(Map<String, dynamic> json) {
  final run = CampusRun(
      json['seed'] as int,
      demo: json['demo'] == true,
      // FALLBACK_POLICY[legacy-save]: Pre-sprint saves omit campaignWeeks and default to fullCampaignWeeks.
      campaignWeeks:
          json['campaignWeeks'] as int? ?? CampusBalanceConfig.fullCampaignWeeks)
    ..majorId = _restoredMajorId(json['majorId'])
    ..enrolledCourseIds = _restoredStringList(json['enrolledCourseIds']).toSet().toList()
    ..completedCourseIds =
        _restoredStringList(json['completedCourseIds']).toSet()
    // FALLBACK_POLICY[legacy-save]: Pre-roguelike saves omit session/week and core stat fields; restore starting defaults.
    ..sessionIndex = (json['sessionIndex'] as int? ?? 1).clamp(1, 10)
    ..weekInSession = json['weekInSession'] as int? ?? 1
    ..totalWeekPlayed = json['totalWeekPlayed'] as int? ?? 1
    ..academic = (json['academic'] as int? ?? CampusBalanceConfig.defaultStartingAcademic).clamp(0, CampusBalanceConfig.maxCoreStat)
    ..tech = (json['tech'] as int? ?? CampusBalanceConfig.defaultStartingTech).clamp(0, CampusBalanceConfig.maxCoreStat)
    ..social = (json['social'] as int? ?? CampusBalanceConfig.defaultStartingSocial).clamp(0, CampusBalanceConfig.maxCoreStat)
    ..money = math.max(0, json['money'] as int? ?? CampusBalanceConfig.defaultStartingMoney)
    ..achievementRunId = json['achievementRunId'] as String?
    ..totalMoneyEarned = json['totalMoneyEarned'] as int? ?? 0
    ..traitId = _restoredTraitId(json['traitId'])
    ..currentSeasonPlan = _restoredSeasonPlan(json['currentSeasonPlan'])
    ..equippedItemIds = _restoredStringList(json['equippedItemIds'])
        .where((id) => campusItemsById[id]?.isConsumable == false)
        .toSet()
    ..ownedItemIds = _restoredStringList(json['ownedItemIds'])
    ..consumables = (_restoredStringIntMap(json['consumables'])
      ..removeWhere((_, count) => count <= 0))
    ..weeklyShopOfferIds = _restoredStringList(json['weeklyShopOfferIds'])
    ..taskBoard = [
      if (json['taskBoard'] is List)
        for (final value in json['taskBoard'] as List)
          if (_restoredTaskCard(value) case final card?) card,
    ]
    ..lockedTaskCard = _restoredTaskCard(json['lockedTaskCard'])
    // FALLBACK_POLICY[legacy-save]: Older saves omit task-board, drop-pity, flow-combo, and event-scheduling fields.
    ..taskBoardWeek = json['taskBoardWeek'] as int? ?? 0
    ..nextTaskCardId = json['nextTaskCardId'] as int? ?? 1
    ..taskBoardRefreshWeek = json['taskBoardRefreshWeek'] as int? ?? 0
    ..taskBoardRefreshCount = json['taskBoardRefreshCount'] as int? ?? 0
    ..dailyDropMisses = json['dailyDropMisses'] as int? ?? 0
    ..flowCombo = (json['flowCombo'] as int? ?? 0)
        .clamp(0, CampusSparkAndTaskBalance.maxFlowCombo)
    ..lastCompletedTaskCardId = json['lastCompletedTaskCardId'] as int?
    ..lastDailyDropItemId = json['lastDailyDropItemId'] as String?
    ..lastDailyDropGuaranteed = json['lastDailyDropGuaranteed'] == true
    ..lastSurpriseDropItemId = json['lastSurpriseDropItemId'] as String?
    ..scheduledRandomEventWeek =
        (json['scheduledRandomEventWeek'] as int? ?? 0)
            .clamp(0, CampusBalanceConfig.fullCampaignWeeks)
    ..scheduledRandomEventIds =
        _restoredStringList(json['scheduledRandomEventIds'])
    ..pendingExtraEvents = [
      if (json['pendingExtraEvents'] is List)
        for (final value in json['pendingExtraEvents'] as List)
          if (CampusPendingExtraEvent.fromJson(value) case final pending?)
            pending,
    ]
    ..recentRandomEventIds = _restoredStringList(json['recentRandomEventIds'])
    ..randomEventPity = _restoredStringIntMap(json['randomEventPity'])
    ..ifProgress = _restoredStringMap(json['ifProgress'], IfRouteProgress.fromJson)
    ..lockedIfRouteId = json['lockedIfRouteId'] as String?
    ..socialNetwork = _restoredStringMap(json['socialNetwork'], CampusNetworkNode.fromJson)
    ..crushIds = _restoredStringList(json['crushIds']).toSet()
    ..roommateBySession.addAll(_restoredRoommateBySession(json['roommateBySession']))
    // FALLBACK_POLICY[legacy-save]: Older saves omit romancePartnerLimit and default to defaultRomancePartnerLimit.
    ..romancePartnerLimit = (json['romancePartnerLimit'] is int
            ? json['romancePartnerLimit'] as int
            : CampusNetworkBalance.defaultRomancePartnerLimit)
        .clamp(1, CampusNetworkBalance.maxRomancePartnerLimit)
    ..roguelikeCounters = _restoredStringIntMap(json['roguelikeCounters'])
    ..sceneReplays.addEntries([
      if (json['sceneReplays'] case final List entries)
        for (final item in entries)
          if (CampusSceneReplay.fromJson(item) case final replay?)
            MapEntry(replay.key, replay),
    ])
    ..chosenSeasonPlans = _restoredStringList(json['chosenSeasonPlans']).toSet()
    ..enteredIfRouteId = json['enteredIfRouteId'] as String?
    ..enteredIfRouteIds = _restoredEnteredIfRouteIds(
        json['enteredIfRouteIds'], json['enteredIfRouteId'] as String?)
    ..primaryEndingOverrideId = json['primaryEndingOverrideId'] as String?
    // FALLBACK_POLICY[legacy-save]: Older saves omit endingHintsEnabled and default to true.
    ..endingHintsEnabled = json['endingHintsEnabled'] as bool? ?? true
    ..studentName = CampusRun.validStudentName(json['studentName']) ?? ''
    ..gender = CampusRun.validGender(json['gender'])
    ..pronouns = CampusRun.validPronouns(json['pronouns'])
    ..researchTopic = relationshipText(json['researchTopic'], 80)
    ..mentorCourse = relationshipText(json['mentorCourse'], 32)
    ..mentorName = relationshipText(json['mentorName'], 24)
    ..researchMentorKeys.addAll({
      for (final key in _restoredStringList(json['researchMentorKeys']))
        if (key.trim().isNotEmpty)
          CampusFacultyRoster.bilingualName(
            key.startsWith('professor:') ? key.substring(10).trim() : key.trim(),
          ).$2,
    })
    ..relationships = CampusRelationships.fromJson(json['relationships'])
    ..contactNames.addAll(_restoredStringMap(
      json['contactNames'],
      (value) => relationshipText(value, 24),
      mapKey: CampusRun.canonicalContactId,
    ))
    ..contactRoles.addAll(_restoredStringMap(
      json['contactRoles'],
      (value) => relationshipText(value, 24),
      mapKey: CampusRun.canonicalContactId,
    ))
    ..contactLooks.addAll(_restoredStringMap(
      json['contactLooks'],
      (value) => value is String ? value : null,
      mapKey: CampusRun.canonicalContactId,
    ))
    ..contactGenders.addAll(_restoredStringMap(
      json['contactGenders'],
      (value) => value == 'man' || value == 'woman' ? value as String : null,
      mapKey: CampusRun.canonicalContactId,
    ))
    ..contactSprites.addAll(_restoredStringMap(
      json['contactSprites'],
      CampusContactSpriteOverride.fromJson,
      mapKey: CampusRun.canonicalContactId,
    ))
    ..contactPortraits.addAll(_restoredStringMap(
      json['contactPortraits'],
      CampusCustomPortrait.tryFromJson,
      mapKey: CampusRun.canonicalContactId,
    ))
    ..studentHistory = {
      for (final entry in (json['studentHistory'] as Map? ?? {}).entries)
        if (entry.value is List)
          entry.key as String: [
            for (final raw in entry.value as List)
              if (CampusRelationshipEpisode.fromJson(raw) case final episode?)
                episode
          ],
    }
    ..completedCustomInvites = {
      if (json['completedCustomInvites'] is Map)
        for (final item in (json['completedCustomInvites'] as Map).values)
          if (CampusRelationshipEpisode.fromJson(item) case final episode?)
            episode.id: episode,
    }
    ..session = json['session'] as int
    ..week = json['week'] as int
    ..phase = CampusPhase.values.byName(json['phase'] as String)
    ..track = json['track'] as String?
    ..targetCourse = json['targetCourse'] as String?
    // FALLBACK_POLICY[legacy-save]: Older career saves may omit goal, grading, energy, sanity, or study; restore original defaults.
    ..goal = json['goal'] as String? ?? 'balanced'
    ..grading = json['grading'] as String? ?? 'balanced'
    ..energy = json['energy'] as int? ?? 80
    ..dailyLife = (json['dailyLife'] as int?)?.clamp(0, 100)
    ..sanity = (json['sanity'] as int? ?? 5)
        .clamp(0, json['dailyLife'] == null ? 8 : 100)
    ..research = json['research'] as int
    ..study = json['study'] as int? ?? 65
    ..life = json['life'] as int
    ..pe = json['pe'] as int
    ..doingPe = json['doingPe'] == true
    ..rushWaitlist = json['rushWaitlist'] == true
    ..waitlist = json['waitlist'] as String?
    ..backup = json['backup'] as String?
    ..fullCourse = json['fullCourse'] as String?
    ..courses = List<String>.from(json['courses'] as List)
    ..careerWeeks.addEntries([
      for (final item
          in (json['careerWeeks'] as List? ?? const []).whereType<Map>())
        MapEntry(item['round'] as int, CampusCareerWeek.fromJson(item)),
    ])
    ..summerPaths.addEntries([
      for (final item
          in (json['summerPaths'] as List? ?? const []).whereType<Map>())
        MapEntry(item['year'] as int,
            (path: item['path'] as String, showcase: item['showcase'] == true)),
    ])
    ..transcript = Map<String, int>.from(json['transcript'] as Map)
    ..memories = _restoredStringList(json['memories'])
    .._restoreProfessors(json)
    .._seedResearchMentorKeys();
  // FALLBACK_POLICY[legacy-save]: Retained equipment from older saves without ownedItemIds implies ownership.
  run.ownedItemIds.addAll(
    run.equippedItemIds.where((id) => !run.ownedItemIds.contains(id)),
  );
  return run;
}

// FALLBACK_POLICY[legacy-save]: Missing or retired majorId in legacy saves defaults to 'amcs'.
String _restoredMajorId(Object? value) =>
    value is String && CampusRun.supportedMajorIds.contains(value)
        ? value
        : 'amcs';

// FALLBACK_POLICY[legacy-save]: Missing or retired traitId in legacy saves defaults to 'perfect_gpa'.
String _restoredTraitId(Object? value) => value is String &&
        (campusTraitConfigs.containsKey(value) ||
            value == campusDefaultTraitConfig.id)
    ? value
    : 'perfect_gpa';

// FALLBACK_POLICY[legacy-save]: Missing or retired season plan IDs in legacy saves clear to null.
String? _restoredSeasonPlan(Object? value) =>
    value is String && campusSeasonPlanConfigs.containsKey(value)
        ? value
        : null;

// FALLBACK_POLICY[legacy-save]: Drop task cards referencing retired templates when loading older saves.
CampusTaskCard? _restoredTaskCard(Object? value) {
  if (value is! Map) return null;
  final card = CampusTaskCard.fromJson(value);
  return campusTaskTemplates.containsKey(card.templateId) ? card : null;
}

// FALLBACK_POLICY[legacy-save]: Backfill enteredIfRouteIds from legacy single-value enteredIfRouteId.
List<String> _restoredEnteredIfRouteIds(
  Object? listValue,
  String? enteredSingle,
) {
  final restored = _restoredStringList(listValue);
  if (enteredSingle != null && !restored.contains(enteredSingle)) {
    restored.add(enteredSingle);
  }
  return restored;
}

List<String> _restoredStringList(Object? value) => [
      if (value is List)
        for (final item in value)
          if (item is String) item,
    ];

Map<String, V> _restoredStringMap<V>(
  Object? value,
  V? Function(Object? raw) parse, {
  String Function(String key)? mapKey,
}) =>
    {
      if (value is Map)
        for (final entry in value.entries)
          if (entry.key is String)
            if (parse(entry.value) case final parsed?)
              (mapKey != null
                  ? mapKey(entry.key as String)
                  : entry.key as String): parsed,
    };

Map<String, int> _restoredStringIntMap(Object? value) =>
    _restoredStringMap(value, (raw) => raw is int ? raw : null);

Map<int, String> _restoredRoommateBySession(Object? value) {
  if (value is! Map) return const {};
  final result = <int, String>{};
  for (final entry in value.entries) {
    final session = entry.key is int
        ? entry.key as int
        : int.tryParse(entry.key.toString());
    final rawId = entry.value;
    if (session == null || session < 1 || session > 10 || rawId is! String) {
      continue;
    }
    final canonical = CampusRun.canonicalContactId(rawId);
    if (canonical.isNotEmpty && !canonical.startsWith('professor:')) {
      result[session] = canonical;
    }
  }
  return result;
}

extension _CampusRunCodec on CampusRun {
  // FALLBACK_POLICY[legacy-save]: Backfill researchMentorKeys from legacy single mentor fields.
  void _seedResearchMentorKeys() {
    if (researchMentorKeys.isNotEmpty) return;
    final key = researchMentorKey;
    if (key != null && key.trim().isNotEmpty) {
      final normalized = CampusFacultyRoster.bilingualName(key.trim()).$2;
      if (!researchMentorKeys.contains(normalized)) {
        researchMentorKeys.add(normalized);
      }
    }
  }

  Map<String, dynamic> _encodeCampusRunJson() => {
        'seed': seed,
        'demo': demo,
        'campaignWeeks': campaignWeeks,
        'majorId': majorId,
        'enrolledCourseIds': enrolledCourseIds,
        'completedCourseIds': completedCourseIds.toList(),
        'sessionIndex': sessionIndex,
        'weekInSession': weekInSession,
        'totalWeekPlayed': totalWeekPlayed,
        'academic': academic,
        'tech': tech,
        'social': social,
        'money': money,
        if (achievementRunId != null) 'achievementRunId': achievementRunId,
        'totalMoneyEarned': totalMoneyEarned,
        'traitId': traitId,
        'currentSeasonPlan': currentSeasonPlan,
        'equippedItemIds': equippedItemIds,
        'ownedItemIds': ownedItemIds,
        'consumables': consumables,
        'weeklyShopOfferIds': weeklyShopOfferIds,
        'taskBoard': [for (final card in taskBoard) card.toJson()],
        'lockedTaskCard': lockedTaskCard?.toJson(),
        'taskBoardWeek': taskBoardWeek,
        'nextTaskCardId': nextTaskCardId,
        'taskBoardRefreshWeek': taskBoardRefreshWeek,
        'taskBoardRefreshCount': taskBoardRefreshCount,
        'dailyDropMisses': dailyDropMisses,
        'flowCombo': flowCombo,
        'lastCompletedTaskCardId': lastCompletedTaskCardId,
        'lastDailyDropItemId': lastDailyDropItemId,
        'lastDailyDropGuaranteed': lastDailyDropGuaranteed,
        'lastSurpriseDropItemId': lastSurpriseDropItemId,
        'scheduledRandomEventWeek': scheduledRandomEventWeek,
        'scheduledRandomEventIds': scheduledRandomEventIds,
        'pendingExtraEvents': [
          for (final pending in pendingExtraEvents) pending.toJson(),
        ],
        'recentRandomEventIds': recentRandomEventIds,
        'randomEventPity': randomEventPity,
        'ifProgress': ifProgress.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'lockedIfRouteId': lockedIfRouteId,
        'socialNetwork': socialNetwork.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'crushIds': crushIds.toList(),
        if (roommateBySession.isNotEmpty)
          'roommateBySession': {
            for (final entry in roommateBySession.entries)
              '${entry.key}': entry.value,
          },
        'romancePartnerLimit': romancePartnerLimit,
        'roguelikeCounters': roguelikeCounters,
        if (sceneReplays.isNotEmpty)
          'sceneReplays': sceneReplays.values.map((entry) => entry.toJson()).toList(),
        'chosenSeasonPlans': chosenSeasonPlans.toList(),
        'enteredIfRouteId': enteredIfRouteId,
        'enteredIfRouteIds': enteredIfRouteIds,
        if (primaryEndingOverrideId != null)
          'primaryEndingOverrideId': primaryEndingOverrideId,
        'endingHintsEnabled': endingHintsEnabled,
        'studentName': studentName,
        'gender': gender,
        'pronouns': pronouns,
        'researchTopic': researchTopic,
        'mentorCourse': mentorCourse,
        'mentorName': mentorName,
        if (researchMentorKeys.isNotEmpty)
          'researchMentorKeys': List<String>.of(researchMentorKeys),
        'facultyNames': Map<String, String>.of(_facultyNames),
        if (contactNames.isNotEmpty) 'contactNames': Map.of(contactNames),
        if (contactRoles.isNotEmpty) 'contactRoles': Map.of(contactRoles),
        if (contactLooks.isNotEmpty) 'contactLooks': Map.of(contactLooks),
        if (contactGenders.isNotEmpty) 'contactGenders': Map.of(contactGenders),
        if (contactSprites.isNotEmpty)
          'contactSprites': {
            for (final entry in contactSprites.entries)
              entry.key: entry.value.toJson(),
          },
        if (contactPortraits.isNotEmpty)
          'contactPortraits': {
            for (final entry in contactPortraits.entries)
              entry.key: entry.value.toJson(),
          },
        if (studentHistory.isNotEmpty)
          'studentHistory': {
            for (final e in studentHistory.entries)
              e.key: [for (final item in e.value) item.toJson()]
          },
        if (dailyLife != null) 'dailyLife': dailyLife,
        'professorEncounters': {
          for (final entry in professorEncounters.entries)
            entry.key: [entry.value.$1, entry.value.$2]
        },
        'relationships': relationships.toJson(),
        if (completedCustomInvites.isNotEmpty)
          'completedCustomInvites': completedCustomInvites
              .map((key, value) => MapEntry(key, value.toJson())),
        'session': session,
        'week': week,
        'phase': phase.name,
        'track': track,
        'targetCourse': targetCourse,
        'goal': goal,
        'grading': grading,
        'energy': energy,
        'sanity': sanity,
        'study': study,
        'research': research,
        'life': life,
        'pe': pe,
        'doingPe': doingPe,
        'waitlist': waitlist,
        if (rushWaitlist) 'rushWaitlist': true,
        'backup': backup,
        'fullCourse': fullCourse,
        'courses': courses,
        'transcript': transcript,
        if (careerWeeks.isNotEmpty)
          'careerWeeks': [for (final w in careerWeeks.values) w.toJson()],
        if (summerPaths.isNotEmpty)
          'summerPaths': [
            for (final s in summerPaths.entries)
              {
                'year': s.key,
                'path': s.value.path,
                'showcase': s.value.showcase
              }
          ],
        'memories': memories,
      };
}
