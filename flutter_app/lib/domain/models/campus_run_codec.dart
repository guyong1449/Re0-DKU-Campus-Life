part of 'campus_run.dart';

CampusRun _campusRunFromJson(Map<String, dynamic> json) {
  final rawMentor = json['mentorName'];
  final mentor = rawMentor is String
      ? CampusFacultyDirectory.find(rawMentor)?.nameZh ??
          relationshipText(rawMentor, 24)
      : null;
  final run = CampusRun(
      json['seed'] as int,
      demo: json['demo'] as bool? ?? false,
      campaignWeeks:
          json['campaignWeeks'] as int? ?? CampusBalanceConfig.fullCampaignWeeks)
    ..majorId = json['majorId'] as String? ?? 'amcs'
    ..enrolledCourseIds = _restoredStringList(json['enrolledCourseIds']).toSet().toList()
    ..completedCourseIds =
        _restoredStringList(json['completedCourseIds']).toSet()
    ..sessionIndex = (json['sessionIndex'] as int? ?? 1).clamp(1, 10)
    ..weekInSession = json['weekInSession'] as int? ?? 1
    ..totalWeekPlayed = json['totalWeekPlayed'] as int? ?? 1
    ..academic = (json['academic'] as int? ??
            CampusBalanceConfig.defaultStartingAcademic)
        .clamp(0, CampusBalanceConfig.maxCoreStat)
    ..tech = (json['tech'] as int? ?? CampusBalanceConfig.defaultStartingTech)
        .clamp(0, CampusBalanceConfig.maxCoreStat)
    ..social =
        (json['social'] as int? ?? CampusBalanceConfig.defaultStartingSocial)
            .clamp(0, CampusBalanceConfig.maxCoreStat)
    ..money = math.max(
        0, json['money'] as int? ?? CampusBalanceConfig.defaultStartingMoney)
    ..achievementRunId = json['achievementRunId'] as String?
    ..totalMoneyEarned = json['totalMoneyEarned'] as int? ?? 0
    ..traitId = json['traitId'] == null
        ? campusDefaultTraitConfig.id
        : _requireTraitId(json['traitId'])
    ..currentSeasonPlan = _requireSeasonPlan(json['currentSeasonPlan'])
    ..equippedItemIds = _restoredStringList(json['equippedItemIds'])
        .where((id) => campusItemsById[id]?.isConsumable == false)
        .toSet()
    ..ownedItemIds = _restoredStringList(json['ownedItemIds'])
    ..consumables = (_restoredStringIntMap(json['consumables'])
      ..removeWhere((_, count) => count <= 0))
    ..weeklyShopOfferIds = _restoredStringList(json['weeklyShopOfferIds'])
    ..taskBoard = [
      for (final value in (json['taskBoard'] as List?) ?? const [])
        _requireTaskCard(value),
    ]
    ..lockedTaskCard = json['lockedTaskCard'] == null
        ? null
        : _requireTaskCard(json['lockedTaskCard'])
    ..taskBoardWeek = json['taskBoardWeek'] as int? ?? 0
    ..nextTaskCardId = json['nextTaskCardId'] as int? ?? 1
    ..taskBoardRefreshWeek = json['taskBoardRefreshWeek'] as int? ?? 0
    ..taskBoardRefreshCount = json['taskBoardRefreshCount'] as int? ?? 0
    ..dailyDropMisses = json['dailyDropMisses'] as int? ?? 0
    ..flowCombo = (json['flowCombo'] as int? ?? 0)
        .clamp(0, CampusSparkAndTaskBalance.maxFlowCombo)
    ..lastCompletedTaskCardId = json['lastCompletedTaskCardId'] as int?
    ..lastDailyDropItemId = json['lastDailyDropItemId'] as String?
    ..lastDailyDropGuaranteed = json['lastDailyDropGuaranteed'] as bool? ?? false
    ..lastSurpriseDropItemId = json['lastSurpriseDropItemId'] as String?
    ..scheduledRandomEventWeek = (json['scheduledRandomEventWeek'] as int? ?? 0)
        .clamp(0, CampusBalanceConfig.fullCampaignWeeks)
    ..scheduledRandomEventIds =
        _restoredStringList(json['scheduledRandomEventIds'])
    ..pendingExtraEvents = [
      for (final value in (json['pendingExtraEvents'] as List?) ?? const [])
        if (CampusPendingExtraEvent.fromJson(value) case final pending?)
          pending,
    ]
    ..recentRandomEventIds = _restoredStringList(json['recentRandomEventIds'])
    ..randomEventPity = _restoredStringIntMap(json['randomEventPity'])
    ..ifProgress = _restoredStringMap(json['ifProgress'], IfRouteProgress.fromJson)
    ..lockedIfRouteId = json['lockedIfRouteId'] as String?
    ..socialNetwork = _restoredSocialNetwork(json['socialNetwork'])
    ..crushIds = _restoredStringList(json['crushIds'])
        .map(_migrateContactId)
        .where(CampusClassmateRoster.isRegisteredSlot)
        .toSet()
    ..roommateBySession.addAll(_restoredRoommateBySession(json['roommateBySession']))
    ..romancePartnerLimit = (json['romancePartnerLimit'] as int? ??
            CampusNetworkBalance.defaultRomancePartnerLimit)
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
    ..endingHintsEnabled = json['endingHintsEnabled'] as bool? ?? true
    ..studentName = json['studentName'] as String? ?? ''
    ..gender = json['gender'] as String? ?? 'unspecified'
    ..pronouns = json['pronouns'] as String? ?? 'name'
    ..researchTopic = relationshipText(json['researchTopic'], 80)
    ..mentorCourse = relationshipText(json['mentorCourse'], 32)
    ..mentorName = mentor != null &&
            !isCampusSceneOnlyActorKey('professor:$mentor')
        ? mentor
        : null
    ..researchMentorKeys.addAll({
      for (final key in _restoredStringList(json['researchMentorKeys']))
        if (key.trim().isNotEmpty &&
            !isCampusSceneOnlyActorKey(
                key.startsWith('professor:') ? key : 'professor:$key'))
          CampusFacultyRoster.bilingualName(
            key.startsWith('professor:') ? key.substring(10).trim() : key.trim(),
          ).$2,
    })
    ..relationships = json['relationships'] == null
        ? CampusRelationships()
        : CampusRelationships.fromJson(json['relationships'])
    ..contactNames.addAll(_restoredStringMap(
      json['contactNames'],
      (value) => relationshipText(value, 24),
      mapKey: _migrateContactId,
    ))
    ..contactRoles.addAll(_restoredStringMap(
      json['contactRoles'],
      (value) => relationshipText(value, 24),
      mapKey: _migrateContactId,
    ))
    ..contactLooks.addAll(_restoredStringMap(
      json['contactLooks'],
      (value) => value is String ? value : null,
      mapKey: _migrateContactId,
    ))
    ..contactGenders.addAll(_restoredStringMap(
      json['contactGenders'],
      (value) => value == 'man' || value == 'woman' ? value as String : null,
      mapKey: _migrateContactId,
    ))
    ..contactSprites.addAll(_restoredStringMap(
      json['contactSprites'],
      CampusContactSpriteOverride.fromJson,
      mapKey: _migrateContactId,
    ))
    ..contactPortraits.addAll(_restoredStringMap(
      json['contactPortraits'],
      CampusCustomPortrait.tryFromJson,
      mapKey: _migrateContactId,
    ))
    ..studentHistory = _restoredStudentHistory(json['studentHistory'])
    ..completedCustomInvites = {
      if (json['completedCustomInvites'] is Map)
        for (final item in (json['completedCustomInvites'] as Map).values)
          if (CampusRelationshipEpisode.fromJson(item) case final episode?)
            episode.id: episode,
    }
    ..session = json['session'] as int? ?? 0
    ..week = json['week'] as int? ?? 0
    ..phase = json['phase'] == null
        ? CampusPhase.plan
        : CampusPhase.values.byName(json['phase'] as String)
    ..track = json['track'] as String?
    ..targetCourse = json['targetCourse'] as String?
    ..goal = json['goal'] as String? ?? 'balanced'
    ..grading = json['grading'] as String? ?? 'balanced'
    ..energy = json['energy'] as int? ?? CampusRun.maxEnergy
    ..dailyLife = (json['dailyLife'] as int?)?.clamp(0, 100)
    ..sanity = (json['sanity'] as int? ?? 5)
        .clamp(0, json['dailyLife'] == null ? 8 : 100)
    ..research = json['research'] as int? ?? 0
    ..study = json['study'] as int? ?? 65
    ..life = json['life'] as int? ?? 0
    ..pe = json['pe'] as int? ?? 0
    ..doingPe = json['doingPe'] as bool? ?? false
    ..rushWaitlist = json['rushWaitlist'] == true
    ..waitlist = json['waitlist'] as String?
    ..backup = json['backup'] as String?
    ..fullCourse = json['fullCourse'] as String?
    ..courses = List<String>.from((json['courses'] as List?) ?? const [])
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
    ..transcript = Map<String, int>.from((json['transcript'] as Map?) ?? const {})
    ..memories = _restoredStringList(json['memories'])
    .._restoreProfessors(json);
  return run;
}

String _migrateContactId(String rawId) {
  final canonical = CampusRun.canonicalContactId(rawId);
  return canonical == 'zhou' ? 'rival' : canonical;
}

CampusNetworkNode _mergeNetworkNode(
  CampusNetworkNode existing,
  CampusNetworkNode incoming,
) =>
    CampusNetworkNode(
      level: math.max(existing.level, incoming.level),
      familiarityPoints:
          math.max(existing.familiarityPoints, incoming.familiarityPoints),
      recentInteractions: [
        ...existing.recentInteractions,
        ...incoming.recentInteractions,
      ].reversed.take(6).toList().reversed,
      pendingMilestoneLevels: {
        ...existing.pendingMilestoneLevels,
        ...incoming.pendingMilestoneLevels,
      },
    );

Map<String, CampusNetworkNode> _restoredSocialNetwork(Object? value) {
  if (value is! Map) return {};
  final result = <String, CampusNetworkNode>{};
  for (final entry in value.entries) {
    if (entry.key is! String) continue;
    final key = _migrateContactId(entry.key as String);
    if (key.isEmpty) continue;
    final node = CampusNetworkNode.fromJson(entry.value);
    final existing = result[key];
    result[key] = existing == null ? node : _mergeNetworkNode(existing, node);
  }
  return result;
}

Map<String, List<CampusRelationshipEpisode>> _restoredStudentHistory(
  Object? value,
) {
  if (value is! Map) return {};
  final result = <String, List<CampusRelationshipEpisode>>{};
  final seenIds = <String, Set<String>>{};
  for (final entry in value.entries) {
    if (entry.key is! String || entry.value is! List) continue;
    final key = _migrateContactId(entry.key as String);
    if (key.isEmpty) continue;
    final list = result.putIfAbsent(key, () => []);
    final ids = seenIds.putIfAbsent(key, () => {});
    for (final raw in entry.value as List) {
      if (CampusRelationshipEpisode.fromJson(raw) case final episode?) {
        if (ids.add(episode.id)) {
          list.add(episode);
        }
      }
    }
  }
  return result;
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
}) {
  if (value is! Map) return {};
  final result = <String, V>{};
  for (final entry in value.entries) {
    if (entry.key is! String) continue;
    final parsed = parse(entry.value);
    if (parsed == null) continue;
    final rawKey = entry.key as String;
    final key = mapKey != null ? mapKey(rawKey) : rawKey;
    if (key.isEmpty) continue;
    if (!result.containsKey(key) || rawKey == key) {
      result[key] = parsed;
    }
  }
  return result;
}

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
    final canonical = _migrateContactId(rawId);
    if (CampusClassmateRoster.isRegisteredSlot(canonical)) {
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
        // An empty record distinguishes skipped courses from legacy saves.
        if (_attendedFacultyCourses.isNotEmpty ||
            completedCourseIds.isNotEmpty ||
            transcript.isNotEmpty)
          'attendedFacultyCourses': {
            for (final entry in _attendedFacultyCourses.entries)
              entry.key: entry.value.toList(),
          },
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
