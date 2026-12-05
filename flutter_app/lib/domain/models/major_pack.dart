class MajorPack {
  factory MajorPack({
    required String id,
    required String nameZh,
    required String nameEn,
    required String techLabelZh,
    required String techLabelEn,
    Iterable<String> coreCourseIds = const [],
    Iterable<String> electiveCourseIds = const [],
    Iterable<String> signatureEventTags = const [],
    required String starterHintZh,
    required String starterHintEn,
  }) =>
      MajorPack._(
        id: id,
        nameZh: nameZh,
        nameEn: nameEn,
        techLabelZh: techLabelZh,
        techLabelEn: techLabelEn,
        coreCourseIds: List.unmodifiable(coreCourseIds),
        electiveCourseIds: List.unmodifiable(electiveCourseIds),
        signatureEventTags: List.unmodifiable(signatureEventTags),
        starterHintZh: starterHintZh,
        starterHintEn: starterHintEn,
      );

  const MajorPack._({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.techLabelZh,
    required this.techLabelEn,
    required this.coreCourseIds,
    required this.electiveCourseIds,
    required this.signatureEventTags,
    required this.starterHintZh,
    required this.starterHintEn,
  });

  factory MajorPack.fromJson(Map<String, dynamic> json) => MajorPack(
        id: json['id'] as String,
        nameZh: json['nameZh'] as String,
        nameEn: json['nameEn'] as String,
        techLabelZh: json['techLabelZh'] as String,
        techLabelEn:
            json['techLabelEn'] as String? ?? json['techLabelZh'] as String,
        coreCourseIds: _stringList(json['coreCourseIds']),
        electiveCourseIds: _stringList(json['electiveCourseIds']),
        signatureEventTags: _stringList(json['signatureEventTags']),
        starterHintZh: json['starterHintZh'] as String,
        starterHintEn:
            json['starterHintEn'] as String? ?? json['starterHintZh'] as String,
      );

  final String id;
  final String nameZh;
  final String nameEn;
  final String techLabelZh;
  final String techLabelEn;
  final List<String> coreCourseIds;
  final List<String> electiveCourseIds;
  final List<String> signatureEventTags;
  final String starterHintZh;
  final String starterHintEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameZh': nameZh,
        'nameEn': nameEn,
        'techLabelZh': techLabelZh,
        'techLabelEn': techLabelEn,
        'coreCourseIds': coreCourseIds,
        'electiveCourseIds': electiveCourseIds,
        'signatureEventTags': signatureEventTags,
        'starterHintZh': starterHintZh,
        'starterHintEn': starterHintEn,
      };
}

List<String> _stringList(Object? value) => [
      if (value is List)
        for (final item in value)
          if (item is String) item,
    ];
