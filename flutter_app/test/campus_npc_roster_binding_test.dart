import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';

void main() {
  test('every run seed assigns 11 unique Chinese (小+姓) & International classmates', () {
    for (var seed = 1; seed <= 50; seed++) {
      final run = CampusRun.fresh(seed);
      final enNames = <String>{};
      final zhNames = <String>{};
      var intlCount = 0;
      var zhCount = 0;

      for (final slot in CampusClassmateRoster.canonicalSlots) {
        final identity = run.classmateIdentity(slot);
        final name = run.classmateName(slot);
        expect(name.$1, identity.en);
        expect(name.$2, identity.zh);
        expect(enNames.add(name.$1), isTrue,
            reason: 'duplicate EN name ${name.$1} on seed $seed');
        expect(zhNames.add(name.$2), isTrue,
            reason: 'duplicate ZH name ${name.$2} on seed $seed');
        if (identity.heritage.isInternational) {
          intlCount++;
          expect(
            campusContactDisplayName((name.$1, name.$1), true),
            name.$1,
          );
          expect(
            campusContactDisplayName((name.$2, name.$2), false),
            name.$1,
          );
        } else {
          zhCount++;
          expect(name.$2.startsWith('小'), isTrue);
          expect(name.$1.startsWith('Xiao '), isTrue);
        }
      }
      expect(intlCount, inInclusiveRange(4, 5), reason: 'seed $seed');
      expect(zhCount, inInclusiveRange(6, 7), reason: 'seed $seed');
    }
  });

  test('international faculty names use original spelling in Chinese UI', () {
    expect(
      campusContactDisplayName(('Amelia Patel', '阿米莉亚·帕特尔'), true),
      'Amelia Patel',
    );
    expect(
      campusContactDisplayName(('阿米莉亚·帕特尔', '阿米莉亚·帕特尔'), true),
      'Amelia Patel',
    );
    expect(campusContactDisplayName(('Zhou Yi’an', '周以安'), true), '周以安');
  });

  test('NPC gender, portrait, and international heritage palette stay strictly synced', () {
    for (var seed = 1; seed <= 25; seed++) {
      final run = CampusRun.fresh(seed);
      for (final slot in CampusClassmateRoster.canonicalSlots) {
        final styleKey = slot == 'crush'
            ? 'contact-crush'
            : campusRecurringContacts.containsKey(slot)
                ? 'contact-$slot'
                : 'peer:$slot';
        final style = campusPersonStyle(run, styleKey);
        final expectedWoman = run.classmateIsWoman(slot);
        final expectedHeritage = run.classmateHeritage(slot);

        expect(style.isWoman, expectedWoman,
            reason: 'gender mismatch for $slot on seed $seed');
        expect(style.portrait.isWoman, expectedWoman,
            reason: 'portrait gender mismatch for $slot on seed $seed');
        expect(style.heritage, expectedHeritage);
        expect(style.isInternational, expectedHeritage.isInternational);
        if (expectedHeritage.isInternational) {
          expect(style.skin.toARGB32(), expectedHeritage.skinHex);
          expect(style.iris?.toARGB32(), expectedHeritage.irisHex);
          expect(expectedHeritage.hairHexes, contains(style.hair.toARGB32()));
          expect(style.featuredPeer, isFalse,
              reason: 'international peer should not bypass heritage palette');
        }
      }
    }
  });

  test('crush and senior use unified styleKeys and dynamic names across scenes', () {
    final run = CampusRun.fresh(42);
    final crushA = campusPersonStyle(run, 'contact-crush');
    final crushB = campusPersonStyle(run, 'contact-romance');
    final crushC = campusPersonStyle(run, 'peer:crush');
    expect(crushA, crushB);
    expect(crushA, crushC);

    final odenEvent = campusExtraEvents
        .firstWhere((e) => e.id == 'familymart_oden_midnight');
    final odenContact = campusEventContact(run, odenEvent.dialogueFor(run))!;
    expect(odenContact.styleKey, 'contact-${run.activeCrushId}');
    expect(odenContact.name, run.classmateName(run.activeCrushId));

    // Senior is no longer hard-coded to m01 across all seeds.
    final seniorStyles = {
      for (var s = 1; s <= 12; s++)
        campusPersonStyle(CampusRun.fresh(s), 'contact-senior').code,
    };
    expect(seniorStyles.length, greaterThan(4));

    // Milestone scene uses dynamic classmate name & gender-matched senior title.
    run.socialNetwork['senior'] = CampusNetworkNode(
      familiarityPoints: 20,
      level: 2,
      pendingMilestoneLevels: [2],
    );
    final milestoneScene = resolvePostAnimationDialogue(
      run,
      'social',
      sceneSource: 'majorMixer',
    );
    final seniorName = run.classmateName('senior');
    expect(milestoneScene.speakerNameZh, contains(seniorName.$2));
    expect(milestoneScene.speakerNameEn, contains(seniorName.$1));
    final expectedTitle = run.classmateIsWoman('senior') == true ? '学姐' : '学长';
    expect(milestoneScene.speakerNameZh, startsWith(expectedTitle));
  });

  test('speaker binding matches recurring contacts, international names, and rotates peers', () {
    final run = CampusRun.fresh(19);
    // Resolve the same actor through the production contact path.
    final rmName = run.classmateName('roommate');
    expect(
      campusPersonStyle(run, campusEventContact(run, DialogueScene(
        sceneId: 'regular:dormCoop',
        speakerNameEn: rmName.$1,
        speakerNameZh: rmName.$2,
        expressionTag: 'daily',
      ))!.styleKey),
      campusPersonStyle(run, 'contact-roommate'),
    );

    // Known peers rotate across scenes instead of always picking the top-count peer.
    run.studentHistory['che'] = [
      CampusRelationshipEpisode(
        id: 'm1',
        bond: CampusBond.friendship,
        contact: run.classmateName('che'),
        title: ('A', '甲'),
        message: ('hi', '你好'),
        action: ('Meal', '吃饭'),
        success: ('Good', '不错'),
        affinity: 2,
      ),
      CampusRelationshipEpisode(
        id: 'm2',
        bond: CampusBond.friendship,
        contact: run.classmateName('che'),
        title: ('B', '乙'),
        message: ('hi', '你好'),
        action: ('Meal', '吃饭'),
        success: ('Good', '不错'),
        affinity: 2,
      ),
    ];
    run.studentHistory['maya'] = [
      CampusRelationshipEpisode(
        id: 'm3',
        bond: CampusBond.friendship,
        contact: run.classmateName('maya'),
        title: ('C', '丙'),
        message: ('hi', '你好'),
        action: ('Meal', '吃饭'),
        success: ('Good', '不错'),
        affinity: 1,
      ),
    ];
    run.studentHistory['zhou'] = [
      CampusRelationshipEpisode(
        id: 'm4',
        bond: CampusBond.friendship,
        contact: run.classmateName('zhou'),
        title: ('D', '丁'),
        message: ('hi', '你好'),
        action: ('Meal', '吃饭'),
        success: ('Good', '不错'),
        affinity: 1,
      ),
    ];

    final picked = <String>{};
    for (var i = 0; i < 12; i++) {
      final scene = DialogueScene(
        sceneId: 'routine:scene_$i',
        speakerNameEn: 'Classmate',
        speakerNameZh: '同学',
        expressionTag: 'normal',
        linesEn: const ['Hi'],
        linesZh: const ['你好'],
        choices: const [],
      );
      final contact = campusAuthoredEventContact(run, scene, ('Classmate', '同学'));
      if (contact != null) picked.add(contact.id);
    }
    expect(picked.length, greaterThan(1));
  });

  test('Week-1 empty history binds real roster peers (no ghost role desync) and ad-hoc roles sync heritage', () {
    final freshRun = CampusRun.fresh(42);
    expect(freshRun.studentHistory, isEmpty);
    final scene = DialogueScene(
      sceneId: 'routine:gcc',
      speakerNameEn: 'Classmate',
      speakerNameZh: '同班同学',
      expressionTag: 'normal',
      linesEn: const ['Hi'],
      linesZh: const ['你好'],
      choices: const [],
    );
    final contact =
        campusAuthoredEventContact(freshRun, scene, ('Classmate', '同班同学'))!;
    expect(campusPeers.containsKey(contact.id), isTrue);
    expect(contact.styleKey, 'peer:${contact.id}');
    expect(contact.name, freshRun.classmateName(contact.id));

    // Even ad-hoc role:... keys stay synced with gender & heritage.
    const roleKey = 'role:custom_scene:Student from another major';
    final expected = CampusClassmateRoster.assignSlot(freshRun.seed, roleKey);
    final roleStyle = campusPersonStyle(freshRun, roleKey);
    expect(roleStyle.isWoman, expected.isWoman);
    expect(roleStyle.heritage, expected.heritage);

    // Every seed guarantees both international women and international men.
    for (var s = 1; s <= 50; s++) {
      final r = CampusRun.fresh(s);
      var intlW = 0;
      var intlM = 0;
      for (final slot in CampusClassmateRoster.canonicalSlots) {
        final id = r.classmateIdentity(slot);
        if (id.heritage.isInternational) {
          if (id.isWoman == true) {
            intlW++;
          } else {
            intlM++;
          }
        }
      }
      expect(intlW, greaterThanOrEqualTo(2), reason: 'seed $s');
      expect(intlM, greaterThanOrEqualTo(2), reason: 'seed $s');
    }
  });

  test('roommate always matches player gender across 50 seeds (same-gender dorm rule)', () {
    for (final playerGender in const ['woman', 'man']) {
      final expectedWoman = playerGender == 'woman';
      for (var seed = 1; seed <= 50; seed++) {
        final run = CampusRun.fresh(seed)..gender = playerGender;
        expect(run.playerIsWoman, expectedWoman);
        expect(
          run.classmateIsWoman('roommate'),
          expectedWoman,
          reason: 'roommate gender mismatch for $playerGender on seed $seed',
        );
        final style = campusPersonStyle(run, 'contact-roommate');
        expect(style.isWoman, expectedWoman);
        expect(style.portrait.isWoman, expectedWoman);

        final names = <String>{};
        var intlCount = 0;
        for (final slot in CampusClassmateRoster.canonicalSlots) {
          final id = run.classmateIdentity(slot);
          expect(names.add(id.en), isTrue, reason: 'duplicate on seed $seed');
          if (id.heritage.isInternational) intlCount++;
        }
        expect(intlCount, inInclusiveRange(4, 5));
      }
    }
  });

  test('CampusRun.fromJson clamps flowCombo to CampusSparkAndTaskBalance.maxFlowCombo', () {
    final run = CampusRun.fresh(9)..flowCombo = CampusSparkAndTaskBalance.maxFlowCombo + 5;
    final restored = CampusRun.fromJson(run.toJson());
    expect(restored.flowCombo, CampusSparkAndTaskBalance.maxFlowCombo);
  });
}
