enum CampusItemRarity { common, rare, epic }

class CampusItem {
  factory CampusItem({
    required String id,
    required String nameZh,
    required String nameEn,
    required String category,
    CampusItemRarity rarity = CampusItemRarity.common,
    bool isConsumable = false,
    required int price,
    required String flavorTextZh,
    String flavorTextEn = '',
    Map<String, int> statModifiers = const {},
    String? unlockedChoiceTag,
    String? choiceLabelZh,
    String? choiceLabelEn,
    String? choiceResultZh,
    String? choiceResultEn,
    String? ifAffinityRouteId,
  }) =>
      CampusItem._(
        id: id,
        nameZh: nameZh,
        nameEn: nameEn,
        category: category,
        rarity: rarity,
        isConsumable: isConsumable,
        price: price,
        flavorTextZh: flavorTextZh,
        flavorTextEn: flavorTextEn,
        statModifiers: Map.unmodifiable(statModifiers),
        unlockedChoiceTag: unlockedChoiceTag,
        choiceLabelZh: choiceLabelZh,
        choiceLabelEn: choiceLabelEn,
        choiceResultZh: choiceResultZh,
        choiceResultEn: choiceResultEn,
        ifAffinityRouteId: ifAffinityRouteId,
      );

  const CampusItem._({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.category,
    required this.rarity,
    required this.isConsumable,
    required this.price,
    required this.flavorTextZh,
    required this.flavorTextEn,
    required this.statModifiers,
    required this.unlockedChoiceTag,
    required this.choiceLabelZh,
    required this.choiceLabelEn,
    required this.choiceResultZh,
    required this.choiceResultEn,
    required this.ifAffinityRouteId,
  });

  factory CampusItem.fromJson(Map<String, dynamic> json) => CampusItem(
        id: json['id'] as String,
        nameZh: json['nameZh'] as String,
        nameEn: json['nameEn'] as String,
        category: json['category'] as String,
        rarity: CampusItemRarity.values.byName(json['rarity'] as String),
        isConsumable: json['isConsumable'] == true,
        price: json['price'] as int,
        flavorTextZh: json['flavorTextZh'] as String,
        flavorTextEn: json['flavorTextEn'] as String? ?? '',
        statModifiers: _stringIntMap(json['statModifiers']),
        unlockedChoiceTag: json['unlockedChoiceTag'] as String?,
        choiceLabelZh: json['choiceLabelZh'] as String?,
        choiceLabelEn: json['choiceLabelEn'] as String?,
        choiceResultZh: json['choiceResultZh'] as String?,
        choiceResultEn: json['choiceResultEn'] as String?,
        ifAffinityRouteId: json['ifAffinityRouteId'] as String?,
      );

  final String id;
  final String nameZh;
  final String nameEn;
  final String category;
  final CampusItemRarity rarity;
  final bool isConsumable;
  final int price;
  final String flavorTextZh;
  final String flavorTextEn;
  final Map<String, int> statModifiers;
  final String? unlockedChoiceTag;
  final String? choiceLabelZh;
  final String? choiceLabelEn;
  final String? choiceResultZh;
  final String? choiceResultEn;
  final String? ifAffinityRouteId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameZh': nameZh,
        'nameEn': nameEn,
        'category': category,
        'rarity': rarity.name,
        'isConsumable': isConsumable,
        'price': price,
        'flavorTextZh': flavorTextZh,
        'flavorTextEn': flavorTextEn,
        'statModifiers': statModifiers,
        'unlockedChoiceTag': unlockedChoiceTag,
        if (choiceLabelZh != null) 'choiceLabelZh': choiceLabelZh,
        if (choiceLabelEn != null) 'choiceLabelEn': choiceLabelEn,
        if (choiceResultZh != null) 'choiceResultZh': choiceResultZh,
        if (choiceResultEn != null) 'choiceResultEn': choiceResultEn,
        'ifAffinityRouteId': ifAffinityRouteId,
      };
}

Map<String, int> _stringIntMap(Object? value) => {
      if (value is Map)
        for (final entry in value.entries)
          if (entry.key is String && entry.value is int)
            entry.key as String: entry.value as int,
    };
