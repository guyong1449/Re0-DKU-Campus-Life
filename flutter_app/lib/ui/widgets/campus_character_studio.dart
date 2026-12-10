import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart' show CampusContactAvatar;
import 'campus_idle_face_picker.dart';
import 'campus_npc_style.dart';
import 'campus_custom_portrait_cropper.dart';
import 'campus_portrait.dart';

/// Shared selectable portrait looks (excluding reserved NPC/faculty portraits).
final List<CampusPortraitLook> campusSelectableStudioLooks =
    CampusPortraitLook.values
        .where((look) => !campusReservedPortraitLooks.contains(look))
        .toList(growable: false);

/// Centralized full-screen studio scaffold (no backdrop shadow AlertDialog).
class CampusStudioScaffold extends StatelessWidget {
  const CampusStudioScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.onSave,
    required this.saveLabel,
    this.saveKey,
    this.saving = false,
  });

  final String title;
  final Widget body;
  final VoidCallback? onSave;
  final String saveLabel;
  final Key? saveKey;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageInk,
      appBar: AppBar(
        backgroundColor: pageInk,
        surfaceTintColor: Colors.transparent,
        title: Text(
          title,
          style: campusHeading.copyWith(fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: saving ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: body,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: panelInk,
          border: Border(top: BorderSide(color: cardLine)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: saving ? null : () => Navigator.of(context).pop(),
                  child: Text(context.choose('Cancel', '取消')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: saveKey,
                  onPressed: saving ? null : onSave,
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(saveLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live preview card showing portrait + active wardrobe/style summary chips.
class CampusStudioPreviewCard extends StatelessWidget {
  const CampusStudioPreviewCard({
    super.key,
    required this.appearance,
    required this.displayName,
    this.subtitle,
    this.previewKey,
    this.showWardrobeTags = true,
  });

  final CampusAppearance appearance;
  final String displayName;
  final String? subtitle;
  final Key? previewKey;
  final bool showWardrobeTags;

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final tags = <String>[
      isZh ? appearance.character.chinese : appearance.character.english,
      if (appearance.hair != CampusHair.original)
        isZh ? appearance.hair.chinese : appearance.hair.english,
      isZh ? appearance.hoodie.chinese : appearance.hoodie.english,
      if (appearance.outerwear != CampusOuterwear.none)
        isZh ? appearance.outerwear.chinese : appearance.outerwear.english,
      if (appearance.scarf != CampusScarf.none)
        isZh ? appearance.scarf.chinese : appearance.scarf.english,
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panelInk,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: surfaceCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderDefault),
            ),
            child: CampusHalfPortrait(
              key: previewKey,
              size: 86,
              appearance: appearance,
              headshot: true,
              interactive: false,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName.trim().isEmpty
                      ? context.choose('Unnamed', '未命名')
                      : displayName.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: gameInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (showWardrobeTags) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final tag in tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: surfaceCardMuted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable portrait look strip with quick gender filter.
class CampusStudioLookPicker extends StatefulWidget {
  const CampusStudioLookPicker({
    super.key,
    required this.selectedLook,
    required this.onSelected,
    this.enabled = true,
    this.includeCurrentReserved = true,
  });

  final CampusPortraitLook selectedLook;
  final ValueChanged<CampusPortraitLook> onSelected;
  final bool enabled;
  final bool includeCurrentReserved;

  @override
  State<CampusStudioLookPicker> createState() => _CampusStudioLookPickerState();
}

class _CampusStudioLookPickerState extends State<CampusStudioLookPicker> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final allLooks = <CampusPortraitLook>[
      for (final look in CampusPortraitLook.values)
        if (!campusReservedPortraitLooks.contains(look) ||
            (widget.includeCurrentReserved && look == widget.selectedLook))
          look,
    ];
    final looks = allLooks.where((look) {
      return switch (_filter) {
        'women' => look.isWoman,
        'men' => !look.isWoman,
        _ => true,
      };
    }).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              context.choose('Portrait Look', '人物立绘'),
              style: const TextStyle(
                color: gameInk,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            for (final (id, en, zh) in const [
              ('all', 'All', '全部'),
              ('women', 'Style A', '女款'),
              ('men', 'Style B', '男款'),
            ])
              Padding(
                padding: const EdgeInsets.only(left: 5),
                child: CampusChoiceChip(
                  label: context.choose(en, zh),
                  selected: _filter == id,
                  onSelected: widget.enabled
                      ? (_) {
                          CampusAudio.playSoftTap();
                          setState(() => _filter = id);
                        }
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: looks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final look = looks[index];
              final selected = look == widget.selectedLook;
              return GestureDetector(
                key: ValueKey('studio-look:${look.name}'),
                onTap: widget.enabled
                    ? () {
                        CampusAudio.playSoftTap();
                        widget.onSelected(look);
                      }
                    : null,
                child: Container(
                  width: 72,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: selected
                        ? Color.lerp(panelInk, seafoam, .18)
                        : surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? seafoam : borderDefault,
                      width: selected ? 2.2 : 1.0,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CampusPortrait(
                      size: 66,
                      appearance: CampusAppearance(portraitLook: look),
                      frame: look.welcomeSmileFrame,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Tabbed wardrobe customizer exposing Hair, Hoodie, Outerwear, Scarf, and Base Style.
class CampusStudioWardrobePicker extends StatefulWidget {
  const CampusStudioWardrobePicker({
    super.key,
    required this.appearance,
    required this.onChanged,
  });

  final CampusAppearance appearance;
  final ValueChanged<CampusAppearance> onChanged;

  @override
  State<CampusStudioWardrobePicker> createState() =>
      _CampusStudioWardrobePickerState();
}

class _CampusStudioWardrobePickerState
    extends State<CampusStudioWardrobePicker> {
  String _category = 'hair';

  CampusAppearance _copyWith({
    CampusCharacter? character,
    CampusHair? hair,
    CampusHoodie? hoodie,
    CampusOuterwear? outerwear,
    CampusScarf? scarf,
  }) =>
      CampusAppearance(
        character: character ?? widget.appearance.character,
        hair: hair ?? widget.appearance.hair,
        hoodie: hoodie ?? widget.appearance.hoodie,
        outerwear: outerwear ?? widget.appearance.outerwear,
        scarf: scarf ?? widget.appearance.scarf,
        restingFace: widget.appearance.restingFace,
        portraitLook: widget.appearance.portraitLook,
        portraitFrame: widget.appearance.portraitFrame,
        idleFaceFrame: widget.appearance.idleFaceFrame,
        customPortrait: widget.appearance.customPortrait,
      );

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final categories = <(String, IconData, String, String)>[
      ('hair', Icons.content_cut_rounded, 'Hair', '发型'),
      ('hoodie', Icons.checkroom_rounded, 'Hoodie', '卫衣'),
      ('outerwear', Icons.dry_cleaning_rounded, 'Outerwear', '外套'),
      ('scarf', Icons.waves_rounded, 'Scarf', '围巾'),
      ('base', Icons.palette_outlined, 'Hair/Skin', '发色肤色'),
    ];

    final chips = <Widget>[
      if (_category == 'hair')
        for (final item in CampusHair.values)
          CampusChoiceChip(
            label: isZh ? item.chinese : item.english,
            selected: widget.appearance.hair == item,
            onSelected: (_) {
              CampusAudio.playSoftTap();
              widget.onChanged(_copyWith(hair: item));
            },
          ),
      if (_category == 'hoodie')
        for (final item in CampusHoodie.values)
          CampusChoiceChip(
            label: isZh ? item.chinese : item.english,
            selected: widget.appearance.hoodie == item,
            onSelected: (_) {
              CampusAudio.playSoftTap();
              widget.onChanged(_copyWith(hoodie: item));
            },
          ),
      if (_category == 'outerwear')
        for (final item in CampusOuterwear.values)
          CampusChoiceChip(
            label: isZh ? item.chinese : item.english,
            selected: widget.appearance.outerwear == item,
            onSelected: (_) {
              CampusAudio.playSoftTap();
              widget.onChanged(_copyWith(outerwear: item));
            },
          ),
      if (_category == 'scarf')
        for (final item in CampusScarf.values)
          CampusChoiceChip(
            label: isZh ? item.chinese : item.english,
            selected: widget.appearance.scarf == item,
            onSelected: (_) {
              CampusAudio.playSoftTap();
              widget.onChanged(_copyWith(scarf: item));
            },
          ),
      if (_category == 'base')
        for (final item in CampusCharacter.values)
          CampusChoiceChip(
            label: isZh
                ? '${item.skinTone.chinese} · ${item.chinese}'
                : '${item.skinTone.english} · ${item.english}',
            selected: widget.appearance.character == item,
            onSelected: (_) {
              CampusAudio.playSoftTap();
              widget.onChanged(_copyWith(character: item));
            },
          ),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panelInk,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.choose('Outfit & Hair', '服装与发型细节'),
            style: const TextStyle(
              color: gameInk,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (id, icon, en, zh) in categories) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      avatar: Icon(
                        icon,
                        size: 15,
                        color: _category == id ? seafoam : softInk,
                      ),
                      label: Text(context.choose(en, zh)),
                      selected: _category == id,
                      showCheckmark: false,
                      onSelected: (_) {
                        CampusAudio.playSoftTap();
                        setState(() => _category = id);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: chips,
          ),
        ],
      ),
    );
  }
}

/// Full-screen player profile customizer.
class CampusProfileStudioPage extends StatefulWidget {
  const CampusProfileStudioPage({
    super.key,
    required this.name,
    required this.appearance,
    this.pronouns,
  });

  final String name;
  final CampusAppearance appearance;
  final String? pronouns;

  @override
  State<CampusProfileStudioPage> createState() =>
      _CampusProfileStudioPageState();
}

class _CampusProfileStudioPageState extends State<CampusProfileStudioPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: CampusRun.validStudentName(widget.name) ?? 'Alex',
  );
  final _customPronounController = TextEditingController();
  late CampusAppearance _appearance = widget.appearance;
  late String _pronounChoice;
  bool _pronounTouched = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.pronouns?.trim() ?? '';
    final lookDefault = _appearance.look.isWoman ? 'she' : 'he';
    if (initial == 'he' || initial == 'she') {
      _pronounChoice = initial;
      _pronounTouched = initial != lookDefault;
    } else if (initial.isNotEmpty &&
        !const {'he', 'she', 'they', 'name'}.contains(initial)) {
      _pronounChoice = 'custom';
      _customPronounController.text = initial;
      _pronounTouched = true;
    } else {
      _pronounChoice = lookDefault;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _customPronounController.dispose();
    super.dispose();
  }

  String get _resolvedPronouns => switch (_pronounChoice) {
        'he' => 'he',
        'she' => 'she',
        _ => CampusRun.validPronouns(_customPronounController.text),
      };

  String get _resolvedGender => switch (_pronounChoice) {
        'he' => 'man',
        'she' => 'woman',
        _ => 'other',
      };

  void _finish() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      name: CampusRun.validStudentName(_name.text)!,
      appearance: _appearance,
      gender: _resolvedGender,
      pronouns: _resolvedPronouns,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return CampusStudioScaffold(
      key: const ValueKey('campus-profile-editor'),
      title: context.choose('Character Studio', '自定义人物档案'),
      saveKey: const ValueKey('campus-profile-save'),
      saveLabel: context.choose('Save changes', '保存人物设置'),
      onSave: _finish,
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            CampusStudioPreviewCard(
              appearance: _appearance,
              displayName: _name.text,
              subtitle: _pronounChoice == 'he'
                  ? 'he/him'
                  : _pronounChoice == 'she'
                      ? 'she/her'
                      : _customPronounController.text.trim(),
              previewKey: const ValueKey('campus-profile-face-preview'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: panelInk,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    key: const ValueKey('campus-profile-name'),
                    controller: _name,
                    maxLength: 24,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: context.choose('Name', '名字'),
                    ),
                    validator: (value) => CampusRun.validStudentName(value) == null
                        ? context.choose('Enter a name', '请输入名字')
                        : null,
                    onFieldSubmitted: (_) => _finish(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.choose('What should we call you?', '希望被称呼为？'),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      CampusChoiceChip(
                        key: const ValueKey('campus-profile-pronoun-he'),
                        label: 'he/him',
                        selected: _pronounChoice == 'he',
                        onSelected: (_) => setState(() {
                          _pronounChoice = 'he';
                          _pronounTouched = true;
                        }),
                      ),
                      CampusChoiceChip(
                        key: const ValueKey('campus-profile-pronoun-she'),
                        label: 'she/her',
                        selected: _pronounChoice == 'she',
                        onSelected: (_) => setState(() {
                          _pronounChoice = 'she';
                          _pronounTouched = true;
                        }),
                      ),
                      CampusChoiceChip(
                        key: const ValueKey('campus-profile-pronoun-custom'),
                        label: context.choose('Other', '其他'),
                        selected: _pronounChoice == 'custom',
                        onSelected: (_) => setState(() {
                          _pronounChoice = 'custom';
                          _pronounTouched = true;
                        }),
                      ),
                    ],
                  ),
                  if (_pronounChoice == 'custom') ...[
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('campus-profile-pronoun-custom-input'),
                      controller: _customPronounController,
                      maxLength: 20,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        isDense: true,
                        counterText: '',
                        labelText:
                            context.choose('Custom pronoun / label', '自定义称呼'),
                        hintText: context.choose(
                          'Type how you want to be called',
                          '输入你想用的称呼',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: panelInk,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CampusCustomPortraitActionBar(
                    appearance: _appearance,
                    onChanged: (updated) =>
                        setState(() => _appearance = updated),
                  ),
                  const SizedBox(height: 12),
                  CampusStudioLookPicker(
                    selectedLook: _appearance.look,
                    onSelected: (look) {
                      if (_appearance.look == look &&
                          !_appearance.hasCustomPortrait) {
                        return;
                      }
                      setState(() {
                        _appearance = _appearance
                            .withPortrait(look, null, true)
                            .withIdleFace(look.welcomeSmileFrame);
                        if (!_pronounTouched) {
                          _pronounChoice = look.isWoman ? 'she' : 'he';
                        }
                      });
                    },
                  ),
                  if (!_appearance.hasCustomPortrait) ...[
                    const SizedBox(height: 12),
                    CampusIdleFacePicker(
                      appearance: _appearance,
                      keyPrefix: 'campus-profile-idle-face',
                      onSelected: (frame) {
                        setState(() =>
                            _appearance = _appearance.withIdleFace(frame));
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            CampusStudioWardrobePicker(
              appearance: _appearance,
              onChanged: (updated) => setState(() => _appearance = updated),
            ),
          ],
        ),
      ),
    );
  }
}

const _contactSpriteHairOptions = <(String, String, String)>[
  ('sideBob', 'Side Bob', '侧分波波'),
  ('roundBob', 'Round Bob', '圆润波波'),
  ('asymBob', 'Asym Bob', '不对称短发'),
  ('waves', 'Wavy Long', '微卷长发'),
  ('straightLong', 'Straight Long', '长直发'),
  ('curledBob', 'Curled Bob', '内扣卷发'),
  ('bluntBob', 'Blunt Bob', '齐刘海短发'),
  ('sideLock', 'Side Lock', '侧束长发'),
  ('slightPart', 'Slight Part', '偏分短发'),
  ('longSweep', 'Long Sweep', '斜刘海短发'),
  ('spikes', 'Spiky', '利落碎发'),
  ('wisps', 'Wispy', '蓬松碎发'),
  ('layers', 'Layered', '层次短发'),
  ('cowlick', 'Cowlick', '呆毛短发'),
  ('neat', 'Neat Short', '清爽短发'),
  ('softPart', 'Soft Part', '柔顺中分'),
];

const _contactSpriteHairColors = <(int, String, String)>[
  (0xff393438, 'Ink Black', '乌黑'),
  (0xff5a4636, 'Dark Brown', '深栗'),
  (0xff765343, 'Chestnut', '暖棕'),
  (0xff965445, 'Auburn', '栗红'),
  (0xff483953, 'Plum Ash', '深紫灰'),
  (0xff646675, 'Slate Ash', '冷灰'),
  (0xffa07a5a, 'Honey Tan', '焦糖棕'),
  (0xffefc161, 'Blonde', '浅亚麻'),
  (0xffed9fa7, 'Dusty Pink', '雾粉'),
  (0xff414856, 'Midnight', '墨蓝灰'),
];

const _contactSpriteClothesOptions = <(String, String, String)>[
  ('casualShirt', 'Shirt', '休闲衬衫'),
  ('knit', 'Knit', '针织毛衣'),
  ('cardigan', 'Cardigan', '开衫外套'),
  ('hoodie', 'Hoodie', '连帽卫衣'),
  ('parka', 'Parka', '冲锋外套'),
  ('blazer', 'Blazer', '学院西装'),
  ('dress', 'Dress', '连衣裙'),
  ('hoodieDress', 'Hoodie Dress', '卫衣裙'),
  ('sailor', 'Sailor', '学院水手领'),
  ('scarf', 'Scarf Knit', '围巾毛衣'),
];

const _contactSpriteOutfitColors = <(int, String, String)>[
  (0xff2f5d4a, 'Pine', '松林绿'),
  (0xff4f6d5a, 'Sage', '鼠尾草绿'),
  (0xff3e6385, 'Denim', '牛仔蓝'),
  (0xff56738c, 'Slate Blue', '雾霾蓝'),
  (0xff243b55, 'Deep Navy', '藏青'),
  (0xff2e4765, 'Oxford', '牛津蓝'),
  (0xff7a2e3a, 'Burgundy', '酒红'),
  (0xff8c3b3b, 'Crimson', '砖红'),
  (0xff9e7452, 'Camel', '驼色'),
  (0xffcfc5b4, 'Oatmeal', '燕麦米'),
  (0xff454b52, 'Charcoal', '炭灰'),
  (0xff2c5b63, 'Teal', '孔雀青'),
  (0xff26436e, 'Duke Navy', '杜克蓝'),
  (0xff9a6e42, 'Ochre', '焦糖棕'),
  (0xff614a60, 'Plum', '梅子紫'),
];

const _contactSpriteBagOptions = <(String, String, String)>[
  ('none', 'No Bag', '无包'),
  ('backpack', 'Backpack', '双肩包'),
  ('tote', 'Tote', '帆布托特'),
  ('sling', 'Sling', '斜挎包'),
  ('satchel', 'Satchel', '邮差包'),
];

String? _labelForKey(
  List<(String, String, String)> options,
  String? key,
  bool isZh,
) {
  if (key == null) return null;
  for (final item in options) {
    if (item.$1 == key) return isZh ? item.$3 : item.$2;
  }
  return null;
}

class _CampusContactSpritePreviewCard extends StatelessWidget {
  const _CampusContactSpritePreviewCard({
    required this.npcStyle,
    required this.spriteOverride,
    required this.displayName,
    required this.subtitle,
    required this.isCrush,
  });

  final CampusNpcStyle npcStyle;
  final CampusContactSpriteOverride spriteOverride;
  final String displayName;
  final String subtitle;
  final bool isCrush;

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final tags = <String>[
      if (_labelForKey(_contactSpriteHairOptions, spriteOverride.hairStyle, isZh)
          case final hairLabel?)
        hairLabel,
      if (_labelForKey(_contactSpriteClothesOptions, spriteOverride.clothes, isZh)
          case final clothesLabel?)
        clothesLabel,
      if (spriteOverride.outfitIndex case final idx?
          when idx >= 0 && idx < _contactSpriteOutfitColors.length)
        isZh
            ? _contactSpriteOutfitColors[idx].$3
            : _contactSpriteOutfitColors[idx].$2,
      if (_labelForKey(_contactSpriteBagOptions, spriteOverride.bag, isZh)
          case final bagLabel? when spriteOverride.bag != 'none')
        bagLabel,
      if (npcStyle.glasses) context.choose('Glasses', '戴眼镜'),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panelInk,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: surfaceCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderDefault),
            ),
            alignment: Alignment.center,
            child: CampusContactAvatar(
              isCrush ? CampusBond.romance : CampusBond.friendship,
              size: 100,
              npc: npcStyle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName.trim().isEmpty
                      ? context.choose('Unnamed', '未命名')
                      : displayName.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: gameInk,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (tags.isNotEmpty)
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final tag in tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: surfaceCardMuted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  )
                else
                  Text(
                    context.choose(
                      'Tap below to customize hair, outfit & accessories',
                      '在下方调整小人的发型、衣服与配饰',
                    ),
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 11.5,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CampusContactSpritePicker extends StatefulWidget {
  const _CampusContactSpritePicker({
    required this.npcStyle,
    required this.spriteOverride,
    required this.enabled,
    required this.onChanged,
    required this.onReset,
  });

  final CampusNpcStyle npcStyle;
  final CampusContactSpriteOverride spriteOverride;
  final bool enabled;
  final ValueChanged<CampusContactSpriteOverride> onChanged;
  final VoidCallback onReset;

  @override
  State<_CampusContactSpritePicker> createState() =>
      _CampusContactSpritePickerState();
}

class _CampusContactSpritePickerState
    extends State<_CampusContactSpritePicker> {
  String _category = 'hair';

  Widget _colorChip({
    required Color swatch,
    required String label,
    required bool selected,
    required VoidCallback? onTap,
  }) =>
      ChoiceChip(
        avatar: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: swatch,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black.withValues(alpha: .22),
              width: 1,
            ),
          ),
        ),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: onTap == null ? null : (_) => onTap(),
      );

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final ov = widget.spriteOverride;
    final categories = <(String, IconData, String, String)>[
      ('hair', Icons.content_cut_rounded, 'Hair', '发型'),
      ('hairColor', Icons.palette_outlined, 'Hair Color', '发色'),
      ('clothes', Icons.checkroom_rounded, 'Outfit', '衣服'),
      ('outfitColor', Icons.color_lens_outlined, 'Color', '衣色'),
      ('accessory', Icons.backpack_outlined, 'Accessories', '配饰'),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panelInk,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                context.choose('Chibi Appearance', '小人外观'),
                style: const TextStyle(
                  color: gameInk,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (!ov.isEmpty)
                TextButton(
                  onPressed: widget.enabled ? widget.onReset : null,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(context.choose('Reset', '恢复默认')),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (id, icon, en, zh) in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      avatar: Icon(
                        icon,
                        size: 15,
                        color: _category == id ? seafoam : softInk,
                      ),
                      label: Text(context.choose(en, zh)),
                      selected: _category == id,
                      showCheckmark: false,
                      onSelected: widget.enabled
                          ? (_) {
                              CampusAudio.playSoftTap();
                              setState(() => _category = id);
                            }
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (_category == 'hair')
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (id, en, zh) in _contactSpriteHairOptions)
                  CampusChoiceChip(
                    label: isZh ? zh : en,
                    selected: ov.hairStyle == id,
                    onSelected: widget.enabled
                        ? (_) {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(hairStyle: id));
                          }
                        : null,
                  ),
              ],
            )
          else if (_category == 'hairColor')
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (hex, en, zh) in _contactSpriteHairColors)
                  _colorChip(
                    swatch: Color(hex),
                    label: isZh ? zh : en,
                    selected: ov.hairColorHex == hex,
                    onTap: widget.enabled
                        ? () {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(hairColorHex: hex));
                          }
                        : null,
                  ),
              ],
            )
          else if (_category == 'clothes')
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (id, en, zh) in _contactSpriteClothesOptions)
                  CampusChoiceChip(
                    label: isZh ? zh : en,
                    selected: ov.clothes == id,
                    onSelected: widget.enabled
                        ? (_) {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(clothes: id));
                          }
                        : null,
                  ),
              ],
            )
          else if (_category == 'outfitColor')
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < _contactSpriteOutfitColors.length; i++)
                  _colorChip(
                    swatch: Color(_contactSpriteOutfitColors[i].$1),
                    label: isZh
                        ? _contactSpriteOutfitColors[i].$3
                        : _contactSpriteOutfitColors[i].$2,
                    selected: ov.outfitIndex == i,
                    onTap: widget.enabled
                        ? () {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(outfitIndex: i));
                          }
                        : null,
                  ),
              ],
            )
          else ...[
            Text(
              context.choose('Bag', '书包'),
              style: const TextStyle(
                color: softInk,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (id, en, zh) in _contactSpriteBagOptions)
                  CampusChoiceChip(
                    label: isZh ? zh : en,
                    selected: ov.bag == id,
                    onSelected: widget.enabled
                        ? (_) {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(bag: id));
                          }
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                context.choose('Glasses', '佩戴眼镜'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: gameInk,
                ),
              ),
              value: widget.npcStyle.glasses,
              activeColor: seafoam,
              onChanged: widget.enabled
                  ? (v) {
                      CampusAudio.playSoftTap();
                      widget.onChanged(ov.copyWith(glasses: v));
                    }
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// Full-screen classmate / faculty customizer (replaces AlertDialog with shadow).
class CampusContactStudioPage extends StatefulWidget {
  const CampusContactStudioPage({
    super.key,
    required this.name,
    required this.isClassmate,
    required this.initialRole,
    required this.initialLook,
    this.initialNpcStyle,
    this.initialSprite,
    required this.initialIsCrush,
    required this.onSave,
  });

  final String name;
  final bool isClassmate;
  final String initialRole;
  final CampusPortraitLook initialLook;
  final CampusNpcStyle? initialNpcStyle;
  final CampusContactSpriteOverride? initialSprite;
  final bool initialIsCrush;
  final Future<bool> Function({
    required String name,
    String? role,
    String? lookName,
    bool? isCrush,
    CampusContactSpriteOverride? sprite,
  }) onSave;

  @override
  State<CampusContactStudioPage> createState() =>
      _CampusContactStudioPageState();
}

class _CampusContactStudioPageState extends State<CampusContactStudioPage> {
  late final _name = TextEditingController(text: widget.name);
  late final _role = TextEditingController(text: widget.initialRole);
  late CampusContactSpriteOverride _spriteOverride =
      widget.initialSprite ?? const CampusContactSpriteOverride();
  late bool _isCrush = widget.initialIsCrush;
  bool _spriteChanged = false;
  bool _saving = false;
  String? _error;

  CampusNpcStyle get _baseNpcStyle =>
      widget.initialNpcStyle ??
      CampusNpcStyle(
        widget.initialLook.isWoman ? 1 : 0,
        false,
        namedPortrait: widget.initialLook,
      );

  CampusNpcStyle get _previewNpcStyle =>
      _baseNpcStyle.withSpriteOverride(_spriteOverride);

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = relationshipText(_name.text, 24);
    if (name == null) {
      setState(() => _error = context.choose(
          'Enter a name with 1–24 characters.', '请输入 1–24 个字符的名字'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final saved = await widget.onSave(
      name: name,
      role: widget.isClassmate ? _role.text.trim() : null,
      isCrush: widget.isClassmate ? _isCrush : null,
      sprite: widget.isClassmate && _spriteChanged ? _spriteOverride : null,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = context.choose('Could not save changes.', '保存失败，请重试');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const rolePresets = CampusTerms.classmateRolePresetsEn;
    final previewStyle = _previewNpcStyle;
    return CampusStudioScaffold(
      title: widget.isClassmate
          ? context.choose('Customize Classmate', '自定义同学')
          : context.choose('Edit Faculty Name', '编辑教授名字'),
      saveKey: const ValueKey('campus-contact-name-save'),
      saveLabel: context.choose('Save changes', '保存修改'),
      saving: _saving,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (widget.isClassmate) ...[
            _CampusContactSpritePreviewCard(
              npcStyle: previewStyle,
              spriteOverride: _spriteOverride,
              displayName: _name.text,
              subtitle: _role.text.trim().isNotEmpty
                  ? _role.text.trim()
                  : (_isCrush ? 'Crush' : 'Classmate'),
              isCrush: _isCrush,
            ),
            const SizedBox(height: 14),
          ],
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: panelInk,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardLine),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const ValueKey('campus-contact-name-field'),
                  controller: _name,
                  enabled: !_saving,
                  maxLength: 24,
                  autofocus: !widget.isClassmate,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.done,
                  onSubmitted: widget.isClassmate ? null : (_) => _save(),
                  decoration: InputDecoration(
                    labelText: context.choose('Name', '名字'),
                    errorText: _error,
                  ),
                ),
                if (widget.isClassmate) ...[
                  const SizedBox(height: 10),
                  Text(
                    context.choose('Identity / Tag', '身份标签'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: softInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final preset in rolePresets)
                        CampusChoiceChip(
                          label: preset,
                          selected: _role.text.trim() == preset,
                          fontWeight: FontWeight.w500,
                          selectedFontWeight: FontWeight.w500,
                          onSelected: _saving
                              ? null
                              : (_) => setState(() => _role.text = preset),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('campus-contact-role-field'),
                    controller: _role,
                    enabled: !_saving,
                    maxLength: 20,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: context.choose('Custom role', '自定义身份'),
                      hintText: context.choose(
                        CampusTerms.classmateRoleHintEn,
                        CampusTerms.classmateRoleHintZh,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      context.choose('Set as Crush', '设为心动对象'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: gameInk,
                      ),
                    ),
                    subtitle: Text(
                      context.choose(
                        'Unlocks 1-on-1 walks & romance progression',
                        '可直接在校园约Ta单独散步并推进心动阶段',
                      ),
                      style: const TextStyle(fontSize: 11.5, color: softInk),
                    ),
                    value: _isCrush,
                    activeColor: alert,
                    onChanged: _saving
                        ? null
                        : (v) => setState(() => _isCrush = v),
                  ),
                ],
              ],
            ),
          ),
          if (widget.isClassmate) ...[
            const SizedBox(height: 14),
            _CampusContactSpritePicker(
              npcStyle: previewStyle,
              spriteOverride: _spriteOverride,
              enabled: !_saving,
              onChanged: (updated) {
                setState(() {
                  _spriteOverride = updated;
                  _spriteChanged = true;
                });
              },
              onReset: () {
                CampusAudio.playSoftTap();
                setState(() {
                  _spriteOverride = const CampusContactSpriteOverride();
                  _spriteChanged = true;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}
