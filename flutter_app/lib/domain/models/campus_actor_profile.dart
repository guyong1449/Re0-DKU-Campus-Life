import '../engine/campus_catalog.dart';
import '../engine/campus_copy_config.dart';
import 'campus_appearance.dart';
import 'campus_run.dart';

/// Unified warm natural skin tone for default/non-custom campus actors.
const campusDefaultSkinHex = 0xfff2d8c9;

final campusNpcSkinSwatches = List<(int, String, String)>.unmodifiable([
  (campusDefaultSkinHex, 'Campus Neutral', '校园自然肤'),
  (CampusNpcHeritage.eastAsian.skinHex, 'Light Beige', '浅米肤'),
  (0xfff0d5ad, 'Golden Beige', '浅金米肤'),
  (campusPortraitPaletteHex(CampusPortraitLook.f07).skin, 'Soft Beige', '柔米肤'),
  (campusPortraitPaletteHex(CampusPortraitLook.m14).skin, 'Warm Beige', '暖米肤'),
  (campusPortraitPaletteHex(CampusPortraitLook.f04).skin, 'Soft Peach', '柔桃肤'),
  (CampusNpcHeritage.warmChestnut.skinHex, 'Warm Peach', '暖桃肤'),
  (CampusNpcHeritage.oliveBrunette.skinHex, 'Olive Beige', '橄榄米肤'),
  (CampusNpcHeritage.southAsian.skinHex, 'Warm Wheat', '暖麦肤'),
]);

typedef CampusPortraitPaletteHex = ({
  int hair,
  int skin,
  int shirt,
  int collar,
  int iris,
});

enum CampusNpcAppearance {
  interviewer(true, 0xff50425d, 0xff635665, 0xff386b65, 0xfff2e1bd),
  shopClerk(false, 0xff443830, 0xff684936, 0xff843f46, 0xfff7e5c3),
  facultyMentor(false, 0xff68636b, 0xff535f64, 0xff394d6d, 0xffcfdfd7);

  const CampusNpcAppearance(
      this.isWoman, this.hair, this.iris, this.shirt, this.collar);

  final bool isWoman;
  final int hair, iris, shirt, collar;

  CampusPortraitPaletteHex get palette => (
        hair: hair,
        skin: campusDefaultSkinHex,
        shirt: shirt,
        collar: collar,
        iris: iris,
      );
}

CampusPortraitPaletteHex campusPortraitPaletteHex(CampusPortraitLook look) =>
    switch (look) {
      CampusPortraitLook.f03 => (
          hair: 0xff47465b,
          skin: 0xfff2d8c7,
          shirt: 0xffe4e8eb,
          collar: 0xfff5eee6,
          iris: 0xff985273,
        ),
      CampusPortraitLook.f04 => (
          hair: 0xff8d6c77,
          skin: 0xfff0cdbf,
          shirt: 0xff222d40,
          collar: 0xffb94864,
          iris: 0xffac6968,
        ),
      CampusPortraitLook.f20 => (
          hair: 0xff352d38,
          skin: 0xfff2d0c7,
          shirt: 0xffdcd7dc,
          collar: 0xffad3858,
          iris: 0xffb53e50,
        ),
      CampusPortraitLook.m03 => (
          hair: 0xff695959,
          skin: 0xffefd4c3,
          shirt: 0xff28272d,
          collar: 0xff3b363b,
          iris: 0xff926a54,
        ),
      CampusPortraitLook.m09 => (
          hair: 0xff817578,
          skin: 0xfffff4eb,
          shirt: 0xff55564d,
          collar: 0xffe0c9b3,
          iris: 0xff74636f,
        ),
      CampusPortraitLook.m14 => (
          hair: 0xff92745e,
          skin: 0xffedcdb8,
          shirt: 0xff635a58,
          collar: 0xff29282b,
          iris: 0xff44866e,
        ),
      CampusPortraitLook.m16 => (
          hair: 0xff969087,
          skin: 0xffecd0c1,
          shirt: 0xffaaa09d,
          collar: 0xffeee3dc,
          iris: 0xff507f9a,
        ),
      CampusPortraitLook.f01 => (
          hair: 0xff775f5c,
          skin: 0xfff2d8c9,
          shirt: 0xffa59a87,
          collar: 0xff995b5a,
          iris: 0xff995c55,
        ),
      CampusPortraitLook.f06 => (
          hair: 0xff293448,
          skin: 0xfff3d8d2,
          shirt: 0xff2e3645,
          collar: 0xffe4e2e2,
          iris: 0xff876a85,
        ),
      CampusPortraitLook.f07 => (
          hair: 0xffa39883,
          skin: 0xfff0d6c3,
          shirt: 0xff343741,
          collar: 0xffeeebe7,
          iris: 0xff598d91,
        ),
      CampusPortraitLook.m01 => (
          hair: 0xff976e58,
          skin: 0xffedcbb5,
          shirt: 0xff57534f,
          collar: 0xffe1dad9,
          iris: 0xff99684c,
        ),
      CampusPortraitLook.m05 => (
          hair: 0xff64495b,
          skin: 0xffeccfc8,
          shirt: 0xff282b34,
          collar: 0xffa38d58,
          iris: 0xff537d8b,
        ),
      CampusPortraitLook.m06 => (
          hair: 0xff313a51,
          skin: 0xffeacbc3,
          shirt: 0xff252830,
          collar: 0xffb09f72,
          iris: 0xff72607a,
        ),
      CampusPortraitLook.f11 => (
          hair: 0xffb78f9e,
          skin: 0xfff0cfc8,
          shirt: 0xffaa8493,
          collar: 0xffe6d6ca,
          iris: 0xffb56f77,
        ),
      CampusPortraitLook.m15 => (
          hair: 0xffae987d,
          skin: 0xffedd2c6,
          shirt: 0xffbfbac0,
          collar: 0xff5c9dad,
          iris: 0xff956f9e,
        ),
      CampusPortraitLook.f05 => (
          hair: 0xff7d8d74,
          skin: 0xfff1d9cc,
          shirt: 0xff303237,
          collar: 0xff76616b,
          iris: 0xff6a8c77,
        ),
      CampusPortraitLook.m04 => (
          hair: 0xff8eacc1,
          skin: 0xffead4cb,
          shirt: 0xff395977,
          collar: 0xff33323d,
          iris: 0xff6885a7,
        ),
      CampusPortraitLook.m07Black => (
          hair: 0xff33353e,
          skin: 0xffeed5ce,
          shirt: 0xff334568,
          collar: 0xff6b748b,
          iris: 0xff62748d,
        ),
      CampusPortraitLook.m07White => (
          hair: 0xffcfbeb9,
          skin: 0xffeed5cf,
          shirt: 0xff46464e,
          collar: 0xff6e6a72,
          iris: 0xffa55c50,
        ),
      CampusPortraitLook.f09Black => (
          hair: 0xff433846,
          skin: 0xfff4d6ce,
          shirt: 0xffd6c8df,
          collar: 0xffa784b2,
          iris: 0xff9b535e,
        ),
      CampusPortraitLook.f09White => (
          hair: 0xffc9bfd6,
          skin: 0xfff4d6d2,
          shirt: 0xff343346,
          collar: 0xff687895,
          iris: 0xff6885b0,
        ),
    };

/// Player-selected chibi sprite overrides for a classmate (hairstyle, hair
/// color, clothes, outfit palette, bag, glasses, and optional portrait-derived
/// skin/shirt/collar/iris colors).
class CampusContactSpriteOverride {
  const CampusContactSpriteOverride({
    this.hairStyle,
    this.hairColorHex,
    this.clothes,
    this.outfitIndex,
    this.bag,
    this.glasses,
    this.glassesShape,
    this.facialHair,
    this.skinColorHex,
    this.shirtColorHex,
    this.collarColorHex,
    this.irisColorHex,
    this.bagColorHex,
  });

  final String? hairStyle;
  final int? hairColorHex;
  final String? clothes;
  final int? outfitIndex;
  final String? bag;
  final bool? glasses;
  final CampusGlassesShape? glassesShape;
  final CampusFacialHair? facialHair;
  final int? skinColorHex;
  final int? shirtColorHex;
  final int? collarColorHex;
  final int? irisColorHex;
  final int? bagColorHex;

  bool get isEmpty =>
      hairStyle == null &&
      hairColorHex == null &&
      clothes == null &&
      outfitIndex == null &&
      bag == null &&
      glasses == null &&
      glassesShape == null &&
      facialHair == null &&
      skinColorHex == null &&
      shirtColorHex == null &&
      collarColorHex == null &&
      irisColorHex == null &&
      bagColorHex == null;

  CampusContactSpriteOverride copyWith({
    String? hairStyle,
    int? hairColorHex,
    String? clothes,
    int? outfitIndex,
    String? bag,
    bool? glasses,
    CampusGlassesShape? glassesShape,
    CampusFacialHair? facialHair,
    int? skinColorHex,
    int? shirtColorHex,
    int? collarColorHex,
    int? irisColorHex,
    int? bagColorHex,
    bool clearCustomShirt = false,
  }) =>
      CampusContactSpriteOverride(
        hairStyle: hairStyle ?? this.hairStyle,
        hairColorHex: hairColorHex ?? this.hairColorHex,
        clothes: clothes ?? this.clothes,
        outfitIndex: outfitIndex ?? this.outfitIndex,
        bag: bag ?? this.bag,
        glasses: glasses ?? this.glasses,
        glassesShape: glassesShape ?? this.glassesShape,
        facialHair: facialHair ?? this.facialHair,
        skinColorHex: skinColorHex ?? this.skinColorHex,
        shirtColorHex:
            clearCustomShirt ? null : (shirtColorHex ?? this.shirtColorHex),
        collarColorHex:
            clearCustomShirt ? null : (collarColorHex ?? this.collarColorHex),
        irisColorHex: irisColorHex ?? this.irisColorHex,
        bagColorHex: bagColorHex ?? this.bagColorHex,
      );

  Map<String, dynamic> toJson() => {
        if (hairStyle != null) 'hairStyle': hairStyle,
        if (hairColorHex != null) 'hairColorHex': hairColorHex,
        if (clothes != null) 'clothes': clothes,
        if (outfitIndex != null) 'outfitIndex': outfitIndex,
        if (bag != null) 'bag': bag,
        if (glasses != null) 'glasses': glasses,
        if (glassesShape != null) 'glassesShape': glassesShape!.name,
        if (facialHair != null) 'facialHair': facialHair!.name,
        if (skinColorHex != null) 'skinColorHex': skinColorHex,
        if (shirtColorHex != null) 'shirtColorHex': shirtColorHex,
        if (collarColorHex != null) 'collarColorHex': collarColorHex,
        if (irisColorHex != null) 'irisColorHex': irisColorHex,
        if (bagColorHex != null) 'bagColorHex': bagColorHex,
      };

  static CampusContactSpriteOverride? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final parsed = CampusContactSpriteOverride(
      hairStyle:
          raw['hairStyle'] is String ? raw['hairStyle'] as String : null,
      hairColorHex:
          raw['hairColorHex'] is int ? raw['hairColorHex'] as int : null,
      clothes: raw['clothes'] is String ? raw['clothes'] as String : null,
      outfitIndex:
          raw['outfitIndex'] is int ? raw['outfitIndex'] as int : null,
      bag: raw['bag'] is String ? raw['bag'] as String : null,
      glasses: raw['glasses'] is bool ? raw['glasses'] as bool : null,
      glassesShape: CampusGlassesShape.values.asNameMap()[raw['glassesShape']],
      facialHair: CampusFacialHair.values.asNameMap()[raw['facialHair']],
      skinColorHex:
          raw['skinColorHex'] is int ? raw['skinColorHex'] as int : null,
      shirtColorHex:
          raw['shirtColorHex'] is int ? raw['shirtColorHex'] as int : null,
      collarColorHex:
          raw['collarColorHex'] is int ? raw['collarColorHex'] as int : null,
      irisColorHex:
          raw['irisColorHex'] is int ? raw['irisColorHex'] as int : null,
      bagColorHex:
          raw['bagColorHex'] is int ? raw['bagColorHex'] as int : null,
    );
    return parsed.isEmpty ? null : parsed;
  }

  @override
  bool operator ==(Object other) =>
      other is CampusContactSpriteOverride &&
      other.hairStyle == hairStyle &&
      other.hairColorHex == hairColorHex &&
      other.clothes == clothes &&
      other.outfitIndex == outfitIndex &&
      other.bag == bag &&
      other.glasses == glasses &&
      other.glassesShape == glassesShape &&
      other.facialHair == facialHair &&
      other.skinColorHex == skinColorHex &&
      other.shirtColorHex == shirtColorHex &&
      other.collarColorHex == collarColorHex &&
      other.irisColorHex == irisColorHex &&
      other.bagColorHex == bagColorHex;

  @override
  int get hashCode => Object.hash(
        hairStyle,
        hairColorHex,
        clothes,
        outfitIndex,
        bag,
        glasses,
        glassesShape,
        facialHair,
        skinColorHex,
        shirtColorHex,
        collarColorHex,
        irisColorHex,
        bagColorHex,
      );
}

/// Single source of truth for a campus actor's resolved visual identity.
///
/// Whenever a registered actor has a player-selected [customLook], skin, hair,
/// iris, hairstyle, and wardrobe all follow that portrait holistically instead
/// of patching individual channels on top of a heritage or random NPC palette.
class CampusActorProfile {
  const CampusActorProfile({
    required this.canonicalKey,
    required this.code,
    required this.portraitLook,
    required this.skinHex,
    required this.hairHex,
    required this.irisHex,
    required this.isWoman,
    required this.usePortraitWardrobe,
    this.faculty = false,
    this.ta = false,
    this.heritage,
    this.customLook,
    this.staffRole,
    this.rosterEnName,
    this.spriteOverride,
    this.customPortrait,
    this.npcAppearance,
  });

  final String canonicalKey;
  final int code;
  final CampusPortraitLook? portraitLook;
  final CampusNpcAppearance? npcAppearance;
  final int skinHex;
  final int hairHex;
  final int irisHex;
  final bool isWoman;
  final bool usePortraitWardrobe;
  final bool faculty;
  final bool ta;
  final CampusNpcHeritage? heritage;
  final CampusPortraitLook? customLook;
  final String? staffRole;
  final String? rosterEnName;
  final CampusContactSpriteOverride? spriteOverride;
  final CampusCustomPortrait? customPortrait;

  bool get hasCustomPortrait => customPortrait != null && customPortrait!.isValid;

  bool get hasCustomLook => customLook != null;
  bool get hasSpriteOverride =>
      spriteOverride != null && !spriteOverride!.isEmpty;
  bool get isInternational => heritage?.isInternational ?? false;
  bool get usesHeritagePalette => !hasCustomLook && isInternational;

  @override
  bool operator ==(Object other) =>
      other is CampusActorProfile &&
      other.canonicalKey == canonicalKey &&
      other.code == code &&
      other.portraitLook == portraitLook &&
      other.npcAppearance == npcAppearance &&
      other.skinHex == skinHex &&
      other.hairHex == hairHex &&
      other.irisHex == irisHex &&
      other.isWoman == isWoman &&
      other.usePortraitWardrobe == usePortraitWardrobe &&
      other.faculty == faculty &&
      other.ta == ta &&
      other.heritage == heritage &&
      other.customLook == customLook &&
      other.staffRole == staffRole &&
      other.rosterEnName == rosterEnName &&
      other.spriteOverride == spriteOverride &&
      other.customPortrait == customPortrait;

  @override
  int get hashCode => Object.hash(
        canonicalKey,
        code,
        portraitLook,
        npcAppearance,
        skinHex,
        hairHex,
        irisHex,
        isWoman,
        usePortraitWardrobe,
        faculty,
        ta,
        heritage,
        customLook,
        staffRole,
        rosterEnName,
        spriteOverride,
        customPortrait,
      );
}

const _studentWomanSelectableLooks = <CampusPortraitLook>[
  CampusPortraitLook.f01,
  CampusPortraitLook.f03,
  CampusPortraitLook.f06,
  CampusPortraitLook.f07,
  CampusPortraitLook.f20,
];

const _studentManSelectableLooks = <CampusPortraitLook>[
  CampusPortraitLook.m01,
  CampusPortraitLook.m03,
  CampusPortraitLook.m05,
  CampusPortraitLook.m06,
  CampusPortraitLook.m09,
];

const _defaultHairColors = <int>[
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

const _taNaturalHairIndices = <int>[0, 1, 2, 3, 4, 8, 9, 10, 11];

int _actorProfileHash(String text) {
  var value = 17;
  for (final unit in text.codeUnits) {
    value = (value * 31 + unit) & 0x7fffffff;
  }
  return value;
}

int _lerpArgb(int a, int b, double t) {
  int ch(int shift) {
    final va = (a >> shift) & 0xff;
    final vb = (b >> shift) & 0xff;
    return (va + (vb - va) * t).round().clamp(0, 255);
  }

  return (ch(24) << 24) | (ch(16) << 16) | (ch(8) << 8) | ch(0);
}

CampusPortraitLook _resolveNamedPeerPortrait(
  String key,
  int seed, {
  required bool isWoman,
}) {
  const peerSlots = ['peer:maya', 'peer:yan', 'peer:che', 'peer:he'];
  final slotIndex = peerSlots.indexOf(key);
  final pool =
      isWoman ? _studentWomanSelectableLooks : _studentManSelectableLooks;
  final start = (seed.abs() + (isWoman ? 0 : 7)) % pool.length;
  return pool[(start + slotIndex) % pool.length];
}

CampusPortraitLook? campusDefaultPortraitForRole({
  required int code,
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
  if (faculty) {
    const facultyWomen = [
      CampusPortraitLook.f04,
      CampusPortraitLook.f06,
      CampusPortraitLook.f03,
      CampusPortraitLook.f07,
      CampusPortraitLook.f01,
    ];
    const facultyMen = [
      CampusPortraitLook.m16,
      CampusPortraitLook.m15,
      CampusPortraitLook.m06,
      CampusPortraitLook.m03,
      CampusPortraitLook.m05,
    ];
    final pool = isWoman ? facultyWomen : facultyMen;
    return pool[lookIndex % pool.length];
  }
  final pool = isWoman
      ? const [
        CampusPortraitLook.f03,
        CampusPortraitLook.f01,
        CampusPortraitLook.f06,
        CampusPortraitLook.f07,
        CampusPortraitLook.f20,
        ]
      : const [
          CampusPortraitLook.m01,
          CampusPortraitLook.m03,
          CampusPortraitLook.m05,
          CampusPortraitLook.m06,
          CampusPortraitLook.m09,
        ];
  return pool[lookIndex % pool.length];
}

int _defaultNpcHairHex({
  required int code,
  required bool faculty,
  required bool ta,
}) {
  final lookIndex = code ~/ 2;
  if (ta) {
    return _defaultHairColors[
        _taNaturalHairIndices[(lookIndex ~/ 8) % _taNaturalHairIndices.length]];
  }
  final i = (lookIndex ~/ 8) % _defaultHairColors.length;
  final base = _defaultHairColors[i];
  return faculty && (i == 5 || i == 7)
      ? _lerpArgb(base, 0xff7d8a96, .55)
      : base;
}

String canonicalCampusActorKey(String key) {
  if (isCampusSceneOnlyActorKey(key)) return key;
  if (key.startsWith('professor:')) return CampusRun.canonicalContactId(key);
  if (key == 'contact-romance') {
    return 'contact-${CampusClassmateRoster.primaryCrushSlot}';
  }
  final rawId = switch (key) {
    _ when key.startsWith('peer:') => key.substring(5),
    _ when key.startsWith('contact-') => key.substring(8),
    _ => key,
  };
  final id = CampusClassmateRoster.normalizeClassmateSlot(rawId);
  if (CampusClassmateRoster.isCrushSlot(id)) {
    return 'contact-${CampusClassmateRoster.normalizeCrushId(id)}';
  }
  if (CampusClassmateRoster.isDynamicRoommateSlot(id) ||
      campusRecurringContacts.containsKey(id)) {
    return 'contact-$id';
  }
  if (campusPeers.containsKey(id)) return 'peer:$id';
  return key;
}

String? classmateSlotIdFromActorKey(String key) {
  if (key.startsWith('peer:')) {
    final normalized = CampusClassmateRoster.normalizeClassmateSlot(key);
    final canonical = CampusClassmateRoster.normalizeCrushId(normalized);
    return CampusClassmateRoster.isRegisteredSlot(canonical) ? canonical : null;
  }
  if (key.startsWith('contact-')) {
    final raw = CampusClassmateRoster.normalizeClassmateSlot(key.substring(8));
    if (raw == 'crush' || CampusClassmateRoster.crushSlots.contains(raw)) {
      return CampusClassmateRoster.normalizeCrushId(raw);
    }
    if (CampusClassmateRoster.isDynamicRoommateSlot(raw) ||
        campusRecurringContacts.containsKey(raw)) {
      return raw;
    }
  }
  return null;
}

CampusActorProfile _fixedActorProfile(
  String canonicalKey,
  int code,
  CampusPortraitLook portraitLook, {
  bool faculty = false,
  String? staffRole,
}) {
  final palette = campusPortraitPaletteHex(portraitLook);
  return CampusActorProfile(
    canonicalKey: canonicalKey,
    code: code,
    portraitLook: portraitLook,
    skinHex: campusDefaultSkinHex,
    hairHex: _defaultNpcHairHex(code: code, faculty: faculty, ta: false),
    irisHex: palette.iris,
    isWoman: portraitLook.isWoman,
    usePortraitWardrobe: false,
    faculty: faculty,
    staffRole: staffRole,
  );
}

/// Resolves the canonical appearance profile for any registered classmate,
/// crush slot (`crush_1..3`), professor, TA, or ad-hoc scene role.
CampusActorProfile resolveCampusActorProfile(
  CampusRun? run,
  String key, {
  bool? roommateIsWoman,
}) {
  switch (key) {
    case 'npc:community-host':
      return _fixedActorProfile(
        key,
        6243,
        CampusPortraitLook.f11,
        staffRole: 'community-host',
      );
    case 'npc:resident':
      return _fixedActorProfile(
        key,
        6240,
        CampusPortraitLook.m06,
        staffRole: 'resident',
      );
  }

  final canonicalKey = canonicalCampusActorKey(key);
  final sceneOnly = isCampusSceneOnlyActorKey(canonicalKey);
  final professorKey = canonicalKey.startsWith('professor:')
      ? canonicalKey.substring(10)
      : null;
  final faculty = professorKey != null || canonicalKey.startsWith('role:faculty:');
  final isTa = canonicalKey.startsWith('ta:');
  final isAdHocRole = canonicalKey.startsWith('role:');
  final classmateId = classmateSlotIdFromActorKey(canonicalKey);

  final index = sceneOnly
      ? -1
      : professorKey != null
      ? run?.facultyAppearanceSlot(professorKey) ?? -1
      : canonicalKey.startsWith('peer:')
          ? campusPeers.keys.toList().indexOf(canonicalKey.substring(5))
          : canonicalKey.startsWith('contact-')
              ? CampusClassmateRoster.canonicalSlots.indexOf(
                  classmateId == CampusClassmateRoster.primaryCrushSlot
                      ? 'crush'
                      : classmateId ?? canonicalKey.substring(8),
                )
              : -1;
  final slot = index < 0
      ? 1024 + _actorProfileHash(canonicalKey) % 175000
      : (canonicalKey.startsWith('contact-') ? 128 : 0) + index;
  final seed = run?.seed ?? 306;
  final roleOffset = faculty ? 271 : (isTa ? 137 : 0);
  final baseCode =
      ((seed % 184320) * 8191 + (slot + roleOffset) * 19741) % 184320;

  // Ad-hoc `role:` actors never draw randomly from the international roster pool.
  final CampusClassmateIdentity? roster = switch (canonicalKey) {
    _ when classmateId != null && run != null =>
      run.classmateIdentity(classmateId),
    _ when classmateId != null => CampusClassmateRoster.assignSlot(
        seed,
        classmateId,
        roommateIsWoman: roommateIsWoman,
      ),
    _ when canonicalKey.startsWith('story-person:') =>
      CampusClassmateRoster.lookup(canonicalKey.substring(13)),
    _ when canonicalKey.startsWith('speaker:') =>
      CampusClassmateRoster.lookup(canonicalKey.substring(8)),
    _ => null,
  };

  final contactLookupKey =
      sceneOnly ? null : classmateId ?? (faculty ? canonicalKey : null);
  final customLook =
      contactLookupKey == null ? null : run?.customLookFor(contactLookupKey);
  final CampusContactSpriteOverride? spriteOverride = contactLookupKey == null ? null : run?.customSpriteFor(contactLookupKey);
  final customPortrait =
      contactLookupKey == null ? null : run?.customPortraitFor(contactLookupKey);
  final hasCustomPortrait = customPortrait != null && customPortrait.isValid;

  final hasSpriteOverride =
      spriteOverride != null && !spriteOverride.isEmpty;
  final enforcedRoommateWoman = classmateId != null &&
          run?.playerIsWoman != null &&
          (run!.isCurrentRoommate(classmateId) ||
              CampusClassmateRoster.isRoommateSlot(classmateId))
      ? run.playerIsWoman
      : null;
  final genderOverride =
      enforcedRoommateWoman ??
          (contactLookupKey == null
              ? null
              : run?.contactGenderOverrideIsWoman(canonicalKey));
  final authoredWoman = genderOverride ??
      (faculty
          ? customLook?.isWoman ??
              customPortrait?.generatedSprite?.isWoman ??
              (professorKey == null ? null : CampusRun.builtInFacultyIsWoman(professorKey))
          : customLook?.isWoman ??
              customPortrait?.generatedSprite?.isWoman ??
          (classmateId == 'roommate' && run?.playerIsWoman == null
              ? roommateIsWoman ?? roster?.isWoman
              : roster?.isWoman));
  final heritage = professorKey != null
      ? CampusFacultyRoster.heritageFor(professorKey)
      : isAdHocRole
          ? CampusNpcHeritage.eastAsian
          : roster?.heritage;

  final code = authoredWoman == null
      ? baseCode
      : (baseCode ~/ 2) * 2 + (authoredWoman ? 1 : 0);
  final resolvedWoman = code.isOdd;
  final isIntl = heritage?.isInternational ?? false;
  final isFeaturedEastAsianPeer = !isIntl &&
      const {'peer:maya', 'peer:yan', 'peer:che'}.contains(canonicalKey);
  final usePortraitWardrobe =
      !hasSpriteOverride && (customLook != null || isFeaturedEastAsianPeer);

  final portraitLook = (genderOverride != null &&
          customLook != null &&
          customLook.isWoman != genderOverride
      ? null
      : customLook) ??
      switch (canonicalKey) {
        'professor:mock-interviewer' || 'npc:clerk' => null,
        'peer:maya' ||
        'peer:he' ||
        'peer:yan' ||
        'peer:che' =>
          _resolveNamedPeerPortrait(
            canonicalKey,
            seed,
            isWoman: resolvedWoman,
          ),
        'npc:guard' => CampusPortraitLook.m06,
        'npc:familiar' => CampusPortraitLook.f06,
        'npc:passerby' => CampusPortraitLook.f03,
        'npc:seller' => CampusPortraitLook.m05,
        _ => campusDefaultPortraitForRole(
            code: code,
            faculty: faculty,
            ta: isTa,
            isWoman: resolvedWoman,
          ),
      };

  final npcAppearance = switch (canonicalKey) {
    'professor:mock-interviewer' => CampusNpcAppearance.interviewer,
    'npc:clerk' => CampusNpcAppearance.shopClerk,
    _ => null,
  };
  final palette =
      npcAppearance?.palette ?? campusPortraitPaletteHex(portraitLook!);
  final usesHeritage =
      customLook == null && !hasSpriteOverride && !hasCustomPortrait && isIntl;
  final lookIndex = code ~/ 2;

  final skinHex = (customLook != null || usePortraitWardrobe)
      ? palette.skin
      : usesHeritage
          ? heritage!.skinHex
          : campusDefaultSkinHex;
  final hairHex = spriteOverride?.hairColorHex ??
      npcAppearance?.hair ??
      (usePortraitWardrobe
          ? palette.hair
          : usesHeritage
              ? () {
                  final base = heritage!
                      .hairHexes[(lookIndex ~/ 8) % heritage.hairHexes.length];
                  return faculty ? _lerpArgb(base, 0xff9aa0a6, .28) : base;
                }()
              : _defaultNpcHairHex(code: code, faculty: faculty, ta: isTa));
  final irisHex =
      npcAppearance?.iris ?? (usesHeritage ? heritage!.irisHex : palette.iris);

  final isActiveRoommate = classmateId != null
      ? (run != null
          ? run.isCurrentRoommate(classmateId)
          : canonicalKey == 'contact-roommate')
      : canonicalKey == 'contact-roommate';
  final staffRole = isActiveRoommate
      ? 'roommate'
      : canonicalKey.startsWith('npc:')
          ? canonicalKey.substring(4)
          : null;

  return CampusActorProfile(
    canonicalKey: canonicalKey,
    code: code,
    portraitLook: portraitLook,
    skinHex: skinHex,
    hairHex: hairHex,
    irisHex: irisHex,
    isWoman: npcAppearance?.isWoman ?? portraitLook!.isWoman,
    usePortraitWardrobe: usePortraitWardrobe,
    npcAppearance: npcAppearance,
    faculty: faculty,
    ta: isTa,
    heritage: heritage,
    customLook: customLook,
    staffRole: staffRole,
    rosterEnName: roster?.en,
    spriteOverride: spriteOverride,
    customPortrait: hasCustomPortrait ? customPortrait : null,
  );
}
