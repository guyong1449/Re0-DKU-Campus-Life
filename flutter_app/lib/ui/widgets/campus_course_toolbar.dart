import 'package:flutter/material.dart';

import '../campus_dashboard_nav_fx.dart' show CampusSyncGlowPulse;
import '../language.dart';
import '../theme.dart';
import 'campus_course_picker_list.dart' show campusCourseFilterLabel;

class CampusCourseToolbar extends StatelessWidget {
  const CampusCourseToolbar({
    super.key,
    required this.treeButtonKey,
    required this.filterButtonKey,
    required this.onOpenTree,
    required this.onToggleFilter,
    required this.highlightTree,
    required this.filtersVisible,
    required this.hasActiveFilter,
  });

  final Key treeButtonKey;
  final Key filterButtonKey;
  final VoidCallback onOpenTree;
  final VoidCallback onToggleFilter;
  final bool highlightTree;
  final bool filtersVisible;
  final bool hasActiveFilter;

  @override
  Widget build(BuildContext context) {
    final filterActive = filtersVisible || hasActiveFilter;
    final treeFill =
        Color.lerp(surfaceCard, seafoam, highlightTree ? .13 : .05)!;
    final filterFill =
        filterActive ? Color.lerp(surfaceCard, seafoam, .08)! : surfaceCard;
    return Row(
      children: [
        Expanded(
          child: CampusSyncGlowPulse(
            key: const ValueKey('campus-course-tree-glow'),
            active: highlightTree,
            color: seafoam,
            borderRadius: 13,
            fillColor: treeFill,
            child: OutlinedButton(
              key: treeButtonKey,
              style: OutlinedButton.styleFrom(
                backgroundColor: highlightTree ? Colors.transparent : treeFill,
                foregroundColor: seafoam,
                minimumSize: const Size(0, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                side: BorderSide(
                  color: seafoam.withValues(alpha: highlightTree ? .58 : .36),
                  width: highlightTree ? 1.35 : 1.0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              onPressed: onOpenTree,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.account_tree_outlined,
                    size: 17,
                    color: seafoam,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      context.choose('Prereq Tree', '前置树'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: campusHeading.copyWith(
                        fontSize: 14.5,
                        color: seafoam,
                        height: 1.15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            key: filterButtonKey,
            style: OutlinedButton.styleFrom(
              backgroundColor: filterFill,
              foregroundColor: filterActive ? seafoam : gameInk,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              side: BorderSide(
                color: filterActive
                    ? seafoam.withValues(alpha: .46)
                    : cardLine,
                width: filterActive ? 1.25 : 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            onPressed: onToggleFilter,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 17,
                  color: filterActive ? seafoam : softInk,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    context.choose('Filter', '筛选'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: campusHeading.copyWith(
                      fontSize: 14.5,
                      color: filterActive ? seafoam : gameInk,
                      height: 1.15,
                    ),
                  ),
                ),
                if (!filtersVisible && hasActiveFilter) ...[
                  const SizedBox(width: 5),
                  Container(
                    key: const ValueKey('campus-course-filter-active-dot'),
                    width: 6.5,
                    height: 6.5,
                    decoration: const BoxDecoration(
                      color: seafoam,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
                const SizedBox(width: 2),
                Icon(
                  filtersVisible
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 17,
                  color: filterActive ? seafoam : softInk,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CampusCourseFilterPanel extends StatefulWidget {
  const CampusCourseFilterPanel({
    super.key,
    required this.showFilters,
    required this.majorId,
    required this.selectedFilter,
    required this.query,
    required this.filterIds,
    required this.searchFieldKey,
    required this.filterKeyPrefix,
    required this.onQueryChanged,
    required this.onFilterChanged,
    this.onResetFilters,
  });

  final bool showFilters;
  final String majorId;
  final String selectedFilter;
  final String query;
  final List<String> filterIds;
  final Key searchFieldKey;
  final String filterKeyPrefix;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback? onResetFilters;

  @override
  State<CampusCourseFilterPanel> createState() =>
      _CampusCourseFilterPanelState();
}

class _CampusCourseFilterPanelState extends State<CampusCourseFilterPanel> {
  late final TextEditingController _searchController =
      TextEditingController(text: widget.query);

  bool get _hasActiveFilter =>
      widget.selectedFilter != 'all' || widget.query.trim().isNotEmpty;

  @override
  void didUpdateWidget(covariant CampusCourseFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showFilters && !widget.showFilters) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (widget.query != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    if (widget.onResetFilters != null) {
      widget.onResetFilters!();
      return;
    }
    _searchController.clear();
    widget.onQueryChanged('');
    widget.onFilterChanged('all');
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (widget.showFilters) {
      content = Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Container(
          key: const ValueKey('campus-course-filter-panel'),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: surfacePanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: widget.searchFieldKey,
                controller: _searchController,
                onChanged: widget.onQueryChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: surfaceCard,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: borderDefault),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: borderDefault),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: seafoam, width: 1.4),
                  ),
                  prefixIcon: const Icon(Icons.search, size: 19),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                  suffixIcon: widget.query.isNotEmpty
                      ? IconButton(
                          key: const ValueKey('campus-course-search-clear'),
                          tooltip: context.choose('Clear search', '清空搜索'),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            widget.onQueryChanged('');
                          },
                        )
                      : null,
                  hintText:
                      context.choose('Course code or title', '输入课程代码或名称'),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final filterId in widget.filterIds)
                    if (filterId != 'major' || widget.majorId != 'undecided')
                      CampusChoiceChip(
                        key: ValueKey('${widget.filterKeyPrefix}$filterId'),
                        label: campusCourseFilterLabel(context, filterId),
                        selected: widget.selectedFilter == filterId,
                        onSelected: (_) => widget.onFilterChanged(filterId),
                      ),
                ],
              ),
            ],
          ),
        ),
      );
    } else if (!_hasActiveFilter) {
      content = const SizedBox(width: double.infinity, height: 0);
    } else {
      content = Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Container(
          key: const ValueKey('campus-course-active-filter-bar'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Color.lerp(surfaceCard, seafoam, .06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: seafoam.withValues(alpha: .28)),
          ),
          child: Row(
            children: [
              const Icon(Icons.filter_alt_outlined, size: 15, color: seafoam),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  [
                    if (widget.selectedFilter != 'all')
                      campusCourseFilterLabel(context, widget.selectedFilter),
                    if (widget.query.trim().isNotEmpty)
                      '"${widget.query.trim()}"',
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: seafoam,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              TextButton(
                key: const ValueKey('campus-course-filter-reset-inline'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 28),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: _resetFilters,
                child: Text(
                  context.choose('Reset', '重置'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: const Cubic(0.16, 1.0, 0.3, 1.0),
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: content,
    );
  }
}

class CampusCourseEmptyState extends StatelessWidget {
  const CampusCourseEmptyState({
    super.key,
    required this.hasActiveFilter,
    this.onResetFilters,
  });

  final bool hasActiveFilter;
  final VoidCallback? onResetFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('campus-course-empty-state'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: surfacePanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 22, color: softInk),
          const SizedBox(height: 6),
          Text(
            context.choose('No matching courses', '没有匹配的课程'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: softInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (hasActiveFilter && onResetFilters != null) ...[
            const SizedBox(height: 6),
            TextButton(
              key: const ValueKey('campus-course-empty-reset'),
              onPressed: onResetFilters,
              child: Text(context.choose('Reset filters', '重置筛选')),
            ),
          ],
        ],
      ),
    );
  }
}
