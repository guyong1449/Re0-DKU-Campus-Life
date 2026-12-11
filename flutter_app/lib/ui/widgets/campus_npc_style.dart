import 'dart:ui' show Color;

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import 'campus_scene_registry.dart' show campusSceneSpec;
import 'scene/campus_scene_spec.dart' show CampusSetting;
import 'scene/campus_sprite_palette.dart';

enum CampusClassmateShirt {
  mistBlue(Color(0xff90adbf)),
  softLilac(Color(0xffa895ad));

  const CampusClassmateShirt(this.color);
  final Color color;

  static CampusClassmateShirt? forName(String? name) =>
      switch (CampusClassmateRoster.lookup(name ?? '')?.en) {
        'Amara' => mistBlue,
        'Tariq' => softLilac,
        _ => null,
      };
}

/// Stable, compact appearance for a campus NPC.
///
/// The six appearance choices are packed into [code] in the documented radix
/// order. Keeping the code stable makes an NPC look the same across scenes.
class CampusNpcStyle {
  static Iterable<Color> get outfitShirts =>
      _outfits.map((outfit) => Color(outfit.$1));
  static int get outfitCount => _outfits.length;
  static List<int> get outfitShirtHexes => [for (final o in _outfits) o.$1];

  const CampusNpcStyle(
    this.code,
    this.faculty, {
    this.ta = false,
    this.namedPortrait,
    this.staffRole,
    this.featuredPeer = false,
    this.heritage,
    this.classmateShirt,
    this.profile,
    this.portraitOverride,
  });

  factory CampusNpcStyle.fromProfile(CampusActorProfile profile) =>
      CampusNpcStyle(
        profile.code,
        profile.faculty,
        ta: profile.ta,
        namedPortrait: profile.portraitLook,
        staffRole: profile.staffRole,
        featuredPeer: !profile.isInternational &&
            const {'peer:maya', 'peer:yan', 'peer:che'}
                .contains(profile.canonicalKey),
        heritage: profile.heritage,
        classmateShirt: !profile.faculty &&
                !profile.ta &&
                !profile.usePortraitWardrobe
            ? CampusClassmateShirt.forName(profile.rosterEnName)
            : null,
        profile: profile,
      );


  final int code;

  /// Senior professor / research mentor / visiting faculty. Drives the
  /// mature portrait pool, hair greying and the senior sprite scaling.
  final bool faculty;

  /// Course TA / young teaching assistant. Sits between [faculty] and the
  /// student pool: young natural hair, tidy casual clothes, no senior scaling.
  final bool ta;
  final CampusPortraitLook? namedPortrait;
  final String? staffRole;
  final bool featuredPeer;
  final CampusNpcHeritage? heritage;
  final CampusClassmateShirt? classmateShirt;
  final CampusActorProfile? profile;
  final CampusPortraitLook? portraitOverride;

  bool get hasCustomLook => profile?.hasCustomLook ?? false;
  CampusCustomPortrait? get customPortrait => profile?.customPortrait;
  CampusContactSpriteOverride? get spriteOverride => profile?.spriteOverride;

  CampusNpcStyle withGender(bool targetIsWoman) {
    if (isWoman == targetIsWoman) return this;
    final nextCode = (code ~/ 2) * 2 + (targetIsWoman ? 1 : 0);
    final nextPortrait = _portraitForCode(
      nextCode,
      faculty: faculty,
      ta: ta,
      isWoman: targetIsWoman,
    );
    final base = profile;
    final updatedProfile = base == null
        ? null
        : CampusActorProfile(
            canonicalKey: base.canonicalKey,
            code: nextCode,
            portraitLook: nextPortrait,
            skinHex: base.skinHex,
            hairHex: base.hairHex,
            irisHex: base.irisHex,
            isWoman: targetIsWoman,
            usePortraitWardrobe: base.usePortraitWardrobe,
            faculty: base.faculty,
            ta: base.ta,
            heritage: base.heritage,
            customLook: base.customLook,
            staffRole: base.staffRole,
            rosterEnName: base.rosterEnName,
            spriteOverride: base.spriteOverride,
            customPortrait: base.customPortrait,
            npcAppearance: base.npcAppearance,
          );
    return CampusNpcStyle(
      nextCode,
      faculty,
      ta: ta,
      namedPortrait: nextPortrait,
      staffRole: staffRole,
      featuredPeer: featuredPeer,
      heritage: heritage,
      classmateShirt: classmateShirt,
      profile: updatedProfile,
    );
  }

  static CampusPortraitLook _portraitForCode(
    int code, {
    required bool faculty,
    required bool ta,
    required bool isWoman,
  }) {
    final lookIndex = code ~/ 2;
    if (ta) {
      const taWomen = [
        CampusPortraitLook.f06,
        CampusPortraitLook.f07,
        CampusPortraitLook.f03,
        CampusPortraitLook.f01,
      ];
      const taMen = [
        CampusPortraitLook.m05,
        CampusPortraitLook.m06,
        CampusPortraitLook.m01,
        CampusPortraitLook.m03,
      ];
      final pool = isWoman ? taWomen : taMen;
      return pool[lookIndex % pool.length];
    }
    final pool = switch ((faculty, isWoman)) {
      (true, true) => const [CampusPortraitLook.f04],
      (true, false) => const [
          CampusPortraitLook.m15,
          CampusPortraitLook.m16,
        ],
      (false, true) => const [
          CampusPortraitLook.f03,
          CampusPortraitLook.f01,
          CampusPortraitLook.f06,
          CampusPortraitLook.f07,
          CampusPortraitLook.f20,
        ],
      (false, false) => const [
          CampusPortraitLook.m01,
          CampusPortraitLook.m03,
          CampusPortraitLook.m05,
          CampusPortraitLook.m06,
          CampusPortraitLook.m09,
        ],
    };
    return pool[lookIndex % pool.length];
  }

  CampusNpcStyle withSpriteOverride(CampusContactSpriteOverride override) {
    final base = profile;
    final hasOverride = !override.isEmpty;
    final CampusActorProfile? updatedProfile;
    if (base == null) {
      if (!hasOverride) return this;
      final defaultPalette = portrait?.spritePalette;
      updatedProfile = CampusActorProfile(
        canonicalKey: 'preview:$code',
        code: code,
        portraitLook: portrait,
        skinHex: override.skinColorHex ?? skin.toARGB32(),
        hairHex: override.hairColorHex ?? hair.toARGB32(),
        irisHex: override.irisColorHex ?? (iris ?? defaultPalette?.iris ?? const Color(0xff3c2e28)).toARGB32(),
        isWoman: isWoman,
        usePortraitWardrobe: false,
        faculty: faculty,
        ta: ta,
        heritage: heritage,
        staffRole: staffRole,
        spriteOverride: override,
      );
    } else {
      final restoredPortraitWardrobe =
          !hasOverride && (base.customLook != null || featuredPeer);
      final defaultHairHex = !hasOverride && base.spriteOverride?.hairColorHex != null
          ? CampusNpcStyle(
              code,
              faculty,
              ta: ta,
              namedPortrait: base.portraitLook,
              staffRole: staffRole,
              featuredPeer: featuredPeer,
              heritage: heritage,
              classmateShirt: classmateShirt,
            ).hair.toARGB32()
          : base.hairHex;
      updatedProfile = CampusActorProfile(
        canonicalKey: base.canonicalKey,
        code: base.code,
        portraitLook: base.portraitLook,
        skinHex: override.skinColorHex ?? base.skinHex,
        hairHex: override.hairColorHex ?? defaultHairHex,
        irisHex: override.irisColorHex ?? base.irisHex,
        isWoman: base.isWoman,
        usePortraitWardrobe: restoredPortraitWardrobe,
        faculty: base.faculty,
        ta: base.ta,
        heritage: base.heritage,
        customLook: base.customLook,
        staffRole: base.staffRole,
        rosterEnName: base.rosterEnName,
        spriteOverride: hasOverride ? override : null,
        customPortrait: base.customPortrait,
      );
    }
    return CampusNpcStyle(
      code,
      faculty,
      ta: ta,
      namedPortrait: namedPortrait,
      staffRole: staffRole,
      featuredPeer: featuredPeer,
      heritage: heritage,
      classmateShirt: classmateShirt,
      profile: updatedProfile,
      portraitOverride: portraitOverride,
    );
  }

  bool get usesHeritagePalette =>
      profile?.usesHeritagePalette ?? (!usePortraitWardrobe && isInternational);
  bool get usePortraitWardrobe => profile?.usePortraitWardrobe ?? featuredPeer;

  bool get isInternational => heritage?.isInternational ?? false;

  bool get isWoman => profile?.isWoman ?? namedPortrait?.isWoman ?? code.isOdd;

  CampusPortraitLook? get portrait {
    if (portraitOverride case final look?) return look;
    if (profile case final p?) return p.portraitLook;
    return namedPortrait ??
        campusDefaultPortraitForRole(
            code: code, faculty: faculty, ta: ta, isWoman: isWoman);
  }

  CampusNpcAppearance? get npcAppearance => profile?.npcAppearance;

  CampusNpcStyle avoidingPlayerLook(CampusPortraitLook? playerLook) {
    final look = portrait;
    if (look == null ||
        playerLook == null ||
        _artworkKey(look) != _artworkKey(playerLook)) {
      return this;
    }
    final candidates = CampusPortraitLook.values
        .where((candidate) =>
            candidate.isWoman == look.isWoman &&
            _artworkKey(candidate) != _artworkKey(playerLook))
        .toList(growable: false);
    return CampusNpcStyle(
      code,
      faculty,
      ta: ta,
      namedPortrait: namedPortrait,
      staffRole: staffRole,
      featuredPeer: featuredPeer,
      heritage: heritage,
      classmateShirt: classmateShirt,
      profile: profile,
      portraitOverride: candidates[_look % candidates.length],
    );
  }

  // Independent character IDs can still share a portrait's facial artwork.
  // Group them only when comparing what appears together in a scene.
  static CampusPortraitLook _artworkKey(CampusPortraitLook look) => switch (look) {
        CampusPortraitLook.f09White => CampusPortraitLook.f09Black,
        CampusPortraitLook.m07White => CampusPortraitLook.m07Black,
        _ => look,
      };

  int get _look => code ~/ 2;
  int get hairShape => _look % 8;
  Color get hair {
    if (spriteOverride?.hairColorHex case final hex?) return Color(hex);
    if (portraitOverride case final look? when usePortraitWardrobe) {
      return look.spritePalette.hair;
    }
    if (profile case final p?) return Color(p.hairHex);
    if (usePortraitWardrobe && portrait != null) return portrait!.spritePalette.hair;
    if (heritage case final h? when usesHeritagePalette) {
      final base = Color(h.hairHexes[(_look ~/ 8) % h.hairHexes.length]);
      return faculty
          ? Color.lerp(base, const Color(0xff9aa0a6), .28)!
          : base;
    }
    const colors = [
      0xff393438,
      0xff765343,
      0xff483953,
      0xff805a43,
      0xff965445,
      0xffefc161,
      0xff646675,
      0xffed9fa7,
      0xff5a4636,
      0xff6b5873,
      0xffa07a5a,
      0xff414856,
    ];
    // TA keeps young natural colours only; the bleached blonde (5), ash (6)
    // and pink (7) shades stay out of the teaching-assistant pool.
    const taNatural = [0, 1, 2, 3, 4, 8, 9, 10, 11];
    if (ta) return Color(colors[taNatural[(_look ~/ 8) % taNatural.length]]);
    final i = (_look ~/ 8) % colors.length;
    final base = Color(colors[i]);
    // Only the two bright bleached shades are muted for faculty; the added
    // natural browns and ash tones stay in the normal palette for everyone.
    return faculty && (i == 5 || i == 7)
        ? Color.lerp(base, const Color(0xff7d8a96), .55)!
        : base;
  }

  Color get skin {
    if (spriteOverride?.skinColorHex case final hex?) return Color(hex);
    if (portraitOverride case final look? when usePortraitWardrobe) {
      return look.spritePalette.skin;
    }
    return (profile == null ? null : Color(profile!.skinHex)) ??
        (usesHeritagePalette
            ? Color(heritage!.skinHex)
            : portrait?.spritePalette.skin ?? const Color(campusDefaultSkinHex));
  }

  Color? get iris {
    if (spriteOverride?.irisColorHex case final hex?) return Color(hex);
    if (portraitOverride case final look? when usePortraitWardrobe) {
      return look.spritePalette.iris;
    }
    if (profile case final actor?) return Color(actor.irisHex);
    return usesHeritagePalette ? Color(heritage!.irisHex) : null;
  }

  // Curated campus lookbook outfits: (shirt, collar, paired trousers A, paired trousers B).
  // Built around forest/sage green, denim/slate blue, deep navy, burgundy/crimson,
  // Duke varsity tones, and grounded campus neutrals so every NPC looks cohesive.
  static const _outfits = <(int, int, int, int)>[
    (0xff2f5d4a, 0xffe9e2d0, 0xff9b8b73, 0xff2f343a), // Forest pine + khaki / charcoal
    (0xff4f6d5a, 0xffede7d8, 0xff464c54, 0xff4e3f35), // Sage olive + slate / espresso
    (0xff3e6385, 0xffe8ecef, 0xff9b8b73, 0xff2f343a), // Classic denim blue + warm khaki / charcoal
    (0xff56738c, 0xffefece4, 0xff263448, 0xff464c54), // Slate blue + deep indigo / slate grey
    (0xff243b55, 0xfff1ece1, 0xff9b8b73, 0xff4b637a), // Deep navy + light khaki / washed denim
    (0xff2e4765, 0xffcbd6e2, 0xff464c54, 0xff9b8b73), // Oxford navy + warm grey / khaki
    (0xff7a2e3a, 0xffefe7db, 0xff263448, 0xff2f343a), // Burgundy + deep indigo / charcoal
    (0xff8c3b3b, 0xffece2d2, 0xff4b637a, 0xff464c54), // Terracotta crimson + washed denim / slate
    (0xff9e7452, 0xfff2ece0, 0xff263448, 0xff2f343a), // Camel tan + deep indigo / charcoal
    (0xffcfc5b4, 0xff5c493c, 0xff263448, 0xff4e3f35), // Oatmeal stone + deep indigo / espresso
    (0xff454b52, 0xffe6e8ea, 0xff4b637a, 0xff9b8b73), // Charcoal slate + washed denim / warm khaki
    (0xff2c5b63, 0xffede8dc, 0xff9b8b73, 0xff2f343a), // Deep teal + warm khaki / charcoal
    (0xff26436e, 0xfff3ede0, 0xff9b8b73, 0xff2f343a), // Duke varsity navy + cream / khaki
    (0xff9a6e42, 0xfff4efe4, 0xff263448, 0xff464c54), // Warm ochre knit + ivory / indigo
    (0xff614a60, 0xffeee7dc, 0xff464c54, 0xff2f343a), // Heather plum cardigan + oat / slate
  ];

  static const _taOutfitIndices = <int>[4, 0, 6, 3, 10, 8];

  (int, int, int, int) get _outfit {
    if (spriteOverride?.outfitIndex case final idx?) {
      return _outfits[idx.abs() % _outfits.length];
    }
    final slot = _look ~/ 384;
    if (faculty) {
      return portrait == CampusPortraitLook.m16
          ? (0xff627d70, 0xffeee3cf, 0xff4e5964, 0xff4e5964)
          : (0xff59728a, 0xffede5d7, 0xff4b5665, 0xff4b5665);
    }
    if (ta) {
      return _outfits[_taOutfitIndices[slot % _taOutfitIndices.length]];
    }
    return _outfits[slot % _outfits.length];
  }

  Color get shirt => spriteOverride?.shirtColorHex != null
      ? Color(spriteOverride!.shirtColorHex!)
      : spriteOverride?.outfitIndex != null
          ? Color(_outfit.$1)
          : usePortraitWardrobe
              ? portrait!.spritePalette.shirt
              : npcAppearance != null
                  ? Color(npcAppearance!.shirt)
              : staffRole == 'community-host'
                  ? const Color(0xff648c86)
                  : classmateShirt?.color ?? Color(_outfit.$1);

  int get accessory => (_look ~/ 3840) % 4;
  Color get collar => spriteOverride?.collarColorHex != null
      ? Color(spriteOverride!.collarColorHex!)
      : spriteOverride?.outfitIndex != null
          ? Color(_outfit.$2)
          : usePortraitWardrobe
              ? portrait!.spritePalette.collar
              : npcAppearance != null
                  ? Color(npcAppearance!.collar)
              : staffRole == 'community-host'
                  ? const Color(0xffeadcc5)
                  : Color(_outfit.$2);
  bool get tiedHair => hairShape == 1 || hairShape == 4 || hairShape == 7;
  bool get glasses => spriteOverride?.glasses ??
      switch (npcAppearance) {
        CampusNpcAppearance.interviewer || CampusNpcAppearance.facultyMentor => true,
        CampusNpcAppearance.shopClerk => false,
        null => accessory == 1,
      };

  // Derive the wardrobe independently without changing existing face identities.
  int get _wardrobe => (((code + 1) * 48271) % 2147483647 * 48271) % 2147483647;
  Color get trousers =>
      Color(_wardrobe.isEven ? _outfit.$3 : _outfit.$4);
  bool get skirt => (_wardrobe ~/ 6) % 5 == 0;
  int get neckline => (_wardrobe ~/ 24) % 3;
  // No bag, backpack, or hand-carried bag.
  int get bag => (_wardrobe ~/ 72) % 3;
  bool get earrings => (_wardrobe ~/ 216) % 5 == 0;
  Color get trim => Color(const [
        0xff8c5051,
        0xff355d70,
        0xff8e6a44,
        0xff4c695a,
        0xff6a7f8e,
        0xff7a5a72,
      ][(_wardrobe ~/ 864) % 6]);
  @override
  bool operator ==(Object other) =>
      other is CampusNpcStyle &&
      other.code == code &&
      other.faculty == faculty &&
      other.ta == ta &&
      other.namedPortrait == namedPortrait &&
      other.portraitOverride == portraitOverride &&
      other.staffRole == staffRole &&
      other.featuredPeer == featuredPeer &&
      other.heritage == heritage &&
      other.classmateShirt == classmateShirt &&
      other.profile == profile;

  @override
  int get hashCode => Object.hash(
      code, faculty, ta, namedPortrait, portraitOverride, staffRole, featuredPeer, heritage,
      classmateShirt, profile);
}

int campusCastHash(String text) {
  var value = 17;
  for (final unit in text.codeUnits) {
    value = (value * 31 + unit) & 0x7fffffff;
  }
  return value;
}

CampusNpcStyle campusPersonStyle(CampusRun? run, String key,
        {bool? roommateIsWoman}) =>
    CampusNpcStyle.fromProfile(
      resolveCampusActorProfile(run, key, roommateIsWoman: roommateIsWoman),
    );

CampusNpcStyle campusSceneNpc(CampusRun? run, CampusTask task,
    {String? person}) {
  if (task.id == 'mock') {
    return campusPersonStyle(run, 'professor:mock-interviewer');
  }
  if (person != null) return campusPersonStyle(run, 'peer:$person');
  final parts = task.id.split(':');
  if (parts.length >= 3 &&
      {'peerInvite', 'peerMeal', 'peerStudy'}.contains(parts.first)) {
    return campusPersonStyle(run, 'peer:${parts[2]}');
  }
  if (run != null) {
    if (task.id.startsWith('classroom:') && task.course != null) {
      return campusPersonStyle(
          run, 'professor:${run.instructor(task.course!).$2}');
    }
    final peer = campusActivityPeer(run, task.id);
    if (peer != null) return campusPersonStyle(run, 'peer:$peer');
  }
  if (const {
    'senior_group_meeting_invite',
    'encrypted_usb',
    'sem_grid_drop',
  }.contains(task.id)) {
    return campusPersonStyle(run, 'contact-senior');
  }
  final bond = task.contactBond;
  final visitor = task.id == 'officeMap' ||
      task.id == 'profLunch' ||
      task.id == 'profCoffee' ||
      task.id == 'copy_mentor_schedule' ||
      task.id == 'guestLecture' ||
      task.id == 'ecoHumanities' ||
      task.id.startsWith('facultyCustom:');
  final spec = campusSceneSpec(task);
  // Senior faculty: research mentor, visiting professor, guest speakers,
  // faculty office scenes, and custom faculty invites. Course TAs /
  // office-hours help use the younger TA pool instead.
  final professor = visitor ||
      bond == CampusBond.mentor ||
      spec.setting == CampusSetting.facultyOffice ||
      {
        'contact',
        'mentor',
        'mentorJunior',
        'referral',
        'visit',
        'srs',
        'familymart_professor',
      }.contains(task.id);
  if (professor) {
    String? name;
    if (run != null) {
      if (visitor) {
        name = run.visitingProfessor.$2;
      } else if (run.researchMentorKey != null) {
        name = run.researchMentorKey;
      } else if (task.id == 'contact' &&
          run.mentorCourse == null &&
          run.courses.isNotEmpty) {
        name = run.instructor(run.courses.first).$2;
      } else {
        name = run.contact(CampusBond.mentor).$2;
      }
    }
    return campusPersonStyle(run, 'professor:${name ?? task.id}');
  }
  // TA / young teaching assistant: office-hours help and the makeup-review
  // TA. No senior scaling, no faculty hair greying; keyed by id so each TA
  // slot stays stable across scenes.
  final isTa = {'help', 'makeupReview'}.contains(task.id);
  if (isTa) return campusPersonStyle(run, 'ta:${task.id}');
  if (bond == CampusBond.romance) {
    return campusPersonStyle(run, 'contact-crush');
  }
  if (bond != null) return campusPersonStyle(run, 'contact-${bond.name}');
  return campusPersonStyle(run, 'extra:${task.id}:${run?.round ?? 0}');
}
