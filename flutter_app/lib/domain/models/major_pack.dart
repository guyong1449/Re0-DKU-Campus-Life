class MajorPack {
  factory MajorPack({
    required String id,
    required String nameZh,
    required String nameEn,
    required String techLabelZh,
    Iterable<String> coreCourseIds = const [],
    Iterable<String> electiveCourseIds = const [],
    Iterable<String> signatureEventTags = const [],
    required String starterHintZh,
  }) =>
      MajorPack._(
        id: id,
        nameZh: nameZh,
        nameEn: nameEn,
        techLabelZh: techLabelZh,
        coreCourseIds: List.unmodifiable(coreCourseIds),
        electiveCourseIds: List.unmodifiable(electiveCourseIds),
        signatureEventTags: List.unmodifiable(signatureEventTags),
        starterHintZh: starterHintZh,
      );

  const MajorPack._({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.techLabelZh,
    required this.coreCourseIds,
    required this.electiveCourseIds,
    required this.signatureEventTags,
    required this.starterHintZh,
  });

  factory MajorPack.fromJson(Map<String, dynamic> json) => MajorPack(
        id: json['id'] as String,
        nameZh: json['nameZh'] as String,
        nameEn: json['nameEn'] as String,
        techLabelZh: json['techLabelZh'] as String,
        coreCourseIds: _stringList(json['coreCourseIds']),
        electiveCourseIds: _stringList(json['electiveCourseIds']),
        signatureEventTags: _stringList(json['signatureEventTags']),
        starterHintZh: json['starterHintZh'] as String,
      );

  final String id;
  final String nameZh;
  final String nameEn;
  final String techLabelZh;
  final List<String> coreCourseIds;
  final List<String> electiveCourseIds;
  final List<String> signatureEventTags;
  final String starterHintZh;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameZh': nameZh,
        'nameEn': nameEn,
        'techLabelZh': techLabelZh,
        'coreCourseIds': coreCourseIds,
        'electiveCourseIds': electiveCourseIds,
        'signatureEventTags': signatureEventTags,
        'starterHintZh': starterHintZh,
      };
}

List<String> _stringList(Object? value) => [
      if (value is List)
        for (final item in value)
          if (item is String) item,
    ];
