part of 'campus_if_catalog.dart';

final campusIfRoutes = List<CampusIfRoute>.unmodifiable([
  CampusIfRoute(
    id: 'pride',
    displayNameZh: '傲慢 IF',
    actionId: 'class',
    activityTab: CampusActivityTab.study,
    counterKey: 'prideCount',
    stage1Condition: (run) =>
        run.academic >= CampusIfRouteBalance.prideStage1Academic ||
        _counter(run, 'prideCount') >= 1,
    stageRewards: const {
      1: {'academic': 2},
      2: {'academic': 3},
      3: {'academic': 5}
    },
  ),
  CampusIfRoute(
    id: 'greed',
    displayNameZh: '强欲 IF',
    actionId: 'class',
    activityTab: CampusActivityTab.study,
    stageActivityTabs: const {3: CampusActivityTab.research},
    counterKey: 'greedCount',
    stage1Condition: (run) =>
        _counter(run, 'academicOnlyWeeks') >= 1 ||
        _counter(run, 'greedCount') >= 1 ||
        campusPlannerIfBoost(run, 'greed') ||
        (run.academic >= CampusIfRouteBalance.greedStage1Academic &&
            run.tech >= CampusIfRouteBalance.greedStage1Tech),
    stageRewards: const {
      1: {'academic': 2},
      2: {'tech': 3},
      3: {'academic': 4, 'tech': 4}
    },
  ),
  CampusIfRoute(
    id: 'sloth',
    endingId: 'if_sloth',
    lowEnergyBoostEligible: true,
    displayNameZh: '怠惰 IF',
    actionId: 'rest',
    activityTab: CampusActivityTab.rest,
    counterKey: 'sleepCount',
    stage1Condition: (run) =>
        _slothTotal(run) >= 1 || campusPlannerIfBoost(run, 'sloth'),
    stageRewards: const {
      1: {'energy': 5},
      2: {'social': 2},
      3: {'energy': 12}
    },
  ),
  CampusIfRoute(
    id: 'vainglory',
    displayNameZh: '虚饰 IF',
    actionId: 'research',
    activityTab: CampusActivityTab.social,
    variantActivityTabs: const {'vainglory_data': CampusActivityTab.research},
    counterKey: 'vaingloryACount',
    stage1Condition: (run) =>
        _counter(run, 'vaingloryACount') >= 1 ||
        _counter(run, 'vaingloryBCount') >= 1 ||
        run.social >= CampusIfRouteBalance.vaingloryStage1Social,
    stageRewards: const {
      1: {'social': 2, 'money': -45},
      2: {'social': 3, 'money': -45},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'gluttony',
    displayNameZh: '暴食 IF',
    actionId: 'class',
    activityTab: CampusActivityTab.study,
    counterKey: 'imitationCount',
    stage1Condition: (run) =>
        _networkLevel(run, 'senior') >= 1 ||
        _owned(run, const {'senior_usb_drive', 'senior_usb'}) ||
        run.memories.contains('mem:senior_usb_drive') ||
        (_counter(run, 'imitationCount') + _counter(run, 'gluttonyCount')) >= 1,
    stageRewards: const {
      1: {'academic': 1, 'tech': 1},
      2: {'academic': 2},
      3: {'academic': 4}
    },
  ),
  CampusIfRoute(
    id: 'wrath',
    endingId: 'if_wrath',
    lowEnergyBoostEligible: true,
    displayNameZh: '愤怒 IF',
    actionId: 'class',
    activityTab: CampusActivityTab.study,
    stageActivityTabs: const {2: CampusActivityTab.clubs},
    counterKey: 'wrathCount',
    stage1Condition: (run) =>
        _counter(run, 'consecutiveNegativeEvents') >= 1 ||
        _counter(run, 'wrathCount') >= 1,
    stageRewards: const {
      1: {'tech': 1},
      2: {'academic': 2},
      3: {'tech': 5}
    },
  ),
  CampusIfRoute(
    id: 'envy',
    displayNameZh: '嫉妒 IF',
    actionId: 'social',
    activityTab: CampusActivityTab.social,
    counterKey: 'envyCount',
    stage1Condition: (run) =>
        run.memories.any((m) => m.startsWith('regret:')) ||
        run.memories.contains('mem:microwave_rewind') ||
        _counter(run, 'envyCount') >= 1 ||
        run.lv2ContactCount >= 1,
    stageRewards: const {
      1: {'social': 2},
      2: {'energy': 3, 'social': 3},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'advent',
    endingId: 'advent',
    displayNameZh: '降临',
    actionId: 'class',
    activityTab: CampusActivityTab.study,
    stageActivityTabs: const {
      2: CampusActivityTab.research,
      3: CampusActivityTab.research,
    },
    counterKey: 'adventCount',
    stage1Condition: (run) =>
        _counter(run, 'adventCount') >= 1 ||
        run.tech >= CampusIfRouteBalance.adventStage1Tech,
    stageRewards: const {
      1: {'tech': 2},
      2: {'tech': 4},
      3: {'tech': 7}
    },
  ),
  CampusIfRoute(
    id: 'galaxy_railway',
    endingId: 'galaxy_railway',
    lowEnergyBoostEligible: true,
    displayNameZh: '银河铁道',
    actionId: 'social',
    activityTab: CampusActivityTab.social,
    counterKey: 'galaxyCount',
    stage1Condition: (run) =>
        run.memories.contains('mem:started_stream') ||
        run.memories.contains('mem:listened_stream') ||
        _counter(run, 'galaxyCount') >= 1 ||
        _counter(run, 'streamCount') >= 1,
    stageRewards: const {
      1: {'energy': 4},
      2: {'social': 2},
      3: {'energy': 10}
    },
  ),
  CampusIfRoute(
    id: 'esports',
    endingId: 'esports',
    displayNameZh: '上号',
    actionId: 'social',
    activityTab: CampusActivityTab.social,
    counterKey: 'esportsCount',
    stage1Condition: (run) =>
        _counter(run, 'gameCount') >= 1 || _counter(run, 'esportsCount') >= 1,
    stageRewards: const {
      1: {},
      2: {'money': 40},
      3: {'money': 100}
    },
  ),
  CampusIfRoute(
    id: 'wanderer',
    endingId: 'wanderer',
    displayNameZh: '漫游',
    actionId: 'social',
    activityTab: CampusActivityTab.outings,
    counterKey: 'wandererCount',
    stage1Condition: (run) => _counter(run, 'wandererCount') >= 1,
    stageRewards: const {
      1: {'social': 2, 'money': -45},
      2: {'energy': 5},
      3: {'social': 5, 'energy': 8, 'money': -60}
    },
  ),
]);

final campusIfRoutesById = Map<String, CampusIfRoute>.unmodifiable({
  for (final route in campusIfRoutes) route.id: route,
});
