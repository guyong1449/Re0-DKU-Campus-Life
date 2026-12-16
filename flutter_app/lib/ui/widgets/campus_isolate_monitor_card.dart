import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../game_controller.dart';
import '../language.dart';
import '../theme.dart';

class CampusIsolateMonitorCard extends StatefulWidget {
  const CampusIsolateMonitorCard({super.key, required this.controller});

  final GameController controller;

  @override
  State<CampusIsolateMonitorCard> createState() =>
      _CampusIsolateMonitorCardState();
}

class _CampusIsolateMonitorCardState extends State<CampusIsolateMonitorCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  bool _reveal = false;
  late final AnimationController _pulse;
  GameController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _controller.clock.addListener(_onTick);
  }

  void _onTick() => _pulse.forward(from: 0);

  @override
  void didUpdateWidget(CampusIsolateMonitorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.clock.removeListener(_onTick);
      _controller.clock.addListener(_onTick);
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _controller.clock.removeListener(_onTick);
    _pulse.dispose();
    super.dispose();
  }

  void _showDetails() {
    if (!_reveal) return;
    _reveal = false;
    Scrollable.ensureVisible(
      context,
      alignment: .12,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  String _timing(int calls, double ms) {
    if (calls == 0) return context.choose('No calls yet', '尚无调用记录');
    final duration = ms.toStringAsFixed(1);
    return context.choose(
      '$calls successful · Last $duration ms',
      '成功 $calls 次 · 最近 $duration ms',
    );
  }

  String _playTime(int total) {
    String pad(int n) => n.toString().padLeft(2, '0');
    final hours = total ~/ 3600;
    return '${hours > 0 ? "$hours:" : ""}${pad(total ~/ 60 % 60)}:${pad(total % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final running = _controller.clockRunning;
    return Material(
      key: const ValueKey('campus-isolate-monitor-card'),
      color: surfacePanel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        onEnd: _showDetails,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              expanded: _expanded,
              child: InkWell(
                key: const ValueKey('campus-isolate-monitor-toggle'),
                onTap: () => setState(() {
                  _expanded = !_expanded;
                  _reveal = _expanded;
                }),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      const Icon(Icons.memory_outlined, size: 20, color: sky),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.choose(
                              kIsWeb ? 'Runtime monitor' : 'Isolate monitor',
                              '运行监视器'),
                          style: campusHeading.copyWith(
                              fontSize: 14, color: gameInk),
                        ),
                      ),
                      ScaleTransition(
                        key: const ValueKey('campus-clock-pulse'),
                        scale: TweenSequence<double>([
                          TweenSequenceItem(
                              tween: Tween(begin: 1.0, end: 1.45), weight: 30),
                          TweenSequenceItem(
                              tween: Tween(begin: 1.45, end: 1.0), weight: 70),
                        ]).animate(_pulse),
                        child: Icon(
                          running
                              ? Icons.monitor_heart_outlined
                              : Icons.pause_circle_outline,
                          color: running ? seafoam : softInk,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedRotation(
                        turns: _expanded ? .5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more_rounded,
                            size: 20, color: softInk),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  children: [
                    _IsolateRow(
                      key: const ValueKey('isolate-row-main'),
                      icon: Icons.touch_app_outlined,
                      accent: seafoam,
                      tint: academicMist,
                      title: context.choose('Root · UI', 'Root · 主界面'),
                      metric: _controller.foreground
                          ? context.choose(
                              'Foreground · Input & rendering', '前台 · 交互与渲染')
                          : context.choose('Background', '后台'),
                    ),
                    const SizedBox(height: 6),
                    _IsolateRow(
                      key: const ValueKey('isolate-row-scheduler'),
                      icon: Icons.account_tree_outlined,
                      accent: sky,
                      tint: professionalMist,
                      title:
                          context.choose('Scheduler · On demand', '调度 · 按需启动'),
                      metric: _timing(
                          _controller.schedulerCalls, _controller.schedulerMs),
                    ),
                    const SizedBox(height: 6),
                    _IsolateRow(
                      key: const ValueKey('isolate-row-storage'),
                      icon: Icons.save_outlined,
                      accent: moneyAccent,
                      tint: moneyMist,
                      title: kIsWeb
                          ? context.choose('Storage · Browser', '存储 · 当前浏览器')
                          : context.choose('Storage · On demand', '存储 · 按需启动'),
                      metric: _timing(
                          _controller.storageCalls, _controller.storageMs),
                    ),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<int>(
                      valueListenable: _controller.clock,
                      builder: (context, _, __) {
                        final ticks = _controller.irqCalls;
                        final playTime =
                            _playTime(_controller.campusPlaySeconds);
                        return _IsolateRow(
                          key: const ValueKey('isolate-row-clock'),
                          icon: Icons.schedule_rounded,
                          accent: energyAccent,
                          tint: energyMist,
                          title: running
                              ? context.choose('Clock · Resident', '时钟 · 常驻')
                              : context.choose('Clock', '时钟'),
                          metric: running
                              ? context.choose('Ticks $ticks · Play $playTime',
                                  '心跳 $ticks 次 · 游戏 $playTime')
                              : context.choose('Clock not running', '时钟未启动'),
                        );
                      },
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

class _IsolateRow extends StatelessWidget {
  const _IsolateRow({
    super.key,
    required this.icon,
    required this.accent,
    required this.tint,
    required this.title,
    required this.metric,
  });

  final IconData icon;
  final Color accent;
  final Color tint;
  final String title;
  final String metric;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderSubtle),
        ),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                  color: tint, borderRadius: BorderRadius.circular(9)),
              child: Padding(
                padding: const EdgeInsets.all(7),
                child: Icon(icon, size: 17, color: accent),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: gameInk)),
                  const SizedBox(height: 2),
                  Text(metric,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: softInk,
                          fontFeatures: [FontFeature.tabularFigures()])),
                ],
              ),
            ),
          ],
        ),
      );
}
