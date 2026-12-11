import '../engine/campus_fallback_policy.dart';

/// Shared activity vocabulary used by the roguelike dashboard, task board and
/// event cards.  The legacy action id remains the persistence/dispatch key;
/// this model is the semantic key used for grouping and matching.
enum CampusActivityDomain { study, research, social, life, work, rest }

enum CampusActivitySource { daily, major, urgent, scenery, story }

class CampusActivityTag {
  const CampusActivityTag({
    required this.domain,
    required this.source,
    required this.labelZh,
    required this.labelEn,
    this.majorAbbreviation,
  });

  final CampusActivityDomain domain;
  final CampusActivitySource source;
  final String labelZh;
  final String labelEn;
  final String? majorAbbreviation;

  String label(bool chinese) => chinese ? labelZh : labelEn;

  String get sourceKey => source.name;

  String get domainKey => domain.name;

  CampusActivityTag copyWith({
    CampusActivityDomain? domain,
    CampusActivitySource? source,
    String? labelZh,
    String? labelEn,
    String? majorAbbreviation,
  }) =>
      CampusActivityTag(
        domain: domain ?? this.domain,
        source: source ?? this.source,
        labelZh: labelZh ?? this.labelZh,
        labelEn: labelEn ?? this.labelEn,
        majorAbbreviation: majorAbbreviation ?? this.majorAbbreviation,
      );
}

class CampusActivityCardDescription {
  const CampusActivityCardDescription({
    required this.titleZh,
    required this.titleEn,
    required this.detailZh,
    required this.detailEn,
    required this.tag,
    this.baseStat,
    this.baseGain = 0,
    this.randomSpark = false,
  });

  final String titleZh;
  final String titleEn;
  final String detailZh;
  final String detailEn;
  final CampusActivityTag tag;
  final String? baseStat;
  final int baseGain;
  final bool randomSpark;

  String title(bool chinese) => chinese ? titleZh : titleEn;
  String detail(bool chinese) => chinese ? detailZh : detailEn;
}

CampusActivityDomain campusActivityDomainFor(
  String actionId, {
  String? sceneSource,
}) {
  final source = sceneSource ?? actionId;
  if (source == 'campusBreakfast' || source == 'noodlePickup') {
    return CampusActivityDomain.life;
  }
  if (source == 'peerMeal' ||
      source == 'dateMeet' ||
      source == 'club' ||
      source == 'social' ||
      source == 'friends' ||
      actionId == 'club' ||
      actionId == 'social' ||
      actionId == 'friends') {
    return CampusActivityDomain.social;
  }
  return switch (actionId) {
    'class' => CampusActivityDomain.study,
    'research' || 'offlineDemo' || 'lab' || 'demoLab' =>
      CampusActivityDomain.research,
    'work' || 'fair' => CampusActivityDomain.work,
    'rest' => CampusActivityDomain.rest,
    'life' => CampusActivityDomain.life,
    'meal' => CampusActivityDomain.social,
    _ => CampusFallbackPolicy.failMissingConfig(
        'activity.domain',
        'Unknown actionId "$actionId" (sceneSource: "$sceneSource")',
      ),
  };
}

CampusActivitySource campusActivitySourceFor({
  String? actionId,
  String? sceneSource,
  bool isMajor = false,
  bool isUrgent = false,
  bool isScenery = false,
  bool isStory = false,
}) {
  if (isStory) return CampusActivitySource.story;
  if (isUrgent) return CampusActivitySource.urgent;
  if (isScenery) return CampusActivitySource.scenery;
  if (isMajor) return CampusActivitySource.major;
  final source = sceneSource ?? actionId;
  if (source != null &&
      const {'campusBreakfast', 'noodlePickup', 'peerMeal', 'dateMeet'}
          .contains(source)) {
    return CampusActivitySource.daily;
  }
  return CampusActivitySource.daily;
}

CampusActivityTag campusActivityTagFor({
  required String actionId,
  String? sceneSource,
  bool isMajor = false,
  bool isUrgent = false,
  bool isScenery = false,
  bool isStory = false,
  String? majorAbbreviation,
}) {
  final domain = campusActivityDomainFor(actionId, sceneSource: sceneSource);
  final source = campusActivitySourceFor(
    actionId: actionId,
    sceneSource: sceneSource,
    isMajor: isMajor,
    isUrgent: isUrgent,
    isScenery: isScenery,
    isStory: isStory,
  );
  const zh = {
    CampusActivitySource.daily: '日常',
    CampusActivitySource.major: '专业',
    CampusActivitySource.urgent: '突发',
    CampusActivitySource.scenery: '风物',
    CampusActivitySource.story: '剧情推进',
  };
  const en = {
    CampusActivitySource.daily: 'Daily',
    CampusActivitySource.major: 'Major',
    CampusActivitySource.urgent: 'Weekly event',
    CampusActivitySource.scenery: 'Campus scenery',
    CampusActivitySource.story: 'Story progress',
  };
  return CampusActivityTag(
    domain: domain,
    source: source,
    labelZh: '${zh[source]}${majorAbbreviation == null ? '' : ' · $majorAbbreviation'}',
    labelEn: '${en[source]}${majorAbbreviation == null ? '' : ' · $majorAbbreviation'}',
    majorAbbreviation: majorAbbreviation,
  );
}

bool campusActivityDomainsMatch(String left, String right) {
  return campusActivityDomainFor(left) == campusActivityDomainFor(right);
}
