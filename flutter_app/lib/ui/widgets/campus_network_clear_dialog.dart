import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_relationship.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_scene.dart' show CampusContactPortraitView;
import 'campus_npc_style.dart';

enum CampusClearContactScope { all, classmates, professors }

class CampusClearableContact {
  const CampusClearableContact({
    required this.id,
    required this.displayName,
    required this.isProfessor,
    required this.summary,
    required this.bond,
    required this.npcStyle,
    this.character,
  });

  final String id;
  final String displayName;
  final bool isProfessor;
  final String summary;
  final CampusBond bond;
  final CampusNpcStyle npcStyle;
  final CampusCharacter? character;
}

typedef CampusSelectiveClearResult = ({
  List<String> contactIds,
  bool clearLibrary,
});

Future<CampusSelectiveClearResult?> showCampusSelectiveClearDialog(
  BuildContext context, {
  required List<CampusClearableContact> targets,
  required CampusClearContactScope initialScope,
  required int portraitLibraryCount,
}) =>
    showDialog<CampusSelectiveClearResult>(
      context: context,
      builder: (_) => CampusSelectiveClearContactsDialog(
        targets: targets,
        initialScope: initialScope,
        portraitLibraryCount: portraitLibraryCount,
      ),
    );

class CampusSelectiveClearContactsDialog extends StatefulWidget {
  const CampusSelectiveClearContactsDialog({
    super.key,
    required this.targets,
    required this.initialScope,
    required this.portraitLibraryCount,
  });

  final List<CampusClearableContact> targets;
  final CampusClearContactScope initialScope;
  final int portraitLibraryCount;

  @override
  State<CampusSelectiveClearContactsDialog> createState() =>
      _CampusSelectiveClearContactsDialogState();
}

class _CampusSelectiveClearContactsDialogState
    extends State<CampusSelectiveClearContactsDialog> {
  final Set<String> _selectedIds = <String>{};
  late CampusClearContactScope _scope;
  bool _clearLibrary = false;

  late final List<CampusClearableContact> _classmates = [
    for (final t in widget.targets)
      if (!t.isProfessor) t,
  ];
  late final List<CampusClearableContact> _professors = [
    for (final t in widget.targets)
      if (t.isProfessor) t,
  ];

  bool get _hasBothGroups =>
      _classmates.isNotEmpty && _professors.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _scope = _resolveInitialScope();
  }

  CampusClearContactScope _resolveInitialScope() {
    if (!_hasBothGroups) return CampusClearContactScope.all;
    if (widget.initialScope == CampusClearContactScope.professors &&
        _professors.isNotEmpty) {
      return CampusClearContactScope.professors;
    }
    if (widget.initialScope == CampusClearContactScope.classmates &&
        _classmates.isNotEmpty) {
      return CampusClearContactScope.classmates;
    }
    return CampusClearContactScope.all;
  }

  List<CampusClearableContact> get _visibleTargets => switch (_scope) {
        CampusClearContactScope.classmates => _classmates,
        CampusClearContactScope.professors => _professors,
        CampusClearContactScope.all => widget.targets,
      };

  void _toggleId(String id) {
    CampusAudio.playSoftTap();
    setState(() {
      if (!_selectedIds.remove(id)) {
        _selectedIds.add(id);
      }
    });
  }

  void _toggleSelectAllVisible(
    List<CampusClearableContact> visible,
    bool allVisibleSelected,
  ) {
    CampusAudio.playSoftTap();
    setState(() {
      if (allVisibleSelected) {
        for (final item in visible) {
          _selectedIds.remove(item.id);
        }
      } else {
        for (final item in visible) {
          _selectedIds.add(item.id);
        }
      }
    });
  }

  String _confirmLabel(BuildContext context) {
    final count = _selectedIds.length;
    if (count > 0 && _clearLibrary) {
      return context.choose('Clear ($count + Library)', '删除 ($count + 图库)');
    }
    if (count > 0) {
      return context.choose('Clear ($count)', '删除 ($count)');
    }
    if (_clearLibrary) {
      return context.choose('Clear Library', '清空图库');
    }
    return context.choose('Clear', '删除');
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleTargets;
    final selectedVisibleCount =
        visible.where((item) => _selectedIds.contains(item.id)).length;
    final allVisibleSelected =
        visible.isNotEmpty && selectedVisibleCount == visible.length;
    final canConfirm = _selectedIds.isNotEmpty || _clearLibrary;

    return Dialog(
      key: const ValueKey('campus-selective-clear-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: campusDialogShape,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.choose('Select to Clear', '自选删除'),
                      style: campusHeading.copyWith(fontSize: 18, color: gameInk),
                    ),
                  ),
                  IconButton(
                    tooltip: context.choose('Close', '关闭'),
                    onPressed: () => Navigator.of(context).pop(),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              if (_hasBothGroups) ...[
                const SizedBox(height: 8),
                Wrap(
                  key: const ValueKey('campus-clear-scope-chips'),
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    CampusChoiceChip(
                      key: const ValueKey('campus-clear-scope-classmates'),
                      label: context.choose(
                        'Classmates (${_classmates.length})',
                        '同学 (${_classmates.length})',
                      ),
                      selected: _scope == CampusClearContactScope.classmates,
                      onSelected: (_) {
                        CampusAudio.playSoftTap();
                        setState(() => _scope = CampusClearContactScope.classmates);
                      },
                    ),
                    CampusChoiceChip(
                      key: const ValueKey('campus-clear-scope-professors'),
                      label: context.choose(
                        'Faculty (${_professors.length})',
                        '教授 (${_professors.length})',
                      ),
                      selected: _scope == CampusClearContactScope.professors,
                      onSelected: (_) {
                        CampusAudio.playSoftTap();
                        setState(() => _scope = CampusClearContactScope.professors);
                      },
                    ),
                    CampusChoiceChip(
                      key: const ValueKey('campus-clear-scope-all'),
                      label: context.choose(
                        'All (${widget.targets.length})',
                        '全部 (${widget.targets.length})',
                      ),
                      selected: _scope == CampusClearContactScope.all,
                      onSelected: (_) {
                        CampusAudio.playSoftTap();
                        setState(() => _scope = CampusClearContactScope.all);
                      },
                    ),
                  ],
                ),
              ],
              if (visible.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.choose(
                          '$selectedVisibleCount / ${visible.length} selected',
                          '已选 $selectedVisibleCount / ${visible.length}',
                        ),
                        style: const TextStyle(fontSize: 12.5, color: softInk),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('campus-clear-select-all-btn'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () =>
                          _toggleSelectAllVisible(visible, allVisibleSelected),
                      child: Text(
                        allVisibleSelected
                            ? context.choose('Deselect all', '取消全选')
                            : context.choose('Select all', '全选'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final item = visible[index];
                      final selected = _selectedIds.contains(item.id);
                      final groupPrefix = _hasBothGroups &&
                              _scope == CampusClearContactScope.all
                          ? (item.isProfessor
                              ? context.choose('Faculty', '教授')
                              : context.choose('Classmate', '同学'))
                          : null;
                      final subtitle = groupPrefix == null
                          ? item.summary
                          : '$groupPrefix · ${item.summary}';
                      return Material(
                        color: selected
                            ? academicMist.withValues(alpha: 0.65)
                            : surfaceCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: selected
                                ? seafoam.withValues(alpha: 0.55)
                                : borderSubtle,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: ValueKey('campus-clear-item-${item.id}'),
                          onTap: () => _toggleId(item.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: selected,
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  onChanged: (_) => _toggleId(item.id),
                                ),
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: surfacePanel,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color: cardLine.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: CampusContactPortraitView(
                                    item.bond,
                                    size: 34,
                                    borderRadius: 7,
                                    npc: item.npcStyle,
                                    character: item.character,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: gameInk,
                                        ),
                                      ),
                                      if (subtitle.isNotEmpty) ...[
                                        const SizedBox(height: 1),
                                        Text(
                                          subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: softInk,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              if (widget.portraitLibraryCount > 0) ...[
                if (visible.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: borderSubtle),
                ],
                CheckboxListTile(
                  key: const ValueKey('campus-clear-all-also-library'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    context.choose(
                      'Portrait Library (${widget.portraitLibraryCount})',
                      '立绘图库 (${widget.portraitLibraryCount})',
                    ),
                    style: const TextStyle(fontSize: 13.5, color: gameInk),
                  ),
                  value: _clearLibrary,
                  onChanged: (v) {
                    CampusAudio.playSoftTap();
                    setState(() => _clearLibrary = v ?? false);
                  },
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 6,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.choose('Cancel', '取消')),
                  ),
                  FilledButton(
                    key: const ValueKey('campus-clear-all-confirm'),
                    onPressed: !canConfirm
                        ? null
                        : () => Navigator.of(context).pop((
                              contactIds: _selectedIds.toList(growable: false),
                              clearLibrary: _clearLibrary,
                            )),
                    child: Text(_confirmLabel(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
