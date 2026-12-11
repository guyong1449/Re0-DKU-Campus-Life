part of 'campus_run.dart';

CampusRun _campusRunFromJson(Map<String, dynamic> json) {
  final run = CampusRun(
      json['seed'] as int,
      demo: json['demo'] as bool,
      campaignWeeks: json['campaignWeeks'] as int)
    ..majorId = json['majorId'] as String
    ..enrolledCourseIds = _restoredStringList(json['enrolledCourseIds']).toSet().toList()
    ..completedCourseIds =
        _restoredStringList(json['completedCourseIds']).toSet()
    ..sessionIndex = (json['sessionIndex'] as int).clamp(1, 10)
    ..weekInSession = json['weekInSession'] as int
    ..totalWeekPlayed = json['totalWeekPlayed'] as int
    ..academic = (json['academic'] as int).clamp(0, CampusBalanceConfig.maxCoreStat)
    ..tech = (json['tech'] as int).clamp(0, CampusBalanceConfig.maxCoreStat)
    ..social = (json['social'] as int).clamp(0, CampusBalanceConfig.maxCoreStat)
    ..money = math.max(0, json['money'] as int)
    ..achievementRunId = json['achievementRunId'] as String?
    ..totalMoneyEarned = json['totalMoneyEarned'] as int
    ..traitId = _requireTraitId(json['traitId'])
    ..currentSeasonPlan = _requireSeasonPlan(json['currentSeasonPlan'])
    ..equippedItemIds = _restoredStringList(json['equippedItemIds'])
        .where((id) => campusItemsById[id]?.isConsumable == false)
        .toSet()
    ..ownedItemIds = _restoredStringList(json['ownedItemIds'])
    ..consumables = (_restoredStringIntMap(json['consumables'])
      ..removeWhere((_, count) => count <= 0))
    ..weeklyShopOfferIds = _restoredStringList(json['weeklyShopOfferIds'])
    ..taskBoard = [
      for (final value in json['taskBoard'] as List) _requireTaskCard(value),
    ]
    ..lockedTaskCard = json['lockedTaskCard'] == null
        ? null
        : _requireTaskCard(json['lockedTaskCard'])
    ..taskBoardWeek = json['taskBoardWeek'] as int
    ..nextTaskCardId = json['nextTaskCardId'] as int
    ..taskBoardRefreshWeek = json['taskBoardRefreshWeek'] as int
    ..taskBoardRefreshCount = json['taskBoardRefreshCount'] as int
    ..dailyDropMisses = json['dailyDropMisses'] as int
    ..flowCombo = (json['flowCombo'] as int)
        .clamp(0, CampusSparkAndTaskBalance.maxFlowCombo)
    ..lastCompletedTaskCardId = json['lastCompletedTaskCardId'] as int?
    ..lastDailyDropItemId = json['lastDailyDropItemId'] as String?
    ..lastDailyDropGuaranteed = json['lastDailyDropGuaranteed'] as bool
    ..lastSurpriseDropItemId = json['lastSurpriseDropItemId'] as String?
    ..scheduledRandomEventWeek = (json['scheduledRandomEventWeek'] as int)
        .clamp(0, CampusBalanceConfig.fullCampaignWeeks)
    ..scheduledRandomEventIds =
        _restoredStringList(json['scheduledRandomEventIds'])
    ..pendingExtraEvents = [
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
    ..romancePartnerLimit = (json['romancePartnerLimit'] as int)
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
    ..enteredIfRouteIds = _restoredStringList(json['enteredIfRouteIds'])
    ..primaryEndingOverrideId = json['primaryEndingOverrideId'] as String?
    ..endingHintsEnabled = json['endingHintsEnabled'] as bool
    ..studentName = json['studentName'] as String
    ..gender = json['gender'] as String
    ..pronouns = json['pronouns'] as String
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
      if (json['studentHistory'] case final Map history)
        for (final entry in history.entries)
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
    ..goal = json['goal'] as String
    ..grading = json['grading'] as String
    ..energy = json['energy'] as int
    ..dailyLife = (json['dailyLife'] as int?)?.clamp(0, 100)
    ..sanity = (json['sanity'] as int)
        .clamp(0, json['dailyLife'] == null ? 8 : 100)
    ..research = json['research'] as int
    ..study = json['study'] as int
    ..life = json['life'] as int
    ..pe = json['pe'] as int
    ..doingPe = json['doingPe'] as bool
    ..rushWaitlist = json['rushWaitlist'] == true
    ..waitlist = json['waitlist'] as String?
    ..backup = json['backup'] as String?
    ..fullCourse = json['fullCourse'] as String?
    ..courses = List<String>.from(json['courses'] as List)
    ..careerWeeks.addEntries([
      if (json['careerWeeks'] case final List items)
        for (final item in items.whereType<Map>())
          MapEntry(item['round'] as int, CampusCareerWeek.fromJson(item)),
    ])
    ..summerPaths.addEntries([
      if (json['summerPaths'] case final List items)
        for (final item in items.whereType<Map>())
          MapEntry(item['year'] as int,
              (path: item['path'] as String, showcase: item['showcase'] == true)),
    ])
    ..transcript = Map<String, int>.from(json['transcript'] as Map)
    ..memories = _restoredStringList(json['memories'])
    .._restoreProfessors(json);
  return run;
}

String _requireTraitId(Object? value) {
  if (value is String &&
      (campusTraitConfigs.containsKey(value) ||
          value == campusDefaultTraitConfig.id)) {
    return value;
  }
  CampusFallbackPolicy.failMissingConfig(
    'run.trait',
    'Unknown traitId "$value"',
  );
}

String? _requireSeasonPlan(Object? value) {
  if (value == null) return null;
  if (value is String && campusSeasonPlanConfigs.containsKey(value)) {
    return value;
  }
  CampusFallbackPolicy.failMissingConfig(
    'run.seasonPlan',
    'Unknown season plan "$value"',
  );
}

CampusTaskCard _requireTaskCard(Object? value) {
  final card = CampusTaskCard.fromJson(value as Map);
  if (!campusTaskTemplates.containsKey(card.templateId)) {
    CampusFallbackPolicy.failMissingConfig(
      'run.taskCard',
      'Unknown task card template "${card.templateId}"',
    );
  }
  return card;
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
