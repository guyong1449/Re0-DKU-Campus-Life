import 'dart:async';
import 'package:flutter/material.dart';

import '../domain/engine/campus_engine.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/models/campus_appearance.dart';

import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import 'campus_audio.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_career_report.dart';
import 'widgets/campus_ending_export.dart';
import 'widgets/campus_item_icon.dart';


import 'campus_keepsake_copy.dart';

class CampusEndingPage extends StatefulWidget {
  const CampusEndingPage({
    super.key,
    required this.run,
    required this.appearance,
    required this.catalog,
    required this.onHome,
    required this.onNewRun,
    this.onExtendToFull,
    this.onSelectPrimaryEnding,
  });

  final CampusRun run;
  final CampusAppearance appearance;
  final GameCatalog catalog;
  final VoidCallback onHome;
  final Future<void> Function() onNewRun;
  final Future<void> Function()? onExtendToFull;
  final Future<void> Function(String endingId)? onSelectPrimaryEnding;

  @override
  State<CampusEndingPage> createState() => _CampusEndingPageState();
}

class _CampusEndingPageState extends State<CampusEndingPage> {
  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final keepsakes = [
      for (final id in run.memories)
        if (campusKeepsakeLabel(id) case final label?)
          (label: label, item: CampusItemArt.keepsake(id)),
    ];
    final composite = evaluateCompositeRoguelikeEnding(run);
    final ending = composite.primaryEnding;
    final selectableEndings = composite.selectableEndings;
    final endingTitle = context.choose(ending.titleEn, ending.titleZh);
    final canExtendSprint =
        run.campaignWeeks <= CampusRoguelikeEngine.sprintCampaignWeeks &&
            widget.onExtendToFull != null;
    return Scaffold(
      key: const ValueKey('campus-finale-page'),
      backgroundColor: pageInk,
      body: SafeArea(
        child: ListView(
          key: const ValueKey('campus-finale-report-scroll'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            if (selectableEndings.length > 1) ...[
              _buildEndingPicker(context, selectableEndings, ending.id),
              const SizedBox(height: 12),
            ],
            CampusEndingExportView(
              title: endingTitle,
              builder: (cardEnd) => CampusCareerReport(
                run: run,
                catalog: widget.catalog,
                cardEndKey: cardEnd,
                appearance: widget.appearance,
                keepsakes: [for (final keepsake in keepsakes) keepsake.label],
                keepsakeIcons: {
                  for (final keepsake in keepsakes)
                    keepsake.label: keepsake.item,
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Material(
          color: panelInk,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (canExtendSprint) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('campus-finale-extend-24'),
                      onPressed: widget.onExtendToFull,
                      icon: const Icon(Icons.fast_forward_rounded),
                      label: Text(
                        context.choose(
                          'Keep Save & Continue to 24 Weeks',
                          '保留当前存档，继续推进到 24 周',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('campus-finale-home'),
                      onPressed: widget.onHome,
                      icon: const Icon(Icons.home_outlined),
                      label: Text(context.choose('Back home', '返回首页')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: canExtendSprint
                        ? OutlinedButton.icon(
                            key: const ValueKey('campus-finale-new-run'),
                            onPressed: widget.onNewRun,
                            icon: const Icon(Icons.replay_rounded),
                            label: Text(
                              context.choose('Start a new run', '开启新局'),
                            ),
                          )
                        : FilledButton.icon(
                            key: const ValueKey('campus-finale-new-run'),
                            onPressed: widget.onNewRun,
                            icon: const Icon(Icons.replay_rounded),
                            label: Text(
                              context.choose('Start a new run', '开启新局'),
                            ),
                          ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEndingPicker(
    BuildContext context,
    List<RoguelikeEnding> endings,
    String selectedId,
  ) {
    return Container(
      key: const ValueKey('campus-finale-ending-picker'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: panelInk,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.alt_route_rounded, size: 18, color: seafoam),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  context.choose(
                    '${endings.length} endings triggered · Choose your ending',
                    '本局同时触发了 ${endings.length} 个结局 · 自选主结局',
                  ),
                  style: campusHeading.copyWith(fontSize: 14.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.choose(
              'All triggered endings count toward your gallery; tap one to feature and export.',
              '已触发结局都会记入图鉴与成就，点选任意一个作为本局主结局展示和导出。',
            ),
            style: const TextStyle(
              color: softInk,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in endings)
                _endingChoiceChip(
                  context,
                  item: item,
                  selected: item.id == selectedId,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _endingChoiceChip(
    BuildContext context,
    {
    required RoguelikeEnding item,
    required bool selected,
  }) {
    final accent = item.isHiddenIf ? ifRouteInk : seafoam;
    final title = context.choose(item.titleEn, item.titleZh);
    return Material(
      color: selected ? accent : pageInk,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? accent : cardLine,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        key: ValueKey('campus-finale-ending-choice:${item.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: selected
            ? null
            : () {
                CampusAudio.playSoftTap();
                setState(() {
                  widget.run.primaryEndingOverrideId = item.id;
                });
                unawaited(widget.onSelectPrimaryEnding?.call(item.id));
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.isHiddenIf) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'IF',
                    style: TextStyle(
                      color: selected ? Colors.white : accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                title,
                style: TextStyle(
                  color: selected ? Colors.white : gameInk,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
