import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart' show CampusTask;
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart'
    show
        CampusContactAvatar,
        CampusLiveEventViewport,
        CampusNpcStyle,
        CampusPlayerSpritePreview,
        CampusSceneBackdrop,
        CampusSpriteExpression,
        campusPersonStyle;
import 'campus_lounge_catalog.dart';
import 'campus_lounge_stage.dart';
import 'scene/campus_scene_spec.dart';

enum _StudioSection {
  presets,
  cast,
  settings,
  activities,
  expressions,
  fx;

  String label(bool isZh) => switch (this) {
        presets => isZh ? '场景' : 'Scenes',
        cast => isZh ? '人物' : 'Cast',
        settings => isZh ? '地点' : 'Places',
        activities => isZh ? '动作' : 'Action',
        expressions => isZh ? '表情' : 'Mood',
        fx => isZh ? '特效' : 'FX',
      };
}

class CampusLoungeStudioPage extends StatefulWidget {
  const CampusLoungeStudioPage({
    super.key,
    required this.run,
    required this.appearance,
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
  late List<String> _residentIds;
  late String _sceneId;
  late String? _settingOverride;
  late String? _activityOverride;
  late String? _expressionOverride;
  late String? _fxOverride;

  late final List<CampusLoungePreset> _presets;
  late final List<CampusPerson> _roster;
  late final PageController _pageController;

  _StudioSection _section = _StudioSection.presets;
  String _presetCategory = 'all';
  String _settingFilter = '';
  CampusActivityFamily? _activityFamily;
  String _editingActorId = 'all';

  @override
  void initState() {
    super.initState();
    _presets = buildCampusLoungePresets();
    _roster = buildCampusLoungeRoster(widget.run);
    _pageController = PageController(initialPage: _section.index);

    _sceneId = normalizeCampusLoungeSceneId(widget.initialSceneId);
    _settingOverride = widget.initialSettingOverride;
    _activityOverride = widget.initialActivityOverride;
    _expressionOverride = widget.initialExpressionOverride;
    _fxOverride = widget.initialFxOverride;

    final validIds = {for (final p in _roster) p.id};
    final initialIds = widget.initialResidentIds;
    if (initialIds != null) {
      _residentIds = initialIds.where(validIds.contains).take(3).toList();
    } else if (_roster.isNotEmpty) {
      _residentIds = [_roster.first.id];
    } else {
      _residentIds = [];
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _emitChange() {
    widget.onChanged(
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
      _settingOverride = null;
      _activityOverride = null;
    });
    _emitChange();
  }

  void _selectPartner(String? personId) {
    setState(() {
      if (personId == null) {
        _residentIds = [];
        _editingActorId = 'all';
      } else if (_residentIds.contains(personId)) {
        _residentIds = [..._residentIds]..remove(personId);
        if (_editingActorId == personId) {
          _editingActorId = 'all';
        }
      } else if (_residentIds.length < 3) {
        _residentIds = [..._residentIds, personId];
      }
    });
    _emitChange();
  }

  void _resetAll() {
    setState(() {
      _sceneId = campusLoungeDefaultSceneId;
      _settingOverride = null;
      _activityOverride = null;
      _expressionOverride = null;
      _fxOverride = null;
      _editingActorId = 'all';
      _residentIds = _roster.isNotEmpty ? [_roster.first.id] : [];
    });
    _emitChange();
  }

  void _selectSection(_StudioSection next) {
    if (_section == next) return;
    setState(() => _section = next);
    _pageController.animateToPage(
      next.index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  CampusPerson? get _selectedPartner {
    if (_residentIds.isEmpty) return null;
    final id = _residentIds.first;
    for (final p in _roster) {
      if (p.id == id) return p;
    }
    return null;
  }

  CampusNpcStyle? get _selectedPartnerStyle {
    final partner = _selectedPartner;
    if (partner == null) return null;
    return campusPersonStyle(widget.run, partner.styleKey);
  }

  @override
  Widget build(BuildContext context) {
    final isZh = context.isChinese;

    return Scaffold(
      backgroundColor: surfaceCanvas,
      appBar: AppBar(
        backgroundColor: panelInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isZh ? '场景与动画工坊' : 'Scene & Animation Studio',
          style: campusHeading.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: gameInk,
          ),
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
              residentIds: _residentIds,
              sceneId: _sceneId,
              settingOverride: _settingOverride,
              activityOverride: _activityOverride,
              expressionOverride: _expressionOverride,
              fxOverride: _fxOverride,
              selectedActorId: (_section == _StudioSection.expressions ||
                      _section == _StudioSection.fx)
                  ? _editingActorId
                  : null,
              onActorSelected: (actorId) =>
                  setState(() => _editingActorId = actorId),
              height: 196,
            ),
          ),
          _StudioNavigation(
            sections: _StudioSection.values,
            active: _section,
            isZh: isZh,
            onSelected: _selectSection,
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                final next = _StudioSection.values[index];
                if (_section != next) {
                  setState(() => _section = next);
                }
              },
              children: [
                _buildPresetsPage(isZh),
                _buildCastPage(isZh),
                _buildSettingsPage(isZh),
                _buildActivitiesPage(isZh),
                _buildExpressionsPage(isZh),
                _buildFxPage(isZh),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsPage(bool isZh) {
    final filteredPresets = _presetCategory == 'all'
        ? _presets
        : _presets.where((p) => p.categoryKey == _presetCategory).toList();
    final partnerStyle = _selectedPartnerStyle;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: _buildPresetCategoryBar(isZh),
        ),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.24,
            ),
            itemCount: filteredPresets.length,
            itemBuilder: (context, index) {
              final preset = filteredPresets[index];
              final selected = _sceneId == preset.id &&
                  _settingOverride == null &&
                  _activityOverride == null;
              final spec = resolveCampusLoungeSceneSpec(
                sceneId: preset.id,
                settingOverride: null,
                activityOverride: null,
                hasPartner: partnerStyle != null,
              );
              return _VisualSelectCard(
                label: isZh ? preset.titleZh : preset.titleEn,
                selected: selected,
                onTap: () => _applyPreset(preset),
                preview: _StaticSceneThumbnail(
                  spec: spec,
                  run: widget.run,
                  appearance: widget.appearance,
                  npc: partnerStyle,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCastPage(bool isZh) {
    final totalCount = 1 + _roster.length;

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.86,
      ),
      itemCount: totalCount,
      itemBuilder: (context, index) {
        if (index == 0) {
          final selected = _residentIds.isEmpty;
          return _VisualSelectCard(
            label: isZh ? '仅自己' : 'Solo',
            selected: selected,
            onTap: () => _selectPartner(null),
            preview: Container(
              color: Color.lerp(surfaceCard, seafoam, 0.08),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                child: CampusPlayerSpritePreview(
                  appearance: widget.appearance,
                  size: 74,
                  expression: CampusSpriteExpression.smile,
                  showBag: false,
                  paintGroundShadow: false,
                ),
              ),
            ),
          );
        }

        final person = _roster[index - 1];
        final selected = _residentIds.contains(person.id);
        final style = campusPersonStyle(widget.run, person.styleKey);
        final bond = person.isProfessor
            ? CampusBond.mentor
            : (person.isDating || person.isCrush)
                ? CampusBond.romance
                : CampusBond.friendship;
        final tint = Color.lerp(surfaceCard, seafoam, 0.06) ?? surfaceCard;

        return _VisualSelectCard(
          key: ValueKey('campus-studio-cast-${person.id}'),
          label: person.displayName(chinese: isZh),
          leadingIcon: person.isProfessor ? Icons.school_outlined : null,
          selected: selected,
          onTap: () => _selectPartner(person.id),
          preview: Container(
            color: tint,
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              child: CampusContactAvatar(
                bond,
                size: 74,
                npc: style,
                expression: selected
                    ? CampusSpriteExpression.smile
                    : CampusSpriteExpression.calm,
                showBag: false,
                paintGroundShadow: false,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingsPage(bool isZh) {
    final query = _settingFilter.trim().toLowerCase();
    final filteredSettings = CampusSetting.values.where((s) {
      if (query.isEmpty) return true;
      final zh = loungeSettingLabel(s, isZh: true).toLowerCase();
      final en = loungeSettingLabel(s, isZh: false).toLowerCase();
      return zh.contains(query) ||
          en.contains(query) ||
          s.name.toLowerCase().contains(query);
    }).toList();

    final baseSpec = resolveCampusLoungeSceneSpec(
      sceneId: _sceneId,
      settingOverride: null,
      activityOverride: _activityOverride,
      hasPartner: _selectedPartnerStyle != null,
    );
    final includePresetTile = query.isEmpty;
    final totalCount = (includePresetTile ? 1 : 0) + filteredSettings.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => _settingFilter = value),
            style: const TextStyle(fontSize: 13, color: gameInk),
            decoration: InputDecoration(
              isDense: true,
              hintText: isZh ? '搜索地点' : 'Search places',
              hintStyle: const TextStyle(fontSize: 12.5, color: softInk),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 17,
                color: softInk,
              ),
              filled: true,
              fillColor: surfaceCard,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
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
        ),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.32,
            ),
            itemCount: totalCount,
            itemBuilder: (context, index) {
              if (includePresetTile && index == 0) {
                return _VisualSelectCard(
                  label: isZh ? '跟随预设' : 'Preset',
                  leadingIcon: Icons.layers_outlined,
                  selected: _settingOverride == null,
                  onTap: () {
                    setState(() => _settingOverride = null);
                    _emitChange();
                  },
                  preview: RepaintBoundary(
                    child: CampusSceneBackdrop(spec: baseSpec),
                  ),
                );
              }
              final setting =
                  filteredSettings[includePresetTile ? index - 1 : index];
              final spec = resolveCampusLoungeSceneSpec(
                sceneId: _sceneId,
                settingOverride: setting.name,
                activityOverride: _activityOverride,
                hasPartner: _selectedPartnerStyle != null,
              );
              return _VisualSelectCard(
                label: loungeSettingLabel(setting, isZh: isZh),
                selected: _settingOverride == setting.name,
                onTap: () {
                  setState(() => _settingOverride = setting.name);
                  _emitChange();
                },
                preview: RepaintBoundary(
                  child: CampusSceneBackdrop(spec: spec),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActivitiesPage(bool isZh) {
    final filteredActivities = CampusSceneActivity.values.where((a) {
      if (_activityFamily == null) return true;
      return a.family == _activityFamily;
    }).toList();

    final baseSpec = resolveCampusLoungeSceneSpec(
      sceneId: _sceneId,
      settingOverride: _settingOverride,
      activityOverride: null,
      hasPartner: _selectedPartnerStyle != null,
    );
    final partnerStyle = _selectedPartnerStyle;
    final includePresetTile = _activityFamily == null;
    final totalCount = (includePresetTile ? 1 : 0) + filteredActivities.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: _buildActivityFamilyBar(isZh),
        ),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.24,
            ),
            itemCount: totalCount,
            itemBuilder: (context, index) {
              if (includePresetTile && index == 0) {
                return _VisualSelectCard(
                  label: isZh ? '跟随预设' : 'Preset',
                  leadingIcon: Icons.layers_outlined,
                  selected: _activityOverride == null,
                  onTap: () {
                    setState(() => _activityOverride = null);
                    _emitChange();
                  },
                  preview: _StaticSceneThumbnail(
                    spec: baseSpec,
                    run: widget.run,
                    appearance: widget.appearance,
                    npc: partnerStyle,
                  ),
                );
              }

              final act =
                  filteredActivities[includePresetTile ? index - 1 : index];
              final spec = resolveCampusLoungeSceneSpec(
                sceneId: _sceneId,
                settingOverride: _settingOverride,
                activityOverride: act.name,
                hasPartner: partnerStyle != null,
              );
              return _VisualSelectCard(
                label: loungeActivityLabel(act, isZh: isZh),
                selected: _activityOverride == act.name,
                onTap: () {
                  setState(() => _activityOverride = act.name);
                  _emitChange();
                },
                preview: _StaticSceneThumbnail(
                  spec: spec,
                  run: widget.run,
                  appearance: widget.appearance,
                  npc: partnerStyle,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  ({CampusNpcStyle? npcStyle, CampusBond bond}) _editingTargetStyle() {
    if (_editingActorId == 'all' || _editingActorId == 'player') {
      return (npcStyle: null, bond: CampusBond.friendship);
    }
    for (final person in _roster) {
      if (person.id == _editingActorId) {
        final bond = person.isProfessor
            ? CampusBond.mentor
            : (person.isDating || person.isCrush)
                ? CampusBond.romance
                : CampusBond.friendship;
        return (
          npcStyle: campusPersonStyle(widget.run, person.styleKey),
          bond: bond,
        );
      }
    }
    return (npcStyle: null, bond: CampusBond.friendship);
  }

  Widget _buildActorTargetBar(bool isZh) {
    final rosterById = {for (final p in _roster) p.id: p};
    final chips = <(String id, String label)>[
      ('all', isZh ? '全部' : 'All'),
      ('player', isZh ? '自己' : 'Me'),
      for (final id in _residentIds)
        if (rosterById[id] case final person?)
          (id, person.displayName(chinese: isZh)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _StudioFilterChip(
              label: chips[i].$2,
              selected: _editingActorId == chips[i].$1,
              onTap: () => setState(() => _editingActorId = chips[i].$1),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpressionsPage(bool isZh) {
    const expressions = CampusSpriteExpression.values;
    final expMap = decodeCampusLoungeActorMap(_expressionOverride);
    final currentExp = _editingActorId == 'all'
        ? (expMap.length == 1 ? expMap['all'] : null)
        : expMap[_editingActorId];
    final target = _editingTargetStyle();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: _buildActorTargetBar(isZh),
        ),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.88,
            ),
            itemCount: 1 + expressions.length,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _VisualSelectCard(
                  label: isZh ? '默认' : 'Default',
                  selected: currentExp == null,
                  onTap: () {
                    setState(() {
                      if (_editingActorId == 'all') {
                        _expressionOverride = null;
                      } else {
                        final next = Map<String, String>.from(expMap)
                          ..remove(_editingActorId);
                        _expressionOverride = encodeCampusLoungeActorMap(next);
                      }
                    });
                    _emitChange();
                  },
                  preview: Container(
                    color: Color.lerp(surfaceCard, seafoam, 0.06),
                    alignment: Alignment.center,
                    child: _AnimatedChibiPreview(
                      appearance: widget.appearance,
                      npcStyle: target.npcStyle,
                      bond: target.bond,
                      expression: CampusSpriteExpression.calm,
                      size: 74,
                    ),
                  ),
                );
              }

              final exp = expressions[index - 1];
              return _VisualSelectCard(
                label: loungeExpressionLabel(exp, isZh: isZh),
                selected: currentExp == exp.name,
                onTap: () {
                  setState(() {
                    if (_editingActorId == 'all') {
                      _expressionOverride = exp.name;
                    } else {
                      final next = Map<String, String>.from(expMap)
                        ..[_editingActorId] = exp.name;
                      _expressionOverride = encodeCampusLoungeActorMap(next);
                    }
                  });
                  _emitChange();
                },
                preview: Container(
                  color: surfacePanel,
                  alignment: Alignment.center,
                  child: _AnimatedChibiPreview(
                    appearance: widget.appearance,
                    npcStyle: target.npcStyle,
                    bond: target.bond,
                    expression: exp,
                    size: 74,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFxPage(bool isZh) {
    final fxMap = decodeCampusLoungeActorMap(_fxOverride);
    final currentFx = _editingActorId == 'all'
        ? (fxMap.length == 1 ? fxMap['all'] : null)
        : fxMap[_editingActorId];
    final target = _editingTargetStyle();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: _buildActorTargetBar(isZh),
        ),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.24,
            ),
            itemCount: campusLoungeFxOptions.length,
            itemBuilder: (context, index) {
              final fx = campusLoungeFxOptions[index];
              final selected = (currentFx ?? 'none') == fx.id;
              return _VisualSelectCard(
                label: isZh ? fx.labelZh : fx.labelEn,
                selected: selected,
                onTap: () {
                  setState(() {
                    if (_editingActorId == 'all') {
                      _fxOverride = fx.id == 'none' ? null : fx.id;
                    } else {
                      final next = Map<String, String>.from(fxMap);
                      if (fx.id == 'none') {
                        next.remove(_editingActorId);
                      } else {
                        next[_editingActorId] = fx.id;
                      }
                      _fxOverride = encodeCampusLoungeActorMap(next);
                    }
                  });
                  _emitChange();
                },
                preview: RepaintBoundary(
                  child: Container(
                    color: surfacePanel,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 112,
                      height: 82,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          _AnimatedChibiPreview(
                            appearance: widget.appearance,
                            npcStyle: target.npcStyle,
                            bond: target.bond,
                            expression: fx.chibiFx == CampusChibiFx.sleep
                                ? CampusSpriteExpression.tired
                                : CampusSpriteExpression.smile,
                            size: 68,
                          ),
                          if (fx.chibiFx != CampusChibiFx.none)
                            Positioned(
                              right: 2,
                              top: 0,
                              width: 42,
                              height: 36,
                              child: IgnorePointer(
                                child: CampusLoungeFxOverlay(
                                  fxOption: fx,
                                  size: 42,
                                ),
                              ),
                            ),
                        ],
                      ),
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
            _StudioFilterChip(
              label: tabs[i].$2,
              selected: _presetCategory == tabs[i].$1,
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
            _StudioFilterChip(
              label: families[i].$2,
              selected: _activityFamily == families[i].$1,
              onTap: () => setState(() => _activityFamily = families[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _StudioNavigation extends StatelessWidget {
  const _StudioNavigation({
    required this.sections,
    required this.active,
    required this.isZh,
    required this.onSelected,
  });

  final List<_StudioSection> sections;
  final _StudioSection active;
  final bool isZh;
  final ValueChanged<_StudioSection> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / sections.length;
          return DecoratedBox(
            key: const ValueKey('studio-section-switcher'),
            decoration: const BoxDecoration(
              color: panelInk,
              border: Border(bottom: BorderSide(color: cardLine)),
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    for (final item in sections)
                      Expanded(
                        child: Semantics(
                          selected: item == active,
                          child: TextButton(
                            onPressed: () => onSelected(item),
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  item == active ? seafoam : softInk,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              minimumSize: const Size(0, 44),
                              shape: const RoundedRectangleBorder(),
                            ),
                            child: Text(
                              item.label(isZh),
                              key: ValueKey('studio-section-${item.name}'),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: campusHeading.copyWith(
                                fontSize: isZh ? 14 : 13,
                                fontWeight: item == active
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                AnimatedPositioned(
                  key: const ValueKey('studio-active-underline'),
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: sections.indexOf(active) * width + width * .14,
                  bottom: 0,
                  width: width * .72,
                  height: 3,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: seafoam,
                        borderRadius: BorderRadius.all(Radius.circular(3)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _VisualSelectCard extends StatelessWidget {
  const _VisualSelectCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.preview,
    this.leadingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget preview;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Material(
      color: selected ? academicMist : surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? seafoam : borderSubtle,
          width: selected ? 1.5 : 0.85,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  preview,
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: seafoam,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? academicMist : surfaceCard,
                border: const Border(
                  top: BorderSide(color: borderSubtle, width: 0.6),
                ),
              ),
              child: Row(
                children: [
                  if (leadingIcon != null) ...[
                    Icon(
                      leadingIcon,
                      size: 13,
                      color: selected ? seafoam : softInk,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: selected ? seafoam : gameInk,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaticSceneThumbnail extends StatelessWidget {
  const _StaticSceneThumbnail({
    required this.spec,
    required this.run,
    required this.appearance,
    this.npc,
  });

  final CampusSceneSpec spec;
  final CampusRun run;
  final CampusAppearance appearance;
  final CampusNpcStyle? npc;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 300,
          height: 166,
          child: CampusLiveEventViewport(
            task: const CampusTask(
              'lounge_thumb',
              ('Scene', '场景'),
              ('', ''),
              'academic',
              0,
              0,
            ),
            appearance: appearance,
            npc: npc,
            solo: npc == null,
            spec: spec,
            run: run,
            active: false,
          ),
        ),
      ),
    );
  }
}

class _AnimatedChibiPreview extends StatefulWidget {
  const _AnimatedChibiPreview({
    required this.appearance,
    required this.expression,
    required this.size,
    this.npcStyle,
    this.bond = CampusBond.friendship,
  });

  final CampusAppearance appearance;
  final CampusSpriteExpression expression;
  final double size;
  final CampusNpcStyle? npcStyle;
  final CampusBond bond;

  @override
  State<_AnimatedChibiPreview> createState() => _AnimatedChibiPreviewState();
}

class _AnimatedChibiPreviewState extends State<_AnimatedChibiPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final wave = math.sin(t * 2 * math.pi);
        final isBlinking = widget.expression == CampusSpriteExpression.blink
            ? (t % 0.5) < 0.22
            : (t >= 0.84 && t < 0.91);
        final headTilt = wave * 0.045;
        final bobY = wave * 1.4;
        return Transform.translate(
          offset: Offset(0, bobY),
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            child: widget.npcStyle != null
                ? CampusContactAvatar(
                    widget.bond,
                    size: widget.size,
                    npc: widget.npcStyle,
                    expression: widget.expression,
                    headTilt: headTilt,
                    isBlinking: isBlinking,
                    showBag: false,
                    paintGroundShadow: false,
                  )
                : CampusPlayerSpritePreview(
                    appearance: widget.appearance,
                    size: widget.size,
                    expression: widget.expression,
                    headTilt: headTilt,
                    isBlinking: isBlinking,
                    showBag: false,
                    paintGroundShadow: false,
                  ),
          ),
        );
      },
    );
  }
}

class _StudioFilterChip extends StatelessWidget {
  const _StudioFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
