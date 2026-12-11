import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report_colors.dart' show careerReportPaper;
import 'campus_career_report_style.dart'
    show careerReportRule, careerReportRuleStrong, careerReportTitleStyle;
import 'campus_custom_portrait_cropper.dart';
import 'campus_event_scene.dart'
    show CampusContactAvatar, CampusPlayerSpritePreview;
import 'campus_idle_face_picker.dart';
import 'campus_glasses_shape_picker.dart';
import 'campus_npc_style.dart';
import 'campus_portrait.dart';
import 'campus_sprite_hair_picker.dart';
import 'scene/campus_sprite_palette.dart';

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
          style: careerReportTitleStyle.copyWith(color: gameInk, fontSize: 18),
        ),
        leading: IconButton(
          tooltip: context.choose('Cancel', '取消'),
          icon: const Icon(Icons.close_rounded),
          onPressed: saving ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: body,
      ),
      bottomNavigationBar: CampusBottomActionBar(
        color: surfacePanel,
        showTopBorder: true,
        topBorderColor: borderSubtle,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: saveKey,
            onPressed: saving ? null : onSave,
            style: FilledButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w500),
            ),
            icon: saving
                ? const SizedBox.square(
                    dimension: 17,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_rounded, size: 18),
            label: Text(saveLabel),
          ),
        ),
      ),
    );
  }
}

enum _PreviewColor { skin, hair, shirt }

/// Live preview and fast adjustments for the colours used by the scene sprite.
class CampusStudioPreviewCard extends StatefulWidget {
  const CampusStudioPreviewCard({
    super.key,
    required this.appearance,
    required this.displayName,
    this.subtitle,
    this.previewKey,
    this.showWardrobeTags = true,
    this.identityEditor,
    this.onAppearanceChanged,
  });

  final CampusAppearance appearance;
  final String displayName;
  final String? subtitle;
  final Key? previewKey;
  final bool showWardrobeTags;
  final Widget? identityEditor;
  final ValueChanged<CampusAppearance>? onAppearanceChanged;

  @override
  State<CampusStudioPreviewCard> createState() => _CampusStudioPreviewCardState();
}

class _CampusStudioPreviewCardState extends State<CampusStudioPreviewCard> {
  var _darkBackdrop = false;
  var _selectedColor = _PreviewColor.skin;

  Color _color(_PreviewColor type) {
    final appearance = widget.appearance;
    final palette = appearance.look.spritePalette;
    final sprite = appearance.effectiveSprite;
    return switch (type) {
      _PreviewColor.skin => Color(sprite?.skinColorHex ?? palette.skin.toARGB32()),
      _PreviewColor.hair => Color(sprite?.hairColorHex ?? palette.hair.toARGB32()),
      _PreviewColor.shirt => Color(sprite?.shirtColorHex ?? palette.shirt.toARGB32()),
    };
  }

  void _changeColor(HSLColor color) {
    final appearance = widget.appearance;
    final hex = color.toColor().toARGB32();
    final sprite = appearance.effectiveSprite ?? const CampusSpriteCustomization();
    final edited = switch (_selectedColor) {
      _PreviewColor.skin => sprite.copyWith(skinColorHex: hex),
      _PreviewColor.hair => sprite.copyWith(hairColorHex: hex),
      _PreviewColor.shirt => sprite.copyWith(shirtColorHex: hex),
    };
    widget.onAppearanceChanged?.call(appearance.withSpriteConfig(
      spriteMode: CampusPlayerSpriteMode.custom,
      customSprite: edited,
    ));
  }

  String _colorLabel(BuildContext context, _PreviewColor color) => switch (color) {
        _PreviewColor.skin => context.choose('Skin', '肤色'),
        _PreviewColor.hair => context.choose('Hair', '发色'),
        _PreviewColor.shirt => context.choose('Clothes', '衣色'),
      };

  @override
  Widget build(BuildContext context) {
    final appearance = widget.appearance;
    final subtitle = widget.subtitle;
    final isZh = context.isChinese;
    final tags = <String>[
      if (!appearance.hasCustomPortrait)
        isZh ? appearance.character.chinese : appearance.character.english,
      if (appearance.hair != CampusHair.original)
        isZh ? appearance.hair.chinese : appearance.hair.english,
      if (appearance.hoodie != CampusHoodie.cocoa)
        isZh ? appearance.hoodie.chinese : appearance.hoodie.english,
      if (appearance.outerwear != CampusOuterwear.none)
        isZh ? appearance.outerwear.chinese : appearance.outerwear.english,
      if (appearance.scarf != CampusScarf.none)
        isZh ? appearance.scarf.chinese : appearance.scarf.english,
    ];
    final background = _darkBackdrop ? const Color(0xff303940) : surfaceCard;
    final color = HSLColor.fromColor(_color(_selectedColor));
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: careerReportPaper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: careerReportRuleStrong),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.identityEditor case final editor?) editor else Text(
                  widget.displayName.trim().isEmpty
                      ? context.choose('Unnamed', '未命名')
                      : widget.displayName.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: gameInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (widget.identityEditor == null && subtitle != null && subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: softInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (widget.showWardrobeTags && tags.isNotEmpty) ...[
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
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (widget.onAppearanceChanged != null) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 3,
                    children: [
                      for (final swatch in _PreviewColor.values)
                        IconButton(
                          key: ValueKey('studio-color-${swatch.name}'),
                          tooltip: _colorLabel(context, swatch),
                          isSelected: _selectedColor == swatch,
                          onPressed: () => setState(() => _selectedColor = swatch),
                          style: campusPaperToolStyle(selected: _selectedColor == swatch),
                          icon: Container(
                            width: 21,
                            height: 21,
                            decoration: BoxDecoration(
                              color: _color(swatch),
                              shape: BoxShape.circle,
                              border: Border.all(color: cardLine),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Tooltip(
                        message: context.choose('Brightness', '明度'),
                        child: const Icon(Icons.brightness_6_outlined,
                            size: 18, color: softInk),
                      ),
                      Expanded(
                        child: Slider(
                          key: const ValueKey('studio-color-lightness'),
                          min: .06,
                          max: .96,
                          value: color.lightness.clamp(.06, .96),
                          semanticFormatterCallback: (value) =>
                              '${_colorLabel(context, _selectedColor)} ${(value * 100).round()}%',
                          onChanged: (value) => _changeColor(color.withLightness(value)),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedColor == _PreviewColor.skin)
                    Row(
                      children: [
                        Tooltip(
                          message: context.choose('Skin saturation', '肤色饱和度'),
                          child: const Icon(Icons.tonality_outlined,
                              size: 18, color: softInk),
                        ),
                        Expanded(
                          child: Slider(
                            key: const ValueKey('studio-skin-saturation'),
                            value: color.saturation,
                            semanticFormatterCallback: (value) => context.choose(
                              'Skin saturation ${(value * 100).round()}%',
                              '肤色饱和度 ${(value * 100).round()}%',
                            ),
                            onChanged: (value) => _changeColor(color.withSaturation(value)),
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 126,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  key: const ValueKey('studio-preview-backdrop'),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderDefault),
                  ),
                  child: Column(
                    children: [
                      CampusHalfPortrait(
                        key: widget.previewKey,
                        size: 106,
                        appearance: appearance,
                        headshot: true,
                        interactive: false,
                      ),
                      Divider(
                        color: borderDefault.withValues(alpha: .65),
                        height: 9,
                        thickness: .7,
                      ),
                      CampusPlayerSpritePreview(
                        appearance: appearance,
                        size: 58,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final dark in [false, true])
                      IconButton(
                        key: ValueKey('studio-background-${dark ? "dark" : "light"}'),
                        tooltip: dark ? context.choose('Dark background', '深色背景') : context.choose('Light background', '浅色背景'),
                        isSelected: _darkBackdrop == dark,
                        style: campusPaperToolStyle(selected: _darkBackdrop == dark),
                        onPressed: () => setState(() => _darkBackdrop = dark),
                        icon: Icon(
                          dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                          size: 18,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _studioChoice({
  required String label,
  required bool selected,
  required ValueChanged<bool>? onSelected,
}) =>
    ChoiceChip(
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? seafoam : gameInk,
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: Color.lerp(surfaceCard, seafoam, .11),
      backgroundColor: surfaceCard,
      side: BorderSide(
        color: selected ? seafoam.withValues(alpha: .55) : borderDefault,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
    );

/// Reusable portrait look strip with quick gender filter.
class CampusStudioLookPicker extends StatefulWidget {
  const CampusStudioLookPicker({
    super.key,
    required this.selectedLook,
    required this.onSelected,
    this.enabled = true,
  });

  final CampusPortraitLook selectedLook;
  final ValueChanged<CampusPortraitLook> onSelected;
  final bool enabled;

  @override
  State<CampusStudioLookPicker> createState() => _CampusStudioLookPickerState();
}

class _CampusStudioLookPickerState extends State<CampusStudioLookPicker> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final looks = CampusPortraitLook.values.where((look) {
      return switch (_filter) {
        'women' => look.isWoman,
        'men' => !look.isWoman,
        _ => true,
      };
    }).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              context.choose('Portraits', '立绘'),
              style: const TextStyle(
                color: gameInk,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: [
                for (final (id, en, zh) in const [
                  ('all', 'All', '全部'),
                  ('women', 'Style A', '女款'),
                  ('men', 'Style B', '男款'),
                ])
                  _studioChoice(
                    label: context.choose(en, zh),
                    selected: _filter == id,
                    onSelected: widget.enabled
                        ? (_) {
                            CampusAudio.playSoftTap();
                            setState(() => _filter = id);
                          }
                        : null,
                  ),
              ],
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
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? seafoam : borderDefault,
                      width: selected ? 1.4 : 1.0,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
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

/// Reusable character studio editor body shared by [CampusProfileStudioPage]
/// and the onboarding character step.
class CampusProfileStudioEditor extends StatelessWidget {
  const CampusProfileStudioEditor({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.customPronounController,
    required this.appearance,
    required this.pronounChoice,
    required this.onAppearanceChanged,
    required this.onPronounChoiceChanged,
    required this.onLookSelected,
    this.onNameSubmitted,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 24),
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController customPronounController;
  final CampusAppearance appearance;
  final String pronounChoice;
  final ValueChanged<CampusAppearance> onAppearanceChanged;
  final ValueChanged<String> onPronounChoiceChanged;
  final ValueChanged<CampusPortraitLook> onLookSelected;
  final ValueChanged<String>? onNameSubmitted;
  final EdgeInsetsGeometry padding;

  Widget _identityEditor(BuildContext context) {
    final choices = [
      ('he', 'he/him', Icons.male_rounded),
      ('she', 'she/her', Icons.female_rounded),
      (
        'custom',
        context.choose('Custom address', '自定义称呼'),
        Icons.edit_note_rounded,
      ),
    ];
    const underline = UnderlineInputBorder(
      borderSide: BorderSide(color: careerReportRule, width: 1),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: context.choose('Name', '名字'),
          child: TextFormField(
            key: const ValueKey('campus-profile-name'),
            controller: nameController,
            maxLength: 24,
            textInputAction: TextInputAction.done,
            style: careerReportTitleStyle.copyWith(color: gameInk, fontSize: 21),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              border: underline,
              enabledBorder: underline,
              hintText: context.choose('Name', '名字'),
            ),
            validator: (value) => CampusRun.validStudentName(value) == null
                ? context.choose('Enter a name', '请输入名字')
                : null,
            onFieldSubmitted: onNameSubmitted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (choice, label, icon) in choices)
              IconButton(
                key: ValueKey('campus-profile-pronoun-$choice'),
                tooltip: label,
                isSelected: pronounChoice == choice,
                style: campusPaperToolStyle(selected: pronounChoice == choice),
                icon: Icon(icon, size: 19),
                onPressed: () => onPronounChoiceChanged(choice),
              ),
          ],
        ),
        if (pronounChoice == 'custom')
          TextField(
            key: const ValueKey('campus-profile-pronoun-custom-input'),
            controller: customPronounController,
            maxLength: 20,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              border: underline,
              enabledBorder: underline,
              hintText: context.choose('Custom address', '自定义称呼'),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: padding,
        children: [
          CampusStudioPreviewCard(
            appearance: appearance,
            displayName: nameController.text,
            identityEditor: _identityEditor(context),
            showWardrobeTags: false,
            previewKey: const ValueKey('campus-profile-face-preview'),
            onAppearanceChanged: onAppearanceChanged,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: panelInk,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cardLine),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CampusCustomPortraitActionBar(
                  appearance: appearance,
                  iconsOnly: true,
                  onChanged: onAppearanceChanged,
                ),
                const SizedBox(height: 12),
                CampusStudioLookPicker(
                  selectedLook: appearance.look,
                  onSelected: onLookSelected,
                ),
                if (!appearance.hasCustomPortrait) ...[
                  const SizedBox(height: 12),
                  CampusIdleFacePicker(
                    appearance: appearance,
                    keyPrefix: 'campus-profile-idle-face',
                    onSelected: (frame) =>
                        onAppearanceChanged(appearance.withIdleFace(frame)),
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

/// Full-screen player profile customizer.
class CampusProfileStudioPage extends StatefulWidget {
  const CampusProfileStudioPage({
    super.key,
    required this.name,
    required this.appearance,
    this.pronouns,
    this.initialGender,
  });

  final String name;
  final CampusAppearance appearance;
  final String? pronouns;
  final String? initialGender;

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
    final genderDefault = switch (widget.initialGender) {
      'woman' => 'she',
      'man' => 'he',
      'other' => 'custom',
      _ => null,
    };
    final lookDefault =
        genderDefault ?? (_appearance.look.isWoman ? 'she' : 'he');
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
    final name = CampusRun.validStudentName(_name.text);
    if (!_form.currentState!.validate() || name == null) return;
    Navigator.pop(context, (
      name: name,
      appearance: _appearance,
      gender: _resolvedGender,
      pronouns: _resolvedPronouns,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return CampusStudioScaffold(
      key: const ValueKey('campus-profile-editor'),
      title: context.choose('Character Studio', '人物'),
      saveKey: const ValueKey('campus-profile-save'),
      saveLabel: context.choose('Save', '保存'),
      onSave: _finish,
      body: CampusProfileStudioEditor(
        formKey: _form,
        nameController: _name,
        customPronounController: _customPronounController,
        appearance: _appearance,
        pronounChoice: _pronounChoice,
        onNameSubmitted: (_) => _finish(),
        onAppearanceChanged: (updated) =>
            setState(() => _appearance = updated),
        onPronounChoiceChanged: (choice) => setState(() {
          _pronounChoice = choice;
          _pronounTouched = true;
        }),
        onLookSelected: (look) {
          if (_appearance.look == look && !_appearance.hasCustomPortrait) {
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
    );
  }
}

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
  ('standCollar', 'Stand-Collar Jacket', '立领外套'),
  ('tailoredSuit', 'Tailored Suit', '正装西服'),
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
    this.customPortrait,
  });

  final CampusNpcStyle npcStyle;
  final CampusContactSpriteOverride spriteOverride;
  final String displayName;
  final String subtitle;
  final bool isCrush;
  final CampusCustomPortrait? customPortrait;

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final tags = <String>[
      if (_labelForKey(campusSpriteHairOptions, spriteOverride.hairStyle, isZh)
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
          if (customPortrait != null &&
              customPortrait!.isValid &&
              File(customPortrait!.avatarPath).existsSync()) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(customPortrait!.avatarPath),
                width: 84,
                height: 84,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            const SizedBox(width: 10),
          ],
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
  bool _generating = false;

  Future<void> _generateFromPortrait() async {
    if (_generating || !widget.enabled) return;
    CampusAudio.playSoftTap();
    setState(() => _generating = true);
    try {
      final picked = await CampusCustomPortraitService.pickImageFile();
      if (picked == null || picked.isEmpty || !mounted) {
        if (mounted) setState(() => _generating = false);
        return;
      }
      final generated =
          await CampusCustomPortraitService.generateContactSpriteFromImageFile(
        picked,
        targetIsWoman: widget.npcStyle.isWoman,
      );
      if (!mounted) return;
      widget.onChanged(generated);
      setState(() => _generating = false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _generating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.choose(
              'Could not generate chibi from portrait: $error',
              '从立绘生成小人失败：$error',
            ),
          ),
        ),
      );
    }
  }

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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                context.choose('Chibi Appearance', '小人外观'),
                style: const TextStyle(
                  color: gameInk,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                key: const ValueKey('contact-sprite-from-portrait-btn'),
                onPressed: widget.enabled && !_generating
                    ? _generateFromPortrait
                    : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: seafoam,
                  side: BorderSide(color: seafoam.withValues(alpha: 0.45)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: _generating
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 1.8),
                      )
                    : const Icon(Icons.auto_awesome_outlined, size: 13.5),
                label: Text(
                  context.choose('From Portrait', '从立绘生成'),
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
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
            CampusSpriteHairPicker(
              style: ov.hairStyle,
              previewBuilder: (id) => ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: 74,
                  maxWidth: 74,
                  minHeight: 74,
                  maxHeight: 74,
                  child: CampusContactAvatar(
                    CampusBond.friendship,
                    size: 74,
                    npc: widget.npcStyle.withSpriteOverride(
                      ov.copyWith(hairStyle: id),
                    ),
                  ),
                ),
              ),
              isWoman: widget.npcStyle.isWoman,
              onChanged: widget.enabled
                  ? (id) => widget.onChanged(ov.copyWith(hairStyle: id))
                  : null,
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
                  CampusSpriteOptionTile(
                    label: isZh ? zh : en,
                    selected: ov.clothes == id,
                    width: 70,
                    previewHeight: 54,
                    onTap: widget.enabled
                        ? () {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(clothes: id));
                          }
                        : null,
                    child: CampusContactAvatar(
                      CampusBond.friendship,
                      size: 54,
                      npc: widget.npcStyle.withSpriteOverride(
                        ov.copyWith(clothes: id),
                      ),
                    ),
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
                            widget.onChanged(
                              ov.copyWith(
                                outfitIndex: i,
                                clearCustomShirt: true,
                              ),
                            );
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
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (id, en, zh) in _contactSpriteBagOptions)
                  CampusSpriteOptionTile(
                    label: isZh ? zh : en,
                    selected: ov.bag == id,
                    width: 70,
                    previewHeight: 54,
                    onTap: widget.enabled
                        ? () {
                            CampusAudio.playSoftTap();
                            widget.onChanged(ov.copyWith(bag: id));
                          }
                        : null,
                    child: CampusContactAvatar(
                      CampusBond.friendship,
                      size: 54,
                      npc: widget.npcStyle.withSpriteOverride(
                        ov.copyWith(bag: id),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            CampusGlassesShapePicker(
              shape: widget.npcStyle.glasses
                  ? ov.glassesShape ?? CampusGlassesShape.defaultShape
                  : null,
              previewBuilder: (option) => ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: 74,
                  maxWidth: 74,
                  minHeight: 74,
                  maxHeight: 74,
                  child: CampusContactAvatar(
                    CampusBond.friendship,
                    size: 74,
                    npc: widget.npcStyle.withSpriteOverride(
                      ov.copyWith(
                        glasses: option != null,
                        glassesShape: option,
                      ),
                    ),
                  ),
                ),
              ),
              onChanged: widget.enabled
                  ? (shape) => widget.onChanged(ov.copyWith(
                        glasses: shape != null,
                        glassesShape: shape,
                      ))
                  : null,
            ),
            CampusFacialHairPicker(
              style: ov.facialHair,
              onChanged: widget.enabled
                  ? (style) => widget.onChanged(ov.copyWith(facialHair: style))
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
    this.initialPortrait,
    this.onReset,
    required this.initialIsCrush,
    required this.onSave,
  });

  final String name;
  final bool isClassmate;
  final String initialRole;
  final CampusPortraitLook initialLook;
  final CampusNpcStyle? initialNpcStyle;
  final CampusContactSpriteOverride? initialSprite;
  final CampusCustomPortrait? initialPortrait;
  final Future<bool> Function()? onReset;
  final bool initialIsCrush;
  final Future<bool> Function(CampusContactPatch patch) onSave;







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
  late bool _isWoman = _baseNpcStyle.isWoman;
  bool _genderChanged = false;
  bool _spriteChanged = false;
  late CampusCustomPortrait? _customPortrait = widget.initialPortrait;
  bool _portraitChanged = false;
  bool _clearPortrait = false;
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
      _baseNpcStyle.withGender(_isWoman).withSpriteOverride(_spriteOverride);

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    super.dispose();
  }

  Future<void> _pickPortraitFromLibrary() async {
    if (_saving) return;
    CampusAudio.playSoftTap();
    final picked = await showCampusBatchPortraitLibrary(
      context,
      currentPortrait: _customPortrait,
    );
    if (picked == null || !mounted) return;
    final generated = spriteOverrideFromCustomPortrait(picked);
    setState(() {
      _customPortrait = picked;
      _portraitChanged = true;
      _clearPortrait = false;
      if (generated != null) {
        _spriteOverride = generated;
        _spriteChanged = true;
      }
      final pickedWoman = picked.generatedSprite?.isWoman;
      if (pickedWoman != null) {
        _isWoman = pickedWoman;
        _genderChanged = true;
      }
      final label = widget.isClassmate
          ? picked.label?.trim()
          : preferredProfessorPackName(picked.label);
      if (label != null && label.isNotEmpty) {
        _name.text = label.length > 24 ? label.substring(0, 24) : label;
      }
    });
  }

  Future<void> _confirmReset() async {
    final reset = widget.onReset;
    if (_saving || reset == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.choose('Restore Default', '还原默认设置')),
        content: Text(
          context.choose(
            'Clear all custom name, title, portrait, and sprite overrides for this character?',
            '确定清除该人物的自定义姓名、头衔、立绘和小人外观，恢复为默认角色吗？',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: alert),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.choose('Restore Default', '确认还原')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    var ok = false;
    try {
      ok = await reset();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _error = context.choose('Could not restore default.', '还原失败，请重试');
      });
    }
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
    var saved = false;
    try {
      saved = await widget.onSave(
        CampusContactPatch(
          name: name,
          role: widget.isClassmate ? _role.text.trim() : null,
          gender: _genderChanged ? (_isWoman ? 'woman' : 'man') : null,
          isCrush: widget.isClassmate ? _isCrush : null,
          sprite: _spriteChanged ? _spriteOverride : null,
          portrait:
              _portraitChanged && !_clearPortrait ? _customPortrait : null,
          clearPortrait: _clearPortrait,
        ),
      );
    } catch (_) {
      saved = false;
    }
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
          : context.choose('Customize Faculty', '自定义教授'),
      saveKey: const ValueKey('campus-contact-name-save'),
      saveLabel: context.choose('Save changes', '保存修改'),
      saving: _saving,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _CampusContactSpritePreviewCard(
            npcStyle: previewStyle,
            spriteOverride: _spriteOverride,
            displayName: _name.text,
            subtitle: widget.isClassmate && _role.text.trim().isNotEmpty
                ? _role.text.trim()
                : widget.isClassmate
                    ? (_isCrush
                        ? context.choose('Crush', '心动对象')
                        : context.choose('Classmate', '同学'))
                    : context.choose('Faculty', '教授'),
            isCrush: widget.isClassmate && _isCrush,
            customPortrait: _clearPortrait ? null : _customPortrait,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('campus-contact-pick-portrait'),
                  onPressed: _saving ? null : _pickPortraitFromLibrary,
                  icon: const Icon(Icons.photo_library_outlined, size: 17),
                  label: Text(
                    context.choose('Pick from Portrait Library', '从立绘图库替换'),
                  ),
                ),
              ),
              if (!_clearPortrait &&
                  _customPortrait != null &&
                  _customPortrait!.isValid) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  key: const ValueKey('campus-contact-clear-portrait'),
                  onPressed: _saving
                      ? null
                      : () {
                          CampusAudio.playSoftTap();
                          setState(() {
                            _customPortrait = null;
                            _clearPortrait = true;
                            _portraitChanged = true;
                          });
                        },
                  icon: const Icon(Icons.hide_image_outlined, size: 17),
                  label: Text(context.choose('Remove', '移除立绘')),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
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
                const SizedBox(height: 10),
                Text(
                  context.choose('Gender', '性别'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: softInk,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    CampusChoiceChip(
                      key: const ValueKey('campus-contact-gender-man'),
                      label: context.choose('Male', '男'),
                      selected: !_isWoman,
                      fontWeight: FontWeight.w500,
                      selectedFontWeight: FontWeight.w600,
                      onSelected: _saving
                          ? null
                          : (_) {
                              CampusAudio.playSoftTap();
                              setState(() {
                                _isWoman = false;
                                _genderChanged = true;
                              });
                            },
                    ),
                    CampusChoiceChip(
                      key: const ValueKey('campus-contact-gender-woman'),
                      label: context.choose('Female', '女'),
                      selected: _isWoman,
                      fontWeight: FontWeight.w500,
                      selectedFontWeight: FontWeight.w600,
                      onSelected: _saving
                          ? null
                          : (_) {
                              CampusAudio.playSoftTap();
                              setState(() {
                                _isWoman = true;
                                _genderChanged = true;
                              });
                            },
                    ),
                  ],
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
          if (widget.onReset != null) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: const ValueKey('campus-contact-reset'),
              onPressed: _saving ? null : _confirmReset,
              style: OutlinedButton.styleFrom(foregroundColor: alert),
              icon: const Icon(Icons.restore_rounded, size: 18),
              label: Text(context.choose('Restore Default', '还原默认设置')),
            ),
          ],
        ],
      ),
    );
  }
}
