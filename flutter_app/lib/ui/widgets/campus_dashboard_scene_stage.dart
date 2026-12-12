import 'package:flutter/material.dart';

import '../../domain/engine/campus_spark_engine.dart' show CampusSparkEngine;
import '../../domain/engine/campus_stat_preview.dart';
import '../../domain/events/event_registry.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_dialogue.dart';
import '../../domain/models/campus_run.dart';
import '../campus_dashboard_session.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_dashboard_scene_presentation.dart';
import 'campus_dashboard_scene_settlement.dart' show campusHasEnvyRewind;
import 'campus_dialogue_overlay.dart' show CampusDialogueOverlay;
import 'campus_dialogue_settlement_view_data.dart';
import 'campus_continue_arrow.dart';
import 'campus_event_scene.dart' show CampusLiveEventViewport;
import 'campus_npc_style.dart' show campusPersonStyle;

class CampusDashboardSceneStage {
  const CampusDashboardSceneStage({
    required ValueGetter<CampusAppearance> appearance,
    required Future<CampusDialogueSettlement?> Function(DialogueChoice)
        applyChoice,
    required ValueGetter<bool> campusTabActive,
    required bool Function(DialogueChoice) canChoose,
    required bool Function(CampusDashboardActiveScene) canContinueBlockedEvent,
    required CampusChoicePreview Function(DialogueChoice) choicePreview,
    required VoidCallback closeEvent,
    required VoidCallback continueBlockedEvent,
    required this.context,
    required CampusDashboardEventPresentation Function(
            CampusDashboardActiveScene)
        eventPresentation,
    required Future<void> Function() quickSkipWeeklyClasses,
    VoidCallback? rewindExitEvent,
    required ValueGetter<CampusRun> run,
    required Future<bool> Function(String action, String itemId,
            {bool itemFeedback})
        shopAction,
  })  : _getAppearance = appearance,
        _applyChoice = applyChoice,
        _getCampusTabActive = campusTabActive,
        _canChoose = canChoose,
        _canContinueBlockedEvent = canContinueBlockedEvent,
        _choicePreview = choicePreview,
        _closeEvent = closeEvent,
        _continueBlockedEvent = continueBlockedEvent,
        _eventPresentation = eventPresentation,
        _quickSkipWeeklyClasses = quickSkipWeeklyClasses,
        _rewindExitEvent = rewindExitEvent,
        _getRun = run,
        _shopAction = shopAction;

  final ValueGetter<CampusAppearance> _getAppearance;
  final Future<CampusDialogueSettlement?> Function(DialogueChoice) _applyChoice;
  final ValueGetter<bool> _getCampusTabActive;
  final bool Function(DialogueChoice) _canChoose;
  final bool Function(CampusDashboardActiveScene) _canContinueBlockedEvent;
  final CampusChoicePreview Function(DialogueChoice) _choicePreview;
  final VoidCallback _closeEvent;
  final VoidCallback _continueBlockedEvent;
  final BuildContext context;
  final CampusDashboardEventPresentation Function(CampusDashboardActiveScene)
      _eventPresentation;
  final Future<void> Function() _quickSkipWeeklyClasses;
  final VoidCallback? _rewindExitEvent;
  final ValueGetter<CampusRun> _getRun;
  final Future<bool> Function(String action, String itemId, {bool itemFeedback})
      _shopAction;

  CampusAppearance get _appearance => _getAppearance();
  bool get _campusTabActive => _getCampusTabActive();
  CampusRun get run => _getRun();

  Widget activeEventPage(CampusDashboardActiveScene active) {
    final task = active.task;
    final weekly = active.weeklyClass;
    final scene = active.dialogue;
    final presentation = _eventPresentation(active);
    final sceneTask = presentation.visualTask;
    final sceneSpec = presentation.spec;
    final eventContact = presentation.contact;
    final resolvedNpc = presentation.style?.avoidingPlayerLook(_appearance.look);
    final guest = presentation.guest;
    final blocked = _canContinueBlockedEvent(active);
    return SingleChildScrollView(
      key: const ValueKey('campus-active-event'),
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            if (weekly != null)
              const Padding(
                padding: EdgeInsetsDirectional.only(end: 8),
                child: Icon(Icons.school_rounded, color: seafoam, size: 22),
              ),
            Expanded(
              flex: 2,
              child: Text(
                scene.isIfScene && scene.speakerNameZh.trim().isNotEmpty
                    ? context.choose(scene.speakerNameEn, scene.speakerNameZh)
                    : context.choose(task.title.$1, task.title.$2),
                style: campusHeading.copyWith(color: eventInk),
              ),
            ),
            if (campusEventRegistry.byId[scene.sceneId]?.location
                case final location?)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Text(
                    context.choose(location.$1, location.$2),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: softInk),
                  ),
                ),
              ),
            if (weekly != null && run.totalWeekPlayed >= 3 && active.canSettle)
              IconButton(
                key: const ValueKey('weekly-class-quick-skip'),
                tooltip: context.choose(
                  'Quick finish classes',
                  '快速上完本周主课',
                ),
                onPressed: _quickSkipWeeklyClasses,
                icon: const Icon(
                  Icons.keyboard_double_arrow_right_rounded,
                  color: seafoam,
                ),
              ),
            if (!blocked &&
                weekly == null &&
                !active.isWeeklyFestival &&
                active.canSettle &&
                _rewindExitEvent != null &&
                campusHasEnvyRewind(run))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: TextButton.icon(
                  key: const ValueKey('campus-event-rewind-exit'),
                  onPressed: _rewindExitEvent,
                  style: TextButton.styleFrom(
                    foregroundColor: seafoam,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.history_rounded, size: 16),
                  label: Text(
                    context.choose('Rewind', '回溯返回'),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
          ]),
          if (blocked)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: CampusContinueArrow(
                key: const ValueKey('campus-continue-blocked-event'),
                onPressed: active.canSettle ? _continueBlockedEvent : null,
              ),
            )
          else if (active.canLeavePurchase)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('campus-leave-purchase'),
                onPressed: _closeEvent,
                child: Text(context.choose('Leave shop', '先不买')),
              ),
            ),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.only(bottom: weekly == null ? 10 : 18),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: weekly != null
                    ? Color.lerp(eventPaper, seafoam, .04)
                    : eventPaper,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: weekly != null
                        ? seafoam.withValues(alpha: .32)
                        : cardLine),
              ),
              child: Stack(
                children: [
                  if (weekly != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _WeeklyRoutinePatternPainter(
                            courseCode: weekly.courseId,
                            accent: seafoam,
                          ),
                        ),
                      ),
                    ),
                  _CampusSceneSlideSwitcher(
                    sceneKey: ValueKey(('roguelike-scene', task.id, scene.sceneId, active.occurrence)),
                    child: CampusLiveEventViewport(
                      key: ValueKey(('roguelike-scene', task.id, scene.sceneId, active.occurrence)),
                    task: sceneTask,
                    spec: sceneSpec,
                    active: _campusTabActive,
                    resultExpression: active.settlement?.expression,
                    settledChoiceId: active.settlement?.choiceId,
                    run: run,
                    resultBeat: active.settlement?.faceBeat,
                    appearance: _appearance,
                    npc: sceneSpec.isSolo ? null : resolvedNpc,
                    guest: guest == null ? null : campusPersonStyle(run, guest.styleKey),
                    requirePairedCast: !sceneSpec.isSolo,
                    friendlyOpening: active.targetContactId != null &&
                        !scene.isSpecialStoryScene &&
                        !sceneSpec.isSolo,
                    occurrence: active.occurrence,
                    ),
                  ),
                ],
              ),
            ),
          ),
          CampusDialogueOverlay(
            key: ValueKey(scene.sceneId),
            scene: scene,
            contact: eventContact,
            contactStyle: resolvedNpc,
            castResolved: true,
            run: active.displayRun ?? run,
            appearance: _appearance,
            title: context.choose(task.title.$1, task.title.$2),
            intro: context.choose(task.detail.$1, task.detail.$2),
            previewForChoice: _choicePreview,
            canChoose: _canChoose,
            showChoices: !blocked,
            sparkSuppliesAvailable:
                CampusSparkEngine.canRollSpark(active.actionId ?? ''),
            onUseItem: (id) =>
                _shopAction('roguelikeUseItem', id, itemFeedback: false),
            onChoice: _applyChoice,
            settlement: active.settlement,
            onContinue: active.canClose ? _closeEvent : null,
          ),
        ],
      ),
    );
  }
}

class _CampusSceneSlideSwitcher extends StatelessWidget {
  const _CampusSceneSlideSwitcher({
    required this.sceneKey,
    required this.child,
  });

  final Key sceneKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 340),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.center,
        children: [
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == sceneKey;
        final offsetTween = isIncoming
            ? Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            : Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero);
        return ClipRect(
          child: SlideTransition(
            position: offsetTween.animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _WeeklyRoutinePatternPainter extends CustomPainter {
  const _WeeklyRoutinePatternPainter({
    required this.courseCode,
    required this.accent,
  });

  final String courseCode;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = accent.withValues(alpha: .065)
      ..strokeWidth = 1.0;
    const step = 22.0;
    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * .45, size.height),
        gridPaint,
      );
    }
    final dotPaint = Paint()..color = accent.withValues(alpha: .08);
    for (var x = 14.0; x < size.width; x += 36) {
      for (var y = 14.0; y < size.height; y += 32) {
        canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
      }
    }
    final tp = TextPainter(
      text: TextSpan(
        text: courseCode.toUpperCase(),
        style: TextStyle(
          color: accent.withValues(alpha: .085),
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 3.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 14, 10));
  }

  @override
  bool shouldRepaint(_WeeklyRoutinePatternPainter oldDelegate) =>
      oldDelegate.courseCode != courseCode || oldDelegate.accent != accent;
}
