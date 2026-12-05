class DialogueScene {
  factory DialogueScene({
    required String sceneId,
    required String speakerNameZh,
    String? speakerNameEn,
    required String expressionTag,
    Iterable<String> linesZh = const [],
    Iterable<String> linesEn = const [],
    Iterable<DialogueChoice> choices = const [],
  }) =>
      DialogueScene._(
        sceneId: sceneId,
        speakerNameZh: speakerNameZh,
        speakerNameEn: speakerNameEn ?? speakerNameZh,
        expressionTag: expressionTag,
        linesZh: List.unmodifiable(linesZh),
        linesEn: List.unmodifiable(linesEn),
        choices: List.unmodifiable(choices),
      );

  const DialogueScene._({
    required this.sceneId,
    required this.speakerNameZh,
    required this.speakerNameEn,
    required this.expressionTag,
    required this.linesZh,
    required this.linesEn,
    required this.choices,
  });

  factory DialogueScene.fromJson(Map<String, dynamic> json) => DialogueScene(
        sceneId: json['sceneId'] as String,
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
  final String speakerNameZh;
  final String speakerNameEn;
  final String expressionTag;
  final List<String> linesZh;
  final List<String> linesEn;
  final List<DialogueChoice> choices;

  Map<String, dynamic> toJson() => {
        'sceneId': sceneId,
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
    required String labelZh,
    String? labelEn,
    String? requiredItemId,
    String? requiredContactId,
    Map<String, int> statDeltas = const {},
    int moneyDelta = 0,
    int contactDelta = 0,
    String? grantItemId,
    String? advanceIfRouteId,
    bool isIfHook = false,
    required String resultTextZh,
    String? resultTextEn,
  }) =>
      DialogueChoice._(
        choiceId: choiceId,
        labelZh: labelZh,
        labelEn: labelEn ?? labelZh,
        requiredItemId: requiredItemId,
        requiredContactId: requiredContactId,
        statDeltas: Map.unmodifiable(statDeltas),
        moneyDelta: moneyDelta,
        contactDelta: contactDelta,
        grantItemId: grantItemId,
        advanceIfRouteId: advanceIfRouteId,
        isIfHook: isIfHook,
        resultTextZh: resultTextZh,
        resultTextEn: resultTextEn ?? resultTextZh,
      );

  const DialogueChoice._({
    required this.choiceId,
    required this.labelZh,
    required this.labelEn,
    required this.requiredItemId,
    required this.requiredContactId,
    required this.statDeltas,
    required this.moneyDelta,
    required this.contactDelta,
    required this.grantItemId,
    required this.advanceIfRouteId,
    required this.isIfHook,
    required this.resultTextZh,
    required this.resultTextEn,
  });

  factory DialogueChoice.fromJson(Map<String, dynamic> json) => DialogueChoice(
        choiceId: json['choiceId'] as String,
        labelZh: json['labelZh'] as String,
        labelEn: json['labelEn'] as String?,
        requiredItemId: json['requiredItemId'] as String?,
        requiredContactId: json['requiredContactId'] as String?,
        statDeltas: _stringIntMap(json['statDeltas']),
        moneyDelta: json['moneyDelta'] as int? ?? 0,
        contactDelta: json['contactDelta'] as int? ?? 0,
        grantItemId: json['grantItemId'] as String?,
        advanceIfRouteId: json['advanceIfRouteId'] as String?,
        isIfHook: json['isIfHook'] == true,
        resultTextZh: json['resultTextZh'] as String,
        resultTextEn: json['resultTextEn'] as String?,
      );

  final String choiceId;
  final String labelZh;
  final String labelEn;
  final String? requiredItemId;
  final String? requiredContactId;
  final Map<String, int> statDeltas;
  final int moneyDelta;
  final int contactDelta;
  final String? grantItemId;
  final String? advanceIfRouteId;
  final bool isIfHook;
  final String resultTextZh;
  final String resultTextEn;

  Map<String, dynamic> toJson() => {
        'choiceId': choiceId,
        'labelZh': labelZh,
        'labelEn': labelEn,
        'requiredItemId': requiredItemId,
        'requiredContactId': requiredContactId,
        'statDeltas': statDeltas,
        'moneyDelta': moneyDelta,
        'contactDelta': contactDelta,
        'grantItemId': grantItemId,
        'advanceIfRouteId': advanceIfRouteId,
        'isIfHook': isIfHook,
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
