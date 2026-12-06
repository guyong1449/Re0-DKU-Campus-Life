import 'campus_item.dart';

class CampusTaskCard {
  const CampusTaskCard({
    required this.id,
    required this.templateId,
    required this.actionId,
    required this.rarity,
    required this.offeredWeek,
    this.requiresUnlock = false,
    this.unlocked = true,
  });

  factory CampusTaskCard.fromJson(Object? value) {
    final json = value as Map;
    return CampusTaskCard(
      id: json['id'] as int,
      templateId: json['templateId'] as String,
      actionId: json['actionId'] as String,
      rarity: CampusItemRarity.values.byName(json['rarity'] as String),
      offeredWeek: json['offeredWeek'] as int,
      requiresUnlock: json['requiresUnlock'] == true,
      unlocked: json['unlocked'] == true,
    );
  }

  final int id;
  final String templateId;
  final String actionId;
  final CampusItemRarity rarity;
  final int offeredWeek;
  final bool requiresUnlock;
  final bool unlocked;

  CampusTaskCard copyWith({bool? unlocked}) => CampusTaskCard(
        id: id,
        templateId: templateId,
        actionId: actionId,
        rarity: rarity,
        offeredWeek: offeredWeek,
        requiresUnlock: requiresUnlock,
        unlocked: unlocked ?? this.unlocked,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'actionId': actionId,
        'rarity': rarity.name,
        'offeredWeek': offeredWeek,
        'requiresUnlock': requiresUnlock,
        'unlocked': unlocked,
      };
}
