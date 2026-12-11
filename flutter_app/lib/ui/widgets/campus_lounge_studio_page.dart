import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart'
    show
        CampusContactAvatar,
        CampusPlayerSpritePreview,
        CampusSpriteExpression,
        campusPersonStyle;
import 'campus_lounge_catalog.dart';
import 'campus_lounge_stage.dart';
import 'scene/campus_scene_spec.dart';

class CampusLoungeStudioPage extends StatefulWidget {
  const CampusLoungeStudioPage({
    super.key,
    required this.run,
    required this.appearance,
    this.initialThemeOverride,
    this.initialResidentIds,
    this.initialSceneId,
    this.initialSettingOverride,
    this.initialActivityOverride,
    this.initialExpressionOverride,
    this.initialFxOverride,
    required this.onChanged,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final String? initialThemeOverride;
  final List<String>? initialResidentIds;
  final String? initialSceneId;
  final String? initialSettingOverride;
  final String? initialActivityOverride;
  final String? initialExpressionOverride;
  final String? initialFxOverride;
  final CampusLoungeChanged onChanged;

  @override
  State<CampusLoungeStudioPage> createState() => _CampusLoungeStudioPageState();
}

class _CampusLoungeStudioPageState extends State<CampusLoungeStudioPage> {
  late String? _themeOverride;
  late List<String> _residentIds;
  late String? _sceneId;
  late String? _settingOverride;
  late String? _activityOverride;
  late String? _expressionOverride;
  late String? _fxOverride;

  late final List<CampusLoungePreset> _presets;
  late final List<CampusPerson> _roster;

  String _presetCategory = 'all';
  String _settingFilter = '';
  CampusActivityFamily? _activityFamily;

  @override
  void initState() {
    super.initState();
    _presets = buildCampusLoungePresets();
    _roster = buildCampusLoungeRoster(widget.run);
    _themeOverride = widget.initialThemeOverride;
    _sceneId = widget.initialSceneId;
    if (_sceneId == null || _sceneId!.isEmpty) {
      _sceneId = loungeSceneIdForDormTheme(_themeOverride);
    }
    _settingOverride = widget.initialSettingOverride;
    _activityOverride = widget.initialActivityOverride;
    _expressionOverride = widget.initialExpressionOverride;
    _fxOverride = widget.initialFxOverride;

    final validIds = {for (final p in _roster) p.id};
    final initialIds = widget.initialResidentIds;
    if (initialIds != null) {
      final firstValid = initialIds.where(validIds.contains).take(1).toList();
      _residentIds = firstValid;
    } else if (_roster.isNotEmpty) {
      _residentIds = [_roster.first.id];
    } else {
      _residentIds = [];
    }
  }

  void _emitChange() {
    widget.onChanged(
      themeOverride: _themeOverride,
      residentIds: List<String>.unmodifiable(_residentIds),
      sceneId: _sceneId,
      settingOverride: _settingOverride,
      activityOverride: _activityOverride,
      expressionOverride: _expressionOverride,
      fxOverride: _fxOverride,
    );
  }

  void _applyPreset(CampusLoungePreset preset) {
    setState(() {
      _sceneId = preset.id;
      _themeOverride = preset.isDorm ? preset.dormTheme : _themeOverride;
      _settingOverride = null;
      _activityOverride = null;
    });
    _emitChange();
  }

  void _selectPartner(String? personId) {
    setState(() {
      if (personId == null || _residentIds.contains(personId)) {
        _residentIds = [];
      } else {
        _residentIds = [personId];
      }
    });
    _emitChange();
  }

  void _resetAll() {
    setState(() {
      _sceneId = 'dorm_auto';
      _themeOverride = null;
      _settingOverride = null;
      _activityOverride = null;
      _expressionOverride = null;
      _fxOverride = null;
      _residentIds = _roster.isNotEmpty ? [_roster.first.id] : [];
    });
    _emitChange();
  }

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;
    final filteredPresets = _presetCategory == 'all'
        ? _presets
        : _presets.where((p) => p.categoryKey == _presetCategory).toList();

    final settingQuery = _settingFilter.trim().toLowerCase();
    final filteredSettings = CampusSetting.values.where((s) {
      if (settingQuery.isEmpty) return true;
      final zh = loungeSettingLabel(s, isZh: true).toLowerCase();
      final en = loungeSettingLabel(s, isZh: false).toLowerCase();
      return zh.contains(settingQuery) ||
          en.contains(settingQuery) ||
          s.name.toLowerCase().contains(settingQuery);
    }).toList();

    final filteredActivities = CampusSceneActivity.values.where((a) {
      if (_activityFamily == null) return true;
      return a.family == _activityFamily;
    }).toList();

    return Scaffold(
      backgroundColor: surfaceCanvas,
      appBar: AppBar(
        backgroundColor: panelInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isZh ? '场景与动画工坊' : 'Scene & Animation Studio',
          style: campusHeading.copyWith(fontSize: 16, color: gameInk),
        ),
        actions: [
          TextButton.icon(
            onPressed: _resetAll,
            icon: const Icon(Icons.restart_alt_rounded, size: 17),
            label: Text(isZh ? '重置' : 'Reset'),
            style: TextButton.styleFrom(foregroundColor: softInk),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: panelInk,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: CampusLoungeStagePreview(
              run: widget.run,
              appearance: widget.appearance,
              themeOverride: _themeOverride,
              residentIds: _residentIds,
              sceneId: _sceneId,
              settingOverride: _settingOverride,
              activityOverride: _activityOverride,
              expressionOverride: _expressionOverride,
              fxOverride: _fxOverride,
              height: 196,
              interactive: true,
            ),
          ),
          const Divider(height: 1, thickness: 1, color: borderSubtle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                _SectionHeader(
                  title: isZh ? '预设场景（一键套用）' : 'Preset Scenes (One-Tap)',
                  subtitle: isZh
                      ? '包含宿舍主题与全部剧情场景'
                      : 'Dorm themes & all campus event scenes',
                ),
                const SizedBox(height: 8),
                _buildPresetCategoryBar(isZh),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredPresets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final preset = filteredPresets[index];
                      final selected = _sceneId == preset.id &&
                          _settingOverride == null &&
                          _activityOverride == null;
                      return _StudioChip(
                        label: isZh ? preset.titleZh : preset.titleEn,
                        selected: selected,
                        onTap: () => _applyPreset(preset),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: isZh ? '出场人物（1–2 人）' : 'Cast (1–2 People)',
                  subtitle: isZh
                      ? '自己单独出场，或选 1 位已认识的同学/教授同框'
                      : 'Go solo or pair with 1 known classmate or professor',
                ),
                const SizedBox(height: 8),
                _buildCastSection(isZh),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: isZh ? '独立切换背景地点' : 'Background Location',
                  subtitle: _settingOverride == null
                      ? (isZh ? '当前：跟随预设' : 'Current: Preset')
                      : (isZh ? '已覆盖预设地点' : 'Custom override'),
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (value) => setState(() => _settingFilter = value),
                  style: const TextStyle(fontSize: 13, color: gameInk),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: isZh ? '搜索地点（如 图书馆、大渔湾、实验室）' : 'Filter locations...',
                    hintStyle: const TextStyle(fontSize: 12.5, color: softInk),
                    prefixIcon: const Icon(Icons.search_rounded, size: 17, color: softInk),
                    filled: true,
                    fillColor: surfaceCard,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: borderSubtle),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: borderSubtle),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 112,
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (settingQuery.isEmpty)
                          _StudioChip(
                            label: isZh ? '跟随预设' : 'Preset',
                            selected: _settingOverride == null,
                            onTap: () {
                              setState(() => _settingOverride = null);
                              _emitChange();
                            },
                          ),
                        for (final setting in filteredSettings)
                          _StudioChip(
                            label: loungeSettingLabel(setting, isZh: isZh),
                            selected: _settingOverride == setting.name,
                            onTap: () {
                              setState(() => _settingOverride = setting.name);
                              _emitChange();
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: isZh ? '独立切换人物动作' : 'Character Action',
                  subtitle: _activityOverride == null
                      ? (isZh ? '当前：跟随预设' : 'Current: Preset')
                      : (isZh ? '已覆盖预设动作' : 'Custom override'),
                ),
                const SizedBox(height: 8),
                _buildActivityFamilyBar(isZh),
                const SizedBox(height: 8),
                SizedBox(
                  height: 112,
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (_activityFamily == null)
                          _StudioChip(
                            label: isZh ? '跟随预设' : 'Preset',
                            selected: _activityOverride == null,
                            onTap: () {
                              setState(() => _activityOverride = null);
                              _emitChange();
                            },
                          ),
                        for (final act in filteredActivities)
                          _StudioChip(
                            label: loungeActivityLabel(act, isZh: isZh),
                            selected: _activityOverride == act.name,
                            onTap: () {
                              setState(() => _activityOverride = act.name);
                              _emitChange();
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: isZh ? '人物表情' : 'Character Expression',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _StudioChip(
                      label: isZh ? '默认循环' : 'Default',
                      selected: _expressionOverride == null,
                      onTap: () {
                        setState(() => _expressionOverride = null);
                        _emitChange();
                      },
                    ),
                    for (final exp in CampusSpriteExpression.values)
                      _StudioChip(
                        label: loungeExpressionLabel(exp, isZh: isZh),
                        selected: _expressionOverride == exp.name,
                        onTap: () {
                          setState(() => _expressionOverride = exp.name);
                          _emitChange();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                _SectionHeader(
                  title: isZh ? '人物特效' : 'Character FX',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final fx in campusLoungeFxOptions)
                      _StudioChip(
                        label: isZh ? fx.labelZh : fx.labelEn,
                        selected: (_fxOverride ?? 'none') == fx.id,
                        onTap: () {
                          setState(() {
                            _fxOverride = fx.id == 'none' ? null : fx.id;
                          });
                          _emitChange();
                        },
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

  Widget _buildPresetCategoryBar(bool isZh) {
    final tabs = [
      ('all', isZh ? '全部' : 'All'),
      ('dorm', isZh ? '宿舍' : 'Dorm'),
      ('academic', isZh ? '学业科研' : 'Academic'),
      ('social', isZh ? '社交互动' : 'Social'),
      ('daily', isZh ? '校园日常' : 'Daily'),
      ('special', isZh ? '特殊剧情' : 'Special'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _StudioChip(
              label: tabs[i].$2,
              selected: _presetCategory == tabs[i].$1,
              subtle: true,
              onTap: () => setState(() => _presetCategory = tabs[i].$1),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActivityFamilyBar(bool isZh) {
    final families = <(CampusActivityFamily?, String)>[
      (null, isZh ? '全部' : 'All'),
      (CampusActivityFamily.academic, isZh ? '学业科研' : 'Academic'),
      (CampusActivityFamily.social, isZh ? '社交互动' : 'Social'),
      (CampusActivityFamily.daily, isZh ? '校园日常' : 'Daily'),
      (CampusActivityFamily.special, isZh ? '特殊' : 'Special'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < families.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _StudioChip(
              label: families[i].$2,
              selected: _activityFamily == families[i].$1,
              subtle: true,
              onTap: () => setState(() => _activityFamily = families[i].$1),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCastSection(bool isZh) {
    final selectedPartnerId =
        _residentIds.isNotEmpty ? _residentIds.first : null;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => _selectPartner(null),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
            decoration: BoxDecoration(
              color: selectedPartnerId == null ? academicMist : surfaceCard,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selectedPartnerId == null
                    ? seafoam.withValues(alpha: 0.65)
                    : borderSubtle,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: Container(
                    width: 24,
                    height: 24,
                    color: surfaceCardMuted,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      child: CampusPlayerSpritePreview(
                        appearance: widget.appearance,
                        size: 34,
                        expression: CampusSpriteExpression.smile,
                        showBag: false,
                        paintGroundShadow: false,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isZh ? '仅自己 (1人)' : 'Solo (1)',
                  style: TextStyle(
                    fontSize: 12,
                    color: selectedPartnerId == null ? seafoam : gameInk,
                    fontWeight: selectedPartnerId == null
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final person in _roster)
          _buildPersonChip(
            person,
            selected: selectedPartnerId == person.id,
            isZh: isZh,
          ),
      ],
    );
  }

  Widget _buildPersonChip(
    CampusPerson person, {
    required bool selected,
    required bool isZh,
  }) {
    final style = campusPersonStyle(widget.run, person.styleKey);
    final bond = person.isProfessor
        ? CampusBond.mentor
        : (person.isDating || person.isCrush)
            ? CampusBond.romance
            : CampusBond.friendship;

    return InkWell(
      key: ValueKey('campus-studio-cast-${person.id}'),
      borderRadius: BorderRadius.circular(999),
      onTap: () => _selectPartner(person.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
        decoration: BoxDecoration(
          color: selected ? academicMist : surfaceCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? seafoam.withValues(alpha: 0.65) : borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Container(
                width: 24,
                height: 24,
                color: selected ? surfaceCard : surfaceCardMuted,
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  child: CampusContactAvatar(
                    bond,
                    size: 34,
                    npc: style,
                    expression: selected
                        ? CampusSpriteExpression.smile
                        : CampusSpriteExpression.calm,
                    showBag: false,
                    paintGroundShadow: false,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),
            if (person.isProfessor) ...[
              Icon(
                Icons.school_outlined,
                size: 12,
                color: selected ? seafoam : softInk,
              ),
              const SizedBox(width: 3),
            ],
            Text(
              person.displayName(chinese: isZh),
              style: TextStyle(
                fontSize: 12,
                color: selected ? seafoam : gameInk,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          title,
          style: campusHeading.copyWith(fontSize: 13.5, color: gameInk),
        ),
        if (subtitle != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: softInk),
            ),
          ),
        ],
      ],
    );
  }
}

class _StudioChip extends StatelessWidget {
  const _StudioChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtle = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsets.symmetric(
          horizontal: subtle ? 10 : 11,
          vertical: subtle ? 5 : 6,
        ),
        decoration: BoxDecoration(
          color: selected ? academicMist : surfaceCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? seafoam.withValues(alpha: 0.6) : borderSubtle,
            width: selected ? 1.0 : 0.85,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? seafoam : gameInk,
            fontSize: subtle ? 11.5 : 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
