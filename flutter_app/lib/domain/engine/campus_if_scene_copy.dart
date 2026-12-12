part of 'campus_if_catalog.dart';

final _ifCopyData = jsonDecode(campusIfCopyJson) as Map<String, dynamic>;

Map<String, T> _ifCopyTable<T>(
    String key, T Function(Map<String, dynamic>) decode) => Map.unmodifiable({
      for (final entry in (_ifCopyData[key] as Map<String, dynamic>).entries)
        entry.key: decode(entry.value as Map<String, dynamic>),
    });

Map<String, String> _ifTitles(String key) => Map.unmodifiable(
    (_ifCopyData[key] as Map<String, dynamic>).cast<String, String>());

typedef CampusIfStoryCopy = ({
  String nameEn,
  String stage1Zh,
  String stage1En,
  String stage2Zh,
  String stage2En,
  String stage3Zh,
  String stage3En,
  String promptZh,
  String promptEn,
  String enterZh,
  String enterEn,
  String declineZh,
  String declineEn,
  String enterResultZh,
  String enterResultEn,
  String declineResultZh,
  String declineResultEn,
});

final campusIfStoryCopies = _ifCopyTable<CampusIfStoryCopy>('story', (row) => (
      nameEn: row['nameEn'] as String,
      stage1Zh: row['stage1Zh'] as String,
      stage1En: row['stage1En'] as String,
      stage2Zh: row['stage2Zh'] as String,
      stage2En: row['stage2En'] as String,
      stage3Zh: row['stage3Zh'] as String,
      stage3En: row['stage3En'] as String,
      promptZh: row['promptZh'] as String,
      promptEn: row['promptEn'] as String,
      enterZh: row['enterZh'] as String,
      enterEn: row['enterEn'] as String,
      declineZh: row['declineZh'] as String,
      declineEn: row['declineEn'] as String,
      enterResultZh: row['enterResultZh'] as String,
      enterResultEn: row['enterResultEn'] as String,
      declineResultZh: row['declineResultZh'] as String,
      declineResultEn: row['declineResultEn'] as String,
    ));

typedef CampusIfActionCopy = ({
  String hookZh,
  String hookEn,
  String hookResultZh,
  String hookResultEn,
  String skipZh,
  String skipEn,
  String skipResultZh,
  String skipResultEn,
  String followZh,
  String followEn,
  String followResultZh,
  String followResultEn,
  String hesitateZh,
  String hesitateEn,
  String hesitateResultZh,
  String hesitateResultEn,
});

final _ifActionCopies = _ifCopyTable<CampusIfActionCopy>('action', (row) => (
      hookZh: row['hookZh'] as String,
      hookEn: row['hookEn'] as String,
      hookResultZh: row['hookResultZh'] as String,
      hookResultEn: row['hookResultEn'] as String,
      skipZh: row['skipZh'] as String,
      skipEn: row['skipEn'] as String,
      skipResultZh: row['skipResultZh'] as String,
      skipResultEn: row['skipResultEn'] as String,
      followZh: row['followZh'] as String,
      followEn: row['followEn'] as String,
      followResultZh: row['followResultZh'] as String,
      followResultEn: row['followResultEn'] as String,
      hesitateZh: row['hesitateZh'] as String,
      hesitateEn: row['hesitateEn'] as String,
      hesitateResultZh: row['hesitateResultZh'] as String,
      hesitateResultEn: row['hesitateResultEn'] as String,
    ));

String _ifMoodForRoute(String routeId) => switch (routeId) {
      'wrath' => 'conflict',
      'esports' => 'competitive',
      'sloth' => 'sad',
      'envy' || 'advent' => 'alarmed',
      'greed' || 'pride' || 'vainglory' || 'gluttony' => 'pressure',
      'galaxy_railway' => 'quiet',
      'wanderer' => 'warm',
      _ => CampusFallbackPolicy.failMissingConfig(
          'if.mood',
          'Unknown IF routeId "$routeId" for mood lookup',
        ),
    };

String _requireIfSceneTitleZh(String routeId, String? variant) =>
    _requireIfSceneTitle(_ifSceneTitleZh, 'if.titleZh', 'Missing IF Chinese scene title for key="${variant ?? routeId}" (route="$routeId")', variant ?? routeId);


String _requireIfSceneTitleEn(String routeId, String? variant) =>
    _requireIfSceneTitle(_ifSceneTitleEn, 'if.titleEn', 'Missing IF English scene title for key="${variant ?? routeId}" (route="$routeId")', variant ?? routeId);


String _requireIfSceneTitle(
  Map<String, String> titles, String domain, String detail, String routeId,
) =>
    titles[routeId] ?? CampusFallbackPolicy.failMissingConfig(domain, detail);

final _ifSceneTitleZh = _ifTitles('titleZh');

final _ifSceneTitleEn = _ifTitles('titleEn');
