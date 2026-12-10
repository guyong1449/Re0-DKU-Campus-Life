import 'dart:convert';
import 'dart:math' show Random;

import '../models/campus_action_error.dart';
import '../models/campus_relationship.dart';
import '../models/campus_run.dart';
import 'campus_balance_config.dart';
import 'campus_catalog_content.dart';
import 'campus_copy_config.dart';
import 'campus_fallback_policy.dart';
import 'campus_metadata.g.dart';
import 'campus_workshops.dart' show campusWorkshopEditions, campusWorkshopEncounter;

const campusNetworkTaskIds = <String, Set<String>>{
  'roommate': {'dormCoop', 'studyRoomCoop', 'peerMeal'},
  'study_partner': {'peer', 'libraryCheckNotes', 'swapNotes'},
  'crush': {'dateMeet', 'outing'},
  'senior': {'majorMixer', 'gradPhoto', 'baseline'},
  'rival': {'courseShowcase', 'srsPoster', 'algoRelay'},
  'mentor_club': {
    'help',




    'hackTeam',
    'clubMusical',

    'fridayRun',
    'bayBoardGame',
  },
};

const _boostedNetworkNodes = <String>{'senior', 'rival', 'mentor_club'};

int campusNetworkInteractionPoints(
  String nodeId, {
  int points = CampusNetworkBalance.defaultInteractionPoints,
}) =>
    points == CampusNetworkBalance.defaultInteractionPoints &&
            _boostedNetworkNodes.contains(nodeId)
        ? CampusNetworkBalance.boostedInteractionPoints
        : points;

String? campusNetworkNodeForAction(String actionId) {
  for (final entry in campusNetworkTaskIds.entries) {
    if (entry.value.contains(actionId)) return entry.key;
  }
  return null;
}

String? campusNetworkContactForAction(CampusRun run, String actionId,
    {String? contactId}) {
  final node = campusNetworkNodeForAction(actionId);
  if (node == null && actionId != 'peerInvite') return null;
  final trimmed = contactId?.trim();
  final resolved = (trimmed != null && trimmed.isNotEmpty) ? trimmed : node;
  if (resolved == null) return null;
  return campusRelationshipContactId(run, resolved);
}

/// Converts authored role references into the keys used by the contact ledger.
String? campusRelationshipContactId(CampusRun run, String? id) {
  if (id == 'crush') return run.activeCrushId;
  if (id != null && id.startsWith('peer:')) {
    final peer = id.substring(5);
    if (CampusClassmateRoster.legacyPeerToCore[peer] case final core?) {
      return core;
    }
    if (campusPeers.containsKey(peer)) return peer;
    CampusFallbackPolicy.failMissingConfig(
      'social.peerContact',
      'Unknown peer contact "$id".',
    );
  }
  if (id != null) {
    return CampusClassmateRoster.legacyPeerToCore[id] ?? id;
  }
  return id;
}

bool campusTracksContactAffinity(CampusRun run, String id) =>
    id != 'crush' &&
    (CampusClassmateRoster.crushSlots.contains(id) ||
    run.socialNetwork.containsKey(id) ||
    campusNetworkTaskIds.containsKey(id) ||
    campusPeers.containsKey(id) ||
        id.startsWith('professor:'));

const _extraFriendSlots = <String>['che', 'maya', 'he', 'yan'];

const _nonStudentRoleTokens = <String>{
  'clerk',
  'guard',
  'resident',
  'cafe owner',
  'owner',
  'seller',
  'vendor',
  'passerby',
  'bystander',
  'interviewer',
  'instructor',
  'professor',
  'lecturer',
  'moderator',
  'speaker',
  'guest speaker',
  'advisor',
  'research advisor',
  'mentor',
  'ta',
  'teaching assistant',
  'host',
  'podcast host',
  'curator',
  'guide',
  'one off guest',
  'participant',
  'test participant',
  'interviewee',
  'staff',
  'librarian',
  'driver',
  'barista',
  'waiter',
  'cashier',
  'doctor',
  'nurse',
  'coach',
  'judge',
  'recruiter',
  'hr',
  'alumni',
  'alumnus',
  'parent',
};

bool _isCanonicalClassmateSlot(CampusRun run, String id) =>
    id != 'crush' &&
    (campusRecurringContacts.containsKey(id) ||
        (campusPeers.containsKey(id) &&
            !CampusClassmateRoster.legacyPeerToCore.containsKey(id)) ||
        CampusClassmateRoster.crushSlots.contains(id) ||
        run.crushIds.contains(id));

int _stableFriendHash(int seed, String key) {
  var hash = seed ^ 0x5f3759df;
  for (final unit in key.codeUnits) {
    hash = ((hash * 31) + unit) & 0x7fffffff;
  }
  return hash;
}

/// Resolves an encounter contact into a canonical classmate slot that can be
/// unlocked and displayed in the classmate directory, or null for mentors and
/// non-student NPCs.
String? campusFriendSlotForEncounterContact(
  CampusRun run,
  String? contactId, {
  CampusBond? bond,
  String? actionId,
  String? sceneSource,
}) {
  if (bond == CampusBond.mentor) return null;
  final trimmed = contactId?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  if (trimmed.startsWith('professor:') ||
      trimmed.startsWith('ta:') ||
      trimmed.startsWith('npc:')) {
    return null;
  }
  final canonical = campusRelationshipContactId(run, trimmed);
  if (canonical != null && _isCanonicalClassmateSlot(run, canonical)) {
    return canonical;
  }
  final isRole = trimmed.startsWith('role:');
  final isStoryPerson = trimmed.startsWith('story-person:');
  if (!isRole && !isStoryPerson) return null;
  final rawToken = trimmed.split(':').last.trim().toLowerCase();
  final normalizedToken =
      rawToken.replaceAll(RegExp(r'[_-]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalizedToken.isEmpty || _nonStudentRoleTokens.contains(normalizedToken)) {
    return null;
  }
  if (normalizedToken.contains('roommate')) return 'roommate';
  if (normalizedToken.contains('senior')) return 'senior';
  if (normalizedToken.contains('rival')) return 'rival';
  if (normalizedToken.contains('club') ||
      normalizedToken.contains('drama') ||
      normalizedToken.contains('kunqu') ||
      normalizedToken.contains('music') ||
      normalizedToken.contains('band') ||
      normalizedToken.contains('photo') ||
      normalizedToken.contains('run')) {
    return 'mentor_club';
  }
  if (normalizedToken.contains('research') ||
      normalizedToken.contains('lab') ||
      normalizedToken.contains('contest') ||
      normalizedToken.contains('algo')) {
    return 'rival';
  }
  if (normalizedToken.contains('study') || normalizedToken.contains('library')) {
    return 'study_partner';
  }
  if (sceneSource != null) {
    final mapped = campusNetworkNodeForAction(sceneSource);
    if (mapped != null && mapped != 'crush') {
      return mapped;
    }
  }
  final unmetExtra = _extraFriendSlots
      .where((slot) => !run.hasMetClassmate(slot))
      .toList(growable: false);
  final pool = unmetExtra.isNotEmpty ? unmetExtra : _extraFriendSlots;
  return pool[_stableFriendHash(run.seed, trimmed) % pool.length];
}

CampusNetworkNode? recordCampusNetworkInteraction(
  CampusRun run,
  String actionId, {
  String? contactId,
  int points = CampusNetworkBalance.defaultInteractionPoints,
}) {
  // Crush routing is determined by the resolved nodeId below.
  final nodeId =
      campusNetworkContactForAction(run, actionId, contactId: contactId);
  if (nodeId == null) return null;
  final effectivePoints = campusNetworkInteractionPoints(nodeId, points: points);
  if (run.crushIds.contains(nodeId) ||
      CampusClassmateRoster.crushSlots.contains(nodeId)) {
    return recordCampusCrushInteraction(run, nodeId, actionId, effectivePoints);
  }
  final previousLevel = run.socialNetwork[nodeId]?.level ?? 0;
  final node = recordCampusContactInteraction(
      run.socialNetwork, nodeId, actionId, effectivePoints);
  scheduleCampusNetworkReferral(run, nodeId, previousLevel, node.level);
  return node;
}

CampusNetworkNode? recordCampusCrushInteraction(
  CampusRun run,
  String id,
  String actionId,
  int points,
) {
  final targetId = id == 'crush' ? run.activeCrushId : id;
  if (!run.markCrush(targetId)) return null;
  return recordCampusContactInteraction(
      run.socialNetwork, targetId, actionId, points);
}

CampusNetworkNode recordCampusContactInteraction(
  Map<String, CampusNetworkNode> contacts,
  String nodeId,
  String actionId,
  int points, {
  bool queueMilestones = true,
}) {
  final node = contacts.putIfAbsent(nodeId, CampusNetworkNode.new);
  final previousLevel = node.level;
  node.addInteraction(actionId, points: points);
  if (queueMilestones && CampusMilestoneCopyCatalog.roleForNode(nodeId) != null) {
    for (final level in CampusNetworkBalance.milestoneLevels) {
      if (previousLevel < level &&
          node.level >= level &&
          !node.pendingMilestoneLevels.contains(level)) {
        node.pendingMilestoneLevels.add(level);
      }
    }
  }
  return node;
}

void scheduleCampusNetworkReferral(
  CampusRun run,
  String nodeId,
  int previousLevel,
  int level,
) {
  if (previousLevel >= CampusNetworkBalance.referralTriggerLevel ||
      level < CampusNetworkBalance.referralTriggerLevel) {
    return;
  }
  final nextWeek = run.totalWeekPlayed + 1;
  if (nextWeek > run.campaignWeeks) return;
  run.roguelikeCounters['networkReferralDueWeek:$nodeId'] = nextWeek;
}

String? campusNetworkReferralNodeForWeek(CampusRun run, int week) {
  for (final nodeId in campusNetworkTaskIds.keys) {
    final dueWeek = run.roguelikeCounters['networkReferralDueWeek:$nodeId'];
    if (dueWeek != null &&
        dueWeek <= week &&
        !run.memories.contains('mem:network_referral:$nodeId')) {
      return nodeId;
    }
  }
  return null;
}

bool _milestoneMatchesAction(String role, String? actionId) {
  if (actionId == null) return true;
  return switch (role) {
    'roommate' =>
      actionId == 'life' || actionId == 'meal' || actionId == 'social',
    'study_partner' => actionId == 'class',
    'rival' => actionId == 'research',
    'mentor_club' => actionId == 'club' || actionId == 'social',
    'senior' =>
      actionId == 'work' || actionId == 'social' || actionId == 'life',
    'crush' =>
      actionId == 'social' || actionId == 'life' || actionId == 'meal',
    _ => true,
  };
}

({String nodeId, int level})? takeCampusNetworkMilestone(
  CampusRun run, {
  String? actionId,
  bool consume = true,
}) {
  for (final entry in run.socialNetwork.entries) {
    final id = entry.key;
    final role = CampusClassmateRoster.crushSlots.contains(id)
        ? (run.crushIds.contains(id) ? 'crush' : null)
        : CampusMilestoneCopyCatalog.roleForNode(id);
    if (id == 'crush' || role == null || !_milestoneMatchesAction(role, actionId)) {
      continue;
    }
    final level = consume
        ? entry.value.consumePendingMilestone()
        : entry.value.pendingMilestoneLevels.firstOrNull;
    if (level != null) return (nodeId: id, level: level);
  }
  return null;
}

typedef CampusPeer = ({
  CampusCopy name,
  CampusCopy interest,
  CampusCopy question
});

final Map<String, dynamic> _socialCatalogData =
    jsonDecode(campusSocialCatalogJson) as Map<String, dynamic>;

final campusPeers = Map<String, CampusPeer>.unmodifiable({
  for (final entry
      in (_socialCatalogData['peers'] as Map<String, dynamic>).entries)
    entry.key: (
      name: decodeCampusCopy((entry.value as Map)['name']),
      interest: decodeCampusCopy((entry.value as Map)['interest']),
      question: decodeCampusCopy((entry.value as Map)['question']),
    ),
});

final campusRecurringContacts = Map<String, CampusCopy>.unmodifiable({
  for (final entry
      in (_socialCatalogData['recurringContacts'] as Map<String, dynamic>)
          .entries)
    entry.key: decodeCampusCopy(entry.value),
});

typedef CampusClassmateProfile = ({CampusCopy major, CampusCopy club});

final campusClassmateProfiles =
    Map<String, CampusClassmateProfile>.unmodifiable({
  for (final entry
      in (_socialCatalogData['classmateProfiles'] as Map<String, dynamic>)
          .entries)
    entry.key: (
      major: decodeCampusCopy((entry.value as Map)['major']),
      club: decodeCampusCopy((entry.value as Map)['club']),
    ),
});

CampusClassmateProfile? campusClassmateProfileFor(String id) =>
    campusClassmateProfiles[CampusMilestoneCopyCatalog.roleForNode(id) ?? id];

CampusCopy campusPeerName(CampusRun run, String id) => run.classmateName(id);

final Map<String, String> _defaultStoryNameIdsZh = {
  for (final peer in campusPeers.entries) peer.value.name.$2: peer.key,
  for (final entry in campusRecurringContacts.entries)
    entry.value.$2: entry.key,
};

final Map<String, String> _defaultStoryNameIdsEn = {
  for (final peer in campusPeers.entries) peer.value.name.$1: peer.key,
  for (final entry in campusRecurringContacts.entries)
    entry.value.$1: entry.key,
};

final RegExp? _defaultStoryNamePatternZh = _defaultStoryNameIdsZh.isEmpty
    ? null
    : RegExp(
        ' *(${_defaultStoryNameIdsZh.keys.map(RegExp.escape).join('|')}) *',
      );

final RegExp? _defaultStoryNamePatternEn = _defaultStoryNameIdsEn.isEmpty
    ? null
    : RegExp(
        r'\b(' +
            _defaultStoryNameIdsEn.keys.map(RegExp.escape).join('|') +
            r')\b',
      );

String resolveCampusStoryNames(
  CampusRun run,
  String text, {
  bool chinese = false,
}) {
  if (text.isEmpty) return text;
  final byDefault = chinese ? _defaultStoryNameIdsZh : _defaultStoryNameIdsEn;
  final pattern =
      chinese ? _defaultStoryNamePatternZh : _defaultStoryNamePatternEn;
  var resolved = pattern == null || !pattern.hasMatch(text)
      ? text
      : text.replaceAllMapped(pattern, (match) {
          final name = match.group(1)!;
          final id = byDefault[name];
          return id == null
              ? name
              : (chinese
                  ? run.classmateName(id).$2
                  : run.classmateName(id).$1);
        });
  if (resolved.contains('{peer:')) {
    resolved = resolved.replaceAllMapped(
      RegExp(r'\{peer:([a-z0-9_]+)\}'),
      (match) {
        final rawPeerId = match.group(1)!;
        final canonical = campusRelationshipContactId(run, 'peer:$rawPeerId')!;
        return chinese
            ? run.classmateName(canonical).$2
            : run.classmateName(canonical).$1;
      },
    );
  }
  if (resolved.contains('{对象名}')) {
    resolved = resolved.replaceAll(
      '{对象名}',
      chinese ? run.storyCompanionName : run.storyCompanionNameEn,
    );
  }
  return resolved;
}

final _meetings = Map<String, PeerMeeting>.unmodifiable({
  for (final entry
      in (_socialCatalogData['meetings'] as Map<String, dynamic>).entries)
    entry.key: (
      people: List<String>.unmodifiable(
          ((entry.value as Map)['people'] as List).cast<String>()),
      greeting: decodeCampusCopy((entry.value as Map)['greeting']),
    ),
});

final extraClubs = Map<String, CampusTask>.unmodifiable({
  for (final entry
      in (_socialCatalogData['extraClubs'] as Map<String, dynamic>).entries)
    entry.key: decodeCampusTask(Map<String, dynamic>.from(entry.value as Map)),
});

final campusDinnerPlaces = Map<String, (CampusCopy, CampusCopy)>.unmodifiable({
  for (final entry
      in (_socialCatalogData['dinnerPlaces'] as Map<String, dynamic>).entries)
    entry.key: (
      decodeCampusCopy((entry.value as Map)['place']),
      decodeCampusCopy((entry.value as Map)['memory']),
    ),
});

typedef StudentEncounter = ({
  String id,
  String person,
  CampusCopy title,
  CampusCopy greeting
});

String? campusActivityPeer(CampusRun run, String source) {
  final meeting = _meetings[source] ?? campusWorkshopEncounter(source);
  if (meeting == null) return null;
  final normalizedPeople = meeting.people
      .map(CampusClassmateRoster.normalizeClassmateSlot)
      .toSet()
      .toList(growable: false);
  final familiar = normalizedPeople
      .where(run.hasMetClassmate)
      .toList(growable: false);
  final pool = familiar.isEmpty ? normalizedPeople : familiar;
  if (campusWorkshopEditions.containsKey(source)) {
    final editionSeed = source.codeUnits
        .fold<int>(run.seed, (hash, c) => (hash * 31 + c) & 0x7fffffff);
    return pool[Random(editionSeed ^ run.round).nextInt(pool.length)];
  }
  return pool[(run.seed + run.round ~/ 8) % pool.length];
}

enum PeerRelationship { undecided, friends, dating }

PeerRelationship campusPeerRelationship(CampusRun run, String who) {
  final normalized = CampusClassmateRoster.normalizeClassmateSlot(who);
  final history = run.studentHistory[normalized] ?? const [];
  if (run.isDating(normalized)) {
    return PeerRelationship.dating;
  }
  if (history.any((e) => e.id == 'relationship:$normalized:friends')) {
    return PeerRelationship.friends;
  }
  return PeerRelationship.undecided;
}

bool campusCanChooseRelationship(CampusRun run, String who) {
  final normalized = CampusClassmateRoster.normalizeClassmateSlot(who);
  return run.phase == CampusPhase.plan &&
      run.relationships.enabled.contains(CampusBond.romance) &&
      (campusRecurringContacts.containsKey(normalized) ||
          campusPeers.containsKey(normalized) ||
          run.crushIds.contains(normalized)) &&
      campusPeerRelationship(run, normalized) == PeerRelationship.undecided &&
      ((run.studentHistory[normalized]
                  ?.any((e) => e.id.startsWith('peerInvite:')) ??
              false) ||
          (run.crushIds.contains(normalized) &&
              (run.socialNetwork[normalized]?.level ?? 0) >= 3));
}

void setCampusRomancePartnerLimit(CampusRun run, int limit) {
  if (run.phase != CampusPhase.plan ||
      limit < 1 || limit > CampusNetworkBalance.maxRomancePartnerLimit) {
    throw const CampusActionError('Choose a valid dating limit', '请选择有效的恋爱人数上限');
  }
  if (limit < run.romancePartnerIds.length) {
    throw const CampusActionError(
      'This is below your current number of partners',
      '上限不能低于已确认的恋爱人数',
    );
  }
  run.romancePartnerLimit = limit;
}

void choosePeerRelationship(CampusRun run, String who, String choice) {
  final normalized = CampusClassmateRoster.normalizeClassmateSlot(who);
  if (!(campusRecurringContacts.containsKey(normalized) ||
          campusPeers.containsKey(normalized) ||
          run.crushIds.contains(normalized)) ||
      !const {'dating', 'friends'}.contains(choice)) {
    throw const CampusActionError("Choose your relationship with this classmate", "请选择你和这位同学的关系");
  }
  final id = 'relationship:$normalized:$choice';
  final history = run.studentHistory[normalized];
  if (history != null && history.any((e) => e.id == id)) return;
  if (!campusCanChooseRelationship(run, normalized)) {
    throw const CampusActionError("Get to know each other a little better first", "等彼此再熟一点吧");
  }
  final dating = choice == 'dating';
  if (dating && !run.canStartDating(normalized)) {
    throw const CampusActionError(
      'Dating limit reached. You can change it in Relationships.',
      '恋爱人数已达上限，可在人际关系里调整',
    );
  }
  final title = dating
      ? ('We started dating', '我们在一起了')
      : ('We decided to stay friends', '我们约好继续当朋友');
  run.studentHistory
      .putIfAbsent(normalized, () => [])
      .add(CampusRelationshipEpisode(
      id: id,
      bond: dating ? CampusBond.romance : CampusBond.friendship,
      contact: campusPeerName(run, normalized),
      title: title,
      message: title,
      action: title,
      success: dating
          ? (
              "I told them I liked them too. We held hands all the way back.",
              "我跟他说我也喜欢他。回宿舍的路上，我们一路都牵着手。"
            )
          : (
              "I said I’d like to stay friends. They nodded: “Deal. We still have to go back to that place from last time.”",
              "我说还是想继续做朋友。他点点头：“行，那说定了，上次那家店还得再去一次。”"
            ),
      affinity: dating ? 2 : 0));
}

final campusPeerHangouts = List<(String, CampusCopy, CampusCopy)>.unmodifiable([
  for (final raw in _socialCatalogData['peerHangouts'] as List)
    (
      (raw as Map)['venue'] as String,
      decodeCampusCopy(raw['activity']),
      decodeCampusCopy(raw['line']),
    ),
]);

bool isCampusPeerPlan(String id) =>
    id.startsWith('peerMeal:') ||
    id.startsWith('peerStudy:') ||
    id.startsWith('peerInvite:');

Iterable<CampusTask> campusPeerPlans(CampusRun run) sync* {
  if (run.demo || run.studentHistory.isEmpty) return;
  bool available(String _) => run.relationships.enabled.contains(CampusBond.club);
  final known = run.studentHistory.keys
      .where((id) =>
          campusPeers.containsKey(id) &&
          !CampusClassmateRoster.legacyPeerToCore.containsKey(id))
      .toList();
  for (final who in known) {
    final name = campusPeerName(run, who);
    for (final entry in campusDinnerPlaces.entries) {
      final id = 'peerMeal:${run.round}:$who:${entry.key}';
      if (!available(id)) continue;
      final place = entry.value.$1;
      yield CampusTask(
          id,
          (
            'Dinner with ${name.$1} at ${place.$1}',
            '约 ${name.$2} 去${place.$2}吃饭'
          ),
          ('Meet at Dayu Bay after class · ♡ +1', '下课在大渔湾碰头 · ♡ +1'),
          'life',
          1,
          1,
          sceneKey: 'peerMeal:${entry.key}');
    }
  }
  final familiar = known
      .where((who) => run.studentHistory[who]!.any((e) =>
          e.id.startsWith('peerMeal:') &&
          !e.id.startsWith('peerMeal:${run.round}:')))
      .toList();
  if (familiar.isNotEmpty) {
    final who = familiar[(run.seed + run.round) % familiar.length];
    final rotation = campusPeerHangouts[
        (run.seed + run.round + campusPeers.keys.toList().indexOf(who)) %
            campusPeerHangouts.length];
    final prefix = 'peerInvite:${run.round}:$who:';
    final (venue, activity, line) = rotation;
    final id = '$prefix$venue';
    if (available(id)) {
      final name = campusPeerName(run, who);
      yield CampusTask(
          id,
          (
            '${name.$1} invites me for ${activity.$1}',
            '${name.$2} 约我${activity.$2}'
          ),
          line,
          'life',
          venue == 'hangzhou' || venue == 'shanghai' ? 2 : 1,
          2,
          sceneSource: venue, sceneKey: 'peerInvite:$venue');
    }
  }
  if (known.isEmpty) return;
  final who = known[(run.seed + run.round) % known.length];
  final person = campusPeers[who]!;
  final name = campusPeerName(run, who);
  final hasMeal = run.studentHistory[who]!.any((e) =>
      e.id.startsWith('peerMeal:') &&
      !e.id.startsWith('peerMeal:${run.round}:'));
  final kind = hasMeal ? 'research' : 'academic';
  final id = 'peerStudy:${run.round}:$who:$kind';
  if (!available(id)) return;
  final topic = run.researchTopic;
  yield CampusTask(
      id,
      hasMeal
          ? ('Try an idea with ${name.$1}', '${name.$2} 约我一起试个想法')
          : (
              '${name.$1} wants to ${person.interest.$1}',
              '${name.$2} 约我${person.interest.$2}'
            ),
      hasMeal
          ? (topic == null
              ? (
                  "I've come up with a way to tackle the question we talked about over dinner. Want to grab a discussion room and try it out?",
                  "上次吃饭聊的那个问题，我想出个法子，要不要找间讨论室试一下？"
                )
              : (
                  'Remember “$topic” from dinner? I found an example we could try. Free after class?',
                  '还记得吃饭时聊的「$topic」吗？我找到了个例子。下课一起试试？'
                ))
          : person.question,
      kind,
      hasMeal ? 2 : 1,
      hasMeal ? 4 : 3, sceneKey: 'peerStudy:$kind');
}

CampusCopy campusDinnerMemory(String venue, int count, CampusCopy name) {
  final usual = campusDinnerPlaces[venue]!.$2;
  if (count.isEven) return usual;
  return switch (venue) {
    'mammamia' => (
        "We went back to Mammamia! and sat at the same window table as last time. This time we finally ordered the pizza we had spent ages deciding on, and my friend said we should have ordered it sooner.",
        "我们又去了 Mammamia!，坐的还是上次靠窗那桌。这回终于把那块犹豫了半天的披萨点了，对面那位吃完说早知道该早点点。"
      ),
    'goobne' => (
        'Back at Goobne, ${name.$1} picked the fried chicken. We picked up our conversation over the first few bites.',
        '又坐回 Goobne 那张桌子。这回${name.$2}点炸鸡。吃了两口，我们就接上了上次的话题。'
      ),
    _ => (
        "That little stall was still in the same spot, so after buying some food we walked over to the lake and sat there for a while.",
        "那家小摊还在老地方，我们买好东西就顺路去湖边坐了一会儿。"
      ),
  };
}

void recordPeerPlan(CampusRun run, CampusTask task) {
  final parts = task.id.split(':');
  final who = parts[2];
  final history = run.studentHistory[who];
  if (history == null || history.any((e) => e.id == task.id)) return;
  final dinner = parts.first == 'peerMeal';
  final invite = parts.first == 'peerInvite';
  final dating = (dinner || invite) &&
      campusPeerRelationship(run, who) == PeerRelationship.dating;
  final success = invite
      ? switch (parts.last) {
          'shanghai' => (
              "We walked along the Huangpu River until dark and were still talking on the ride back, with the conversation going right up until we got off.",
              "我们沿着黄浦江一路走到天黑，回来在车上还在聊，话头都没聊完就到站了。"
            ),
          'hangzhou' => (
              "After walking around West Lake we found a place for two bowls of noodles, and went through today's photos between bites, cracking up.",
              "从西湖绕出来，我们找家店点两碗面，一边吸溜一边翻今天的照片，笑个不停。"
            ),
          'lake' => (
              "We walked the whole way around the lake, then sat on a bench talking until every light along the shore was on, and we still hadn't left.",
              "沿湖走完一整圈，我们就坐在长椅上聊，聊到岸边的灯全亮起来还没走。"
            ),
          'theatre' => (
              "my friend grabbed me and clapped hard through the curtain call, and once we got outside we found out we both had the exact same favorite song.",
              "谢幕那会儿朋友拉着我使劲鼓掌，出来一聊才发现，我俩最喜欢的居然是同一首歌。"
            ),
          _ => (
              "We picked two skewers fresh off the grill, found a spot by the water, and split them bite by bite.",
              "刚烤好的串儿我们挑了俩，走到水边找块地方坐下，一口一口分着吃。"
            )
        }
      : dinner
          ? campusDinnerMemory(
              parts.last,
              history
                  .where((e) =>
                      e.id.startsWith('peerMeal:') &&
                      e.id.endsWith(':${parts.last}'))
                  .length,
              campusPeerName(run, who))
          : parts.last == 'research'
              ? (
                  "We laid out the approaches we'd each tried side by side, and it was clear which worked and which didn't. We agreed to keep going next time.",
                  "我们把各自试过的法子摆在一块儿对比，哪些行哪些不行一目了然，也约好了下次接着试。"
                )
              : (
                  "We met after class, spread out our notes, and talked it through line by line until the question finally made sense.",
                  "下课后我们碰了面，笔记一摊开，你一句我一句，总算把那个问题捋清楚了。"
                );
  history.add(CampusRelationshipEpisode(
      id: task.id,
      bond: dating ? CampusBond.romance : CampusBond.club,
      contact: campusPeerName(run, who),
      title: task.title,
      message: task.detail,
      action: task.title,
      success: success,
      affinity: 1));
}
