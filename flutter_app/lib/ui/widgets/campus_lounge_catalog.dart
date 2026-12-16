import 'dart:convert';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import 'campus_event_scene.dart' show campusSceneOwnsBackdrop;
import 'campus_scene_registry.dart';
import 'campus_sprite_expression.dart';
import 'scene/campus_scene_spec.dart';
import 'scene_registry/approved_and_core.dart' show approvedAndCore;

class CampusLoungePreset {
  const CampusLoungePreset({
    required this.id,
    required this.setting,
    required this.titleEn,
    required this.titleZh,
    required this.categoryKey,
    required this.categoryEn,
    required this.categoryZh,
  });

  final String id;
  final CampusSetting setting;
  final String titleEn;
  final String titleZh;
  final String categoryKey;
  final String categoryEn;
  final String categoryZh;
}

enum CampusChibiFx {
  none,
  smile,
  exclaim,
  question,
  ellipsis,
  music,
  sleep,
  glint,
  bubbles,
  steam,
  motion,
  leaves,
}

class CampusLoungeFxOption {
  const CampusLoungeFxOption({
    required this.id,
    required this.labelEn,
    required this.labelZh,
    required this.chibiFx,
  });

  final String id;
  final String labelEn;
  final String labelZh;
  final CampusChibiFx chibiFx;
}

final _loungeSettingsByName = CampusSetting.values.asNameMap();

CampusSetting loungeSettingForSceneId(String? sceneId) =>
    _loungeSettingsByName[sceneId] ?? CampusSetting.library;

String normalizeCampusLoungeSceneId(String? sceneId) =>
    loungeSettingForSceneId(sceneId).name;

bool campusLoungeHasAmbientActors(String? activityOverride) =>
    !_loungeActivityByName.containsKey(activityOverride);

/// Known classmates, friends, and professors from the current run,
/// sorted by familiarity & relationship priority.
List<CampusPerson> buildCampusLoungeRoster(CampusRun run) {
  final registry = CampusPersonRegistry(run);
  final byId = <String, CampusPerson>{};

  void addContactById(String rawId) {
    final person = registry.byId(rawId);
    if (person != null) {
      byId.putIfAbsent(person.id, () => person);
    }
  }

  for (final rawId in run.socialNetwork.keys) {
    addContactById(rawId);
  }
  for (final prof in registry.allProfessors()) {
    byId.putIfAbsent(prof.id, () => prof);
  }
  for (final key in run.researchMentorKeys) {
    if (key.trim().isNotEmpty) {
      addContactById(
        key.startsWith('professor:') ? key : 'professor:${key.trim()}',
      );
    }
  }
  final customProfIds = <String>{
    ...run.contactNames.keys,
    ...run.contactRoles.keys,
    ...run.contactLooks.keys,
    ...run.contactGenders.keys,
    ...run.contactSprites.keys,
    ...run.studentHistory.keys,
  };
  for (final id in customProfIds) {
    if (id.startsWith('professor:')) {
      addContactById(id);
    }
  }

  final met = run.metProfessors();
  final list = byId.values.where((person) =>
      !person.isProfessor || met.containsKey(person.id.substring('professor:'.length))).toList();
  list.sort((a, b) {
    final byPoints = b.familiarityPoints.compareTo(a.familiarityPoints);
    if (byPoints != 0) return byPoints;
    final byLevel = b.familiarityLevel.compareTo(a.familiarityLevel);
    if (byLevel != 0) return byLevel;
    final aBonus = (a.isDating ? 3 : 0) +
        (a.isCrush ? 2 : 0) +
        (a.isResearchMentor ? 2 : 0);
    final bBonus = (b.isDating ? 3 : 0) +
        (b.isCrush ? 2 : 0) +
        (b.isResearchMentor ? 2 : 0);
    if (aBonus != bBonus) return bBonus.compareTo(aBonus);
    return a.id.compareTo(b.id);
  });
  return list;
}

String _humanizeEnumName(String raw) {
  final buf = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    final ch = raw[i];
    final isUpper = ch.toUpperCase() == ch && ch.toLowerCase() != ch;
    if (i > 0 && isUpper) {
      buf.write(' ');
    }
    buf.write(i == 0 ? ch.toUpperCase() : ch);
  }
  return buf.toString();
}

const _settingLabelsZh = <CampusSetting, String>{
  CampusSetting.nyuQiantan: '前滩校园',
  CampusSetting.xjtluCentral: '西浦中心楼',
  CampusSetting.wuhanCherryLane: '武汉樱花大道',
  CampusSetting.track: '操场跑道',
  CampusSetting.shanghai: '上海街头',
  CampusSetting.hangzhou: '杭州湖畔',
  CampusSetting.courtyard: '校园中庭',
  CampusSetting.library: '图书馆',
  CampusSetting.theatre: '剧场',
  CampusSetting.gallery: '美术馆',
  CampusSetting.pizzeria: '披萨店',
  CampusSetting.chicken: '炸鸡店',
  CampusSetting.market: '校园集市',
  CampusSetting.foodCart: '餐车广场',
  CampusSetting.lake: '大渔湾湖畔',
  CampusSetting.garden: '校园花园',
  CampusSetting.lab: '科研实验室',
  CampusSetting.hackathon: '黑客松场地',
  CampusSetting.lecture: '阶梯教室',
  CampusSetting.cafe: '咖啡角',
  CampusSetting.laundry: '洗衣房',
  CampusSetting.arcade: '电玩厅',
  CampusSetting.lanterns: '灯笼夜街',
  CampusSetting.haunted: '鬼屋探险',
  CampusSetting.dining: '食堂餐厅',
  CampusSetting.trayReturn: '餐盘回收口',
  CampusSetting.dorm: '学生宿舍',
  CampusSetting.pool: '游泳馆',
  CampusSetting.clubroom: '社团活动室',
  CampusSetting.pianoRoom: '二楼琴房',
  CampusSetting.kitchen: '公共厨房',
  CampusSetting.workshop: '手工工坊',
  CampusSetting.tieredHall: '报告厅',
  CampusSetting.seminarRoom: '研讨室',
  CampusSetting.facultyOffice: '教授办公室',
  CampusSetting.cubicles: '工位隔间',
  CampusSetting.atrium: '教学楼中庭',
  CampusSetting.readingWindows: '图书馆窗边',
  CampusSetting.teamStudy: '小组讨论室',
  CampusSetting.digitalHub: '数字媒体中心',
  CampusSetting.printCorner: '打印角',
  CampusSetting.mediaBooth: '媒体展位',
  CampusSetting.coveredWalk: '风雨连廊',
  CampusSetting.catLane: '校园猫巷',
  CampusSetting.treeAvenue: '林荫大道',
  CampusSetting.roofGarden: '屋顶花园',
  CampusSetting.posterHall: '海报展厅',
  CampusSetting.innovationStudio: '创新工作室',
  CampusSetting.backstage: '舞台后台',
  CampusSetting.sportsLawn: '运动草坪',
  CampusSetting.campusGate: '校门口',
  CampusSetting.readingSteps: '阶梯阅读区',
  CampusSetting.teaRoom: '茶室',
  CampusSetting.computerClass: '机房教室',
  CampusSetting.hybridForum: '混合论坛厅',
  CampusSetting.mediaClass: '多媒体教室',
  CampusSetting.screeningRoom: '放映室',
  CampusSetting.teachingLab: '教学实验室',
  CampusSetting.biologyLab: '生物实验室',
  CampusSetting.physicsLab: '物理实验室',
  CampusSetting.materialsLab: '材料实验室',
  CampusSetting.fieldwork: '户外调研地',
  CampusSetting.badmintonHall: '羽毛球馆',
  CampusSetting.dormGaming: '宿舍开黑',
  CampusSetting.groupGaming: '桌游联机室',
  CampusSetting.dormLounge: '宿舍休息区',
  CampusSetting.stadiumStand: '体育场看台',
  CampusSetting.deliveryLocker: '快递柜',
  CampusSetting.parcelDesk: '驿站取件台',
  CampusSetting.tieredCinema: '阶梯影厅',
  CampusSetting.quietCarrels: '静音自习位',
  CampusSetting.avLounge: '影音休息室',
  CampusSetting.facultyMapOffice: '导师地图办公室',
  CampusSetting.bayBistro: '大渔湾小馆',
  CampusSetting.bayBalcony: '大渔湾阳台',
  CampusSetting.bayRoundRoom: '大渔湾圆厅',
  CampusSetting.bayBikePath: '大渔湾骑行道',
  CampusSetting.projectionStudio: '投影工作室',
  CampusSetting.convenienceStore: '便利店',
  CampusSetting.academicFront: '教学楼正门',
  CampusSetting.academicWaterCourt: '水景庭院',
  CampusSetting.corporateOffice: '企业办公室',
  CampusSetting.overpassSunset: '天桥日落',
  CampusSetting.railStation: '高铁站',
  CampusSetting.airportTerminal: '机场航站楼',
  CampusSetting.redLightCrossing: '红绿灯路口',
  CampusSetting.rainyDorm: '雨夜宿舍',
};

const _activityLabelsZh = <CampusSceneActivity, String>{
  CampusSceneActivity.doorRain: '门口避雨',
  CampusSceneActivity.microwave: '微波炉热饭',
  CampusSceneActivity.serveOden: '盛关东煮',
  CampusSceneActivity.wakeRush: '早八赶课',
  CampusSceneActivity.write: '写笔记/论文',
  CampusSceneActivity.peerReview: '同行评审',
  CampusSceneActivity.compute: '跑计算实验',
  CampusSceneActivity.compare: '对照分析',
  CampusSceneActivity.debug: '修 Bug',
  CampusSceneActivity.present: '上台展示',
  CampusSceneActivity.listen: '认真听讲',
  CampusSceneActivity.ask: '举手提问',
  CampusSceneActivity.poster: '海报讲解',
  CampusSceneActivity.submit: '提交投稿',
  CampusSceneActivity.revision: '论文返修',
  CampusSceneActivity.accept: '接收庆祝',
  CampusSceneActivity.mentor: '导师指导',
  CampusSceneActivity.contest: '算法竞赛',
  CampusSceneActivity.model: '数学建模',
  CampusSceneActivity.interview: '面试交流',
  CampusSceneActivity.meet: '会面讨论',
  CampusSceneActivity.prototype: '做原型',
  CampusSceneActivity.audience: '台下观演',
  CampusSceneActivity.backstage: '后台候场',
  CampusSceneActivity.soundcheck: '试音调试',
  CampusSceneActivity.perform: '舞台演出',
  CampusSceneActivity.hangPhoto: '布展挂画',
  CampusSceneActivity.viewPhoto: '看展赏析',
  CampusSceneActivity.portrait: '拍人像',
  CampusSceneActivity.booth: '摆摊值班',
  CampusSceneActivity.packBooth: '收摊整理',
  CampusSceneActivity.career: '招聘交流',
  CampusSceneActivity.gameTable: '桌游局',
  CampusSceneActivity.arcadePlay: '打街机',
  CampusSceneActivity.pizza: '吃披萨',
  CampusSceneActivity.chicken: '吃炸鸡',
  CampusSceneActivity.eat: '用餐聊天',
  CampusSceneActivity.drink: '喝咖啡/奶茶',
  CampusSceneActivity.cart: '逛餐车',
  CampusSceneActivity.prep: '备菜下厨',
  CampusSceneActivity.dumpling: '包饺子',
  CampusSceneActivity.zongzi: '包粽子',
  CampusSceneActivity.mooncake: '分月饼',
  CampusSceneActivity.pumpkin: '刻南瓜',
  CampusSceneActivity.couplet: '写春联',
  CampusSceneActivity.card: '写贺卡',
  CampusSceneActivity.sleep: '打盹休息',
  CampusSceneActivity.remote: '遥控器闲聊',
  CampusSceneActivity.pickup: '取快递',
  CampusSceneActivity.roommateParcels: '拆宿舍快递',
  CampusSceneActivity.roommatePacking: '宿舍收拾',
  CampusSceneActivity.watchSunset: '看日落',
  CampusSceneActivity.boardTrain: '赶高铁',
  CampusSceneActivity.leaveCrossing: '过马路',
  CampusSceneActivity.listenToRain: '听雨发呆',
  CampusSceneActivity.phone: '看手机消息',
  CampusSceneActivity.wash: '洗衣服',
  CampusSceneActivity.dry: '烘干衣物',
  CampusSceneActivity.payment: '扫码付款',
  CampusSceneActivity.water: '浇花喝水',
  CampusSceneActivity.record: '录音记录',
  CampusSceneActivity.volunteerRun: '志愿长跑',
  CampusSceneActivity.picnic: '草坪野餐',
  CampusSceneActivity.tour: '校园导览',
  CampusSceneActivity.sportsWatch: '看比赛',
  CampusSceneActivity.travelPhoto: '旅行拍照',
  CampusSceneActivity.catMeet: '撸猫互动',
  CampusSceneActivity.find: '寻找物品',
  CampusSceneActivity.countdown: '跨年倒数',
  CampusSceneActivity.ride: '骑行兜风',
  CampusSceneActivity.swim: '游泳训练',
  CampusSceneActivity.part: '告别送别',
  CampusSceneActivity.piano: '弹钢琴',
  CampusSceneActivity.jog: '跑步',
  CampusSceneActivity.riddle: '猜灯谜',
  CampusSceneActivity.watchScare: '吓一跳',
};

String loungeSettingLabel(CampusSetting setting, {required bool isZh}) =>
    isZh ? (_settingLabelsZh[setting] ?? _humanizeEnumName(setting.name)) : _humanizeEnumName(setting.name);

String loungeActivityLabel(CampusSceneActivity activity, {required bool isZh}) =>
    isZh ? (_activityLabelsZh[activity] ?? _humanizeEnumName(activity.name)) : _humanizeEnumName(activity.name);

String loungeExpressionLabel(CampusSpriteExpression exp, {required bool isZh}) {
  if (!isZh) return _humanizeEnumName(exp.name);
  return switch (exp) {
    CampusSpriteExpression.calm => '平静',
    CampusSpriteExpression.smile => '微笑',
    CampusSpriteExpression.grin => '大笑',
    CampusSpriteExpression.smirk => '得意笑',
    CampusSpriteExpression.bright => '闪亮开心',
    CampusSpriteExpression.squeeze => '眯眼笑',
    CampusSpriteExpression.surprise => '惊讶',
    CampusSpriteExpression.stern => '严肃',
    CampusSpriteExpression.tired => '疲惫',
    CampusSpriteExpression.sad => '难过',
    CampusSpriteExpression.blink => '眨眼',
    CampusSpriteExpression.talk => '说话',
  };
}

CampusExpression campusExpressionFromSprite(CampusSpriteExpression exp) =>
    switch (exp) {
      CampusSpriteExpression.calm || CampusSpriteExpression.blink => CampusExpression.neutral,
      CampusSpriteExpression.smile => CampusExpression.smile,
      CampusSpriteExpression.grin => CampusExpression.happyLaugh,
      CampusSpriteExpression.smirk => CampusExpression.challengingSmile,
      CampusSpriteExpression.bright => CampusExpression.triumphant,
      CampusSpriteExpression.squeeze => CampusExpression.embarrassedSmileClosed,
      CampusSpriteExpression.surprise => CampusExpression.surprised,
      CampusSpriteExpression.stern => CampusExpression.angry,
      CampusSpriteExpression.tired => CampusExpression.tired,
      CampusSpriteExpression.sad => CampusExpression.sad,
      CampusSpriteExpression.talk => CampusExpression.talk,
    };

const campusLoungeFxOptions = <CampusLoungeFxOption>[
  CampusLoungeFxOption(
    id: 'none',
    labelEn: 'No FX',
    labelZh: '无特效',
    chibiFx: CampusChibiFx.none,
  ),
  CampusLoungeFxOption(
    id: 'chibi:smile',
    labelEn: 'Warm Star',
    labelZh: '暖星闪光',
    chibiFx: CampusChibiFx.smile,
  ),
  CampusLoungeFxOption(
    id: 'chibi:exclaim',
    labelEn: 'Exclaim',
    labelZh: '惊叹气泡',
    chibiFx: CampusChibiFx.exclaim,
  ),
  CampusLoungeFxOption(
    id: 'chibi:question',
    labelEn: 'Question',
    labelZh: '问号气泡',
    chibiFx: CampusChibiFx.question,
  ),
  CampusLoungeFxOption(
    id: 'chibi:ellipsis',
    labelEn: 'Chatting',
    labelZh: '聊天气泡',
    chibiFx: CampusChibiFx.ellipsis,
  ),
  CampusLoungeFxOption(
    id: 'chibi:music',
    labelEn: 'Music Notes',
    labelZh: '跳动音符',
    chibiFx: CampusChibiFx.music,
  ),
  CampusLoungeFxOption(
    id: 'chibi:sleep',
    labelEn: 'Sleepy Zzz',
    labelZh: '瞌睡 Zzz',
    chibiFx: CampusChibiFx.sleep,
  ),
  CampusLoungeFxOption(
    id: 'chibi:glint',
    labelEn: 'Sparkle',
    labelZh: '灵感星芒',
    chibiFx: CampusChibiFx.glint,
  ),
  CampusLoungeFxOption(
    id: 'chibi:bubbles',
    labelEn: 'Bubbles',
    labelZh: '轻盈泡泡',
    chibiFx: CampusChibiFx.bubbles,
  ),
  CampusLoungeFxOption(
    id: 'chibi:steam',
    labelEn: 'Warm Steam',
    labelZh: '热气袅袅',
    chibiFx: CampusChibiFx.steam,
  ),
  CampusLoungeFxOption(
    id: 'chibi:motion',
    labelEn: 'Speed Lines',
    labelZh: '疾风动感',
    chibiFx: CampusChibiFx.motion,
  ),
  CampusLoungeFxOption(
    id: 'chibi:leaves',
    labelEn: 'Breeze Leaves',
    labelZh: '微风落叶',
    chibiFx: CampusChibiFx.leaves,
  ),
];

CampusLoungeFxOption? findCampusLoungeFx(String? fxId) {
  if (fxId == null || fxId.isEmpty || fxId == 'none') return null;
  for (final opt in campusLoungeFxOptions) {
    if (opt.id == fxId) return opt;
  }
  return null;
}

(String key, String en, String zh) _loungeCategoryForSetting(
  CampusSetting setting,
) =>
    switch (setting) {
      CampusSetting.dorm ||
      CampusSetting.dormGaming ||
      CampusSetting.dormLounge ||
      CampusSetting.rainyDorm ||
      CampusSetting.laundry ||
      CampusSetting.kitchen ||
      CampusSetting.deliveryLocker ||
      CampusSetting.parcelDesk =>
        ('dorm', 'Dorm', '宿舍'),
      CampusSetting.library ||
      CampusSetting.readingWindows ||
      CampusSetting.readingSteps ||
      CampusSetting.quietCarrels ||
      CampusSetting.teamStudy ||
      CampusSetting.lecture ||
      CampusSetting.tieredHall ||
      CampusSetting.seminarRoom ||
      CampusSetting.facultyOffice ||
      CampusSetting.facultyMapOffice ||
      CampusSetting.cubicles ||
      CampusSetting.atrium ||
      CampusSetting.digitalHub ||
      CampusSetting.printCorner ||
      CampusSetting.lab ||
      CampusSetting.hackathon ||
      CampusSetting.computerClass ||
      CampusSetting.hybridForum ||
      CampusSetting.mediaClass ||
      CampusSetting.teachingLab ||
      CampusSetting.biologyLab ||
      CampusSetting.physicsLab ||
      CampusSetting.materialsLab ||
      CampusSetting.posterHall ||
      CampusSetting.innovationStudio ||
      CampusSetting.academicFront ||
      CampusSetting.academicWaterCourt =>
        ('academic', 'Academic', '学业科研'),
      CampusSetting.cafe ||
      CampusSetting.teaRoom ||
      CampusSetting.clubroom ||
      CampusSetting.pianoRoom ||
      CampusSetting.groupGaming ||
      CampusSetting.avLounge ||
      CampusSetting.theatre ||
      CampusSetting.gallery ||
      CampusSetting.backstage ||
      CampusSetting.tieredCinema ||
      CampusSetting.screeningRoom ||
      CampusSetting.mediaBooth ||
      CampusSetting.projectionStudio ||
      CampusSetting.workshop ||
      CampusSetting.arcade ||
      CampusSetting.lanterns ||
      CampusSetting.haunted ||
      CampusSetting.market ||
      CampusSetting.foodCart ||
      CampusSetting.pizzeria ||
      CampusSetting.chicken ||
      CampusSetting.dining ||
      CampusSetting.trayReturn ||
      CampusSetting.convenienceStore ||
      CampusSetting.bayBistro ||
      CampusSetting.bayBalcony ||
      CampusSetting.bayRoundRoom =>
        ('social', 'Venues', '场馆食宿'),
      CampusSetting.courtyard ||
      CampusSetting.coveredWalk ||
      CampusSetting.catLane ||
      CampusSetting.treeAvenue ||
      CampusSetting.roofGarden ||
      CampusSetting.garden ||
      CampusSetting.lake ||
      CampusSetting.sportsLawn ||
      CampusSetting.track ||
      CampusSetting.pool ||
      CampusSetting.badmintonHall ||
      CampusSetting.stadiumStand ||
      CampusSetting.campusGate ||
      CampusSetting.bayBikePath ||
      CampusSetting.fieldwork =>
        ('campus', 'Campus', '校园户外'),
      CampusSetting.nyuQiantan ||
      CampusSetting.xjtluCentral ||
      CampusSetting.wuhanCherryLane ||
      CampusSetting.shanghai ||
      CampusSetting.hangzhou ||
      CampusSetting.corporateOffice ||
      CampusSetting.overpassSunset ||
      CampusSetting.railStation ||
      CampusSetting.airportTerminal ||
      CampusSetting.redLightCrossing =>
        ('city', 'Travel', '城际出行'),
    };

List<CampusLoungePreset> buildCampusLoungePresets() {
  const priority = <CampusSetting>[
    CampusSetting.library,
    CampusSetting.dorm,
    CampusSetting.readingWindows,
    CampusSetting.cafe,
    CampusSetting.catLane,
    CampusSetting.roofGarden,
    CampusSetting.lake,
  ];
  final orderedSettings = <CampusSetting>[
    ...priority,
    for (final s in CampusSetting.values)
      if (!priority.contains(s)) s,
  ];
  return [
    for (final setting in orderedSettings)
      () {
        final (catKey, catEn, catZh) = _loungeCategoryForSetting(setting);
        return CampusLoungePreset(
          id: setting.name,
          setting: setting,
          titleEn: loungeSettingLabel(setting, isZh: false),
          titleZh: loungeSettingLabel(setting, isZh: true),
          categoryKey: catKey,
          categoryEn: catEn,
          categoryZh: catZh,
        );
      }(),
  ];
}

typedef CampusLoungeScenePlan = ({
  String visualKey,
  CampusSceneSpec performance,
  CampusSceneSpec backdrop,
  bool composeBackdrop,
});

typedef _ActivityPerformance = ({String id, CampusSceneSpec spec});

final _loungeBackdropSpecs = _indexLoungeBackdropSpecs();

Map<CampusSetting, CampusSceneSpec> _indexLoungeBackdropSpecs() {
  final specs = <CampusSetting, CampusSceneSpec>{};
  for (final spec in campusSceneRegistry.values) {
    specs.putIfAbsent(
      spec.setting,
      () => CampusSceneSpec(
        spec.setting,
        spec.activity,
        spec.act,
        isSolo: true,
        ambientLoop: spec.ambientLoop,
        lighting: spec.lighting,
        playback: spec.playback,
      ),
    );
  }
  return Map.unmodifiable(specs);
}

final _loungeActivityPerformances = _indexLoungeActivityPerformances();
final _loungeActivityByName = {
  for (final activity in _loungeActivityPerformances.keys)
    activity.name: activity,
};

Iterable<CampusSceneActivity> get campusLoungeActivities =>
    CampusSceneActivity.values.where(_loungeActivityPerformances.containsKey);

String? normalizeCampusLoungeActivityId(String? activityId) =>
    activityId == null ? null : _loungeActivityByName[activityId]?.name;

Map<CampusSceneActivity, _ActivityPerformance> _indexLoungeActivityPerformances() {
  final entries = [...approvedAndCore.entries, ...campusSceneBindingsById.entries];
  final performances = <CampusSceneActivity, _ActivityPerformance>{
    // Career has a shared action painter but no standalone story binding.
    CampusSceneActivity.career: (
      id: 'lounge:career',
      spec: const CampusSceneSpec(
        CampusSetting.posterHall,
        CampusSceneActivity.career,
        EventAct.chat,
        isSolo: false,
        ambientLoop: CampusAmbientLoop.breathing,
        playback: CampusScenePlayback.pingPong,
        drawer: CampusSceneDrawer.shared,
      ),
    ),
  };
  for (final entry in entries) {
    final spec = entry.value;
    if (campusSceneOwnsBackdrop(entry.key, spec)) continue;
    performances.putIfAbsent(spec.activity, () => (id: entry.key, spec: spec));
  }
  for (final entry in entries) {
    final spec = entry.value;
    performances.putIfAbsent(spec.activity, () => (id: entry.key, spec: spec));
  }
  return Map.unmodifiable(performances);
}

CampusLoungeScenePlan resolveCampusLoungeScenePlan({
  required String? sceneId,
  required String? activityOverride,
  required bool hasPartner,
}) {
  final selectedSetting = loungeSettingForSceneId(sceneId);
  final backdrop = _loungeBackdropSpecs[selectedSetting] ??
      CampusSceneSpec(
        selectedSetting,
        CampusSceneActivity.write,
        EventAct.chat,
        isSolo: true,
        ambientLoop: CampusAmbientLoop.breathing,
        playback: CampusScenePlayback.pingPong,
      );
  final activity = _loungeActivityByName[activityOverride];
  if (activity == null) {
    return (
      visualKey: 'lounge:${selectedSetting.name}',
      performance: CampusSceneSpec(
        selectedSetting,
        backdrop.activity,
        backdrop.act,
        isSolo: !hasPartner,
        ambientLoop: backdrop.ambientLoop,
        lighting: backdrop.lighting,
        playback: backdrop.playback,
      ),
      backdrop: backdrop,
      composeBackdrop: false,
    );
  }

  final selected = _loungeActivityPerformances[activity]!;
  final motion = selected.spec;
  final usePortableDrawer = campusSceneOwnsBackdrop(selected.id, motion);
  final performance = CampusSceneSpec(
    motion.setting,
    motion.activity,
    motion.act,
    isSolo: !hasPartner,
    ambientLoop: motion.ambientLoop,
    lighting: motion.lighting,
    speaker: motion.speaker,
    interaction: motion.interaction,
    cueMode: motion.cueMode,
    posterStyle: motion.posterStyle,
    photographyWorkshop: motion.photographyWorkshop,
    galleryArtwork: motion.galleryArtwork,
    dormLightsOut: motion.dormLightsOut,
    convenienceStoreExterior: motion.convenienceStoreExterior,
    playback: motion.playback,
    matchingUniformShirt: motion.matchingUniformShirt,
    drawer: usePortableDrawer ? CampusSceneDrawer.shared : motion.drawer,
    travelLoop: motion.travelLoop,
    loopsOnChoice: motion.loopsOnChoice,
    motionMilliseconds: motion.motionMilliseconds,
  );
  return (
    visualKey: selected.id,
    performance: performance,
    backdrop: backdrop,
    composeBackdrop: true,
  );
}

Map<String, String> decodeCampusLoungeActorMap(String? raw) {
  final trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return {};
  if (trimmed.startsWith('{')) {
    try {
      final decoded = jsonDecode(trimmed) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          if (entry.value case final String value
              when entry.key.isNotEmpty && value.isNotEmpty)
            entry.key: value,
      };
    } on FormatException {
      return {};
    }
  }
  return {'all': trimmed};
}

final _loungeExpressionNames = CampusSpriteExpression.values.asNameMap();
final _loungeFxIds = {for (final fx in campusLoungeFxOptions) fx.id};

String? normalizeCampusLoungeExpressionOverride(String? raw) =>
    _normalizeActorOverride(raw, _loungeExpressionNames.containsKey);

String? normalizeCampusLoungeFxOverride(String? raw) =>
    _normalizeActorOverride(raw, _loungeFxIds.contains);

String? _normalizeActorOverride(String? raw, bool Function(String) isValid) =>
    encodeCampusLoungeActorMap({
      for (final entry in decodeCampusLoungeActorMap(raw).entries)
        if (isValid(entry.value)) entry.key: entry.value,
    });

String? encodeCampusLoungeActorMap(Map<String, String> map) {
  final cleaned = <String, String>{};
  for (final entry in map.entries) {
    if (entry.key.isNotEmpty && entry.value.isNotEmpty) {
      cleaned[entry.key] = entry.value;
    }
  }
  if (cleaned.isEmpty) return null;
  if (cleaned.length == 1 && cleaned.containsKey('all')) {
    return cleaned['all'];
  }
  return jsonEncode(cleaned);
}

String? resolveCampusLoungeActorValue(String? raw, String actorId) {
  final map = decodeCampusLoungeActorMap(raw);
  final specific = map[actorId];
  if (specific != null && specific.isNotEmpty) return specific;
  final global = map['all'];
  if (global != null && global.isNotEmpty) return global;
  return null;
}

List<double> campusLoungeSettingHotspots(CampusSetting setting) => switch (setting) {
      CampusSetting.library ||
      CampusSetting.readingWindows ||
      CampusSetting.readingSteps ||
      CampusSetting.quietCarrels ||
      CampusSetting.teamStudy ||
      CampusSetting.seminarRoom ||
      CampusSetting.lecture ||
      CampusSetting.tieredHall ||
      CampusSetting.computerClass ||
      CampusSetting.lab ||
      CampusSetting.teachingLab ||
      CampusSetting.biologyLab ||
      CampusSetting.physicsLab ||
      CampusSetting.materialsLab =>
        const [0.20, 0.48, 0.78],
      CampusSetting.dorm ||
      CampusSetting.rainyDorm ||
      CampusSetting.dormLounge ||
      CampusSetting.dormGaming ||
      CampusSetting.kitchen ||
      CampusSetting.laundry ||
      CampusSetting.clubroom ||
      CampusSetting.pianoRoom =>
        const [0.22, 0.56, 0.80],
      CampusSetting.lake ||
      CampusSetting.garden ||
      CampusSetting.courtyard ||
      CampusSetting.treeAvenue ||
      CampusSetting.roofGarden ||
      CampusSetting.catLane ||
      CampusSetting.bayBikePath ||
      CampusSetting.sportsLawn ||
      CampusSetting.track =>
        const [0.18, 0.50, 0.82],
      _ => const [0.24, 0.52, 0.78],
    };

