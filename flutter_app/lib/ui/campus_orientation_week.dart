import 'dart:convert';

import 'package:flutter/material.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_metadata.g.dart';
import '../domain/engine/campus_copy_config.dart';
import '../domain/models/campus_appearance.dart';
import 'campus_audio.dart';
import 'language.dart';
import 'theme.dart';
import 'widgets/campus_event_scene.dart';
import 'widgets/campus_step_progress.dart';

final Map<String, dynamic> _orientationData =
    jsonDecode(campusOrientationJson) as Map<String, dynamic>;

const campusOrientationGuideStyleKey = 'peer:orientation-leader';

final campusOrientationScenes = List<CampusTask>.unmodifiable([
  for (final raw in _orientationData['scenes'] as List)
    CampusTask(
      (raw as Map)['id'] as String,
      ((raw['title'] as List)[0] as String, (raw['title'] as List)[1] as String),
      ((raw['detail'] as List)[0] as String, (raw['detail'] as List)[1] as String),
      raw['metric'] as String,
      raw['ap'] as int,
      raw['points'] as int,
    ),
]);

final _orientationBeats = List<((String, String), (String, String))>.unmodifiable([
  for (final raw in _orientationData['beats'] as List)
    (
      (((raw as List)[0] as List)[0] as String, (raw[0] as List)[1] as String),
      ((raw[1] as List)[0] as String, (raw[1] as List)[1] as String),
    ),
]);

class CampusOrientationWeek extends StatefulWidget {
  const CampusOrientationWeek({
    super.key,
    required this.appearance,
    required this.onComplete,
    required this.onBack,
  });
  final CampusAppearance appearance;
  final VoidCallback onComplete, onBack;

  @override
  State<CampusOrientationWeek> createState() => _CampusOrientationWeekState();
}

class _CampusOrientationWeekState extends State<CampusOrientationWeek> {
  int _clip = 0;
  bool get _done => _clip == campusOrientationScenes.length - 1;

  void _previous() {
    CampusAudio.playSoftTap();
    if (_clip == 0) {
      widget.onBack();
    } else {
      setState(() => _clip--);
    }
  }

  void _next() {
    CampusAudio.playSoftTap();
    if (_done) {
      widget.onComplete();
    } else {
      setState(() => _clip++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = campusOrientationScenes[_clip];
    final beat = _orientationBeats[_clip];
    final title = context.choose(task.title.$1, task.title.$2);
    final detail = context.choose(task.detail.$1, task.detail.$2);
    final dayLabel = context.choose(beat.$1.$1, beat.$1.$2);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack();
      },
      child: Scaffold(
        backgroundColor: pageInk,
        appBar: AppBar(
          title: Text(
            context.choose('Orientation Week', '迎新周'),
            style: campusHeading,
          ),
          leading: BackButton(
            key: const ValueKey('orientation-back-to-character'),
            onPressed: widget.onBack,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CampusStepProgress(
                      key: const ValueKey('orientation-progress'),
                      steps: campusOrientationScenes.length,
                      current: _clip,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        key: ValueKey('orientation-scroll:$_clip'),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: surfaceCard,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color.lerp(
                                          surfacePanel, seafoam, .12),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      dayLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: seafoam,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_clip + 1} / ${campusOrientationScenes.length}',
                                  style: const TextStyle(
                                    color: softInk,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ]),
                              const SizedBox(height: 10),
                              Text(
                                title,
                                style: campusHeading.copyWith(
                                  fontSize: 20,
                                  color: gameInk,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: surfacePanel,
                                    border: Border.all(color: borderSubtle),
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 300 / 128,
                                    child: CampusEventScene(
                                      key: ValueKey(task.id),
                                      task: task,
                                      title: title,
                                      reward: '',
                                      appearance: widget.appearance,
                                      npc: campusPersonStyle(
                                          null, campusOrientationGuideStyleKey),
                                      requirePairedCast: true,
                                      live: true,
                                      index: _clip,
                                      total: campusOrientationScenes.length,
                                      orientationTravel: 0,
                                      onEnd: () {},
                                      onSkip: () {},
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _OrientationRouteStrip(currentIndex: _clip),
                              const SizedBox(height: 14),
                              Text(
                                detail,
                                style: const TextStyle(
                                  color: gameInk,
                                  fontSize: 15,
                                  height: 1.62,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      spacing: 8,
                      children: [
                        IconButton.outlined(
                          key: const ValueKey('orientation-previous'),
                          tooltip: _clip == 0
                              ? context.choose('Back to character', '回选角')
                              : context.choose('Previous stop', '上一段'),
                          onPressed: _previous,
                          style: IconButton.styleFrom(
                            minimumSize: const Size(50, 50),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('orientation-next'),
                            onPressed: _next,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text(
                              CampusTerms.continueAction,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrientationRouteStrip extends StatelessWidget {
  const _OrientationRouteStrip({required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _orientationBeats.length; i++) ...[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i <= currentIndex ? seafoam : borderDefault,
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == currentIndex ? 10 : 7,
                      height: i == currentIndex ? 10 : 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= currentIndex ? seafoam : surfacePanel,
                        border: Border.all(
                          color: i <= currentIndex ? seafoam : borderDefault,
                          width: 1.5,
                        ),
                      ),
                    ),
                    if (i < _orientationBeats.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i < currentIndex ? seafoam : borderDefault,
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  context.choose(
                    _orientationBeats[i].$2.$1,
                    _orientationBeats[i].$2.$2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        i == currentIndex ? FontWeight.w800 : FontWeight.w500,
                    color: i == currentIndex ? seafoam : softInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
