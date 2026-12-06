import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_extra_events.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

/// 事件宇宙：与 campus_cast_spaces_test 同一构造口径。
List<CampusTask> _universe() => [
      for (final (_, task) in campusActivityIndex()) task,
      for (final event in campusExtraEvents)
        CampusTask(
            event.id, (event.titleEn, event.titleZh), ('', ''), 'life', 1, 0,
            sceneSource: event.sceneSource),
    ];

/// 显式决定落在庭院的 id（不是静默兜底）。relationCustom 是第一批定下来的
/// 户外邀约；裸 dateMeet / peerChat 是无 source 的校园随口碰面，显式落庭院。
bool _courtyardWhitelisted(CampusTask task) {
  if (task.id.startsWith('relationCustom:')) return true;
  if (task.id == 'dateMeet' && task.sceneSource == null) return true;
  if (task.id == 'peerChat' && task.sceneSource == null) return true;
  return false;
}

/// 动作刻意为空的 id：dating 走 event_scene 特殊约会渲染器，不设站立动作。
bool _nullActionWhitelisted(CampusTask task) {
  if (task.id == 'relationship:zhou:dating') return true;
  return false;
}

void main() {
  test('no real event silently falls back to the final courtyard default', () {
    final offenders = <String>[];
    for (final task in _universe()) {
      final setting = eventSetting(task);
      if (setting == CampusSetting.courtyard && !_courtyardWhitelisted(task)) {
        offenders.add('${task.id} (source: ${task.sceneSource ?? '-'})');
      }
    }
    expect(offenders, isEmpty, reason: '未显式映射却落到最终 courtyard 默认');
  });

  test('every resolved event carries a non-null scene action', () {
    final offenders = <String>[];
    for (final task in _universe()) {
      final setting = eventSetting(task);
      final act = eventAct(task);
      final code =
          campusSceneActivityCode(task.id, setting, act, task.sceneSource);
      if (code == null && !_nullActionWhitelisted(task)) {
        offenders.add('${task.id} (source: ${task.sceneSource ?? '-'})');
      }
    }
    expect(offenders, isEmpty, reason: '真实事件解析出 null 动作');
  });

  test('generated family variants resolve to their enumerated destinations',
      () {
    CampusTask outing(int i) =>
        CampusTask('outing:1:friendship:$i', ('', ''), ('', ''), 'life', 1, 0);
    final outingExpect = <(CampusSetting, String)>[
      (CampusSetting.cafe, 'drink'),
      (CampusSetting.dining, 'eat'),
      (CampusSetting.bayBikePath, 'ride'),
      (CampusSetting.foodCart, 'eat'),
      (CampusSetting.theatre, 'audience'),
      (CampusSetting.gallery, 'viewPhoto'),
    ];
    for (final (i, pair) in outingExpect.indexed) {
      final t = outing(i);
      expect(eventSetting(t), pair.$1);
      expect(campusSceneActivityCode(t.id, pair.$1, eventAct(t), t.sceneSource),
          pair.$2);
    }

    CampusTask peerMeal(String place) =>
        CampusTask('peerMeal:1:zhou:$place', ('', ''), ('', ''), 'life', 1, 0);
    for (final (place, setting, action) in const [
      ('mammamia', CampusSetting.pizzeria, 'pizza'),
      ('goobne', CampusSetting.chicken, 'chicken'),
      ('stalls', CampusSetting.foodCart, 'eat'),
    ]) {
      final t = peerMeal(place);
      expect(eventSetting(t), setting);
      expect(campusSceneActivityCode(t.id, setting, eventAct(t), null), action);
    }

    CampusTask peerInvite(String place) =>
        CampusTask('peerInvite:1:zhou:$place', ('', ''), ('', ''), 'life', 1, 0,
            sceneSource: place);
    for (final (place, setting, action) in const [
      ('shanghai', CampusSetting.shanghai, 'travelPhoto'),
      ('hangzhou', CampusSetting.hangzhou, 'travelPhoto'),
      ('lake', CampusSetting.lake, 'tour'),
      ('theatre', CampusSetting.theatre, 'audience'),
      ('stalls', CampusSetting.foodCart, 'eat'),
    ]) {
      final t = peerInvite(place);
      expect(eventSetting(t), setting);
      expect(
          campusSceneActivityCode(t.id, setting, eventAct(t), place), action);
    }

    CampusTask dateMeet(String source) =>
        CampusTask('dateMeet', ('', ''), ('', ''), 'life', 1, 0,
            sceneSource: source);
    for (final (source, setting, action) in const [
      ('guestLecture', CampusSetting.tieredHall, 'peerReview'),
      ('teachBack', CampusSetting.seminarRoom, 'present'),
      ('fair', CampusSetting.posterHall, 'booth'),
      ('hackTeam', CampusSetting.hackathon, 'prototype'),
      ('social', CampusSetting.clubroom, 'gameTable'),
      ('cultureBooth', CampusSetting.market, 'packBooth'),
      ('studyBuddy', CampusSetting.teamStudy, 'compare'),
      ('majorMixer', CampusSetting.atrium, 'present'),
    ]) {
      final t = dateMeet(source);
      expect(eventSetting(t), setting);
      expect(
          campusSceneActivityCode(t.id, setting, eventAct(t), source), action);
    }

    CampusTask peerStudy(String tail, String metric) =>
        CampusTask('peerStudy:1:zhou:$tail', ('', ''), ('', ''), metric, 1, 0);
    final academic = peerStudy('academic', 'academic');
    expect(eventSetting(academic), CampusSetting.library);
    expect(
        campusSceneActivityCode(
            academic.id, CampusSetting.library, eventAct(academic), null),
        'peerReview');
    final research = peerStudy('research', 'research');
    expect(eventSetting(research), CampusSetting.lab);
    expect(
        campusSceneActivityCode(
            research.id, CampusSetting.lab, eventAct(research), null),
        'compare');
  });

  test('summer placeholders and relocated events resolve to explicit spaces',
      () {
    CampusTask summer(String id, String? source) =>
        CampusTask(id, ('', ''), ('', ''), 'life', 1, 0, sceneSource: source);

    // srs 落海报展板，NPC 走资深教授池（科研导师）；动作 listen。
    final srs = summer('srs', null);
    expect(eventSetting(srs), CampusSetting.posterHall);
    expect(
        campusSceneActivityCode(
            srs.id, CampusSetting.posterHall, eventAct(srs), null),
        'listen');

    // Intern works at a desk in the office rather than a remote-call inset.
    final intern = summer('intern', null);
    expect(eventSetting(intern), CampusSetting.corporateOffice);
    expect(
        campusSceneActivityCode(
            intern.id, CampusSetting.corporateOffice, eventAct(intern), null),
        'write');

    // registration:seats 落中庭排队；动作 meet。
    final seats = summer('registration:seats', null);
    expect(eventSetting(seats), CampusSetting.atrium);
    expect(
        campusSceneActivityCode(
            seats.id, CampusSetting.atrium, eventAct(seats), null),
        'meet');

    // personal 落宿舍松弛休息；动作 sleep。
    final personal = summer('personal', null);
    expect(eventSetting(personal), CampusSetting.dorm);
    expect(
        campusSceneActivityCode(
            personal.id, CampusSetting.dorm, eventAct(personal), null),
        'sleep');

    // NPC 身份：srs 走资深教授池；intern / personal / 抢课排队走同学池，
    // 不进教授池或 TA 池。
    final srsNpc = campusSceneNpc(null, srs);
    expect(srsNpc.faculty, isTrue, reason: 'srs 科研导师应在教授池');
    expect(srsNpc.ta, isFalse);
    for (final t in [intern, personal, seats]) {
      final npc = campusSceneNpc(null, t);
      expect(npc.faculty, isFalse, reason: '${t.id} 不应在教授池');
      expect(npc.ta, isFalse, reason: '${t.id} 不应在 TA 池');
    }

    // 上轮审计定案的三条改落既有场景，动作非 null 且不落庭院。
    final relocated = <(String, String?, CampusSetting, String)>[
      ('takeout_mystery', 'diceThesis', CampusSetting.deliveryLocker, 'pickup'),
      ('two_crushes_table', 'shareTable', CampusSetting.dining, 'eat'),
      ('canteenNight', 'shareTable', CampusSetting.dining, 'eat'),
    ];
    for (final (id, source, setting, action) in relocated) {
      final t = summer(id, source);
      expect(eventSetting(t), setting, reason: '$id 落点');
      expect(
          campusSceneActivityCode(t.id, setting, eventAct(t), source), action,
          reason: '$id 动作');
      expect(eventSetting(t), isNot(CampusSetting.courtyard));
    }
  });

  test('five leftover extra events resolve to explicit peer-pool spaces', () {
    CampusTask extra(String id, String? source) =>
        CampusTask(id, ('', ''), ('', ''), 'life', 1, 0, sceneSource: source);

    // id 显式映射压过误导 source；五条均走同学池（faculty=false、ta=false）。
    final cases = <(String, String?, CampusSetting, String)>[
      ('hrc_reimbursement', 'data', CampusSetting.cubicles, 'write'),
      (
        'esports_boosting',
        'diceThesis',
        CampusSetting.dormGaming,
        'arcadePlay'
      ),
      ('food_vlog_ad', 'speakerQuestion', CampusSetting.dining, 'record'),
      ('anonymous_treehole', 'speakerQuestion', CampusSetting.dorm, 'phone'),
      ('local_model_todo', 'data', CampusSetting.digitalHub, 'compute'),
    ];
    for (final (id, source, setting, action) in cases) {
      final t = extra(id, source);
      expect(eventSetting(t), setting, reason: '$id 落点');
      expect(
          campusSceneActivityCode(t.id, setting, eventAct(t), source), action,
          reason: '$id 动作');
      expect(eventSetting(t), isNot(CampusSetting.courtyard));
      final npc = campusSceneNpc(null, t);
      expect(npc.faculty, isFalse, reason: '$id 不应在教授池');
      expect(npc.ta, isFalse, reason: '$id 不应在 TA 池');
    }
  });
}
