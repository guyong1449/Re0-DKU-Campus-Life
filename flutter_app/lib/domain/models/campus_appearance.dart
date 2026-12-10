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

class CampusCustomPortrait {
  const CampusCustomPortrait({
    required this.avatarPath,
    required this.bustPath,
    required this.sourcePath,
    required this.paletteColors,
  });

  final String avatarPath;
  final String bustPath;
  final String sourcePath;
  final List<int> paletteColors;

  bool get isValid => avatarPath.isNotEmpty && bustPath.isNotEmpty;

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
      avatarPath: value['avatarPath'] is String ? value['avatarPath'] as String : '',
      bustPath: value['bustPath'] is String ? value['bustPath'] as String : '',
      sourcePath: value['sourcePath'] is String ? value['sourcePath'] as String : '',
      paletteColors: List.unmodifiable(palette),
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
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CampusCustomPortrait) return false;
    if (avatarPath != other.avatarPath ||
        bustPath != other.bustPath ||
        sourcePath != other.sourcePath ||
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

  bool get hasCustomPortrait => customPortrait?.isValid == true;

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
  ]) =>
      CampusAppearance(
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
        customPortrait: clearCustom ? null : customPortrait,
      );

  CampusAppearance withCustomPortrait(CampusCustomPortrait? custom) =>
      CampusAppearance(
        character: character,
        hoodie: hoodie,
        scarf: scarf,
        hair: hair,
        outerwear: outerwear,
        restingFace: restingFace,
        portraitLook: portraitLook,
        portraitFrame: portraitFrame,
        idleFaceFrame: idleFaceFrame,
        customPortrait: custom?.isValid == true ? custom : null,
      );

  CampusAppearance clearCustomPortrait() => withCustomPortrait(null);

  factory CampusAppearance.fromJson(Object? value) {
    if (value is! Map) return const CampusAppearance();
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
      customPortrait: CampusCustomPortrait.tryFromJson(value['customPortrait']),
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
      };
}
