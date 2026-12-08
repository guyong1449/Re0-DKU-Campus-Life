import 'campus_content_tag.dart';

final _ifSceneIdPattern = RegExp(r'^if_(.+)_stage\d+$');

String? campusIfRouteIdFromSceneId(String sceneId) =>
    _ifSceneIdPattern.firstMatch(sceneId)?.group(1);

class DialogueScene {
  factory DialogueScene({
    required String sceneId,
    String? contactId,
    required String speakerNameZh,
    String? speakerNameEn,
    required String expressionTag,
    Iterable<String> linesZh = const [],
    Iterable<String> linesEn = const [],
    Iterable<DialogueChoice> choices = const [],
  }) =>
      DialogueScene._(
        sceneId: sceneId,
        contactId: contactId,
        speakerNameZh: speakerNameZh,
        speakerNameEn: speakerNameEn ?? speakerNameZh,
        expressionTag: expressionTag,
        linesZh: List.unmodifiable(linesZh),
        linesEn: List.unmodifiable(linesEn),
        choices: List.unmodifiable(choices),
      );

  const DialogueScene._({
    required this.sceneId,
    this.contactId,
    required this.speakerNameZh,
    required this.speakerNameEn,
    required this.expressionTag,
    required this.linesZh,
    required this.linesEn,
    required this.choices,
  });

  factory DialogueScene.fromJson(Map<String, dynamic> json) => DialogueScene(
        sceneId: json['sceneId'] as String,
        contactId: json['contactId'] as String?,
        speakerNameZh: json['speakerNameZh'] as String,
        speakerNameEn: json['speakerNameEn'] as String?,
        expressionTag: json['expressionTag'] as String,
        linesZh: _stringList(json['linesZh']),
        linesEn: _stringList(json['linesEn']),
        choices: [
          if (json['choices'] is List)
            for (final item in json['choices'] as List)
              if (item is Map)
                DialogueChoice.fromJson(item.cast<String, dynamic>()),
        ],
      );

  final String sceneId;
  final String? contactId;
  final String speakerNameZh;
  final String speakerNameEn;
  final String expressionTag;
  final List<String> linesZh;
  final List<String> linesEn;
  final List<DialogueChoice> choices;

  bool get isIfScene => sceneId.startsWith('if_');
  bool get isMilestoneScene => sceneId.startsWith('network_milestone:');
  bool get isSpecialStoryScene => isIfScene || isMilestoneScene;
  String? get ifRouteId => campusIfRouteIdFromSceneId(sceneId);

  Map<String, dynamic> toJson() => {
        'sceneId': sceneId,
        if (contactId != null) 'contactId': contactId,
        'speakerNameZh': speakerNameZh,
        'speakerNameEn': speakerNameEn,
        'expressionTag': expressionTag,
        'linesZh': linesZh,
        'linesEn': linesEn,
        'choices': [for (final choice in choices) choice.toJson()],
      };
}

class DialogueChoice {
  factory DialogueChoice({
    required String choiceId,
    Set<CampusContentTag> tags = const {},
    required String labelZh,
    String? labelEn,
    String? requiredItemId,
    String? requiredContactId,
    String? requiredMemoryTag,
    Map<String, int> requiredStats = const {},
    String? riskSupportNodeId,
    Iterable<String> storyTags = const [],
    Iterable<String> riskSuccessStoryTags = const [],
    Iterable<String> riskNearStoryTags = const [],
    Iterable<String> riskMissStoryTags = const [],
    Map<String, int> counterDeltas = const {},
    Map<String, int> riskSuccessCounterDeltas = const {},
    Map<String, int> riskNearCounterDeltas = const {},
    Map<String, int> riskMissCounterDeltas = const {},
    Map<String, int> statDeltas = const {},
    Map<String, int> riskMissDeltas = const {},
    int moneyDelta = 0,
    int energyRecovery = 0,
    bool fixedEffects = false,
    int contactDelta = 0,
    String? grantItemId,
    String? advanceIfRouteId,
    bool isIfHook = false,
    String? riskStat,
    double riskBaseChance = .55,
    String? riskIfRouteId,
    String? riskNearTextZh,
    String? riskNearTextEn,
    String? riskMissTextZh,
    String? riskMissTextEn,
    required String resultTextZh,
    String? resultTextEn,
  }) =>
      DialogueChoice._(
        choiceId: choiceId,
        tags: Set.unmodifiable(tags),
        labelZh: labelZh,
        labelEn: labelEn ?? labelZh,
        requiredItemId: requiredItemId,
        requiredContactId: requiredContactId,
        requiredMemoryTag: requiredMemoryTag,
        requiredStats: Map.unmodifiable(requiredStats),
        riskSupportNodeId: riskSupportNodeId,
        storyTags: List.unmodifiable(storyTags),
        riskSuccessStoryTags: List.unmodifiable(riskSuccessStoryTags),
        riskNearStoryTags: List.unmodifiable(riskNearStoryTags),
        riskMissStoryTags: List.unmodifiable(riskMissStoryTags),
        counterDeltas: Map.unmodifiable(counterDeltas),
        riskSuccessCounterDeltas: Map.unmodifiable(riskSuccessCounterDeltas),
        riskNearCounterDeltas: Map.unmodifiable(riskNearCounterDeltas),
        riskMissCounterDeltas: Map.unmodifiable(riskMissCounterDeltas),
        statDeltas: Map.unmodifiable(statDeltas),
        riskMissDeltas: Map.unmodifiable(riskMissDeltas),
        moneyDelta: moneyDelta,
        energyRecovery: energyRecovery,
        fixedEffects: fixedEffects,
        contactDelta: contactDelta,
        grantItemId: grantItemId,
        advanceIfRouteId: advanceIfRouteId,
        isIfHook: isIfHook,
        riskStat: riskStat,
        riskBaseChance: riskBaseChance.clamp(0.0, 1.0),
        riskIfRouteId: riskIfRouteId,
        riskNearTextZh: riskNearTextZh,
        riskNearTextEn: riskNearTextEn,
        riskMissTextZh: riskMissTextZh,
        riskMissTextEn: riskMissTextEn,
        resultTextZh: resultTextZh,
        resultTextEn: resultTextEn ?? resultTextZh,
      );

  const DialogueChoice._({
    required this.choiceId,
    required this.tags,
    required this.labelZh,
    required this.labelEn,
    required this.requiredItemId,
    required this.requiredContactId,
    required this.requiredMemoryTag,
    required this.requiredStats,
    required this.riskSupportNodeId,
    required this.storyTags,
    required this.riskSuccessStoryTags,
    required this.riskNearStoryTags,
    required this.riskMissStoryTags,
    required this.counterDeltas,
    required this.riskSuccessCounterDeltas,
    required this.riskNearCounterDeltas,
    required this.riskMissCounterDeltas,
    required this.statDeltas,
    required this.riskMissDeltas,
    required this.moneyDelta,
    required this.energyRecovery,
    required this.fixedEffects,
    required this.contactDelta,
    required this.grantItemId,
    required this.advanceIfRouteId,
    required this.isIfHook,
    required this.riskStat,
    required this.riskBaseChance,
    required this.riskIfRouteId,
    required this.riskNearTextZh,
    required this.riskNearTextEn,
    required this.riskMissTextZh,
    required this.riskMissTextEn,
    required this.resultTextZh,
    required this.resultTextEn,
  });

  factory DialogueChoice.fromJson(Map<String, dynamic> json) => DialogueChoice(
        choiceId: json['choiceId'] as String,
        tags: {for (final tag in _stringList(json['tags'])) CampusContentTag.values.byName(tag)},
        labelZh: json['labelZh'] as String,
        labelEn: json['labelEn'] as String?,
        requiredItemId: json['requiredItemId'] as String?,
        requiredContactId: json['requiredContactId'] as String?,
        requiredMemoryTag: json['requiredMemoryTag'] as String?,
        requiredStats: _stringIntMap(json['requiredStats']),
        riskSupportNodeId: json['riskSupportNodeId'] as String?,
        storyTags: _stringList(json['storyTags']),
        riskSuccessStoryTags: _stringList(json['riskSuccessStoryTags']),
        riskNearStoryTags: _stringList(json['riskNearStoryTags']),
        riskMissStoryTags: _stringList(json['riskMissStoryTags']),
        counterDeltas: _stringIntMap(json['counterDeltas']),
        riskSuccessCounterDeltas:
            _stringIntMap(json['riskSuccessCounterDeltas']),
        riskNearCounterDeltas: _stringIntMap(json['riskNearCounterDeltas']),
        riskMissCounterDeltas: _stringIntMap(json['riskMissCounterDeltas']),
        statDeltas: _stringIntMap(json['statDeltas']),
        riskMissDeltas: _stringIntMap(json['riskMissDeltas']),
        moneyDelta: json['moneyDelta'] as int? ?? 0,
        energyRecovery: json['energyRecovery'] as int? ?? 0,
        fixedEffects: json['fixedEffects'] == true,
        contactDelta: json['contactDelta'] as int? ?? 0,
        grantItemId: json['grantItemId'] as String?,
        advanceIfRouteId: json['advanceIfRouteId'] as String?,
        isIfHook: json['isIfHook'] == true,
        riskStat: json['riskStat'] as String?,
        riskBaseChance: (json['riskBaseChance'] as num?)?.toDouble() ?? .55,
        riskIfRouteId: json['riskIfRouteId'] as String?,
        riskNearTextZh: json['riskNearTextZh'] as String?,
        riskNearTextEn: json['riskNearTextEn'] as String?,
        riskMissTextZh: json['riskMissTextZh'] as String?,
        riskMissTextEn: json['riskMissTextEn'] as String?,
        resultTextZh: json['resultTextZh'] as String,
        resultTextEn: json['resultTextEn'] as String?,
      );

  final String choiceId;
  final Set<CampusContentTag> tags;
  final String labelZh;
  final String labelEn;
  final String? requiredItemId;
  final String? requiredContactId;
  final String? requiredMemoryTag;
  final Map<String, int> requiredStats;
  final String? riskSupportNodeId;
  final List<String> storyTags;
  final List<String> riskSuccessStoryTags;
  final List<String> riskNearStoryTags;
  final List<String> riskMissStoryTags;
  final Map<String, int> counterDeltas;
  final Map<String, int> riskSuccessCounterDeltas;
  final Map<String, int> riskNearCounterDeltas;
  final Map<String, int> riskMissCounterDeltas;
  final Map<String, int> statDeltas, riskMissDeltas;
  final int moneyDelta, energyRecovery;
  final bool fixedEffects;
  final int contactDelta;
  final String? grantItemId;
  final String? advanceIfRouteId;
  final bool isIfHook;
  final String? riskStat;
  final double riskBaseChance;
  final String? riskIfRouteId;
  final String? riskNearTextZh;
  final String? riskNearTextEn;
  final String? riskMissTextZh;
  final String? riskMissTextEn;
  final String resultTextZh;
  final String resultTextEn;

  bool get isRisky => riskStat != null;
  bool get hasStatRequirements => requiredStats.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'choiceId': choiceId,
        if (tags.isNotEmpty) 'tags': tags.map((tag) => tag.name).toList(),
        'labelZh': labelZh,
        'labelEn': labelEn,
        'requiredItemId': requiredItemId,
        'requiredContactId': requiredContactId,
        if (requiredMemoryTag != null) 'requiredMemoryTag': requiredMemoryTag,
        if (requiredStats.isNotEmpty) 'requiredStats': requiredStats,
        if (riskSupportNodeId != null) 'riskSupportNodeId': riskSupportNodeId,
        if (storyTags.isNotEmpty) 'storyTags': storyTags,
        if (riskSuccessStoryTags.isNotEmpty)
          'riskSuccessStoryTags': riskSuccessStoryTags,
        if (riskNearStoryTags.isNotEmpty)
          'riskNearStoryTags': riskNearStoryTags,
        if (riskMissStoryTags.isNotEmpty)
          'riskMissStoryTags': riskMissStoryTags,
        if (counterDeltas.isNotEmpty) 'counterDeltas': counterDeltas,
        if (riskSuccessCounterDeltas.isNotEmpty)
          'riskSuccessCounterDeltas': riskSuccessCounterDeltas,
        if (riskNearCounterDeltas.isNotEmpty)
          'riskNearCounterDeltas': riskNearCounterDeltas,
        if (riskMissCounterDeltas.isNotEmpty)
          'riskMissCounterDeltas': riskMissCounterDeltas,
        'statDeltas': statDeltas,
        if (riskMissDeltas.isNotEmpty) 'riskMissDeltas': riskMissDeltas,
        'moneyDelta': moneyDelta,
        if (energyRecovery != 0) 'energyRecovery': energyRecovery,
        if (fixedEffects) 'fixedEffects': true,
        'contactDelta': contactDelta,
        'grantItemId': grantItemId,
        'advanceIfRouteId': advanceIfRouteId,
        'isIfHook': isIfHook,
        if (riskStat != null) 'riskStat': riskStat,
        if (riskStat != null) 'riskBaseChance': riskBaseChance,
        if (riskIfRouteId != null) 'riskIfRouteId': riskIfRouteId,
        if (riskNearTextZh != null) 'riskNearTextZh': riskNearTextZh,
        if (riskNearTextEn != null) 'riskNearTextEn': riskNearTextEn,
        if (riskMissTextZh != null) 'riskMissTextZh': riskMissTextZh,
        if (riskMissTextEn != null) 'riskMissTextEn': riskMissTextEn,
        'resultTextZh': resultTextZh,
        'resultTextEn': resultTextEn,
      };
}

List<String> _stringList(Object? value) => [
      if (value is List)
        for (final item in value)
          if (item is String) item,
    ];

Map<String, int> _stringIntMap(Object? value) => {
      if (value is Map)
        for (final entry in value.entries)
          if (entry.key is String && entry.value is int)
            entry.key as String: entry.value as int,
    };
