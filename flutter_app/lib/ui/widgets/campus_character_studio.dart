import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/services/campus_custom_portrait_service.dart';
import '../../platform/portrait_io.dart' show File;
import 'campus_portrait_image.dart'
    if (dart.library.js_interop) 'campus_portrait_image_web.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_career_report_colors.dart' show careerReportPaper;
import 'campus_career_report_style.dart'
    show careerReportRule, careerReportRuleStrong, careerReportTitleStyle;
import 'campus_character_fx_palette.dart';
import 'campus_custom_portrait_cropper.dart';
import 'campus_event_scene.dart'
    show CampusContactAvatar, CampusMiniWalk, CampusPlayerSpritePreview;
import 'campus_home_profile.dart' show CampusEditorialBackdrop;
import 'campus_color_wheel_picker.dart';
import 'campus_sprite_editor_tabs.dart';
import 'campus_idle_face_picker.dart';
import 'campus_npc_style.dart';
import 'campus_portrait.dart';
import 'campus_portrait_thumbnail.dart'
    if (dart.library.js_interop) 'campus_portrait_thumbnail_web.dart';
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
              textStyle: const TextStyle(
                fontFamilyFallback: campusFontFallback,
                fontWeight: FontWeight.w500,
              ),
            ),
            icon: saving
                ? const SizedBox.square(
                    dimension: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 18),
            label: Text(saveLabel),
          ),
        ),
      ),
    );
  }
}

/// Live preview card reusing the home profile editorial layout.
class CampusStudioPreviewCard extends StatelessWidget {
  const CampusStudioPreviewCard({
    super.key,
    required this.appearance,
    required this.displayName,
    required this.pronounChoice,
    this.customPronoun,
    this.onEditName,
    this.onPronounChoiceChanged,
    this.onEditCustomPronoun,
    this.previewKey,
  });

  final CampusAppearance appearance;
  final String displayName;
  final String pronounChoice;
  final String? customPronoun;
  final VoidCallback? onEditName;
  final ValueChanged<String>? onPronounChoiceChanged;
  final VoidCallback? onEditCustomPronoun;
  final Key? previewKey;

  @override
  Widget build(BuildContext context) {
    final triad = campusAppearanceFxTriad(appearance);
    final charColor = triad.first;
    final charSecondary = triad[1];
    final charTertiary = triad.length > 2 ? triad[2] : charSecondary;
    final charHighlight = triad.length > 3 ? triad[3] : charSecondary;
    final charAccent = Color.lerp(charColor, gameInk, 0.22)!;
    final customText = customPronoun?.trim() ?? '';
    final choices = [
      ('he', 'he', '男 · he', Icons.male_rounded),
      ('she', 'she', '女 · she', Icons.female_rounded),
      (
        'custom',
        customText.isEmpty ? 'Custom' : customText,
        customText.isEmpty ? '自定义' : customText,
        Icons.edit_note_rounded,
      ),
    ];

    return CampusAccentCard(
      key: const ValueKey('studio-preview-backdrop'),
      accent: charColor,
      fill: surfacePanel,
      borderColor: Color.lerp(cardLine, charColor, 0.32)!,
      radius: 14,
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final portraitSize = (constraints.maxWidth * .31).clamp(90.0, 120.0);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: CampusEditorialBackdrop(
                      primary: charColor,
                      secondary: charSecondary,
                      tertiary: charTertiary,
                      highlight: charHighlight,
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            key: const ValueKey('studio-preview-edit-name'),
                            borderRadius: BorderRadius.circular(6),
                            onTap: onEditName,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName.trim().isEmpty
                                          ? context.choose('Unnamed', '未命名')
                                          : displayName.trim(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          campusHeading.copyWith(fontSize: 19),
                                    ),
                                  ),
                                  if (onEditName != null) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 15,
                                      color: charAccent,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: 72,
                            height: 1.5,
                            margin: const EdgeInsets.only(top: 2, bottom: 8),
                            decoration: BoxDecoration(
                              color: charColor.withValues(alpha: 0.36),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final (choice, en, zh, icon) in choices)
                                _StudioIdentityPill(
                                  key: ValueKey(
                                      'studio-preview-pronoun-$choice'),
                                  label: context.choose(en, zh),
                                  icon: icon,
                                  selected: pronounChoice == choice,
                                  accent: charColor,
                                  accentInk: charAccent,
                                  onTap: () {
                                    CampusAudio.playSoftTap();
                                    onPronounChoiceChanged?.call(choice);
                                    if (choice == 'custom') {
                                      onEditCustomPronoun?.call();
                                    }
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: CampusHalfPortrait(
                      key: previewKey,
                      size: portraitSize,
                      appearance: appearance,
                    ),
                  ),
                ],
              ),
              PositionedDirectional(
                end: portraitSize - 6,
                bottom: 2,
                child: IgnorePointer(
                  child: CampusMiniWalk(
                    key: const ValueKey('studio-preview-mini-walk'),
                    appearance: appearance,
                    cue: 1,
                    portraitMode: true,
                    triangularRoam: true,
                    roamWidth: 52,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StudioIdentityPill extends StatelessWidget {
  const _StudioIdentityPill({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.accentInk,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final Color accentInk;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.14)
              : surfaceCard.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? accent.withValues(alpha: 0.55) : borderDefault,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.5, color: selected ? accentInk : softInk),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 96),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? accentInk : gameInk,
                ),
              ),
            ),
          ],
        ),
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
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.92,
          ),
          itemCount: looks.length,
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
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: selected
                      ? Color.lerp(panelInk, seafoam, .18)
                      : surfaceCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? seafoam : borderDefault,
                    width: selected ? 1.5 : 0.9,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: studioThumbnail(
                    look,
                    CampusPortrait(
                      size: 72,
                      appearance: CampusAppearance(portraitLook: look),
                      frame: look.welcomeSmileFrame,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Reusable character studio editor body shared by [CampusProfileStudioPage]
/// and the onboarding character step.
class CampusProfileStudioEditor extends StatefulWidget {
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

  @override
  State<CampusProfileStudioEditor> createState() =>
      CampusProfileStudioEditorState();
}

class CampusProfileStudioEditorState extends State<CampusProfileStudioEditor> {
  late final PageController _pageController;
  final _nameFocusNode = FocusNode();
  final _customPronounFocusNode = FocusNode();
  int _tabIndex = 0;

  bool validateAndRevealError() {
    final validName = CampusRun.validStudentName(widget.nameController.text);
    final formValid = widget.formKey.currentState?.validate() ?? true;
    if (validName != null && formValid) {
      return true;
    }
    if (_tabIndex != 5) {
      _selectTab(5);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.formKey.currentState?.validate();
      }
    });
    return false;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _customPronounFocusNode.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _focusInfoField(FocusNode node) {
    _selectTab(5);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) node.requestFocus();
    });
  }

  void _selectTab(int index) {
    if (_tabIndex == index) return;
    setState(() => _tabIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  int _regionColorHex(CampusSpriteColorRegion region) {
    final appearance = widget.appearance;
    final palette = appearance.look.spritePalette;
    final sprite = appearance.effectiveSprite;
    return switch (region) {
      CampusSpriteColorRegion.hair =>
        sprite?.hairColorHex ?? palette.hair.toARGB32(),
      CampusSpriteColorRegion.skin =>
        sprite?.skinColorHex ?? palette.skin.toARGB32(),
      CampusSpriteColorRegion.iris =>
        sprite?.irisColorHex ?? palette.iris.toARGB32(),
      CampusSpriteColorRegion.shirt =>
        sprite?.shirtColorHex ?? palette.shirt.toARGB32(),
      CampusSpriteColorRegion.collar =>
        sprite?.collarColorHex ?? palette.collar.toARGB32(),
      CampusSpriteColorRegion.bag =>
        sprite?.bagColorHex ?? campusSpriteBagColorHexes.first,
    };
  }

  void _setRegionColor(CampusSpriteColorRegion region, int hex) {
    final appearance = widget.appearance;
    final sprite =
        appearance.effectiveSprite ?? const CampusSpriteCustomization();
    final edited = switch (region) {
      CampusSpriteColorRegion.hair => sprite.copyWith(hairColorHex: hex),
      CampusSpriteColorRegion.skin => sprite.copyWith(skinColorHex: hex),
      CampusSpriteColorRegion.iris => sprite.copyWith(irisColorHex: hex),
      CampusSpriteColorRegion.shirt => sprite.copyWith(shirtColorHex: hex),
      CampusSpriteColorRegion.collar => sprite.copyWith(collarColorHex: hex),
      CampusSpriteColorRegion.bag => sprite.copyWith(bagColorHex: hex),
    };
    widget.onAppearanceChanged(
      appearance.withSpriteConfig(
        spriteMode: CampusPlayerSpriteMode.custom,
        customSprite: edited,
      ),
    );
  }

  void _setThemeColor(int index, int hex) {
    final custom = widget.appearance.customPortrait;
    if (custom == null) return;
    final next = List<int>.from(custom.paletteColors);
    while (next.length <= index) {
      next.add(campusEditorialThemeColorHexes[
          next.length % campusEditorialThemeColorHexes.length]);
    }
    next[index] = hex;
    widget.onAppearanceChanged(
      widget.appearance.withCustomPortrait(
        custom.copyWith(paletteColors: List.unmodifiable(next)),
        autoApplyGeneratedSprite: false,
      ),
    );
  }

  void _resetThemePalette() {
    final custom = widget.appearance.customPortrait;
    if (custom == null) return;
    widget.onAppearanceChanged(
      widget.appearance.withCustomPortrait(
        custom.copyWith(
          paletteColors: CampusCustomPortraitService.defaultEditorialPalette,
        ),
        autoApplyGeneratedSprite: false,
      ),
    );
  }

  void _resetRegionColor(CampusSpriteColorRegion region) {
    final palette = widget.appearance.look.spritePalette;
    final fallback = switch (region) {
      CampusSpriteColorRegion.hair => palette.hair.toARGB32(),
      CampusSpriteColorRegion.skin => palette.skin.toARGB32(),
      CampusSpriteColorRegion.iris => palette.iris.toARGB32(),
      CampusSpriteColorRegion.shirt => palette.shirt.toARGB32(),
      CampusSpriteColorRegion.collar => palette.collar.toARGB32(),
      CampusSpriteColorRegion.bag => campusSpriteBagColorHexes.first,
    };
    _setRegionColor(region, fallback);
  }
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
            controller: widget.nameController,
            focusNode: _nameFocusNode,
            maxLength: 24,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            style: careerReportTitleStyle.copyWith(color: gameInk, fontSize: 20),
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
            onFieldSubmitted: widget.onNameSubmitted,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (choice, label, icon) in choices)
              IconButton(
                key: ValueKey('campus-profile-pronoun-$choice'),
                tooltip: label,
                isSelected: widget.pronounChoice == choice,
                style:
                    campusPaperToolStyle(selected: widget.pronounChoice == choice),
                icon: Icon(icon, size: 19),
                onPressed: () => widget.onPronounChoiceChanged(choice),
              ),
          ],
        ),
        if (widget.pronounChoice == 'custom')
          TextField(
            key: const ValueKey('campus-profile-pronoun-custom-input'),
            controller: widget.customPronounController,
            focusNode: _customPronounFocusNode,
            onChanged: (_) => setState(() {}),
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

  CampusSpriteCustomization get _sprite =>
      widget.appearance.effectiveSprite ?? const CampusSpriteCustomization();

  void _updateSprite(CampusSpriteCustomization next) {
    widget.onAppearanceChanged(
      widget.appearance.withSpriteConfig(
        spriteMode: CampusPlayerSpriteMode.custom,
        customSprite: next,
      ),
    );
  }

  Widget _headCropPreview(CampusSpriteCustomization override) => ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: 74,
          maxWidth: 74,
          minHeight: 74,
          maxHeight: 74,
          child: CampusPlayerSpritePreview(
            appearance: widget.appearance.withSpriteConfig(
              spriteMode: CampusPlayerSpriteMode.custom,
              customSprite: override,
            ),
            spriteOverride: override,
            size: 74,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.choose('Portrait', '立绘'),
      context.choose('Colors', '调色'),
      context.choose('Hair', '发型'),
      context.choose('Outfit', '穿搭'),
      context.choose('Gear', '配饰'),
      context.choose('Info', '资料'),
    ];
    final sprite = _sprite;
    final previewAppearance = widget.appearance.withSpriteConfig(
      spriteMode: CampusPlayerSpriteMode.custom,
      customSprite: sprite,
    );
    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          Container(
            color: panelInk,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: CampusStudioPreviewCard(
              appearance: widget.appearance,
              displayName: widget.nameController.text,
              pronounChoice: widget.pronounChoice,
              customPronoun: widget.customPronounController.text,
              onEditName: () => _focusInfoField(_nameFocusNode),
              onPronounChoiceChanged: widget.onPronounChoiceChanged,
              onEditCustomPronoun: () =>
                  _focusInfoField(_customPronounFocusNode),
              previewKey: const ValueKey('campus-profile-face-preview'),
            ),
          ),
          CampusStudioNav(
            labels: labels,
            activeIndex: _tabIndex,
            onSelected: _selectTab,
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                if (_tabIndex != index) {
                  setState(() => _tabIndex = index);
                }
              },
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                  children: [
                    CampusCollapsibleSection(
                      title: context.choose('Custom Portrait', '导入立绘 / 真人照'),
                      child: CampusCustomPortraitActionBar(
                        appearance: widget.appearance,
                        compact: true,
                        onChanged: widget.onAppearanceChanged,
                      ),
                    ),
                    const SizedBox(height: 10),
                    CampusCollapsibleSection(
                      title: context.choose('Built-in Looks', '内置立绘'),
                      child: CampusStudioLookPicker(
                        selectedLook: widget.appearance.look,
                        onSelected: widget.onLookSelected,
                      ),
                    ),
                    if (!widget.appearance.hasCustomPortrait) ...[
                      const SizedBox(height: 10),
                      CampusCollapsibleSection(
                        title: context.choose('Expression', '默认表情'),
                        initiallyExpanded: false,
                        child: CampusIdleFacePicker(
                          appearance: widget.appearance,
                          keyPrefix: 'campus-profile-idle-face',
                          onSelected: (frame) => widget.onAppearanceChanged(
                            widget.appearance.withIdleFace(frame),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                CampusSpriteColorsTab(
                  colorForRegion: _regionColorHex,
                  onColorChanged: _setRegionColor,
                  onColorReset: _resetRegionColor,
                  themePaletteColors:
                      widget.appearance.customPortrait?.paletteColors,
                  onThemeColorChanged: _setThemeColor,
                  onThemeColorReset: _resetThemePalette,
                ),
                CampusSpriteHairTab(
                  hairStyle: sprite.hairStyle,
                  isWoman: widget.appearance.look.isWoman,
                  hairColorHex: _regionColorHex(CampusSpriteColorRegion.hair),
                  hairPreviewBuilder: (id) =>
                      _headCropPreview(sprite.copyWith(hairStyle: id)),
                  onHairStyleChanged: (id) =>
                      _updateSprite(sprite.copyWith(hairStyle: id)),
                  onHairColorChanged: (hex) =>
                      _setRegionColor(CampusSpriteColorRegion.hair, hex),
                  onHairColorReset: () =>
                      _resetRegionColor(CampusSpriteColorRegion.hair),
                ),
                CampusSpriteOutfitTab(
                  clothes: sprite.clothes,
                  clothesPreviewBuilder: (id) => CampusPlayerSpritePreview(
                    appearance: previewAppearance,
                    spriteOverride: sprite.copyWith(clothes: id),
                    size: 54,
                  ),
                  onClothesChanged: (id) =>
                      _updateSprite(sprite.copyWith(clothes: id)),
                  colorForRegion: _regionColorHex,
                  onColorChanged: _setRegionColor,
                  onColorReset: _resetRegionColor,
                ),
                CampusSpriteGearTab(
                  bag: sprite.bag,
                  bagColorHex: _regionColorHex(CampusSpriteColorRegion.bag),
                  glassesShape: sprite.glasses == true
                      ? sprite.glassesShape ?? CampusGlassesShape.defaultShape
                      : null,
                  facialHair: sprite.facialHair,
                  bagPreviewBuilder: (id) => CampusPlayerSpritePreview(
                    appearance: previewAppearance,
                    spriteOverride: sprite.copyWith(bag: id),
                    size: 54,
                  ),
                  glassesPreviewBuilder: (option) => _headCropPreview(
                    sprite.copyWith(
                      glasses: option != null,
                      glassesShape: option,
                    ),
                  ),
                  facialHairPreviewBuilder: (choice) => _headCropPreview(
                    sprite.copyWith(facialHair: choice),
                  ),
                  onBagChanged: (id) =>
                      _updateSprite(sprite.copyWith(bag: id)),
                  onBagColorChanged: (hex) =>
                      _setRegionColor(CampusSpriteColorRegion.bag, hex),
                  onBagColorReset: () =>
                      _resetRegionColor(CampusSpriteColorRegion.bag),
                  onGlassesChanged: (shape) => _updateSprite(
                    sprite.copyWith(
                      glasses: shape != null,
                      glassesShape: shape,
                    ),
                  ),
                  onFacialHairChanged: (style) =>
                      _updateSprite(sprite.copyWith(facialHair: style)),
                  extraFooter: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderSubtle),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.choose('Soft Blush', '柔和腮红'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: gameInk,
                        ),
                      ),
                      value: sprite.isWoman ?? widget.appearance.look.isWoman,
                      activeColor: seafoam,
                      onChanged: (v) {
                        CampusAudio.playSoftTap();
                        _updateSprite(sprite.copyWith(isWoman: v));
                      },
                    ),
                  ),
                ),
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  children: [_identityEditor(context)],
                ),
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
  final _editorKey = GlobalKey<CampusProfileStudioEditorState>();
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
    final valid = _editorKey.currentState?.validateAndRevealError() ??
        (_form.currentState?.validate() ?? false);
    final name = CampusRun.validStudentName(_name.text);
    if (!valid || name == null) return;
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
        key: _editorKey,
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
      if (_labelForKey(campusSpriteClothesOptions, spriteOverride.clothes, isZh)
          case final clothesLabel?)
        clothesLabel,
      if (_labelForKey(campusSpriteBagOptions, spriteOverride.bag, isZh)
          case final bagLabel? when spriteOverride.bag != 'none')
        bagLabel,
      if (npcStyle.glasses) context.choose('Glasses', '戴眼镜'),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: careerReportPaper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: careerReportRuleStrong),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (customPortrait != null &&
              customPortrait!.isValid &&
              File(customPortrait!.avatarPath).existsSync()) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image(
                image: CampusPortraitImage(File(customPortrait!.avatarPath)),
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                width: 74,
                height: 74,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: surfaceCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderDefault),
            ),
            alignment: Alignment.center,
            child: CampusContactAvatar(
              isCrush ? CampusBond.romance : CampusBond.friendship,
              size: 80,
              npc: npcStyle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: softInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final tag in tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: surfaceCardMuted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: softInk,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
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

/// Full-screen classmate / faculty customizer (replaces AlertDialog with shadow).
class CampusContactStudioPage extends StatefulWidget {
  const CampusContactStudioPage({
    super.key,
    required this.name,
    required this.isClassmate,
    required this.initialRole,
    required this.initialLook,
    this.initialGender,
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
  final String? initialGender;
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
  late final _customGender = TextEditingController(
    text: (widget.initialGender != null &&
            widget.initialGender != 'man' &&
            widget.initialGender != 'woman')
        ? widget.initialGender!
        : '',
  );
  late CampusContactSpriteOverride _spriteOverride =
      widget.initialSprite ?? const CampusContactSpriteOverride();
  late bool _isCrush = widget.initialIsCrush;
  late String _genderChoice = switch (widget.initialGender?.trim()) {
    'man' => 'man',
    'woman' => 'woman',
    final s? when s.isNotEmpty => 'custom',
    _ => _baseNpcStyle.isWoman ? 'woman' : 'man',
  };
  late bool _isWoman = _genderChoice == 'woman' ||
      (_genderChoice == 'custom' && _baseNpcStyle.isWoman);
  bool _genderChanged = false;
  bool _spriteChanged = false;
  late CampusCustomPortrait? _customPortrait = widget.initialPortrait;
  bool _portraitChanged = false;
  bool _clearPortrait = false;
  bool _saving = false;
  bool _generating = false;
  String? _error;

  late final PageController _pageController;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  CampusNpcStyle get _baseNpcStyle =>
      widget.initialNpcStyle ??
      CampusNpcStyle.fromPortraitLook(widget.initialLook);

  CampusNpcStyle get _previewNpcStyle =>
      _baseNpcStyle.withGender(_isWoman).withSpriteOverride(_spriteOverride);

  @override
  void dispose() {
    _pageController.dispose();
    _name.dispose();
    _role.dispose();
    _customGender.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_tabIndex == index) return;
    setState(() => _tabIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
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
        _genderChoice = pickedWoman ? 'woman' : 'man';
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

  Future<void> _generateFromPortrait() async {
    if (_generating || _saving) return;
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
        targetIsWoman: _previewNpcStyle.isWoman,
      );
      if (!mounted) return;
      setState(() {
        _spriteOverride = generated;
        _spriteChanged = true;
        _generating = false;
      });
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

  Future<void> _confirmReset() async {
    final reset = widget.onReset;
    if (_saving || reset == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.choose('Restore Default', '还原默认设置')),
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
      if (_tabIndex != 0) {
        _selectTab(0);
      }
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
          gender: _genderChanged
              ? (_genderChoice == 'custom'
                  ? _customGender.text.trim()
                  : _genderChoice)
              : null,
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

  Widget _buildInfoTab(BuildContext context) {
    const rolePresets = CampusTerms.classmateRolePresetsEn;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('campus-contact-pick-portrait'),
              onPressed: _saving ? null : _pickPortraitFromLibrary,
              icon: const Icon(Icons.photo_library_outlined, size: 17),
              label: Text(context.choose('Portrait Library', '从立绘图库替换')),
            ),
            OutlinedButton.icon(
              key: const ValueKey('contact-sprite-from-portrait-btn'),
              onPressed: _saving || _generating ? null : _generateFromPortrait,
              icon: _generating
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.8),
                    )
                  : const Icon(Icons.auto_awesome_outlined, size: 16),
              label: Text(context.choose('From Portrait', '从立绘生成')),
            ),
            if (!_clearPortrait &&
                _customPortrait != null &&
                _customPortrait!.isValid)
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
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('campus-contact-name-field'),
          controller: _name,
          enabled: !_saving,
          maxLength: 24,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.done,
          onSubmitted: widget.isClassmate ? null : (_) => _save(),
          decoration: InputDecoration(
            labelText: context.choose('Name', '名字'),
            errorText: _error,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CampusChoiceChip(
              key: const ValueKey('campus-contact-gender-man'),
              label: context.choose('Male', '男'),
              selected: _genderChoice == 'man',
              fontWeight: FontWeight.w500,
              selectedFontWeight: FontWeight.w600,
              onSelected: _saving
                  ? null
                  : (_) {
                      CampusAudio.playSoftTap();
                      setState(() {
                        _genderChoice = 'man';
                        _isWoman = false;
                        _genderChanged = true;
                      });
                    },
            ),
            CampusChoiceChip(
              key: const ValueKey('campus-contact-gender-woman'),
              label: context.choose('Female', '女'),
              selected: _genderChoice == 'woman',
              fontWeight: FontWeight.w500,
              selectedFontWeight: FontWeight.w600,
              onSelected: _saving
                  ? null
                  : (_) {
                      CampusAudio.playSoftTap();
                      setState(() {
                        _genderChoice = 'woman';
                        _isWoman = true;
                        _genderChanged = true;
                      });
                    },
            ),
            CampusChoiceChip(
              key: const ValueKey('campus-contact-gender-custom'),
              label: context.choose('Custom', '自定义'),
              selected: _genderChoice == 'custom',
              fontWeight: FontWeight.w500,
              selectedFontWeight: FontWeight.w600,
              onSelected: _saving
                  ? null
                  : (_) {
                      CampusAudio.playSoftTap();
                      setState(() {
                        _genderChoice = 'custom';
                        _genderChanged = true;
                      });
                    },
            ),
            if (widget.isClassmate)
              InkWell(
                key: const ValueKey('campus-contact-crush-toggle'),
                borderRadius: BorderRadius.circular(999),
                onTap: _saving
                    ? null
                    : () {
                        CampusAudio.playSoftTap();
                        setState(() => _isCrush = !_isCrush);
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _isCrush
                        ? alert.withValues(alpha: 0.12)
                        : surfaceCard,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _isCrush
                          ? alert.withValues(alpha: 0.65)
                          : borderSubtle,
                      width: _isCrush ? 1.1 : 0.85,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isCrush
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 14,
                        color: _isCrush ? alert : softInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        context.choose('Crush', '心动对象'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              _isCrush ? FontWeight.w600 : FontWeight.w500,
                          color: _isCrush ? alert : gameInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (_genderChoice == 'custom') ...[
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('campus-contact-gender-custom-field'),
            controller: _customGender,
            enabled: !_saving,
            maxLength: 16,
            onChanged: (_) => setState(() => _genderChanged = true),
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              labelText: context.choose('Custom gender', '自定义性别'),
            ),
          ),
        ],
        if (widget.isClassmate) ...[
          const SizedBox(height: 12),
          Builder(builder: (context) {
            final selectedTags = _role.text
                .split(RegExp(r'\s*[·,，/、]\s*'))
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            return Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final preset in rolePresets)
                  CampusChoiceChip(
                    label: preset,
                    selected: selectedTags.contains(preset),
                    fontWeight: FontWeight.w500,
                    selectedFontWeight: FontWeight.w600,
                    onSelected: _saving
                        ? null
                        : (_) {
                            CampusAudio.playSoftTap();
                            setState(() {
                              final next = List<String>.of(selectedTags);
                              if (next.contains(preset)) {
                                next.remove(preset);
                              } else {
                                next.add(preset);
                              }
                              final joined = next.join(' · ');
                              _role.text = joined.length > 40
                                  ? joined.substring(0, 40)
                                  : joined;
                            });
                          },
                  ),
              ],
            );
          }),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('campus-contact-role-field'),
            controller: _role,
            enabled: !_saving,
            maxLength: 40,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: context.choose('Custom role', '自定义身份'),
              hintText: context.choose(
                CampusTerms.classmateRoleHintEn,
                CampusTerms.classmateRoleHintZh,
              ),
            ),
          ),
        ],
        if (widget.onReset != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('campus-contact-reset'),
            onPressed: _saving ? null : _confirmReset,
            style: OutlinedButton.styleFrom(foregroundColor: alert),
            icon: const Icon(Icons.restore_rounded, size: 18),
            label: Text(context.choose('Restore Default', '还原默认设置')),
          ),
        ],
      ],
    );
  }

  int _regionFallbackHex(CampusSpriteColorRegion region) {
    final base = _baseNpcStyle.withGender(_isWoman);
    return switch (region) {
      CampusSpriteColorRegion.hair => base.hair.toARGB32(),
      CampusSpriteColorRegion.skin => base.skin.toARGB32(),
      CampusSpriteColorRegion.iris =>
        (base.iris ?? base.portrait?.spritePalette.iris ?? const Color(0xff3c2e28))
            .toARGB32(),
      CampusSpriteColorRegion.shirt => base.shirt.toARGB32(),
      CampusSpriteColorRegion.collar => base.collar.toARGB32(),
      CampusSpriteColorRegion.bag => campusSpriteBagColorHexes.first,
    };
  }

  int _regionColorHex(CampusSpriteColorRegion region) {
    final ov = _spriteOverride;
    final explicit = switch (region) {
      CampusSpriteColorRegion.hair => ov.hairColorHex,
      CampusSpriteColorRegion.skin => ov.skinColorHex,
      CampusSpriteColorRegion.iris => ov.irisColorHex,
      CampusSpriteColorRegion.shirt => ov.shirtColorHex,
      CampusSpriteColorRegion.collar => ov.collarColorHex,
      CampusSpriteColorRegion.bag => ov.bagColorHex,
    };
    return explicit ?? _regionFallbackHex(region);
  }

  void _setRegionColor(CampusSpriteColorRegion region, int hex) {
    setState(() {
      _spriteOverride = switch (region) {
        CampusSpriteColorRegion.hair =>
          _spriteOverride.copyWith(hairColorHex: hex),
        CampusSpriteColorRegion.skin =>
          _spriteOverride.copyWith(skinColorHex: hex),
        CampusSpriteColorRegion.iris =>
          _spriteOverride.copyWith(irisColorHex: hex),
        CampusSpriteColorRegion.shirt =>
          _spriteOverride.copyWith(shirtColorHex: hex),
        CampusSpriteColorRegion.collar =>
          _spriteOverride.copyWith(collarColorHex: hex),
        CampusSpriteColorRegion.bag =>
          _spriteOverride.copyWith(bagColorHex: hex),
      };
      _spriteChanged = true;
    });
  }

  void _resetRegionColor(CampusSpriteColorRegion region) =>
      _setRegionColor(region, _regionFallbackHex(region));

  Widget _headCropPreview(
    CampusNpcStyle previewStyle,
    CampusContactSpriteOverride ov,
  ) =>
      ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: 74,
          maxWidth: 74,
          minHeight: 74,
          maxHeight: 74,
          child: CampusContactAvatar(
            CampusBond.friendship,
            size: 74,
            npc: previewStyle.withSpriteOverride(ov),
          ),
        ),
      );
  @override
  Widget build(BuildContext context) {
    final previewStyle = _previewNpcStyle;
    final ov = _spriteOverride;
    final labels = [
      context.choose('Info', '资料'),
      context.choose('Colors', '调色'),
      context.choose('Hair', '发型'),
      context.choose('Outfit', '穿搭'),
      context.choose('Gear', '配饰'),
    ];
    return CampusStudioScaffold(
      title: widget.isClassmate
          ? context.choose('Customize Classmate', '自定义同学')
          : context.choose('Customize Faculty', '自定义教授'),
      saveKey: const ValueKey('campus-contact-name-save'),
      saveLabel: context.choose('Save changes', '保存修改'),
      saving: _saving,
      onSave: _save,
      body: Column(
        children: [
          Container(
            color: panelInk,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: _CampusContactSpritePreviewCard(
              npcStyle: previewStyle,
              spriteOverride: ov,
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
          ),
          CampusStudioNav(
            labels: labels,
            activeIndex: _tabIndex,
            onSelected: _selectTab,
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                if (_tabIndex != index) {
                  setState(() => _tabIndex = index);
                }
              },
              children: [
                _buildInfoTab(context),
                CampusSpriteColorsTab(
                  colorForRegion: _regionColorHex,
                  onColorChanged: _setRegionColor,
                  onColorReset: _resetRegionColor,
                  enabled: !_saving,
                ),
                CampusSpriteHairTab(
                  hairStyle: ov.hairStyle,
                  isWoman: previewStyle.isWoman,
                  hairColorHex: _regionColorHex(CampusSpriteColorRegion.hair),
                  hairPreviewBuilder: (id) =>
                      _headCropPreview(previewStyle, ov.copyWith(hairStyle: id)),
                  onHairStyleChanged: (id) => setState(() {
                    _spriteOverride = ov.copyWith(hairStyle: id);
                    _spriteChanged = true;
                  }),
                  onHairColorChanged: (hex) =>
                      _setRegionColor(CampusSpriteColorRegion.hair, hex),
                  onHairColorReset: () =>
                      _resetRegionColor(CampusSpriteColorRegion.hair),
                  enabled: !_saving,
                ),
                CampusSpriteOutfitTab(
                  clothes: ov.clothes,
                  clothesPreviewBuilder: (id) => CampusContactAvatar(
                    CampusBond.friendship,
                    size: 54,
                    npc: previewStyle.withSpriteOverride(
                      ov.copyWith(clothes: id),
                    ),
                  ),
                  onClothesChanged: (id) => setState(() {
                    _spriteOverride = ov.copyWith(clothes: id);
                    _spriteChanged = true;
                  }),
                  colorForRegion: _regionColorHex,
                  onColorChanged: _setRegionColor,
                  onColorReset: _resetRegionColor,
                  enabled: !_saving,
                ),
                CampusSpriteGearTab(
                  bag: ov.bag,
                  bagColorHex: _regionColorHex(CampusSpriteColorRegion.bag),
                  glassesShape: previewStyle.glasses
                      ? ov.glassesShape ?? CampusGlassesShape.defaultShape
                      : null,
                  facialHair: ov.facialHair,
                  bagPreviewBuilder: (id) => CampusContactAvatar(
                    CampusBond.friendship,
                    size: 54,
                    npc: previewStyle.withSpriteOverride(
                      ov.copyWith(bag: id),
                    ),
                  ),
                  glassesPreviewBuilder: (option) => _headCropPreview(
                    previewStyle,
                    ov.copyWith(
                      glasses: option != null,
                      glassesShape: option,
                    ),
                  ),
                  facialHairPreviewBuilder: (choice) => _headCropPreview(
                    previewStyle,
                    ov.copyWith(facialHair: choice),
                  ),
                  onBagChanged: (id) => setState(() {
                    _spriteOverride = ov.copyWith(bag: id);
                    _spriteChanged = true;
                  }),
                  onBagColorChanged: (hex) =>
                      _setRegionColor(CampusSpriteColorRegion.bag, hex),
                  onBagColorReset: () =>
                      _resetRegionColor(CampusSpriteColorRegion.bag),
                  onGlassesChanged: (shape) => setState(() {
                    _spriteOverride = ov.copyWith(
                      glasses: shape != null,
                      glassesShape: shape,
                    );
                    _spriteChanged = true;
                  }),
                  onFacialHairChanged: (style) => setState(() {
                    _spriteOverride = ov.copyWith(facialHair: style);
                    _spriteChanged = true;
                  }),
                  enabled: !_saving,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
