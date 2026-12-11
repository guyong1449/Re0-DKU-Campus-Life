part 'campus_portrait_look.dart';

enum CampusSkinTone {
  light('Light skin', '浅肤色'),
  tan('Tan skin', '小麦肤色'),
  deep('Deep skin', '深肤色');

  const CampusSkinTone(this.english, this.chinese);
  final String english;
  final String chinese;
}

enum CampusCharacter {
  brunet(CampusSkinTone.light, 'Brown hair · brown eyes', '棕发 · 棕瞳'),
  blond(CampusSkinTone.light, 'Blond hair · blue eyes', '金发 · 蓝瞳'),
  tan(CampusSkinTone.tan, 'Black hair · brown eyes', '黑发 · 棕瞳'),
  bubblegum(CampusSkinTone.light, 'Pink hair · blue eyes', '粉发 · 蓝瞳'),
  black(CampusSkinTone.deep, 'Black hair · brown eyes', '黑发 · 棕瞳');

  const CampusCharacter(this.skinTone, this.english, this.chinese);
  final CampusSkinTone skinTone;
  final String english;
  final String chinese;

  String get assetPrefix => this == brunet ? '' : '$name/';
}

enum CampusHoodie {
  cocoa('Original outfit', '原装搭配'),
  americano('Americano', '美式咖啡'),
  blue('Blue', '蓝色'),
  darkPowder('Dark Powder', '深粉'),
  forest('Forest', '森林绿'),
  gorhibow('Gorhibow', '渐彩'),
  gothica('Gothica', '哥特黑'),
  gothiple('Gothiple', '哥特紫'),
  necco('Necco', '糖果色'),
  sand('Sand', '沙色'),
  sterillo('Sterillo', '素色'),
  yurio('Yurio', '尤里配色');

  const CampusHoodie(this.english, this.chinese);
  final String english;
  final String chinese;
  String get layer => 'hoodie_${name.toLowerCase()}';
}

enum CampusScarf {
  none('None', '不戴'),
  americana('Americana', '美式撞色'),
  black('Black', '黑色'),
  brown('Brown', '棕色'),
  buttermilk('Buttermilk', '奶油色'),
  caramel('Caramel', '焦糖色'),
  cobalt('Cobalt', '钴蓝'),
  darkBlue('Dark blue', '深蓝'),
  electricRainbow('Electric rainbow', '亮彩虹'),
  fuchsia('Fuchsia', '玫红'),
  green('Green', '绿色'),
  greenTea('Green tea', '抹茶绿'),
  indigo('Indigo', '靛蓝'),
  lavender('Lavender', '薰衣草紫'),
  offWhite('Off-white', '米白'),
  pastelRainbow('Pastel rainbow', '淡彩虹'),
  pink('Pink', '粉色'),
  pinkGora('Pink Gora', '撞色粉'),
  pumpkinSpice('Pumpkin spice', '南瓜橙'),
  purple('Purple', '紫色'),
  red('Red', '红色'),
  sunsetWine('Sunset wine', '暮色酒红'),
  sunSnow('Sun and snow', '日光雪色'),
  tieDye('Tie-dye', '扎染');

  const CampusScarf(this.english, this.chinese);
  final String english;
  final String chinese;
  String get layer => 'scarf_${name.toLowerCase()}';
}

enum CampusHair {
  original('Original', '原版'),
  sidePart('Side part · Men', '侧分短发 · 男款'),
  cropped('Textured crop · Men', '短碎发 · 男款'),
  curls('Soft curls · Men', '蓬松卷发 · 男款'),
  sweptBack('Brushed back · Men', '后梳短发 · 男款'),
  bob('Chin-length bob · Women', '齐下巴波波头 · 女款'),
  waves('Loose waves · Women', '披肩波浪 · 女款'),
  lowPony('Low ponytail · Women', '侧低马尾 · 女款'),
  twinBuns('Twin buns · Women', '双丸子头 · 女款');

  const CampusHair(this.english, this.chinese);
  final String english;
  final String chinese;
  bool get hasBack => this == waves || this == lowPony || this == bob;
}

enum CampusOuterwear {
  none('None', '不加外衣'),
  varsity('Varsity jacket', '棒球夹克'),
  denim('Denim jacket', '牛仔外套'),
  cardigan('Knit cardigan', '针织开衫'),
  labCoat('Lab coat', '实验白外套'),
  windbreaker('Windbreaker', '拼色防风衣');

  const CampusOuterwear(this.english, this.chinese);
  final String english;
  final String chinese;
}

enum CampusExpression {
  neutral('neutral', ('Calm', '平静睁眼')),
  talk('talk', ('Speaking', '睁眼说话')),
  smile('smile', ('Gentle smile', '睁眼轻笑')),
  laugh('laugh', ('Laughing', '爽朗地笑')),
  happySmile('happy', ('Happy smile', '开心闭眼笑')),
  happyLaugh('happylaugh', ('Happy laugh', '开心大笑')),
  resignedSmile('relieved', ('Wry smile', '释然地笑')),
  resignedLaugh('resignedlaugh', ('Wry laugh', '无奈地笑出声')),
  angry('angry', ('Annoyed', '生气皱眉')),
  angryTalk('angrytalk', ('Protesting', '生气地说话')),
  blush('blush', ('Blushing', '害羞脸红')),
  blushHappyLaugh('blushhappylaugh', ('Blushing with joy', '脸红开心大笑')),
  blushHappySmile('blushhappysmile', ('Beaming bashfully', '脸红开心微笑')),
  blushLaugh('blushlaugh', ('Bashful laugh', '害羞地笑出声')),
  blushSmile('blushsmile', ('Bashful smile', '脸红轻笑')),
  blushTalk('blushtalk', ('Speaking bashfully', '脸红地说话')),
  challengingLaugh('challenginglaugh', ('Playful victory laugh', '得意地笑出声')),
  challengingSmile('challengingsmile', ('Competitive grin', '跃跃欲试的笑')),
  flustered('flustered', ('Flustered', '手足无措')),
  flusteredLaugh('flusteredlaugh', ('Awkward laugh', '尴尬地笑出声')),
  flusteredSmile('flusteredsmile', ('Awkward smile', '尴尬微笑')),
  flusteredTalk('flusteredtalk', ('Stumbling for words', '慌张地接话')),
  sad('sad', ('Disappointed', '失落')),
  sadTalk('sadtalk', ('Speaking sadly', '失落地说话')),
  scared('scared', ('Alarmed', '被吓到')),
  scaredLaugh('scaredlaugh', ('Laughing after a scare', '惊魂未定地笑出声')),
  scaredSmile('scaredsmile', ('Shaken smile', '受惊后勉强微笑')),
  scaredTalk('scaredtalk', ('Speaking in alarm', '惊慌地说话')),
  surprised('surprised', ('Surprised', '意外睁大眼')),
  surprisedSmile('surprisedsmile', ('Pleasantly surprised', '惊喜微笑')),
  surprisedTalk('surprisedtalk', ('Exclaiming in surprise', '惊讶地开口')),
  surprisedLaugh('surrpisedlaugh', ('Startled into laughing', '又惊又笑')),
  sweat('sweat', ('Under pressure', '紧张冒汗')),
  sweatLaugh('sweatlaugh', ('Nervous laugh', '冒汗地笑出声')),
  sweatSmile('sweatsmile', ('Relieved under pressure', '冒汗后松口气')),
  sweatTalk('sweattalk', ('Speaking under pressure', '边冒汗边说话')),
  embarrassedLaughClosed(
      'embarrassedlaughclosed', ('Eyes-closed awkward laugh', '尴尬得闭眼笑出声')),
  embarrassedSmileClosed(
      'embarrassedsmileclosed', ('Eyes-closed awkward smile', '尴尬地闭眼微笑')),
  furious('vangry', ('Furious', '气得皱眉')),
  furiousTalk('vangrytalk', ('Angry protest', '强烈地抱怨')),
  furiousLaugh('vangrylaugh', ('Frustrated laugh', '气得笑出声')),
  furiousLaughClosed(
      'vangrylaughclosed', ('Eyes-closed frustrated laugh', '气得闭眼笑出声')),
  furiousSmile('vangrysmile', ('Tense smile', '带着火气的笑')),
  furiousSmileClosed(
      'vangrysmileclosed', ('Eyes-closed tense smile', '憋着火闭眼微笑')),
  furiousPoliteLaugh(
      'vangrypolitelaugh', ('Polite laugh through frustration', '压着火气客套地笑出声')),
  furiousPoliteSmile(
      'vangrypolitesmile', ('Polite smile through frustration', '压着火气客套微笑')),
  worriedSweat('worriedsweat', ('Worried and sweating', '担心得冒汗')),
  worriedSweatTalk('worriedsweattalk', ('Worried speech', '担心得冒汗地说话')),
  sadLaugh('sadlaugh', ('Laughing off a disappointment', '失落地笑出声')),
  sadSmile('sadsmile', ('Disappointed smile', '有点失落的微笑')),
  seriousLaugh('seriouslaugh', ('Getting serious with a laugh', '较真地笑出声')),
  seriousSmile('serioussmile', ('A determined smile', '认真而坚定的笑')),
  triumphant('reaction_triumphant', ('Thrilled', '喜出望外')),
  focused('reaction_focused', ('Focused', '认真投入')),
  refreshed('reaction_refreshed', ('Refreshed', '精神好多了')),
  tired('reaction_tired', ('Tired', '疲惫')),
  dismayed('reaction_dismayed', ('Dismayed', '心里一沉')),
  moved('reaction_moved', ('Moved to tears', '感动含泪'));

  const CampusExpression(this.asset, this.label);
  final String asset;
  final (String, String) label;
}

enum CampusPlayerSpriteMode {
  defaultLook,
  fromPortrait,
  custom,
}

enum CampusGlassesShape {
  round,
  square,
  oval,
  rectangular,
  lowerRim,
  tintedRectangle,
  dShape,
  softSquare;

  static const defaultShape = square;
}

enum CampusSpriteHairGroup {
  shared,
  buzz,
  long;

  static CampusSpriteHairGroup of(String? style) => switch (style) {
        'shaved' || 'closeCrop' || 'crewCut' => buzz,
        'waves' || 'straightLong' || 'ribbon' || 'sideLock' ||
        'looseCurls' || 'lowPony' || 'highPony' || 'topBun' ||
        'sideBraid' || 'twinTails' || 'halfUp' => long,
        _ => shared,
      };

  /// Filters automatic presets by the character settings and detected length.
  static String suggest(
    String style, {
    required bool? targetIsWoman,
    bool hasExtendedHair = false,
  }) {
    if (targetIsWoman != false) return of(style) == buzz ? 'neat' : style;
    if (hasExtendedHair) return style;
    return switch (style) {
      'curtainBob' || 'straightLong' => 'softPart',
      'sideBob' || 'asymBob' || 'tuckedBob' || 'sideLock' => 'slightPart',
      'roundBob' || 'bluntBob' || 'ribbon' || 'twinTails' => 'neat',
      'waves' || 'curledBob' || 'looseCurls' => 'curlyCrop',
      'lowPony' || 'highPony' || 'topBun' || 'sideBraid' || 'halfUp' => 'slickedBack',
      _ => style,
    };
  }
}

enum CampusFacialHair {
  none('None', '无胡须'),
  mustache('Mustache', '上唇胡'),
  shortBeard('Chin stubble', '下巴短胡'),
  fullBeard('Chin stubble and mustache', '下巴短胡和上唇胡'),
  goatee('Goatee', '山羊胡'),
  jawStubble('Jaw stubble', '下颌胡茬');

  const CampusFacialHair(this.english, this.chinese);
  final String english;
  final String chinese;
}

/// Customizable or portrait-derived chibi sprite appearance for the player.
class CampusSpriteCustomization {
  const CampusSpriteCustomization({
    this.hairStyle,
    this.hairColorHex,
    this.skinColorHex,
    this.irisColorHex,
    this.clothes,
    this.shirtColorHex,
    this.collarColorHex,
    this.bag,
    this.glasses,
    this.glassesShape,
    this.facialHair,
    this.isWoman,
  });

  final String? hairStyle;
  final int? hairColorHex;
  final int? skinColorHex;
  final int? irisColorHex;
  final String? clothes;
  final int? shirtColorHex;
  final int? collarColorHex;
  final String? bag;
  final bool? glasses;
  final CampusGlassesShape? glassesShape;
  final CampusFacialHair? facialHair;
  final bool? isWoman;

  bool get isEmpty =>
      hairStyle == null &&
      hairColorHex == null &&
      skinColorHex == null &&
      irisColorHex == null &&
      clothes == null &&
      shirtColorHex == null &&
      collarColorHex == null &&
      bag == null &&
      glasses == null &&
      glassesShape == null &&
      facialHair == null &&
      isWoman == null;

  CampusSpriteCustomization copyWith({
    String? hairStyle,
    int? hairColorHex,
    int? skinColorHex,
    int? irisColorHex,
    String? clothes,
    int? shirtColorHex,
    int? collarColorHex,
    String? bag,
    bool? glasses,
    CampusGlassesShape? glassesShape,
    CampusFacialHair? facialHair,
    bool? isWoman,
  }) =>
      CampusSpriteCustomization(
        hairStyle: hairStyle ?? this.hairStyle,
        hairColorHex: hairColorHex ?? this.hairColorHex,
        skinColorHex: skinColorHex ?? this.skinColorHex,
        irisColorHex: irisColorHex ?? this.irisColorHex,
        clothes: clothes ?? this.clothes,
        shirtColorHex: shirtColorHex ?? this.shirtColorHex,
        collarColorHex: collarColorHex ?? this.collarColorHex,
        bag: bag ?? this.bag,
        glasses: glasses ?? this.glasses,
        glassesShape: glassesShape ?? this.glassesShape,
        facialHair: facialHair ?? this.facialHair,
        isWoman: isWoman ?? this.isWoman,
      );

  static int? _intField(Object? raw) =>
      raw is int ? raw : (raw is num ? raw.toInt() : null);

  static CampusSpriteCustomization? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final parsed = CampusSpriteCustomization(
      hairStyle:
          value['hairStyle'] is String ? value['hairStyle'] as String : null,
      hairColorHex: _intField(value['hairColorHex']),
      skinColorHex: _intField(value['skinColorHex']),
      irisColorHex: _intField(value['irisColorHex']),
      clothes: value['clothes'] is String ? value['clothes'] as String : null,
      shirtColorHex: _intField(value['shirtColorHex']),
      collarColorHex: _intField(value['collarColorHex']),
      bag: value['bag'] is String ? value['bag'] as String : null,
      glasses: value['glasses'] is bool ? value['glasses'] as bool : null,
      glassesShape:
          CampusGlassesShape.values.asNameMap()[value['glassesShape']],
      facialHair: CampusFacialHair.values.asNameMap()[value['facialHair']],
      isWoman: value['isWoman'] is bool ? value['isWoman'] as bool : null,
    );
    return parsed.isEmpty ? null : parsed;
  }

  Map<String, Object?> toJson() => {
        if (hairStyle != null) 'hairStyle': hairStyle,
        if (hairColorHex != null) 'hairColorHex': hairColorHex,
        if (skinColorHex != null) 'skinColorHex': skinColorHex,
        if (irisColorHex != null) 'irisColorHex': irisColorHex,
        if (clothes != null) 'clothes': clothes,
        if (shirtColorHex != null) 'shirtColorHex': shirtColorHex,
        if (collarColorHex != null) 'collarColorHex': collarColorHex,
        if (bag != null) 'bag': bag,
        if (glasses != null) 'glasses': glasses,
        if (glassesShape != null) 'glassesShape': glassesShape!.name,
        if (facialHair != null) 'facialHair': facialHair!.name,
        if (isWoman != null) 'isWoman': isWoman,
      };

  @override
  bool operator ==(Object other) =>
      other is CampusSpriteCustomization &&
      other.hairStyle == hairStyle &&
      other.hairColorHex == hairColorHex &&
      other.skinColorHex == skinColorHex &&
      other.irisColorHex == irisColorHex &&
      other.clothes == clothes &&
      other.shirtColorHex == shirtColorHex &&
      other.collarColorHex == collarColorHex &&
      other.bag == bag &&
      other.glasses == glasses &&
      other.glassesShape == glassesShape &&
      other.facialHair == facialHair &&
      other.isWoman == isWoman;

  @override
  int get hashCode => Object.hash(
        hairStyle,
        hairColorHex,
        skinColorHex,
        irisColorHex,
        clothes,
        shirtColorHex,
        collarColorHex,
        bag,
        glasses,
        glassesShape,
        facialHair,
        isWoman,
      );
}

class CampusCustomPortrait {
  const CampusCustomPortrait({
    required this.avatarPath,
    required this.bustPath,
    required this.sourcePath,
    required this.paletteColors,
    this.generatedSprite,
    this.preferDefaultSprite = false,
    this.label,
    this.packName,
    this.packEntryKey,
    this.sourceDigest,
    this.packRevision = 1,
  });

  final String avatarPath;
  final String bustPath;
  final String sourcePath;
  final List<int> paletteColors;
  final CampusSpriteCustomization? generatedSprite;
  final bool preferDefaultSprite;
  final String? label;
  final String? packName;
  final String? packEntryKey;
  final String? sourceDigest;
  final int packRevision;

  bool get isValid => avatarPath.isNotEmpty && bustPath.isNotEmpty;

  CampusCustomPortrait copyWith({
    String? avatarPath,
    String? bustPath,
    String? sourcePath,
    List<int>? paletteColors,
    CampusSpriteCustomization? generatedSprite,
    bool? preferDefaultSprite,
    String? label,
    String? sourceDigest,
  }) =>
      CampusCustomPortrait(
        avatarPath: avatarPath ?? this.avatarPath,
        bustPath: bustPath ?? this.bustPath,
        sourcePath: sourcePath ?? this.sourcePath,
        paletteColors: paletteColors ?? this.paletteColors,
        generatedSprite: generatedSprite ?? this.generatedSprite,
        preferDefaultSprite: preferDefaultSprite ?? this.preferDefaultSprite,
        label: label ?? this.label,
        packName: packName,
        packEntryKey: packEntryKey,
        sourceDigest: sourceDigest ?? this.sourceDigest,
        packRevision: packRevision,
      );

  factory CampusCustomPortrait.fromJson(Object? value) {
    if (value is! Map) {
      return const CampusCustomPortrait(
        avatarPath: '',
        bustPath: '',
        sourcePath: '',
        paletteColors: [],
      );
    }
    final rawPalette = value['paletteColors'];
    final palette = <int>[
      if (rawPalette is List)
        for (final item in rawPalette)
          if (item is int) item else if (item is num) item.toInt(),
    ];
    return CampusCustomPortrait(
      avatarPath:
          value['avatarPath'] is String ? value['avatarPath'] as String : '',
      bustPath: value['bustPath'] is String ? value['bustPath'] as String : '',
      sourcePath:
          value['sourcePath'] is String ? value['sourcePath'] as String : '',
      paletteColors: List.unmodifiable(palette),
      generatedSprite:
          CampusSpriteCustomization.tryFromJson(value['generatedSprite']),
      preferDefaultSprite: value['preferDefaultSprite'] == true,
      label: value['label'] is String ? value['label'] as String : null,
      packName:
          value['packName'] is String ? value['packName'] as String : null,
      packEntryKey: value['packEntryKey'] is String
          ? value['packEntryKey'] as String
          : null,
      sourceDigest: value['sourceDigest'] is String
          ? value['sourceDigest'] as String
          : null,
      packRevision:
          value['packRevision'] is int ? value['packRevision'] as int : 1,
    );
  }

  static CampusCustomPortrait? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final parsed = CampusCustomPortrait.fromJson(value);
    return parsed.isValid ? parsed : null;
  }

  Map<String, Object?> toJson() => {
        'avatarPath': avatarPath,
        'bustPath': bustPath,
        'sourcePath': sourcePath,
        'paletteColors': paletteColors,
        if (preferDefaultSprite) 'preferDefaultSprite': true,
        if (label != null) 'label': label,
        if (packName != null) 'packName': packName,
        if (packEntryKey != null) 'packEntryKey': packEntryKey,
        if (sourceDigest != null) 'sourceDigest': sourceDigest,
        if (packRevision > 1) 'packRevision': packRevision,
        if (generatedSprite != null && !generatedSprite!.isEmpty)
          'generatedSprite': generatedSprite!.toJson(),
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CampusCustomPortrait) return false;
    if (avatarPath != other.avatarPath ||
        bustPath != other.bustPath ||
        sourcePath != other.sourcePath ||
        preferDefaultSprite != other.preferDefaultSprite ||
        label != other.label ||
        packName != other.packName ||
        packEntryKey != other.packEntryKey ||
        sourceDigest != other.sourceDigest ||
        packRevision != other.packRevision ||
        generatedSprite != other.generatedSprite ||
        paletteColors.length != other.paletteColors.length) {
      return false;
    }
    for (var i = 0; i < paletteColors.length; i++) {
      if (paletteColors[i] != other.paletteColors[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        avatarPath,
        bustPath,
        sourcePath,
        preferDefaultSprite,
        label,
        packName,
        packEntryKey,
        sourceDigest,
        packRevision,
        generatedSprite,
        Object.hashAll(paletteColors),
      );
}

class CampusAppearance {
  const CampusAppearance({
    this.character = CampusCharacter.brunet,
    this.hoodie = CampusHoodie.cocoa,
    this.scarf = CampusScarf.none,
    this.hair = CampusHair.original,
    this.outerwear = CampusOuterwear.none,
    this.restingFace = CampusExpression.smile,
    this.portraitLook,
    this.portraitFrame,
    this.idleFaceFrame,
    this.customPortrait,
    this.spriteMode = CampusPlayerSpriteMode.defaultLook,
    this.customSprite,
    this.customSpritesByLook = const {},
  });

  final CampusCharacter character;
  final CampusHoodie hoodie;
  final CampusScarf scarf;
  final CampusHair hair;
  final CampusOuterwear outerwear;
  final CampusExpression restingFace;
  final CampusPortraitLook? portraitLook;
  final CampusPortraitFrame? portraitFrame;
  final CampusPortraitFrame? idleFaceFrame;
  final CampusCustomPortrait? customPortrait;
  final CampusPlayerSpriteMode spriteMode;
  final CampusSpriteCustomization? customSprite;
  final Map<String, CampusSpriteCustomization> customSpritesByLook;

  bool get hasCustomPortrait => customPortrait?.isValid == true;

  /// Active portrait key for per-look sprite memory:
  /// `'custom'` when using a custom portrait, otherwise `look.name`.
  String get activeLookKey => hasCustomPortrait ? 'custom' : look.name;

  /// Effective chibi sprite override resolved from [spriteMode]:
  /// - `defaultLook`: `null` (use the built-in look's default sprite)
  /// - `fromPortrait`: portrait-derived sprite when available
  /// - `custom`: player-tuned sprite (falling back to portrait-derived)
  CampusSpriteCustomization? get effectiveSprite => switch (spriteMode) {
        CampusPlayerSpriteMode.defaultLook => null,
        CampusPlayerSpriteMode.fromPortrait => customPortrait?.generatedSprite,
        CampusPlayerSpriteMode.custom =>
          (customSprite != null && !customSprite!.isEmpty)
              ? customSprite
              : customPortrait?.generatedSprite,
      };

  CampusPortraitLook get look =>
      portraitLook ??
      switch (character) {
        CampusCharacter.brunet => CampusPortraitLook.m16,
        CampusCharacter.blond => CampusPortraitLook.m01,
        CampusCharacter.tan => CampusPortraitLook.m03,
        CampusCharacter.bubblegum => CampusPortraitLook.f11,
        CampusCharacter.black => CampusPortraitLook.f01,
      };

  CampusPortraitFrame get preferredIdleFace =>
      look.idleFaceChoices.containsKey(idleFaceFrame)
          ? idleFaceFrame!
          : look.welcomeSmileFrame;

  CampusAppearance withIdleFace(CampusPortraitFrame frame) {
    final valid = look.idleFaceChoices.containsKey(frame);
    return CampusAppearance(
      character: character,
      hoodie: hoodie,
      scarf: scarf,
      hair: hair,
      outerwear: outerwear,
      restingFace: restingFace,
      portraitLook: portraitLook,
      portraitFrame: valid ? frame : look.welcomeSmileFrame,
      idleFaceFrame: valid ? frame : null,
      customPortrait: customPortrait,
      spriteMode: spriteMode,
      customSprite: customSprite,
      customSpritesByLook: customSpritesByLook,
    );
  }

  CampusPortraitFrame frameFor([CampusExpression? expression]) =>
      expression == null
          ? portraitFrame ?? preferredIdleFace
          : look.frameFor(expression);

  CampusAppearance withPortrait(
    CampusPortraitLook look, [
    CampusPortraitFrame? frame,
    bool clearCustom = false,
  ]) {
    final prevKey = activeLookKey;
    final nextCustomPortrait = clearCustom ? null : customPortrait;
    final nextHasCustom = nextCustomPortrait?.isValid == true;
    final nextKey = nextHasCustom ? 'custom' : look.name;
    final nextByLook =
        Map<String, CampusSpriteCustomization>.from(customSpritesByLook);
    if (customSprite != null && !customSprite!.isEmpty) {
      nextByLook[prevKey] = customSprite!;
    }
    final CampusPlayerSpriteMode nextMode;
    final CampusSpriteCustomization? nextSprite;
    if (nextKey != prevKey) {
      final restored = nextByLook[nextKey];
      if (restored != null && !restored.isEmpty) {
        nextMode = CampusPlayerSpriteMode.custom;
        nextSprite = restored;
      } else {
        nextMode = nextHasCustom &&
                nextCustomPortrait!.generatedSprite != null &&
                !nextCustomPortrait.preferDefaultSprite
            ? CampusPlayerSpriteMode.fromPortrait
            : CampusPlayerSpriteMode.defaultLook;
        nextSprite = null;
      }
    } else {
      nextMode =
          clearCustom && spriteMode == CampusPlayerSpriteMode.fromPortrait
              ? CampusPlayerSpriteMode.defaultLook
              : spriteMode;
      nextSprite = customSprite;
    }
    return CampusAppearance(
      character: character,
      hoodie: hoodie,
      scarf: scarf,
      hair: hair,
      outerwear: outerwear,
      restingFace: restingFace,
      portraitLook: look,
      idleFaceFrame: look == this.look
          ? (idleFaceFrame ?? look.welcomeSmileFrame)
          : look.welcomeSmileFrame,
      portraitFrame: frame ?? look.welcomeSmileFrame,
      customPortrait: nextCustomPortrait,
      spriteMode: nextMode,
      customSprite: nextSprite,
      customSpritesByLook:
          nextByLook.isEmpty ? const {} : Map.unmodifiable(nextByLook),
    );
  }

  CampusAppearance withCustomPortrait(
    CampusCustomPortrait? custom, {
    bool autoApplyGeneratedSprite = true,
  }) {
    final prevKey = activeLookKey;
    final valid = custom?.isValid == true ? custom : null;
    final generated = valid?.generatedSprite;
    final nextKey = valid != null ? 'custom' : look.name;
    final nextByLook =
        Map<String, CampusSpriteCustomization>.from(customSpritesByLook);
    if (customSprite != null && !customSprite!.isEmpty) {
      nextByLook[prevKey] = customSprite!;
    }
    final CampusPlayerSpriteMode nextMode;
    final CampusSpriteCustomization? nextSprite;
    if (valid == null) {
      final restored = nextKey != prevKey ? nextByLook[nextKey] : customSprite;
      if (restored != null && !restored.isEmpty) {
        nextMode = CampusPlayerSpriteMode.custom;
        nextSprite = restored;
      } else {
        nextMode = spriteMode == CampusPlayerSpriteMode.fromPortrait ||
                nextKey != prevKey
            ? CampusPlayerSpriteMode.defaultLook
            : spriteMode;
        nextSprite = null;
      }
    } else {
      final restoredCustom = nextKey != prevKey ? nextByLook['custom'] : customSprite;
      if (valid.preferDefaultSprite) {
        nextMode = CampusPlayerSpriteMode.defaultLook;
        nextSprite = restoredCustom;
      } else if (autoApplyGeneratedSprite && generated != null) {
        nextMode = CampusPlayerSpriteMode.fromPortrait;
        nextSprite = generated;
        if (!generated.isEmpty) {
          nextByLook['custom'] = generated;
        }
      } else if (restoredCustom != null && !restoredCustom.isEmpty) {
        nextMode = CampusPlayerSpriteMode.custom;
        nextSprite = restoredCustom;
      } else {
        nextMode = spriteMode;
        nextSprite = generated ?? restoredCustom;
      }
    }
    return CampusAppearance(
      character: character,
      hoodie: hoodie,
      scarf: scarf,
      hair: hair,
      outerwear: outerwear,
      restingFace: restingFace,
      portraitLook: portraitLook,
      portraitFrame: portraitFrame,
      idleFaceFrame: idleFaceFrame,
      customPortrait: valid,
      spriteMode: nextMode,
      customSprite: nextSprite,
      customSpritesByLook:
          nextByLook.isEmpty ? const {} : Map.unmodifiable(nextByLook),
    );
  }

  CampusAppearance withSpriteConfig({
    CampusPlayerSpriteMode? spriteMode,
    CampusSpriteCustomization? customSprite,
    bool clearCustomSprite = false,
  }) {
    final nextCustomSprite =
        clearCustomSprite ? null : (customSprite ?? this.customSprite);
    final nextByLook =
        Map<String, CampusSpriteCustomization>.from(customSpritesByLook);
    if (clearCustomSprite || (customSprite != null && customSprite.isEmpty)) {
      nextByLook.remove(activeLookKey);
    } else if (nextCustomSprite != null && !nextCustomSprite.isEmpty) {
      nextByLook[activeLookKey] = nextCustomSprite;
    }
    return CampusAppearance(
      character: character,
      hoodie: hoodie,
      scarf: scarf,
      hair: hair,
      outerwear: outerwear,
      restingFace: restingFace,
      portraitLook: portraitLook,
      portraitFrame: portraitFrame,
      idleFaceFrame: idleFaceFrame,
      customPortrait: customPortrait,
      spriteMode: spriteMode ?? this.spriteMode,
      customSprite: nextCustomSprite,
      customSpritesByLook:
          nextByLook.isEmpty ? const {} : Map.unmodifiable(nextByLook),
    );
  }

  CampusAppearance clearCustomPortrait() => withCustomPortrait(null);

  factory CampusAppearance.fromJson(Object? value) {
    if (value is! Map) return const CampusAppearance();
    final parsedCustom =
        CampusCustomPortrait.tryFromJson(value['customPortrait']);
    final parsedMode =
        CampusPlayerSpriteMode.values.asNameMap()[value['spriteMode']] ??
            (parsedCustom?.generatedSprite != null &&
                    !parsedCustom!.preferDefaultSprite
                ? CampusPlayerSpriteMode.fromPortrait
                : CampusPlayerSpriteMode.defaultLook);
    final rawByLook = value['customSpritesByLook'];
    final parsedByLook = <String, CampusSpriteCustomization>{};
    if (rawByLook is Map) {
      for (final entry in rawByLook.entries) {
        if (entry.key is! String) continue;
        final parsed = CampusSpriteCustomization.tryFromJson(entry.value);
        if (parsed != null && !parsed.isEmpty) {
          parsedByLook[entry.key as String] = parsed;
        }
      }
    }
    return CampusAppearance(
      character: CampusCharacter.values.asNameMap()[value['character']] ??
          CampusCharacter.brunet,
      hoodie: CampusHoodie.values.asNameMap()[value['hoodie']] ??
          CampusHoodie.cocoa,
      scarf: CampusScarf.values.asNameMap()[value['scarf']] ?? CampusScarf.none,
      hair: CampusHair.values.asNameMap()[value['hair']] ?? CampusHair.original,
      outerwear: CampusOuterwear.values.asNameMap()[value['outerwear']] ??
          CampusOuterwear.none,
      restingFace: CampusExpression.values.asNameMap()[value['restingFace']] ??
          CampusExpression.smile,
      portraitLook:
          CampusPortraitLook.values.asNameMap()[value['portraitLook']],
      idleFaceFrame:
          CampusPortraitFrame.values.asNameMap()[value['idleFaceFrame']],
      portraitFrame: CampusPortraitLook.values
              .asNameMap()
              .containsKey(value['portraitLook'])
          ? CampusPortraitFrame.values.asNameMap()[value['portraitFrame']]
          : null,
      customPortrait: parsedCustom,
      spriteMode: parsedMode,
      customSprite:
          CampusSpriteCustomization.tryFromJson(value['customSprite']),
      customSpritesByLook:
          parsedByLook.isEmpty ? const {} : Map.unmodifiable(parsedByLook),
    );
  }

  Map<String, Object?> toJson() => {
        'character': character.name,
        'hoodie': hoodie.name,
        'scarf': scarf.name,
        if (hair != CampusHair.original) 'hair': hair.name,
        if (outerwear != CampusOuterwear.none) 'outerwear': outerwear.name,
        if (restingFace != CampusExpression.smile)
          'restingFace': restingFace.name,
        if (portraitLook != null) 'portraitLook': portraitLook!.name,
        if (portraitFrame != null) 'portraitFrame': portraitFrame!.name,
        if (idleFaceFrame != null) 'idleFaceFrame': idleFaceFrame!.name,
        if (customPortrait != null && customPortrait!.isValid)
          'customPortrait': customPortrait!.toJson(),
        if (spriteMode != CampusPlayerSpriteMode.defaultLook ||
            (customPortrait != null &&
                customPortrait!.isValid &&
                customPortrait!.generatedSprite != null))
          'spriteMode': spriteMode.name,
        if (customSprite != null && !customSprite!.isEmpty)
          'customSprite': customSprite!.toJson(),
        if (customSpritesByLook.isNotEmpty)
          'customSpritesByLook': {
            for (final entry in customSpritesByLook.entries)
              if (!entry.value.isEmpty) entry.key: entry.value.toJson(),
          },
      };
}
