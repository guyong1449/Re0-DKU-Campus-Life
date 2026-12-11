part of 'campus_if_catalog.dart';

final campusIfRoutes = List<CampusIfRoute>.unmodifiable([
  CampusIfRoute(
    id: 'pride',
    displayNameZh: '傲慢 IF',
    taskIds: const {'class', 'research', 'gcc', 'lab'},
    stage1ConditionText: '学业达高线',
    stage2ConditionText: '继续独自重写',
    stage3ConditionText: '学业极高且人际相对偏低',
    stage1Condition: (run, _) =>
        run.academic >=
            _ifStat(
              run,
              full: CampusIfRouteBalance.prideStage1AcademicFull,
              sprint: CampusIfRouteBalance.prideStage1AcademicSprint,
            ) ||
        _counter(run, 'prideCount') >=
            CampusIfRouteBalance.prideStage1MinCount,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >=
            _ifStat(
              run,
              full: CampusIfRouteBalance.prideStage3AcademicFull,
              sprint: CampusIfRouteBalance.prideStage3AcademicSprint,
            ) &&
        (run.social <=
                _ifStat(
                  run,
                  full: CampusIfRouteBalance.prideStage3MaxSocialFull,
                  sprint: CampusIfRouteBalance.prideStage3MaxSocialSprint,
                ) ||
            run.academic - run.social >=
                _ifStat(
                  run,
                  full: CampusIfRouteBalance.prideStage3AcademicLeadFull,
                  sprint: CampusIfRouteBalance.prideStage3AcademicLeadSprint,
                )),
    counterKey: 'prideCount',
    stageRewards: const {
      1: {'academic': 2},
      2: {'academic': 3},
      3: {'academic': 5}
    },
  ),
  CampusIfRoute(
    id: 'greed',
    displayNameZh: '强欲 IF',
    taskIds: const {
      'class',
      'research',
      'work',
      'gcc',
      'lab',
      'baseline',
      'libraryCheckNotes',
      'officeMap',
      'srsPoster',
    },
    stage1ConditionText: '连续 ${CampusIfRouteBalance.greedStage1AcademicOnlyWeeks} 周全选学业/科研，或启用精力上限升级后精力不高于 ${CampusIfRouteBalance.plannerGreedMaxEnergy}',
    stage2ConditionText: '继续加码',
    stage3ConditionText: '学业、专业双高且精力不高于 ${CampusIfRouteBalance.greedStage3MaxEnergy}',
    stage1Condition: (run, _) =>
        _counter(run, 'academicOnlyWeeks') >=
            CampusIfRouteBalance.greedStage1AcademicOnlyWeeks ||
        _counter(run, 'greedCount') >=
            CampusIfRouteBalance.greedStage1MinCount ||
        campusPlannerIfBoost(run, 'greed'),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >=
            _ifStat(
              run,
              full: CampusIfRouteBalance.greedStage3AcademicFull,
              sprint: CampusIfRouteBalance.greedStage3AcademicSprint,
            ) &&
        run.tech >=
            _ifStat(
              run,
              full: CampusIfRouteBalance.greedStage3TechFull,
              sprint: CampusIfRouteBalance.greedStage3TechSprint,
            ) &&
        run.energy <= CampusIfRouteBalance.greedStage3MaxEnergy,
    counterKey: 'greedCount',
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
    taskIds: const {
      'rest',
      'meal',
      'lessonOffline',
      'tieredShorts',
      'dormCoop',
      'peerMeal',
      'noodlePickup',
    },
    stage1ConditionText: '精力不高于 ${CampusIfRouteBalance.slothStage1MaxEnergy} 时频繁消遣，或启用精力上限升级后高精力连续休息/娱乐',
    stage2ConditionText: '继续消遣',
    stage3ConditionText: '合计 ≥ ${CampusIfRouteBalance.slothStage3MinTotal} 且学业 ≤ ${CampusIfRouteBalance.slothStage3MaxAcademicFull}/${CampusIfRouteBalance.slothStage3MaxAcademicSprint}（或累计消遣 ≥ ${CampusIfRouteBalance.slothStage3OverrideTotal}）',
    stage1Condition: (run, _) =>
        ((_counter(run, 'gameCount') >=
                    CampusIfRouteBalance.slothStage1SingleActivityCount ||
                _counter(run, 'streamCount') >=
                    CampusIfRouteBalance.slothStage1SingleActivityCount ||
                _counter(run, 'sleepCount') >=
                    CampusIfRouteBalance.slothStage1SingleActivityCount ||
                _slothTotal(run) >= CampusIfRouteBalance.slothStage1TotalCount) &&
            run.energy <= CampusIfRouteBalance.slothStage1MaxEnergy) ||
        campusPlannerIfBoost(run, 'sloth'),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _slothTotal(run) >= CampusIfRouteBalance.slothStage3MinTotal &&
        (run.academic <=
                _ifStat(
                  run,
                  full: CampusIfRouteBalance.slothStage3MaxAcademicFull,
                  sprint: CampusIfRouteBalance.slothStage3MaxAcademicSprint,
                ) ||
            _slothTotal(run) >= CampusIfRouteBalance.slothStage3OverrideTotal),
    counterKey: 'sleepCount',
    stageRewards: const {
      1: {'energy': 5},
      2: {'social': 2},
      3: {'energy': 12}
    },
  ),
  CampusIfRoute(
    id: 'vainglory',
    displayNameZh: '虚饰 IF',
    taskIds: const {
      'social',
      'research',
      'meal',
      'lab',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: 'A/B 轨合计 ≥ ${CampusIfRouteBalance.vaingloryStage1MinTotal}',
    stage2ConditionText: '沿同轨继续',
    stage3ConditionText: 'A/B 任一轨 ≥ ${CampusIfRouteBalance.vaingloryStage3SingleTrackCount} 或合计 ≥ ${CampusIfRouteBalance.vaingloryStage3TotalCount}',
    stage1Condition: (run, _) =>
        (_counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount')) >=
        CampusIfRouteBalance.vaingloryStage1MinTotal,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'vaingloryACount') >=
            CampusIfRouteBalance.vaingloryStage3SingleTrackCount ||
        _counter(run, 'vaingloryBCount') >=
            CampusIfRouteBalance.vaingloryStage3SingleTrackCount ||
        (_counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount')) >=
            CampusIfRouteBalance.vaingloryStage3TotalCount,
    counterKey: 'vaingloryACount',
    stageRewards: const {
      1: {'social': 2, 'money': -45},
      2: {'social': 3, 'money': -45},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'gluttony',
    displayNameZh: '暴食 IF',
    taskIds: const {'class', 'research', 'gcc', 'lab'},
    stage1ConditionText: '学长 Lv${CampusIfRouteBalance.gluttonyStage1SeniorMinLevel}、拿到旧 U 盘或追随模仿 ≥ ${CampusIfRouteBalance.gluttonyStage1MinImitation} 次',
    stage2ConditionText: '继续追随',
    stage3ConditionText: '追随/模仿计数 ≥ ${CampusIfRouteBalance.gluttonyStage3MinTotal}',
    stage1Condition: (run, _) =>
        _networkLevel(run, 'senior') >=
            CampusIfRouteBalance.gluttonyStage1SeniorMinLevel ||
        _owned(run, const {'senior_usb_drive', 'senior_usb'}) ||
        run.memories.contains('mem:senior_usb_drive') ||
        (_counter(run, 'imitationCount') + _counter(run, 'gluttonyCount')) >=
            CampusIfRouteBalance.gluttonyStage1MinImitation,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        (_counter(run, 'imitationCount') + _counter(run, 'gluttonyCount')) >=
        CampusIfRouteBalance.gluttonyStage3MinTotal,
    counterKey: 'imitationCount',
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
    taskIds: const {
      'class',
      'research',
      'social',
      'gcc',
      'lab',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: '糟心事 ≥ ${CampusIfRouteBalance.wrathStage1NegativeStreak} 或冲突中开团 ≥ ${CampusIfRouteBalance.wrathStage1MinCount}',
    stage2ConditionText: '继续正面回击',
    stage3ConditionText: '硬刚开团 ≥ ${CampusIfRouteBalance.wrathStage3MinCount} 且人际 ≤ ${CampusIfRouteBalance.wrathStage3MaxSocialFull}/${CampusIfRouteBalance.wrathStage3MaxSocialSprint}（或硬刚 ≥ ${CampusIfRouteBalance.wrathStage3OverrideCount}）',
    stage1Condition: (run, _) =>
        _counter(run, 'consecutiveNegativeEvents') >=
            CampusIfRouteBalance.wrathStage1NegativeStreak ||
        _counter(run, 'wrathCount') >=
            CampusIfRouteBalance.wrathStage1MinCount,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'wrathCount') >=
            CampusIfRouteBalance.wrathStage3MinCount &&
        (run.social <=
                _ifStat(
                  run,
                  full: CampusIfRouteBalance.wrathStage3MaxSocialFull,
                  sprint: CampusIfRouteBalance.wrathStage3MaxSocialSprint,
                ) ||
            _counter(run, 'wrathCount') >=
                CampusIfRouteBalance.wrathStage3OverrideCount),
    counterKey: 'wrathCount',
    stageRewards: const {
      1: {'tech': 1},
      2: {'academic': 2},
      3: {'tech': 5}
    },
  ),
  CampusIfRoute(
    id: 'envy',
    displayNameZh: '嫉妒 IF',
    taskIds: const {'social', 'meal', 'peerMeal', 'dateMeet', 'noodlePickup'},
    stage1ConditionText: '触发遗憾/微波炉回溯，或补救关系 ≥ ${CampusIfRouteBalance.envyStage1MinCount} 次',
    stage2ConditionText: '至少 ${CampusIfRouteBalance.envyStage2MinLv2Contacts} 个关系节点 Lv2+',
    stage3ConditionText: '${CampusIfRouteBalance.envyStage3MinLv3Contacts} 个节点 Lv3+ 且挽回成功，或 ${CampusIfRouteBalance.envyStage3FallbackLv2Contacts} 个 Lv2+ 且补救 ≥ ${CampusIfRouteBalance.envyStage3FallbackMinCount} 次',
    stage1Condition: (run, _) =>
        run.memories.any((m) => m.startsWith('regret:')) ||
        run.memories.contains('mem:microwave_rewind') ||
        _counter(run, 'envyCount') >= CampusIfRouteBalance.envyStage1MinCount,
    stage2Condition: (run, _) =>
        run.lv2ContactCount >= CampusIfRouteBalance.envyStage2MinLv2Contacts,
    stage3Condition: (run, _) =>
        (run.lv3ContactCount >= CampusIfRouteBalance.envyStage3MinLv3Contacts &&
            run.memories.where((m) => m.startsWith('mem:rewound_')).isNotEmpty) ||
        (run.lv2ContactCount >=
                CampusIfRouteBalance.envyStage3FallbackLv2Contacts &&
            _counter(run, 'envyCount') >=
                CampusIfRouteBalance.envyStage3FallbackMinCount),
    counterKey: 'envyCount',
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
    taskIds: const {'research', 'class', 'lab', 'gcc'},
    stage1ConditionText: 'AI 协作 ≥ ${CampusIfRouteBalance.adventStage1MinCount} 次或专业达标',
    stage2ConditionText: '继续直面 AGI / RSI',
    stage3ConditionText: 'AI 协作 ≥ ${CampusIfRouteBalance.adventStage3MinCount} 次，或协作 ≥ ${CampusIfRouteBalance.adventStage3TechAltMinCount} 次且专业达标',
    stage1Condition: (run, _) =>
        _counter(run, 'adventCount') >=
            CampusIfRouteBalance.adventStage1MinCount ||
        run.tech >=
            _ifStat(
              run,
              full: CampusIfRouteBalance.adventStage1TechFull,
              sprint: CampusIfRouteBalance.adventStage1TechSprint,
            ),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'adventCount') >=
            CampusIfRouteBalance.adventStage3MinCount ||
        (_counter(run, 'adventCount') >=
                CampusIfRouteBalance.adventStage3TechAltMinCount &&
            run.tech >=
                _ifStat(
                  run,
                  full: CampusIfRouteBalance.adventStage3TechFull,
                  sprint: CampusIfRouteBalance.adventStage3TechSprint,
                )),
    counterKey: 'adventCount',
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
    taskIds: const {
      'rest',
      'meal',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: '精力 ≤ ${CampusIfRouteBalance.galaxyStage1MaxEnergy} 且触发深夜直播/开播/雨夜电台',
    stage2ConditionText: '继续等待那道光',
    stage3ConditionText: '推进 ≥ ${CampusIfRouteBalance.galaxyStage3MinCount} 次',
    stage1Condition: (run, _) =>
        run.energy <= CampusIfRouteBalance.galaxyStage1MaxEnergy &&
        (run.memories.contains('mem:started_stream') ||
            run.memories.contains('mem:listened_stream') ||
            _counter(run, 'galaxyCount') >=
                CampusIfRouteBalance.galaxyStage1MinCount),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'galaxyCount') >=
        CampusIfRouteBalance.galaxyStage3MinCount,
    counterKey: 'galaxyCount',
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
    taskIds: const {
      'rest',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
      'dormCoop'
    },
    stage1ConditionText: '游戏/试训事件 ≥ ${CampusIfRouteBalance.esportsStage1MinCount} 次',
    stage2ConditionText: '队友引荐',
    stage3ConditionText: '游戏/赛事 ≥ ${CampusIfRouteBalance.esportsStage3MinTotal} 次且室友关系 Lv${CampusIfRouteBalance.esportsStage3RoommateMinLevel}+ 或触发引荐',
    stage1Condition: (run, _) =>
        _counter(run, 'gameCount') >=
            CampusIfRouteBalance.esportsStage1MinCount ||
        _counter(run, 'esportsCount') >=
            CampusIfRouteBalance.esportsStage1MinCount,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        (_counter(run, 'gameCount') + _counter(run, 'esportsCount')) >=
            CampusIfRouteBalance.esportsStage3MinTotal &&
        (run.memories.contains('mem:network_referral:roommate') ||
            _networkLevel(run, 'roommate') >=
                CampusIfRouteBalance.esportsStage3RoommateMinLevel),
    counterKey: 'esportsCount',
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
    taskIds: const {
      'rest',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
      'travel'
    },
    stage1ConditionText: '出游 ≥ ${CampusIfRouteBalance.wandererStage1MinCount} 次，或人际 ≥ ${CampusIfRouteBalance.wandererStage1SocialFull}/${CampusIfRouteBalance.wandererStage1SocialSprint} 且出游 ≥ ${CampusIfRouteBalance.wandererStage1SocialAltMinCount} 次',
    stage2ConditionText: '继续出发',
    stage3ConditionText: '出游 ≥ ${CampusIfRouteBalance.wandererStage3MinCount} 次',
    stage1Condition: (run, _) =>
        _counter(run, 'wandererCount') >=
            CampusIfRouteBalance.wandererStage1MinCount ||
        (_counter(run, 'wandererCount') >=
                CampusIfRouteBalance.wandererStage1SocialAltMinCount &&
            run.social >=
                _ifStat(
                  run,
                  full: CampusIfRouteBalance.wandererStage1SocialFull,
                  sprint: CampusIfRouteBalance.wandererStage1SocialSprint,
                )),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'wandererCount') >=
        CampusIfRouteBalance.wandererStage3MinCount,
    counterKey: 'wandererCount',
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
