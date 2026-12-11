import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:dku_amcs_os_simulator/domain/engine/campus_balance_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_copy_config.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_dialogue_engine.dart';
import 'package:dku_amcs_os_simulator/domain/events/event_registry.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_lifecycle_handler.dart';
import 'package:dku_amcs_os_simulator/domain/engine/handlers/campus_social_handler.dart';

import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/scene/campus_sprite_palette.dart';

void main() {
  test('registered contact aliases preserve the same wardrobe slot', () {
    final run = CampusRun.fresh(306);
    for (final id in [
      ...campusPeers.keys,
      ...campusRecurringContacts.keys,
      ...CampusClassmateRoster.crushSlots,
    ]) {
      final key = campusContactById(run, id).styleKey;
      final style = campusPersonStyle(run, key);
      expect(campusPersonStyle(run, id), style, reason: id);
      expect(campusPersonStyle(run, 'peer:$id'), style, reason: id);
    }
    expect(campusPersonStyle(run, 'peer:roommate').staffRole, 'roommate');
  });

  test('the parka uses its portrait skin in both player and NPC sprites', () {
    const look = CampusPortraitLook.m09;
    const cheek = 0xfffff4eb;
    expect(campusSpriteSkin(look).toARGB32(), cheek);

    final run = CampusRun.fromJson(CampusRun.fresh(306).toJson()
      ..['contactLooks'] = {'crush': look.name});
    expect(run.hasMetClassmate('crush_1'), isTrue);
    final style = campusPersonStyle(run, 'crush_1');
    expect(style.portrait, look);
    expect(style.usePortraitWardrobe, isTrue);
    expect(campusSpriteSkin(look, style: style).toARGB32(), cheek);
    expect(campusPersonStyle(run, 'crush'), style);
  });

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
    expect(campusContactDisplayName(('Zhou Yi’an', '周以安'), true), 'Zhou Yi’an');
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
        expect(style.portrait!.isWoman, expectedWoman,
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
    expect(contact.id, 'role:routine:gcc:Classmate');
    expect(contact.styleKey, 'role:routine:gcc:Classmate');
    expect(campusPeers.containsKey(contact.id), isFalse);

    // Ad-hoc role:... keys stay on stable portrait-matched palettes instead of
    // randomly rolling international heritage tones.
    for (var s = 1; s <= 25; s++) {
      final run = CampusRun.fresh(s);
      for (final roleKey in const [
        'role:custom_scene:Student from another major',
        'role:routine:gcc:Classmate',
        'role:if_wrath:teammate',
        'role:if_envy:classmate',
      ]) {
        final roleStyle = campusPersonStyle(run, roleKey);
        expect(roleStyle.heritage, CampusNpcHeritage.eastAsian,
            reason: '$roleKey on seed $s');
        expect(roleStyle.isInternational, isFalse,
            reason: '$roleKey on seed $s');
        expect(roleStyle.skin.toARGB32(), campusDefaultSkinHex,
            reason: '$roleKey on seed $s');
        expect(
          campusSpriteSkin(roleStyle.portrait!, style: roleStyle).toARGB32(),
          campusDefaultSkinHex,
          reason: '$roleKey on seed $s',
        );
        expect(roleStyle.iris, roleStyle.portrait!.spritePalette.iris,
            reason: '$roleKey on seed $s');
      }
    }
    // Keep legacy variable names out of scope below.
    const roleKey = 'role:custom_scene:Student from another major';
    // (ad-hoc role no longer rolls assignSlot)
    final roleStyle = campusPersonStyle(freshRun, roleKey);
    expect(roleStyle.isWoman, roleStyle.portrait!.isWoman);
    expect(roleStyle.heritage, CampusNpcHeritage.eastAsian);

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
        expect(style.portrait!.isWoman, expectedWoman);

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

  test('custom look overrides skin, hair, iris, and wardrobe holistically across aliases', () {
    final run = Iterable<int>.generate(50, (i) => i + 1)
        .map(CampusRun.fresh)
        .firstWhere((r) => r.classmateHeritage('crush_1').isInternational);
    final defaultProfile = run.classmateProfile('crush_1');
    final defaultStyle = campusPersonStyle(run, 'contact-crush_1');
    expect(defaultProfile.usesHeritagePalette, isTrue);
    expect(defaultProfile.usePortraitWardrobe, isFalse);
    expect(defaultStyle.skin.toARGB32(), defaultProfile.heritage!.skinHex);
    expect(defaultStyle.iris?.toARGB32(), defaultProfile.heritage!.irisHex);
    expect(defaultProfile.heritage!.hairHexes,
        contains(defaultStyle.hair.toARGB32()));

    // Customize crush_1 to a look with distinct skin/hair/iris/outfit.
    const chosen = CampusPortraitLook.f20;
    run.applyContactCustomization('crush_1', lookName: chosen.name);
    final chosenPalette = chosen.spritePalette;
    for (final key in const [
      'contact-crush',
      'contact-crush_1',
      'contact-romance',
      'peer:crush',
      'peer:crush_1',
    ]) {
      final profile = run.actorProfile(key);
      final style = campusPersonStyle(run, key);
      expect(profile, run.classmateProfile('crush_1'), reason: key);
      expect(style.portrait, chosen, reason: key);
      expect(style.isWoman, chosen.isWoman, reason: key);
      expect(style.hasCustomLook, isTrue, reason: key);
      expect(style.usePortraitWardrobe, isTrue, reason: key);
      expect(style.usesHeritagePalette, isFalse, reason: key);
      expect(style.heritage, defaultProfile.heritage, reason: key);
      expect(style.skin, chosenPalette.skin, reason: key);
      expect(campusSpriteSkin(style.portrait!, style: style), chosenPalette.skin,
          reason: key);
      expect(style.hair, chosenPalette.hair, reason: key);
      expect(style.iris, chosenPalette.iris, reason: key);
      expect(style.shirt, chosenPalette.shirt, reason: key);
      expect(style.collar, chosenPalette.collar, reason: key);
      expect(style.classmateShirt, isNull, reason: key);
    }

    // Secondary crush slots unify peer: and contact- keys and follow custom looks.
    run.applyContactCustomization('crush_2', lookName: CampusPortraitLook.m05.name);
    final crush2A = campusPersonStyle(run, 'contact-crush_2');
    final crush2B = campusPersonStyle(run, 'peer:crush_2');
    expect(crush2A, crush2B);
    expect(crush2A.portrait, CampusPortraitLook.m05);
    expect(crush2A.skin, CampusPortraitLook.m05.spritePalette.skin);
    expect(crush2A.hair, CampusPortraitLook.m05.spritePalette.hair);
    expect(crush2A.iris, CampusPortraitLook.m05.spritePalette.iris);
    expect(crush2A.shirt, CampusPortraitLook.m05.spritePalette.shirt);
    expect(crush2A.collar, CampusPortraitLook.m05.spritePalette.collar);
  });

  test('unmodified international classmates keep stable heritage palette even when run is null', () {
    final run306 = CampusRun.fresh(306);
    for (final slot in CampusClassmateRoster.canonicalSlots) {
      final key = slot == 'crush'
          ? 'contact-crush_1'
          : campusRecurringContacts.containsKey(slot)
              ? 'contact-$slot'
              : 'peer:$slot';
      final withRun = campusPersonStyle(run306, key);
      final withoutRun = campusPersonStyle(null, key);
      expect(withoutRun.heritage, withRun.heritage, reason: slot);
      expect(withoutRun.skin, withRun.skin, reason: slot);
      expect(withoutRun.hair, withRun.hair, reason: slot);
      expect(withoutRun.iris, withRun.iris, reason: slot);
    }
  });

  test('built-in and mapped professors default to pinyin/English names in Chinese UI', () {
    expect(preferredProfessorPackName('金昱成 · Yucheng Jin'), 'Yucheng Jin');
    expect(preferredProfessorPackName('陈明远 • Mingyuan Chen'), 'Mingyuan Chen');
    expect(
      preferredProfessorPackName('Dr. VeryLongProfessorNameExceeding24Chars'),
      'Dr. VeryLongProfessorNam',
    );

    // Built-in Chinese and international faculty both default to pinyin/English in Chinese UI.
    expect(campusContactDisplayName(('陈明远', '陈明远'), true), 'Chen Mingyuan');
    expect(campusContactDisplayName(('Chen Mingyuan', '陈明远'), true), 'Chen Mingyuan');
    expect(campusContactDisplayName(('阿米莉亚·帕特尔', '阿米莉亚·帕特尔'), true), 'Amelia Patel');
    final run = CampusRun.fresh(306)..enrolledCourseIds = ['CS306'];
    // Classmates still use Chinese names in Chinese UI.
    expect(campusContactDisplayName(run.classmateName('che'), true), run.classmateName('che').$2);
    run.assignCourseInstructor('CS306', '陈明远');
    expect(run.instructor('CS306'), ('Chen Mingyuan', '陈明远'));
    expect(run.instructorDisplayName('CS306'), ('Chen Mingyuan', 'Chen Mingyuan'));
    expect(run.professorDisplayName('professor:陈明远'), ('Chen Mingyuan', 'Chen Mingyuan'));
    expect(run.person('professor:陈明远').displayName(chinese: true), 'Chen Mingyuan');
  });

  test('batchMapProfessors updates contactNames and contactSprites without overwriting customPortrait or contactRoles', () {
    final tempDir = Directory.systemTemp.createTempSync('prof-map-test-');
    try {
      final avatarA = File('${tempDir.path}/a.png')..writeAsBytesSync([1, 2, 3]);
      final bustA = File('${tempDir.path}/ba.png')..writeAsBytesSync([1, 2, 3]);
      final avatarB = File('${tempDir.path}/b.png')..writeAsBytesSync([4, 5, 6]);
      final bustB = File('${tempDir.path}/bb.png')..writeAsBytesSync([4, 5, 6]);

      final existingCustomPortrait = CampusCustomPortrait(
        avatarPath: avatarA.path,
        bustPath: bustA.path,
        sourcePath: '',
        label: 'My Favorite Photo',
        paletteColors: const [0xff3c7a62, 0xff5a8aa8, 0xffd9a76a],
      );
      final packPortrait = CampusCustomPortrait(
        avatarPath: avatarB.path,
        bustPath: bustB.path,
        sourcePath: '',
        label: '金昱成 · Yucheng Jin',
        packName: 'CS Faculty',
        paletteColors: const [0xff3c7a62, 0xff5a8aa8, 0xffd9a76a],
        generatedSprite: const CampusSpriteCustomization(
          hairStyle: 'crewCut',
          glasses: true,
          isWoman: false,
        ),
      );

      final run = CampusRun.fresh(42)..enrolledCourseIds = ['CS306'];
      final profKey = run.instructor('CS306').$2;
      final canonical = 'professor:$profKey';

      // No auto-mapping by default.
      expect(run.contactNames, isEmpty);
      expect(run.contactSprites, isEmpty);
      expect(run.contactPortraits, isEmpty);

      // User manually sets a favorite customPortrait on the professor first.
      CampusSocialHandler.apply(
        run,
        CampusSocialCommand.decode(
          'customizeCampusContact',
          {
            'contactId': canonical,
            'portrait': existingCustomPortrait.toJson(),
          },
          demo: false,
        ),
      );
      expect(run.customPortraitFor(canonical)?.avatarPath, avatarA.path);

      // Now apply batchMapProfessors from .campuspack:
      // should update contactNames (pinyin) + contactSprites,
      // MUST NOT overwrite customPortrait, and MUST NOT write contactRoles.
      final planned = planProfessorPackMapping(run, [packPortrait]);
      expect(planned.keys, contains(canonical));

      CampusSocialHandler.apply(
        run,
        CampusSocialCommand.decode(
          'batchMapProfessors',
          {
            'mappings': [
              {
                'contactId': canonical,
                'name': packPortrait.label,
                'role': 'ShouldBeIgnoredLongTitle',
                'gender': 'man',
                'sprite': spriteOverrideFromCustomPortrait(packPortrait)!.toJson(),
                'portrait': packPortrait.toJson(),
              },
            ],
          },
          demo: false,
        ),
      );

      expect(run.contactNames[canonical], 'Yucheng Jin');
      expect(run.professorDisplayName(canonical), ('Yucheng Jin', 'Yucheng Jin'));
      expect(run.contactSprites[canonical]?.hairStyle, 'crewCut');
      expect(run.contactSprites[canonical]?.glasses, isTrue);
      expect(run.contactRoles.containsKey(canonical), isFalse);
      // Existing customPortrait was NOT overwritten by the professor pack photo.
      expect(run.customPortraitFor(canonical)?.avatarPath, avatarA.path);
      expect(run.actorProfile(canonical).customPortrait?.avatarPath, avatarA.path);

      // User can still manually clear or replace customPortrait on professor:*.
      CampusSocialHandler.apply(
        run,
        CampusSocialCommand.decode(
          'customizeCampusContact',
          {
            'contactId': canonical,
            'clearPortrait': true,
          },
          demo: false,
        ),
      );
      expect(run.customPortraitFor(canonical), isNull);
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('resetCampusContact and clearAllCampusContactCustomizations clear single and all overrides', () {
    final tempDir = Directory.systemTemp.createTempSync('reset-contacts-test-');
    try {
      final av = File('${tempDir.path}/av.png')..writeAsBytesSync([1, 2, 3]);
      final bu = File('${tempDir.path}/bu.png')..writeAsBytesSync([1, 2, 3]);
      final portrait = CampusCustomPortrait(
        avatarPath: av.path,
        bustPath: bu.path,
        sourcePath: '',
        paletteColors: const [0xff3c7a62, 0xff5a8aa8, 0xffd9a76a],
      );

      final run = CampusRun.fresh(77)..enrolledCourseIds = ['CS306'];
      final profId = 'professor:${run.instructor('CS306').$2}';
      run.applyContactPatch(
        profId,
        CampusContactPatch(
          name: 'Custom Prof',
          sprite: const CampusContactSpriteOverride(glasses: true),
          portrait: portrait,
        ),
      );
      run.applyContactPatch(
        'roommate',
        CampusContactPatch(
          name: 'Custom Roommate',
          role: 'Bestie',
          lookName: CampusPortraitLook.f20.name,
          portrait: portrait,
        ),
      );

      // Single reset clears only the target contact.
      CampusSocialHandler.apply(
        run,
        CampusSocialCommand.decode('resetCampusContact', {'contactId': profId}, demo: false),
      );
      expect(run.contactNames.containsKey(profId), isFalse);
      expect(run.contactSprites.containsKey(profId), isFalse);
      expect(run.customPortraitFor(profId), isNull);
      expect(run.contactNames['roommate'], 'Custom Roommate');

      // Re-add prof customization, then clear all.
      run.applyContactPatch(profId, const CampusContactPatch(name: 'Prof Again'));
      CampusSocialHandler.apply(
        run,
        CampusSocialCommand.decode('clearAllCampusContactCustomizations', {}, demo: false),
      );
      expect(run.contactNames, isEmpty);
      expect(run.contactRoles, isEmpty);
      expect(run.contactLooks, isEmpty);
      expect(run.contactGenders, isEmpty);
      expect(run.contactSprites, isEmpty);
      expect(run.contactPortraits, isEmpty);
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('assignCampusCourseInstructor supports built-in and .campuspack professors and persists across save/load', () {
    final tempDir = Directory.systemTemp.createTempSync('course-prof-test-');
    try {
      final av = File('${tempDir.path}/av.png')..writeAsBytesSync([7, 8, 9]);
      final bu = File('${tempDir.path}/bu.png')..writeAsBytesSync([7, 8, 9]);
      final packPortrait = CampusCustomPortrait(
        avatarPath: av.path,
        bustPath: bu.path,
        sourcePath: '',
        label: '金昱成 · Yucheng Jin',
        packName: 'CS Faculty',
        paletteColors: const [0xff3c7a62, 0xff5a8aa8, 0xffd9a76a],
        generatedSprite: const CampusSpriteCustomization(
          hairStyle: 'sidePart',
          glasses: true,
          isWoman: false,
        ),
      );

      final save = GameSave();
      final run = CampusRun.fresh(306)..enrolledCourseIds = ['CS101', 'CS306'];

      // 1. Assign built-in professor via lifecycle handler.
      CampusLifecycleHandler.apply(
        save,
        run,
        CampusLifecycleCommand.decode(
          'assignCampusCourseInstructor',
          {'courseId': 'CS101', 'professorName': 'Chen Mingyuan'},
        ),
        demo: false,
      );
      expect(run.assignedFacultyKey('CS101'), '陈明远');
      expect(run.instructor('CS101'), ('Chen Mingyuan', '陈明远'));
      expect(run.instructorDisplayName('CS101'), ('Chen Mingyuan', 'Chen Mingyuan'));
      expect(run.knownProfessors().containsKey('陈明远'), isTrue);

      // 2. Assign .campuspack professor via lifecycle handler:
      // updates facultyNames, contactNames (pinyin), and contactSprites,
      // does NOT overwrite customPortrait or contactRoles.
      CampusLifecycleHandler.apply(
        save,
        run,
        CampusLifecycleCommand.decode(
          'assignCampusCourseInstructor',
          {
            'courseId': 'CS306',
            'professorName': packPortrait.label,
            'packPortrait': packPortrait.toJson(),
          },
        ),
        demo: false,
      );
      expect(run.assignedFacultyKey('CS306'), 'Yucheng Jin');
      expect(run.instructorDisplayName('CS306'), ('Yucheng Jin', 'Yucheng Jin'));
      expect(run.contactNames['professor:Yucheng Jin'], 'Yucheng Jin');
      expect(run.contactSprites['professor:Yucheng Jin']?.hairStyle, 'sidePart');
      expect(run.customPortraitFor('professor:Yucheng Jin'), isNull);
      expect(run.contactRoles.containsKey('professor:Yucheng Jin'), isFalse);
      expect(run.knownProfessors().containsKey('Yucheng Jin'), isTrue);

      // 3. Round-trip save/load preserves facultyNames & contact overrides.
      final restored = CampusRun.fromJson(run.toJson());
      expect(restored.assignedFacultyKey('CS101'), '陈明远');
      expect(restored.instructorDisplayName('CS101'), ('Chen Mingyuan', 'Chen Mingyuan'));
      expect(restored.assignedFacultyKey('CS306'), 'Yucheng Jin');
      expect(restored.instructorDisplayName('CS306'), ('Yucheng Jin', 'Yucheng Jin'));
      expect(restored.contactSprites['professor:Yucheng Jin']?.hairStyle, 'sidePart');
      expect(restored.customPortraitFor('professor:Yucheng Jin'), isNull);

      // 4. Clearing restores default random assignment.
      CampusLifecycleHandler.apply(
        save,
        restored,
        CampusLifecycleCommand.decode(
          'assignCampusCourseInstructor',
          {'courseId': 'CS101', 'professorName': null},
        ),
        demo: false,
      );
      expect(restored.assignedFacultyKey('CS101'), isNull);
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('social fallback & peerMeal strictly exclude unmet classmates and bind met real names', () {
    final freshRun = CampusRun.fresh(306, campaignWeeks: 24)
      ..totalWeekPlayed = 4
      ..energy = 80
      ..money = 200;

    // 1. Fallback classmate pool only picks met classmates (falls back solely to roommate when none met).
    for (var i = 0; i < 20; i++) {
      final fallback = campusNamedFallbackClassmate(freshRun, 'social_seed_$i');
      expect(fallback.id, 'roommate');
      expect(fallback.name.$2, freshRun.classmateName('roommate').$2);
    }

    // 2. campusActivityPeer never falls back to unmet classmates for social/peerMeal sources.
    expect(campusActivityPeer(freshRun, 'peerMeal'), isNull);
    expect(campusActivityPeer(freshRun, 'dateMeet'), isNull);

    // 3. Scheduled social events with specific contacts are blocked until that contact is met.
    expect(isApprovedEventEligibleForFamily(freshRun, 'outing:bayBoardGame', 'social'), isFalse);
    expect(isApprovedEventEligibleForFamily(freshRun, 'outing:parcelKit', 'social'), isFalse);

    recordCampusContactInteraction(freshRun.socialNetwork, 'che', 'class:1', 5);
    recordCampusContactInteraction(freshRun.socialNetwork, 'mentor_club', 'club:1', 5);
    expect(isApprovedEventEligibleForFamily(freshRun, 'outing:bayBoardGame', 'social'), isTrue);
    expect(isApprovedEventEligibleForFamily(freshRun, 'outing:parcelKit', 'social'), isTrue);
    final boardGameScene = approvedCampusEventsById['outing:bayBoardGame']!.dialogueFor(freshRun);
    expect(boardGameScene.contactId, 'che');
    expect(boardGameScene.speakerNameZh, freshRun.classmateName('che').$2);

    // 4. Queued social events referencing unmet contacts are blocked in isEligible.
    final unmetSocialRun = CampusRun.fresh(306, campaignWeeks: 24)
      ..sessionIndex = 3
      ..totalWeekPlayed = 10
      ..roguelikeCounters['socialActionCount'] = 2;
    expect(campusExtraEventsById['two_crushes_table']!.isEligible(unmetSocialRun), isFalse);
    expect(campusExtraEventsById['extra_iced_coffee']!.isEligible(unmetSocialRun), isFalse);
    expect(campusExtraEventsById['crisis_rainy_door']!.isEligible(unmetSocialRun), isFalse);
    expect(campusExtraEventsById['anonymous_treehole']!.isEligible(unmetSocialRun), isFalse);

    recordCampusContactInteraction(unmetSocialRun.socialNetwork, 'study_partner', 'class:1', 5);
    recordCampusContactInteraction(unmetSocialRun.socialNetwork, 'mentor_club', 'club:1', 5);
    expect(campusExtraEventsById['crisis_rainy_door']!.isEligible(unmetSocialRun), isTrue);
    expect(campusExtraEventsById['anonymous_treehole']!.isEligible(unmetSocialRun), isTrue);

    // 5. resolvePostAnimationDialogue for social/peerMeal always binds a met contact with real name.
    for (var week = 1; week <= 6; week++) {
      final r = CampusRun.fresh(100 + week, campaignWeeks: 24)
        ..totalWeekPlayed = week
        ..energy = 80
        ..money = 200;
      final scene = resolvePostAnimationDialogue(
        r,
        'social',
        sceneSource: 'peerMeal',
        suppressStoryMilestone: true,
        includeIfRoutes: false,
        includeMilestones: false,
        allowApproved: true,
      );
      expect(scene.contactId, isNotNull, reason: 'week $week scene=${scene.sceneId}');
      expect(scene.contactId!.startsWith('role:'), isFalse, reason: 'week $week');
      if (!scene.contactId!.startsWith('professor:')) {
        expect(
          scene.contactId == 'roommate' || r.hasMetClassmate(scene.contactId!),
          isTrue,
          reason: 'week $week contact=${scene.contactId}',
        );
        expect(scene.speakerNameZh, isNot(anyOf('同学', '朋友', '')), reason: 'week $week');
      }
    }
  });
}
