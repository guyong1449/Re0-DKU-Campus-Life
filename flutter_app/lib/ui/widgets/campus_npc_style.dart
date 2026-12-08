part of 'campus_event_scene.dart';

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
  const CampusNpcStyle(
    this.code,
    this.faculty, {
    this.ta = false,
    this.namedPortrait,
    this.staffRole,
    this.featuredPeer = false,
    this.heritage,
    this.classmateShirt,
  });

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

  bool get isInternational => heritage?.isInternational ?? false;

  bool get isWoman => namedPortrait?.isWoman ?? code.isOdd;

  CampusPortraitLook get portrait {
    if (namedPortrait case final look?) return look;
    if (ta) {
      // Reuse the young student looks; the TA pool drops the two most
      // peer-coded portraits (f20 / m09) and rotates the rest first.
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
        CampusPortraitLook.m03
      ];
      final pool = isWoman ? taWomen : taMen;
      return pool[_look % pool.length];
    }
    final pool = switch ((faculty, isWoman)) {
      (true, true) => const [CampusPortraitLook.f04],
      (true, false) => const [
          CampusPortraitLook.m15,
          // m14 reserved for npc:clerk
          CampusPortraitLook.m16
        ],
      (false, true) => const [
          CampusPortraitLook.f03,
          CampusPortraitLook.f01,
          CampusPortraitLook.f06,
          CampusPortraitLook.f07,
          CampusPortraitLook.f20
        ],
      (false, false) => const [
          CampusPortraitLook.m01,
          CampusPortraitLook.m03,
          CampusPortraitLook.m05,
          CampusPortraitLook.m06,
          CampusPortraitLook.m09
        ],
    };
    return pool[_look % pool.length];
  }

  int get _look => code ~/ 2;
  int get hairShape => _look % 8;
  Color get hair {
    if (heritage case final h? when h.isInternational) {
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

  Color get skin => heritage != null && heritage!.isInternational
      ? Color(heritage!.skinHex)
      : portrait.spritePalette.skin;

  Color? get iris => heritage != null && heritage!.isInternational
      ? Color(heritage!.irisHex)
      : null;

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

  // The same faculty portrait always wears the same scene outfit.
  static const _facultyOutfits = <CampusPortraitLook, (int, int, int, int)>{
    CampusPortraitLook.f04: (0xff7896ad, 0xfff3e8d5, 0xff485465, 0xff485465),
    CampusPortraitLook.m15: (0xff59728a, 0xffede5d7, 0xff4b5665, 0xff4b5665),
    CampusPortraitLook.m16: (0xff627d70, 0xffeee3cf, 0xff4e5964, 0xff4e5964),
  };

  static const _taOutfitIndices = <int>[4, 0, 6, 3, 10, 8];

  (int, int, int, int) get _outfit {
    final slot = _look ~/ 384;
    if (faculty) {
      return _facultyOutfits[portrait] ?? _facultyOutfits[CampusPortraitLook.m15]!;
    }
    if (ta) {
      return _outfits[_taOutfitIndices[slot % _taOutfitIndices.length]];
    }
    return _outfits[slot % _outfits.length];
  }

  Color get shirt => classmateShirt?.color ?? Color(_outfit.$1);

  int get accessory => (_look ~/ 3840) % 4;
  Color get collar => Color(_outfit.$2);
  bool get tiedHair => hairShape == 1 || hairShape == 4 || hairShape == 7;
  bool get glasses => accessory == 1;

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
      other.staffRole == staffRole &&
      other.featuredPeer == featuredPeer &&
      other.heritage == heritage &&
      other.classmateShirt == classmateShirt;

  @override
  int get hashCode => Object.hash(
      code, faculty, ta, namedPortrait, staffRole, featuredPeer, heritage, classmateShirt);
}

int _castHash(String text) {
  var value = 17;
  for (final unit in text.codeUnits) {
    value = (value * 31 + unit) & 0x7fffffff;
  }
  return value;
}

String? _classmateSlotIdFromStyleKey(String key) {
  if (key.startsWith('peer:')) {
    final id = key.substring(5);
    return id;
  }
  if (key.startsWith('contact-')) {
    final raw = key.substring(8);
    if (raw == 'crush' || CampusClassmateRoster.crushSlots.contains(raw)) {
      return raw;
    }
    if (campusRecurringContacts.containsKey(raw)) return raw;
  }
  return null;
}

CampusNpcStyle campusPersonStyle(CampusRun? run, String key,
    {CampusPortraitLook? playerLook}) {
  if (key == 'npc:senior-student') {
    return const CampusNpcStyle(6240, false,
        namedPortrait: CampusPortraitLook.m01, staffRole: 'senior-student');
  }
  if (key == 'npc:senior-woman') {
    return const CampusNpcStyle(6241, false,
        namedPortrait: CampusPortraitLook.f01, staffRole: 'senior-student');
  }
  if (key == 'npc:resident') {
    return const CampusNpcStyle(6240, false,
        namedPortrait: CampusPortraitLook.m06, staffRole: 'resident');
  }
  if (key == 'professor:mock-interviewer') {
    return const CampusNpcStyle(6251, true,
        namedPortrait: CampusPortraitLook.f04);
  }
  // Canonicalize crush keys so relationship sheet, dialogue, and scenes match.
  final canonicalKey = switch (key) {
    'peer:crush' || 'contact-romance' ||
    'contact-${CampusClassmateRoster.primaryCrushSlot}' => 'contact-crush',
    _ => key,
  };
  final faculty = canonicalKey.startsWith('professor:');
  final isTa = canonicalKey.startsWith('ta:');
  final classmateId = _classmateSlotIdFromStyleKey(canonicalKey);
  final index = faculty
      ? run?.facultyAppearanceSlot(canonicalKey.substring(10)) ?? -1
      : canonicalKey.startsWith('peer:')
          ? campusPeers.keys.toList().indexOf(canonicalKey.substring(5))
          : canonicalKey.startsWith('contact-')
              ? CampusClassmateRoster.canonicalSlots
                  .indexOf(classmateId ?? canonicalKey.substring(8))
              : -1;
  final slot = index < 0
      ? 1024 + _castHash(canonicalKey) % 175000
      : (canonicalKey.startsWith('contact-') ? 128 : 0) + index;
  // A permutation of the appearance pool keeps roster entries distinct and
  // alternates gender. Faculty, TA and student slots use separate offsets so
  // the three roles never collide on the same derived code.
  final seed = run?.seed ?? 306;
  final roleOffset = faculty ? 271 : (isTa ? 137 : 0);
  final baseCode =
      ((seed % 184320) * 8191 + (slot + roleOffset) * 19741) % 184320;
  final adHocRoleIdentity = canonicalKey.startsWith('role:')
      ? CampusClassmateRoster.assignSlot(seed, canonicalKey)
      : null;
  final customLook =
      classmateId != null && run != null ? run.customLookFor(classmateId) : null;
  final authoredWoman = faculty
      ? CampusRun.builtInFacultyIsWoman(canonicalKey.substring(10))
      : customLook != null
          ? customLook.isWoman
          : classmateId != null && run != null
          ? (classmateId == 'roommate' &&
                  run.playerIsWoman == null &&
                  playerLook != null
              ? playerLook.isWoman
              : run.classmateIsWoman(classmateId))
          : canonicalKey.startsWith('story-person:')
              ? CampusClassmateRoster.isWoman(canonicalKey.substring(13))
              : canonicalKey.startsWith('speaker:')
                  ? CampusClassmateRoster.isWoman(canonicalKey.substring(8))
                  : adHocRoleIdentity?.isWoman;
  final heritage = faculty
      ? CampusFacultyRoster.heritageFor(canonicalKey.substring(10))
      : classmateId != null && run != null
          ? run.classmateHeritage(classmateId)
          : canonicalKey.startsWith('story-person:')
              ? CampusClassmateRoster.heritageFor(canonicalKey.substring(13))
              : canonicalKey.startsWith('speaker:')
                  ? CampusClassmateRoster.heritageFor(canonicalKey.substring(8))
                  : adHocRoleIdentity?.heritage;
  final code = authoredWoman == null
      ? baseCode
      : (baseCode ~/ 2) * 2 + (authoredWoman ? 1 : 0);
  final resolvedWoman = code.isOdd;
  final isIntl = heritage?.isInternational ?? false;
  final String? classmateName = classmateId != null && run != null
      ? run.classmateName(classmateId).$1
      : canonicalKey.startsWith('story-person:')
          ? canonicalKey.substring(13)
          : canonicalKey.startsWith('speaker:')
              ? canonicalKey.substring(8)
              : adHocRoleIdentity?.en;
  return CampusNpcStyle(
    code,
    faculty,
    ta: isTa,
    heritage: heritage,
    classmateShirt: !faculty && !isTa
        ? CampusClassmateShirt.forName(classmateName)
        : null,
    staffRole: canonicalKey == 'contact-roommate'
        ? 'roommate'
        : canonicalKey.startsWith('npc:')
            ? canonicalKey.substring(4)
            : null,
    featuredPeer: !isIntl &&
        const {'peer:maya', 'peer:yan', 'peer:che'}.contains(canonicalKey),
    namedPortrait: customLook ?? switch (canonicalKey) {
      'peer:maya' ||
      'peer:he' ||
      'peer:zhou' ||
      'peer:yan' ||
      'peer:che' =>
        _resolveNamedPortrait(
          canonicalKey,
          seed,
          playerLook: playerLook,
          isWoman: resolvedWoman,
        ),
      'npc:clerk' => CampusPortraitLook.m14,
      'npc:guard' => CampusPortraitLook.m06,
      'npc:familiar' => CampusPortraitLook.f06,
      'npc:passerby' => CampusPortraitLook.f03,
      'npc:seller' => CampusPortraitLook.m05,
      _ => null,
    },
  );
}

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
  final spEn = (spec.speaker?.$1 ?? '').toLowerCase();
  final spZh = spec.speaker?.$2 ?? '';
  final speakerIsFaculty = RegExp(
          r'^(prof|professor|instructor|advisor|faculty|research mentor|guest speaker|speaker|lecturer)')
      .hasMatch(spEn) ||
      spZh.contains('教授') ||
      spZh.contains('老师') ||
      spZh.contains('导师') ||
      spZh.contains('主讲人');
  // Senior faculty: research mentor, visiting professor, guest speakers,
  // faculty office scenes, and custom faculty invites. Course TAs /
  // office-hours help use the younger TA pool instead.
  final professor = visitor ||
      bond == CampusBond.mentor ||
      spec.setting == CampusSetting.facultyOffice ||
      speakerIsFaculty ||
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
