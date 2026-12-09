import 'dart:convert';

import 'campus_metadata.g.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_run.dart';
import 'campus_balance_config.dart';
import 'campus_fallback_policy.dart';

final _ifCopyData = jsonDecode(campusIfCopyJson) as Map<String, dynamic>;

Map<String, T> _ifCopyTable<T>(
    String key, T Function(Map<String, dynamic>) decode) => Map.unmodifiable({
      for (final entry in (_ifCopyData[key] as Map<String, dynamic>).entries)
        entry.key: decode(entry.value as Map<String, dynamic>),
    });

Map<String, String> _ifTitles(String key) => Map.unmodifiable(
    (_ifCopyData[key] as Map<String, dynamic>).cast<String, String>());

typedef CampusIfCondition = bool Function(CampusRun run, String actionId);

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
    ));

class CampusIfRoute {
  const CampusIfRoute({
    required this.id,
    required this.displayNameZh,
    required this.taskIds,
    required this.stage1ConditionText,
    required this.stage2ConditionText,
    required this.stage3ConditionText,
    required this.stage1Condition,
    required this.stage2Condition,
    required this.stage3Condition,
    required this.counterKey,
    required this.stageRewards,
  });

  final String id;
  final String displayNameZh;
  final Set<String> taskIds;
  final String stage1ConditionText;
  final String stage2ConditionText;
  final String stage3ConditionText;
  final CampusIfCondition stage1Condition;
  final CampusIfCondition stage2Condition;
  final CampusIfCondition stage3Condition;
  final String counterKey;
  final Map<int, Map<String, int>> stageRewards;

  CampusIfStoryCopy get story => campusIfStoryCopies[id]!;
  CampusIfActionCopy get actionCopy => _ifActionCopies[id]!;

  DialogueScene get stage1Scene => stage1SceneFor(null);

  DialogueScene stage1SceneFor(CampusRun? run) {
    final copy = _variantStageCopy(run);
    return _stageScene(
      1,
      copy.stage1Zh,
      copy.stage1En,
      [
        DialogueChoice(
          choiceId: 'if_stage1_hook:$id',
          labelZh: copy.hookZh,
          labelEn: copy.hookEn,
          advanceIfRouteId: id,
          isIfHook: true,
          resultTextZh: copy.hookResultZh,
          resultTextEn: copy.hookResultEn,
        ),
        DialogueChoice(
          choiceId: 'if_stage1_skip:$id',
          labelZh: actionCopy.skipZh,
          labelEn: actionCopy.skipEn,
          fixedEffects: true,
          statDeltas: const {'energy': 2},
          resultTextZh: actionCopy.skipResultZh,
          resultTextEn: actionCopy.skipResultEn,
        ),
      ],
    );
  }

  DialogueScene get stage2Scene => stage2SceneFor(null);

  DialogueScene stage2SceneFor(CampusRun? run) {
    final copy = _variantStageCopy(run);
    return _stageScene(
      2,
      copy.stage2Zh,
      copy.stage2En,
      [
        DialogueChoice(
          choiceId: 'if_stage2_follow:$id',
          labelZh: copy.followZh,
          labelEn: copy.followEn,
          resultTextZh: copy.followResultZh,
          resultTextEn: copy.followResultEn,
        ),
        DialogueChoice(
          choiceId: 'if_stage2_hesitate:$id',
          labelZh: '先停一下，别滑得太远',
          labelEn: 'Pause before slipping any further',
          resultTextZh: '你把念头往回拽了半步。这条岔路还在，但今晚你决定先按原计划走。',
          resultTextEn:
              'You pull back half a step. The detour remains open, but tonight you stay on course.',
        ),
      ],
    );
  }

  DialogueScene get stage3Scene => stage3SceneFor(null);

  DialogueScene stage3SceneFor(CampusRun? run, {bool showHintTag = true}) {
    final copy = _variantStageCopy(run);
    return DialogueScene(
      sceneId: 'if_${id}_stage3',
      speakerNameZh: _requireIfSceneTitleZh(id),
      speakerNameEn: _requireIfSceneTitleEn(id),
      expressionTag: _ifMoodForRoute(id),
      linesZh: [copy.stage3Zh, copy.promptZh],
      linesEn: [copy.stage3En, copy.promptEn],
      choices: [
        DialogueChoice(
          choiceId: 'if_stage3_enter:$id',
          labelZh: copy.enterZh,
          labelEn: copy.enterEn,
          advanceIfRouteId: id,
          isIfHook: true,
          resultTextZh: copy.enterResultZh,
          resultTextEn: copy.enterResultEn,
        ),
        DialogueChoice(
          choiceId: 'if_stage3_decline:$id',
          labelZh: copy.declineZh,
          labelEn: copy.declineEn,
          advanceIfRouteId: id,
          resultTextZh: copy.declineResultZh,
          resultTextEn: copy.declineResultEn,
        ),
      ],
    );
  }

  ({
    String stage1Zh,
    String stage1En,
    String stage2Zh,
    String stage2En,
    String stage3Zh,
    String stage3En,
    String promptZh,
    String promptEn,
    String hookZh,
    String hookEn,
    String hookResultZh,
    String hookResultEn,
    String followZh,
    String followEn,
    String followResultZh,
    String followResultEn,
    String enterZh,
    String enterEn,
    String declineZh,
    String declineEn,
    String enterResultZh,
    String enterResultEn,
    String declineResultZh,
    String declineResultEn,
  }) _variantStageCopy(CampusRun? run) {
    var stage1Zh = story.stage1Zh;
    var stage1En = story.stage1En;
    var stage2Zh = story.stage2Zh;
    var stage2En = story.stage2En;
    var stage3Zh = story.stage3Zh;
    var stage3En = story.stage3En;
    var promptZh = story.promptZh;
    var promptEn = story.promptEn;
    var hookZh = actionCopy.hookZh;
    var hookEn = actionCopy.hookEn;
    var hookResultZh = actionCopy.hookResultZh;
    var hookResultEn = actionCopy.hookResultEn;
    var followZh = actionCopy.followZh;
    var followEn = actionCopy.followEn;
    var followResultZh = actionCopy.followResultZh;
    var followResultEn = actionCopy.followResultEn;
    var enterZh = story.enterZh;
    var enterEn = story.enterEn;
    var declineZh = story.declineZh;
    var declineEn = story.declineEn;
    var enterResultZh = story.enterResultZh;
    var enterResultEn = story.enterResultEn;
    var declineResultZh = story.declineResultZh;
    var declineResultEn = story.declineResultEn;

    if (id == 'vainglory' &&
        run != null &&
        _counter(run, 'vaingloryBCount') > _counter(run, 'vaingloryACount')) {
      stage1Zh = '那几个解释不通的离群点被你删掉了。图表立马干净得像论文配图，组会上没人追问。';
      stage1En =
          'You quietly drop the stubborn outliers. The chart looks publication-ready, and nobody questions it in the meeting.';
      stage2Zh =
          '截止前四十分钟，AI 吐出一段顺眼得不像话的结论和三条没核对过的引用。你把文件夹命名成 final_revised，直接点了提交。';
      stage2En =
          'Forty minutes before the deadline, the AI hands you a sleek conclusion and three unchecked citations. You save it in final_revised and submit.';
      stage3Zh = '展示拿到高分，台下同学兴冲冲地问你“那个思路当初怎么想到的”。桌面上那份没读过原文的文献清单还静静躺在后台。';
      stage3En =
          'The presentation earns top marks, and a classmate eagerly asks how you came up with the idea while the unread paper list sits open in the background.';
      promptZh = '还要继续把这份体面演下去吗？';
      promptEn = 'Keep performing this polished version?';
      hookZh = '先把这份体面的图表交上去';
      hookEn = 'Submit the polished chart first';
      hookResultZh = '汇报一路绿灯，没人多问右半边少了的那几个样本点。';
      hookResultEn =
          'The report sails through, and nobody asks about the missing points on the right.';
      followZh = '继续用漂亮的措辞把漏洞盖过去';
      followEn = 'Cover the gap with smoother phrasing again';
      followResultZh = '分数如愿到手，只是你越来越不敢点开原始数据文件夹';
      followResultEn =
          'The grade lands safely, though you avoid opening the raw data folder.';
      enterZh = '演下去，反正没人戳破。';
      enterEn = 'Keep going. Nobody noticed.';
      declineZh = '把原始数据和漏洞补齐重交。';
      declineEn = 'Restore the raw data and fix the gaps.';
      enterResultZh = '你笑着举起水杯，随口抛出一句漂亮话把问题绕了过去。';
      enterResultEn =
          'You smile, raise your cup, and steer past the question with a smooth phrase.';
      declineResultZh = '你深吸一口气，承认那几个异常点还没查清，把原始记录重新放回桌面。';
      declineResultEn =
          'You take a breath, admit the outliers are unresolved, and put the raw logs back on the table.';
    } else if (id == 'sloth' && run != null) {
      final game = _counter(run, 'gameCount');
      final stream = _counter(run, 'streamCount');
      final sleep = _counter(run, 'sleepCount');
      if (game > sleep && game >= stream) {
        stage1Zh = '本来只打算打一把解压，结果连跪两局后语音里又响起“再来一把，赢了就睡”。';
        stage1En =
            'One match to unwind turns into two losses and a voice chat chanting “one more until we win.”';
        stage2Zh = '讲义还停在第三页，客户端却已经自动排进了下一局。键盘发烫，窗外渐渐泛白。';
        stage2En =
            'The notes stay on page three while the client queues another match. The keyboard warms as dawn breaks.';
        stage3Zh = '离最后一份作业截止只剩二十分钟，耳机里还在问“开不开最后一把”。';
        stage3En =
            'Twenty minutes remain before the final deadline while your headset asks for one last queue.';
        promptZh = '再来一把，把作业再往后推十分钟吗？';
        promptEn = 'Queue one more and push the deadline ten more minutes?';
      } else if (stream > sleep && stream > game) {
        stage1Zh = '说好只看五分钟切片，手指却顺着推荐流一路划到了深夜直播间。';
        stage1En =
            'Five minutes of clips stretch down the feed straight into a midnight livestream.';
        stage2Zh = '吃饭配切片、睡前挂直播，几个主播的口头禅不知不觉背得比课纲还熟。';
        stage2En =
            'Meals come with clips and sleep comes with streams until catchphrases outnumber syllabus terms.';
        stage3Zh = '进度条还在自动跳向下一条视频，桌上的作业文档还停在第一行空白处。';
        stage3En =
            'Autoplay rolls into the next video while the assignment document remains blank on line one.';
        promptZh = '今晚也顺着推荐流再滑一会儿吗？';
        promptEn = 'Keep scrolling the feed tonight too?';
      }
    } else if (id == 'galaxy_railway' &&
        run?.memories.contains('mem:started_stream') == true) {
      stage1Zh =
          '改完作业已经一点多，点提交时没什么实感。窗玻璃映着半张发白的屏幕，外头起了薄雾，楼下的路灯蒙成一团模糊的黄。屋里有点冷，你鬼使神差点开了推流，对着三个在线人数念起今天的倒霉事。';
      stage1En =
          'It is past one when you submit. Fog blurs the streetlights outside the cold room, and on impulse you start streaming, reading today’s mishaps aloud to three live viewers.';
    } else if (id == 'wanderer' &&
        (run?.money ?? CampusEndingBalance.wandererLightMoneyThreshold) <
            CampusEndingBalance.wandererLightMoneyThreshold) {
      stage1Zh = '周五下完课看天气不错，挑了张晚班车和评价不错的青旅，背着包去了昆山南站。';
      stage1En =
          'Friday weather looks clear after class, so you book a late train and a well-reviewed hostel, sling on your backpack, and head to Kunshan South.';
    }

    String spanZh(String text) {
      if (run == null || run.campaignWeeks <= 7) return text;
      return text
          .replaceAll('第七周', '第二十四周')
          .replaceAll('这七周', '这二十四周')
          .replaceAll('七周', '二十四周');
    }

    String spanEn(String text) {
      if (run == null || run.campaignWeeks <= 7) return text;
      return text
          .replaceAll('Seven weeks', 'Twenty-four weeks')
          .replaceAll('seven weeks', 'twenty-four weeks')
          .replaceAll('seventh-week', 'twenty-fourth-week')
          .replaceAll('week seven', 'week twenty-four')
          .replaceAll('week-seven', 'week-twenty-four');
    }

    return (
      stage1Zh: spanZh(stage1Zh),
      stage1En: spanEn(stage1En),
      stage2Zh: spanZh(stage2Zh),
      stage2En: spanEn(stage2En),
      stage3Zh: spanZh(stage3Zh),
      stage3En: spanEn(stage3En),
      promptZh: promptZh,
      promptEn: promptEn,
      hookZh: hookZh,
      hookEn: hookEn,
      hookResultZh: hookResultZh,
      hookResultEn: hookResultEn,
      followZh: followZh,
      followEn: followEn,
      followResultZh: followResultZh,
      followResultEn: followResultEn,
      enterZh: enterZh,
      enterEn: enterEn,
      declineZh: declineZh,
      declineEn: declineEn,
      enterResultZh: enterResultZh,
      enterResultEn: enterResultEn,
      declineResultZh: declineResultZh,
      declineResultEn: declineResultEn,
    );
  }

  DialogueScene _stageScene(
    int stage,
    String lineZh,
    String lineEn,
    List<DialogueChoice> choices,
  ) {
    return DialogueScene(
      sceneId: 'if_${id}_stage$stage',
      speakerNameZh: _requireIfSceneTitleZh(id),
      speakerNameEn: _requireIfSceneTitleEn(id),
      expressionTag: _ifMoodForRoute(id),
      linesZh: [lineZh],
      linesEn: [lineEn],
      choices: choices,
    );
  }
}

String _ifMoodForRoute(String routeId) => switch (routeId) {
      'wrath' => 'conflict',
      'esports' => 'competitive',
      'sloth' => 'sad',
      'envy' || 'advent' => 'alarmed',
      'greed' || 'pride' || 'vainglory' || 'gluttony' => 'pressure',
      'galaxy_railway' => 'quiet',
      'wanderer' => 'warm',
      _ => 'quiet',
    };

String _requireIfSceneTitleZh(String routeId) =>
    _ifSceneTitleZh[routeId] ??
    CampusFallbackPolicy.failMissingConfig(
      'if.titleZh',
      'Missing IF Chinese scene title for route="$routeId"',
    );

String _requireIfSceneTitleEn(String routeId) =>
    _ifSceneTitleEn[routeId] ??
    CampusFallbackPolicy.failMissingConfig(
      'if.titleEn',
      'Missing IF English scene title for route="$routeId"',
    );

final _ifSceneTitleZh = _ifTitles('titleZh');

final _ifSceneTitleEn = _ifTitles('titleEn');

int _counter(CampusRun run, String key) => run.roguelikeCounters[key] ?? 0;

int _ifStat(CampusRun run, {required int full, required int sprint}) =>
    run.campaignWeeks <= 7 ? sprint : full;


/// Returns every identifier an IF route may use for one visible campus action.
///
/// The dashboard schedules canonical actions (`class`, `research`, ...), while
/// the dialogue layer renders a concrete scene (`gcc`, `lab`, ...).  Keeping
/// both here lets old saves and event-authored scene ids continue to work
/// without making route activation depend on which id the UI happened to pass.
Set<String> campusIfActionMatchIds(
  String actionId, {
  String? sceneSource,
}) {
  final source = sceneSource ?? actionId;
  final ids = <String>{actionId, source};
  switch (source) {
    case 'gcc':
      ids.add('class');
      break;
    case 'lab':
      ids.add('research');
      break;
    case 'noodlePickup':
    case 'peerMeal':
    case 'dateMeet':
      ids.addAll(const {'social', 'meal'});
      break;
    case 'fair':
      ids.add('work');
      break;
    case 'expo':
    case 'dormCoop':
    case 'lessonOffline':
    case 'tieredShorts':
    case 'outing':
    case 'baySunset':
      ids.addAll(const {'club', 'life'});
      break;
    case 'rest':
      ids.add('rest');
      break;
  }
  return ids;
}

const _plannerUpgradeItemIds = {
  'time_block_planner',
  'dual_core_schedule',
};
const _baseWeeklyActionPoints = 5;
const _plannerAcademicActionIds = {
  'class',
  'research',
  'gcc',
  'lab',
  'baseline',
  'libraryCheckNotes',
  'officeMap',
  'srsPoster',
};
const _plannerLeisureActionIds = {
  'rest',
  'meal',
  'social',
  'life',
  'lessonOffline',
  'tieredShorts',
  'dormCoop',
  'peerMeal',
  'noodlePickup',
  'dateMeet',
};

int _plannerUpgradeCount(CampusRun run) =>
    _plannerUpgradeItemIds.where(run.ownedItemIds.contains).length;

void recordCampusPlannerExtraApUse(CampusRun run, String actionId) {
  final upgrades = _plannerUpgradeCount(run);
  if (upgrades == 0) return;
  final slot = run.roguelikeCounters['actionSlot'] ?? 1;
  final week = run.totalWeekPlayed;
  final marker = 'plannerExtraRecorded:$week:$slot';
  if (_counter(run, marker) > 0) return;

  final isLegacyExtraSlot =
      slot > _baseWeeklyActionPoints && slot <= _baseWeeklyActionPoints + upgrades;
  final isAcademicPacingPush =
      _plannerAcademicActionIds.contains(actionId) &&
      (isLegacyExtraSlot || (slot >= 4 && run.energy <= 45));
  final isLeisurePacingBoost =
      _plannerLeisureActionIds.contains(actionId) &&
      (isLegacyExtraSlot || run.energy >= 75);
  if (!isAcademicPacingPush && !isLeisurePacingBoost) return;

  run.roguelikeCounters[marker] = 1;

  if (isAcademicPacingPush) {
    final weekKey = 'plannerAcademicExtra:$week';
    final used = _counter(run, weekKey) + 1;
    run.roguelikeCounters[weekKey] = used;
    final qualifiedKey = 'plannerAcademicWeek:$week';
    if (used >= 1 && _counter(run, qualifiedKey) == 0) {
      run.roguelikeCounters[qualifiedKey] = 1;
      run.roguelikeCounters.update(
        'plannerAcademicWeeks',
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return;
  }

  if (isLeisurePacingBoost) {
    run.roguelikeCounters.update(
      'plannerLeisureExtra:$week',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
    run.roguelikeCounters.update(
      'plannerLeisureExtraTotal',
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }
}

bool campusPlannerIfBoost(CampusRun run, String routeId) {
  if (_plannerUpgradeCount(run) == 0) return false;
  return switch (routeId) {
    'greed' => run.energy <= 40 && _counter(run, 'plannerAcademicWeeks') >= 1,
    'sloth' =>
      run.energy >= 80 && _counter(run, 'plannerLeisureExtraTotal') >= 2,
    _ => false,
  };
}

int _networkLevel(CampusRun run, String key) =>
    run.socialNetwork[key]?.level ?? 0;
bool _owned(CampusRun run, Iterable<String> ids) =>
    ids.any(run.ownedItemIds.contains);
int _slothTotal(CampusRun run) =>
    _counter(run, 'gameCount') +
    _counter(run, 'streamCount') +
    _counter(run, 'sleepCount');

/// Counts all actions that contribute to a route.
int ifRouteProgressScore(CampusRun run, CampusIfRoute route) => switch (route.id) {
  'sloth' => _slothTotal(run),
  'vainglory' => _counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount'),
  'gluttony' => _counter(run, 'imitationCount') + _counter(run, 'gluttonyCount'),
  'esports' => _counter(run, 'gameCount') + _counter(run, 'esportsCount'),
  _ => _counter(run, route.counterKey),
};

final campusIfRoutes = List<CampusIfRoute>.unmodifiable([
  CampusIfRoute(
    id: 'pride',
    displayNameZh: '傲慢 IF',
    taskIds: const {'class', 'research', 'gcc', 'lab'},
    stage1ConditionText: '学业达高线',
    stage2ConditionText: '继续独自重写',
    stage3ConditionText: '学业极高且人际相对偏低',
    stage1Condition: (run, _) =>
        run.academic >= _ifStat(run, full: 85, sprint: 72) ||
            _counter(run, 'prideCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >= _ifStat(run, full: 140, sprint: 95) &&
        (run.social <= _ifStat(run, full: 140, sprint: 85) ||
            run.academic - run.social >= _ifStat(run, full: 30, sprint: 20)),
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
    stage1ConditionText: '连续 2 周全选学业/科研，或启用精力上限升级后精力不高于 40',
    stage2ConditionText: '继续加码',
    stage3ConditionText: '学业、专业双高且精力偏低',
    stage1Condition: (run, _) =>
        _counter(run, 'academicOnlyWeeks') >= 2 ||
        _counter(run, 'greedCount') >= 1 ||
        campusPlannerIfBoost(run, 'greed'),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        run.academic >= _ifStat(run, full: 130, sprint: 88) &&
        run.tech >= _ifStat(run, full: 110, sprint: 75) &&
        run.energy <= 50,
    counterKey: 'greedCount',
    stageRewards: const {
      1: {'academic': 2},
      2: {'tech': 3},
      3: {'academic': 4, 'tech': 4}
    },
  ),
  CampusIfRoute(
    id: 'sloth',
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
    stage1ConditionText: '低精力时频繁消遣，或启用精力上限升级后高精力连续休息/娱乐',
    stage2ConditionText: '继续消遣',
    stage3ConditionText: '合计 ≥ 4 且学业 ≤ 110（或累计消遣 ≥ 6）',
    stage1Condition: (run, _) =>
        ((_counter(run, 'gameCount') >= 2 ||
                _counter(run, 'streamCount') >= 2 ||
                _counter(run, 'sleepCount') >= 2 ||
                _slothTotal(run) >= 3) &&
            run.energy <= 50) ||
        campusPlannerIfBoost(run, 'sloth'),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _slothTotal(run) >= 4 &&
        (run.academic <= _ifStat(run, full: 145, sprint: 85) ||
            _slothTotal(run) >= 6),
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
    stage1ConditionText: 'A/B 轨合计 ≥ 1',
    stage2ConditionText: '沿同轨继续',
    stage3ConditionText: 'A/B 任一轨 ≥ 2 或合计 ≥ 3',
    stage1Condition: (run, _) =>
        (_counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount')) >=
        1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'vaingloryACount') >= 2 ||
        _counter(run, 'vaingloryBCount') >= 2 ||
        (_counter(run, 'vaingloryACount') + _counter(run, 'vaingloryBCount')) >=
            3,
    counterKey: 'vaingloryACount',
    stageRewards: const {
      1: {'social': 2},
      2: {'social': 3},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'gluttony',
    displayNameZh: '暴食 IF',
    taskIds: const {'class', 'research', 'gcc', 'lab'},
    stage1ConditionText: '学长/学姐 Lv2、拿到旧 U 盘或追随模仿 ≥ 1 次',
    stage2ConditionText: '继续追随',
    stage3ConditionText: '追随/模仿计数 ≥ 2',
    stage1Condition: (run, _) =>
        _networkLevel(run, 'senior') >= 2 ||
        _owned(run, const {'senior_usb_drive', 'senior_usb'}) ||
        run.memories.contains('mem:senior_usb_drive') ||
        _counter(run, 'imitationCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        (_counter(run, 'imitationCount') + _counter(run, 'gluttonyCount')) >= 2,
    counterKey: 'imitationCount',
    stageRewards: const {
      1: {'academic': 1, 'tech': 1},
      2: {'academic': 2},
      3: {'academic': 4}
    },
  ),
  CampusIfRoute(
    id: 'wrath',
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
    stage1ConditionText: '糟心事 ≥ 2 或冲突中开团 ≥ 1',
    stage2ConditionText: '继续正面回击',
    stage3ConditionText: '硬刚开团 ≥ 2 且人际 ≤ 135（或硬刚 ≥ 3）',
    stage1Condition: (run, _) =>
        _counter(run, 'consecutiveNegativeEvents') >= 2 ||
        _counter(run, 'wrathCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'wrathCount') >= 2 &&
        (run.social <= _ifStat(run, full: 165, sprint: 95) ||
            _counter(run, 'wrathCount') >= 3),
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
    stage1ConditionText: '触发遗憾/微波炉回溯，或补救关系 ≥ 1 次',
    stage2ConditionText: '至少 1 个关系节点 Lv2+',
    stage3ConditionText: '1 个节点 Lv3+ 且挽回 ≥ 1 次，或 2 个 Lv2+ 且补救 ≥ 2 次',
    stage1Condition: (run, _) =>
        run.memories.any((m) => m.startsWith('regret:')) ||
        run.memories.contains('mem:microwave_rewind') ||
        _counter(run, 'envyCount') >= 1,
    stage2Condition: (run, _) => run.lv2ContactCount >= 1,
    stage3Condition: (run, _) =>
        (run.lv3ContactCount >= 1 &&
            run.memories.where((m) => m.startsWith('mem:rewound_')).isNotEmpty) ||
        (run.lv2ContactCount >= 2 && _counter(run, 'envyCount') >= 2),
    counterKey: 'envyCount',
    stageRewards: const {
      1: {'social': 2},
      2: {'energy': 3, 'social': 3},
      3: {'social': 6}
    },
  ),
  CampusIfRoute(
    id: 'advent',
    displayNameZh: '降临',
    taskIds: const {'research', 'class', 'lab', 'gcc'},
    stage1ConditionText: 'AI 协作 ≥ 1 次或专业达标',
    stage2ConditionText: '继续直面 AGI / RSI',
    stage3ConditionText: 'AI 协作 ≥ 2 次，或协作 ≥ 1 次且专业达标',
    stage1Condition: (run, _) =>
        _counter(run, 'adventCount') >= 1 ||
            run.tech >= _ifStat(run, full: 80, sprint: 60),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        _counter(run, 'adventCount') >= 2 ||
        (_counter(run, 'adventCount') >= 1 &&
            run.tech >= _ifStat(run, full: 115, sprint: 78)),
    counterKey: 'adventCount',
    stageRewards: const {
      1: {'tech': 2},
      2: {'tech': 4},
      3: {'tech': 7}
    },
  ),
  CampusIfRoute(
    id: 'galaxy_railway',
    displayNameZh: '银河铁道',
    taskIds: const {
      'rest',
      'meal',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
    },
    stage1ConditionText: '精力 ≤ 48 且触发深夜直播/开播/雨夜电台',
    stage2ConditionText: '继续等待那道光',
    stage3ConditionText: '推进 ≥ 2 次',
    stage1Condition: (run, _) =>
        run.energy <= 48 &&
        (run.memories.contains('mem:started_stream') ||
            run.memories.contains('mem:listened_stream') ||
            _counter(run, 'galaxyCount') >= 1),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => _counter(run, 'galaxyCount') >= 2,
    counterKey: 'galaxyCount',
    stageRewards: const {
      1: {'energy': 4},
      2: {'social': 2},
      3: {'energy': 10}
    },
  ),
  CampusIfRoute(
    id: 'esports',
    displayNameZh: '上号',
    taskIds: const {
      'rest',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
      'dormCoop'
    },
    stage1ConditionText: '游戏/试训事件 ≥ 1 次',
    stage2ConditionText: '队友引荐',
    stage3ConditionText: '游戏/赛事 ≥ 2 次且室友熟络 Lv1+ 或触发引荐',
    stage1Condition: (run, _) =>
        _counter(run, 'gameCount') >= 1 || _counter(run, 'esportsCount') >= 1,
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) =>
        (_counter(run, 'gameCount') + _counter(run, 'esportsCount')) >= 2 &&
        (run.memories.contains('mem:network_referral:roommate') ||
            _networkLevel(run, 'roommate') >= 1),
    counterKey: 'esportsCount',
    stageRewards: const {
      1: {'money': 60},
      2: {'money': 100},
      3: {'money': 200}
    },
  ),
  CampusIfRoute(
    id: 'wanderer',
    displayNameZh: '漫游',
    taskIds: const {
      'rest',
      'social',
      'peerMeal',
      'dateMeet',
      'noodlePickup',
      'travel'
    },
    stage1ConditionText: '出游 ≥ 2 次，或人际 ≥ 70 且出游 ≥ 1 次',
    stage2ConditionText: '继续出发',
    stage3ConditionText: '出游 ≥ 2 次',
    stage1Condition: (run, _) =>
        _counter(run, 'wandererCount') >= 2 ||
        (_counter(run, 'wandererCount') >= 1 &&
            run.social >= _ifStat(run, full: 65, sprint: 50)),
    stage2Condition: (_, __) => true,
    stage3Condition: (run, _) => _counter(run, 'wandererCount') >= 2,
    counterKey: 'wandererCount',
    stageRewards: const {
      1: {'social': 2},
      2: {'energy': 5},
      3: {'social': 5, 'energy': 8}
    },
  ),
]);

final campusIfRoutesById = Map<String, CampusIfRoute>.unmodifiable({
  for (final route in campusIfRoutes) route.id: route,
});
