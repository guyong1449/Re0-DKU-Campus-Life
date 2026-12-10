class AchievementTrack {
  factory AchievementTrack({
    required String id,
    required String domain,
    required String titleZh,
    Iterable<AchievementTier> tiers = const [],
    bool isHiddenUntilTriggered = false,
  }) {
    final orderedTiers = tiers.toList()
      ..sort((left, right) => left.level.compareTo(right.level));
    return AchievementTrack._(
      id: id,
      domain: domain,
      titleZh: titleZh,
      tiers: List.unmodifiable(orderedTiers),
      isHiddenUntilTriggered: isHiddenUntilTriggered,
    );
  }

  const AchievementTrack._({
    required this.id,
    required this.domain,
    required this.titleZh,
    required this.tiers,
    required this.isHiddenUntilTriggered,
  });

  factory AchievementTrack.fromJson(Map<String, dynamic> json) =>
      AchievementTrack(
        id: json['id'] as String,
        domain: json['domain'] as String,
        titleZh: json['titleZh'] as String,
        tiers: [
          if (json['tiers'] is List)
            for (final item in json['tiers'] as List)
              if (item is Map)
                AchievementTier.fromJson(item.cast<String, dynamic>()),
        ],
        isHiddenUntilTriggered: json['isHiddenUntilTriggered'] == true,
      );

  final String id;
  final String domain;
  final String titleZh;
  final List<AchievementTier> tiers;
  final bool isHiddenUntilTriggered;

  AchievementTier? getVisibleNextTier(int currentUnlockedLevel) {
    final nextLevel = currentUnlockedLevel + 1;
    for (final tier in tiers) {
      if (tier.level == nextLevel) return tier;
      if (tier.level > nextLevel) return null;
    }
    return null;
  }

  List<AchievementTier> visibleTiers(int currentUnlockedLevel) => [
        for (final tier in tiers)
          if (!tier.isHidden || tier.level <= currentUnlockedLevel) tier,
      ];

  int visibleTierCount(int currentUnlockedLevel) =>
      visibleTiers(currentUnlockedLevel).length;

  int get regularTierCount => tiers.where((tier) => !tier.isHidden).length;

  int get hiddenTierCount => tiers.where((tier) => tier.isHidden).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'domain': domain,
        'titleZh': titleZh,
        'tiers': [for (final tier in tiers) tier.toJson()],
        'isHiddenUntilTriggered': isHiddenUntilTriggered,
      };
}

class AchievementTier {
  const AchievementTier({
    required this.level,
    required this.targetValue,
    this.rewardDescZh = '',
    this.rewardDescEn = '',
    this.unlockShopItemId,
    this.isHidden = false,
  });

  factory AchievementTier.fromJson(Map<String, dynamic> json) =>
      AchievementTier(
        level: json['level'] as int,
        targetValue: json['targetValue'] as int,
        rewardDescZh: json['rewardDescZh'] as String? ?? '',
        rewardDescEn: json['rewardDescEn'] as String? ?? '',
        unlockShopItemId: json['unlockShopItemId'] as String?,
        isHidden: json['isHidden'] == true,
      );

  final int level;
  final int targetValue;
  final String rewardDescZh;
  final String rewardDescEn;
  final String? unlockShopItemId;
  final bool isHidden;

  Map<String, dynamic> toJson() => {
        'level': level,
        'targetValue': targetValue,
        'rewardDescZh': rewardDescZh,
        'rewardDescEn': rewardDescEn,
        'unlockShopItemId': unlockShopItemId,
        'isHidden': isHidden,
      };
}
