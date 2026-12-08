import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_dialogue.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_dialogue_overlay.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_contact.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_portrait.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Static contact-card avatar: the relationship panel swaps the portrait head
// for a still full-body sprite from the shared scene rig. These tests pin the
// pool routing (faculty / TA / student) and the widget wiring; they do not
// change any existing panel or scene assertions.

const _facultyPool = {
  CampusPortraitLook.f04,
  CampusPortraitLook.f03,
  CampusPortraitLook.m15,
  CampusPortraitLook.m14,
  CampusPortraitLook.m16,
};
const _taPool = {
  CampusPortraitLook.f06,
  CampusPortraitLook.f07,
  CampusPortraitLook.f03,
  CampusPortraitLook.f01,
  CampusPortraitLook.m05,
  CampusPortraitLook.m06,
  CampusPortraitLook.m01,
  CampusPortraitLook.m03,
};
const _studentPool = {
  CampusPortraitLook.f03,
  CampusPortraitLook.f01,
  CampusPortraitLook.f06,
  CampusPortraitLook.f07,
  CampusPortraitLook.f20,
  CampusPortraitLook.m01,
  CampusPortraitLook.m03,
  CampusPortraitLook.m05,
  CampusPortraitLook.m06,
  CampusPortraitLook.m09,
};

void main() {
  test('only the three featured peers get the detailed character style', () {
    for (final key in ['maya', 'yan', 'che']) {
      final style = campusPersonStyle(null, 'peer:$key',
          playerLook: CampusPortraitLook.f20);
      expect(style.featuredPeer, isTrue);
      expect(_studentPool.contains(style.portrait), isTrue);
      expect(style.portrait, isNot(CampusPortraitLook.f20));
    }
    expect(campusPersonStyle(null, 'peer:he').featuredPeer, isFalse);
    expect(
        campusPersonStyle(null, 'npc:clerk').portrait, CampusPortraitLook.m14);
    expect(const CampusNpcStyle(1, false, staffRole: 'clerk'),
        isNot(const CampusNpcStyle(1, false, staffRole: 'guard')));
    expect(const CampusNpcStyle(1, false),
        isNot(const CampusNpcStyle(1, false, featuredPeer: true)));
    for (var code = 0; code < 60; code++) {
      expect(
          CampusNpcStyle(code, false).portrait, isNot(CampusPortraitLook.f04));
      expect(CampusNpcStyle(code, false, ta: true).portrait,
          isNot(CampusPortraitLook.f04));
      expect(
          CampusNpcStyle(code, true).portrait, isNot(CampusPortraitLook.m14));
    }
  });

  test('badminton actors stay on their own half throughout a rally', () {
    for (var frame = 0; frame <= 360; frame++) {
      final phase = frame / 360;
      expect(campusBadmintonPlayerX(phase), inInclusiveRange(48, 114));
      expect(campusBadmintonPlayerX(phase, opponent: true),
          inInclusiveRange(186, 252));
    }
  });

  test('faculty, TA and student keys route to separate appearance pools', () {
    final professor = campusPersonStyle(null, 'professor:Visiting scholar');
    expect(professor.faculty, isTrue);
    expect(professor.ta, isFalse);
    expect(_facultyPool.contains(professor.portrait), isTrue,
        reason: 'professor must draw from the senior faculty pool');

    final ta = campusPersonStyle(null, 'ta:help');
    expect(ta.ta, isTrue);
    expect(ta.faculty, isFalse);
    expect(_taPool.contains(ta.portrait), isTrue,
        reason: 'TA must draw from the young teaching-assistant pool');

    final peer = campusPersonStyle(null, 'peer:maya');
    expect(peer.faculty, isFalse);
    expect(peer.ta, isFalse);
    expect(_studentPool.contains(peer.portrait), isTrue,
        reason: 'classmate must draw from the student pool');

    final contact = campusPersonStyle(null, 'contact-friendship');
    expect(_studentPool.contains(contact.portrait), isTrue);
  });

  testWidgets('avatar renders a sprite paint at 54 and 60 without a portrait',
      (tester) async {
    for (final size in [54.0, 60.0]) {
      final style = campusPersonStyle(null, 'professor:Course instructor');
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child:
            CampusContactAvatar(CampusBond.friendship, size: size, npc: style),
      ));

      expect(find.byType(CampusContactAvatar), findsOneWidget);
      // The panel card must no longer carry the portrait head asset.
      expect(
          find.descendant(
              of: find.byType(CampusContactAvatar),
              matching: find.byType(CampusPortrait)),
          findsNothing);
      expect(find.byType(CustomPaint), findsOneWidget);
    }
  });

  test('solo or environmental events do not invent a student contact', () {
    final run = CampusRun.fresh(42);
    final scene = DialogueScene(
      sceneId: 'extra:wifi_ddl',
      speakerNameZh: '校园网断连',
      speakerNameEn: 'Campus Wi-Fi outage',
      expressionTag: 'calm',
      linesZh: const ['网页转圈。'],
      linesEn: const ['The page keeps spinning.'],
    );

    expect(campusEventContact(run, scene), isNull);
  });

  testWidgets('ordinary event roles use their own portrait assets',
      (tester) async {
    const roles = [
      (('Store clerk', '店员'), 'npc:clerk', CampusPortraitLook.m14),
      (('Security guard', '保安'), 'npc:guard', CampusPortraitLook.m06),
      (('Familiar face', '熟人'), 'npc:familiar', CampusPortraitLook.f06),
      (('Passerby', '路人'), 'npc:passerby', CampusPortraitLook.f03),
      (('Seller', '卖家'), 'npc:seller', CampusPortraitLook.m05),
    ];
    for (final (name, key, look) in roles) {
      final run = CampusRun.fresh(43);
      final scene = DialogueScene(
        sceneId: 'extra:role-test',
        speakerNameZh: name.$2,
        speakerNameEn: name.$1,
        expressionTag: 'calm',
        linesZh: const ['你好。'],
        linesEn: const ['Hello.'],
      );
      final contact = campusEventContact(run, scene);
      expect(contact?.styleKey, key);
      expect(campusPersonStyle(run, key).portrait, look);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CampusDialogueOverlay(
            key: ValueKey(key),
            scene: scene,
            run: run,
            appearance: const CampusAppearance(),
            onChoice: (_) async => const CampusDialogueSettlement(),
          ),
        ),
      ));
      final avatar =
          find.byKey(const ValueKey('campus-dialogue-contact-avatar'));
      final contactAvatar = find.descendant(
        of: avatar,
        matching: find.byType(CampusContactAvatar),
      );
      expect(tester.widget<CampusContactAvatar>(contactAvatar).npc!.portrait,
          look);
      expect(find.byType(CampusPortrait), findsNothing);
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dialogue with a resolved null contact hides the NPC avatar',
      (tester) async {
    final run = CampusRun.fresh(43);
    final scene = DialogueScene(
      sceneId: 'extra:api_quota_midnight',
      speakerNameZh: 'API 额度耗尽',
      speakerNameEn: 'API quota exhausted',
      expressionTag: 'calm',
      linesZh: const ['请求停在半夜。'],
      linesEn: const ['The requests stop at midnight.'],
    );
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(
          body: CampusDialogueOverlay(
            scene: scene,
            run: run,
            appearance: const CampusAppearance(),
            contact: null,
            castResolved: true,
            onChoice: (_) async => const CampusDialogueSettlement(),
          ),
        ),
      ),
    ));
    await tester.pump();

    expect(find.text(scene.speakerNameEn), findsNothing);
    expect(find.text(scene.linesEn.first), findsOneWidget);
    expect(
      find.byKey(const ValueKey('campus-dialogue-contact-avatar')),
      findsNothing,
    );
    expect(find.byType(CampusContactAvatar), findsNothing);
  });
}
