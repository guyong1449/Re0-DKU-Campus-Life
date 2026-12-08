import 'package:flutter/material.dart';

import '../game_controller.dart';
import '../language.dart';
import '../theme.dart';

/// Collapsible 4-isolate runtime monitor card displayed on the home screen.
class CampusIsolateMonitorCard extends StatefulWidget {
  const CampusIsolateMonitorCard({
    super.key,
    required this.controller,
  });

  final GameController controller;

  @override
  State<CampusIsolateMonitorCard> createState() =>
      _CampusIsolateMonitorCardState();
}

class _CampusIsolateMonitorCardState extends State<CampusIsolateMonitorCard> {
  bool _expanded = false;

  GameController get _controller => widget.controller;

  String _formatShortDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _controller.clockRunning ? 4 : 3;
    return Container(
      key: const ValueKey('campus-isolate-monitor-card'),
      decoration: BoxDecoration(
        color: surfacePanel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: const ValueKey('campus-isolate-monitor-toggle'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.memory_outlined,
                    size: 18,
                    color: sky,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.choose('Live Isolate Monitor', '实时线程监视器'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: gameInk,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _controller.clockRunning
                          ? academicMist
                          : energyMist,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 7,
                          color: _controller.clockRunning
                              ? seafoam
                              : energyAccent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$activeCount/4 Isolates',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _controller.clockRunning
                                ? seafoam
                                : energyAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: softInk,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            ValueListenableBuilder<int>(
              valueListenable: _controller.clock,
              builder: (context, _, __) => Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.choose(
                        'Live metrics since launch (including isolate message round-trip).',
                        '以下计数来自本次启动后的实际运行，耗时含跨线程通信往返。',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: softInk,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _IsolateRow(
                      rowKey: const ValueKey('isolate-row-main'),
                      icon: Icons.touch_app_outlined,
                      accent: seafoam,
                      tint: academicMist,
                      title: 'Main UI Isolate',
                      subtitle: context.choose(
                        'Root · Rendering, input & audio',
                        'Root · 界面渲染、交互与音频',
                      ),
                      metric: _controller.foreground
                          ? context.choose('Foreground', '前台')
                          : context.choose('Background', '后台'),
                    ),
                    const SizedBox(height: 8),
                    _IsolateRow(
                      rowKey: const ValueKey('isolate-row-scheduler'),
                      icon: Icons.account_tree_outlined,
                      accent: sky,
                      tint: professionalMist,
                      title: 'Scheduler Isolate',
                      subtitle: context.choose(
                        'Worker · Scheduling, turns & rules',
                        'Worker · 调度、周结算与规则引擎',
                      ),
                      metric: context.choose(
                        '${_controller.schedulerCalls} calls · ${_controller.schedulerMs.toStringAsFixed(1)} ms',
                        '${_controller.schedulerCalls} 次 · ${_controller.schedulerMs.toStringAsFixed(1)} ms',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _IsolateRow(
                      rowKey: const ValueKey('isolate-row-storage'),
                      icon: Icons.save_outlined,
                      accent: moneyAccent,
                      tint: moneyMist,
                      title: 'Storage Isolate',
                      subtitle: context.choose(
                        'Worker · Atomic save I/O & .bak recovery',
                        'Worker · JSON 原子落盘与备份恢复',
                      ),
                      metric: context.choose(
                        '${_controller.storageCalls} calls · ${_controller.storageMs.toStringAsFixed(1)} ms',
                        '${_controller.storageCalls} 次 · ${_controller.storageMs.toStringAsFixed(1)} ms',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _IsolateRow(
                      rowKey: const ValueKey('isolate-row-clock'),
                      icon: Icons.schedule_rounded,
                      accent: energyAccent,
                      tint: energyMist,
                      title: 'Clock IRQ Isolate',
                      subtitle: context.choose(
                        'Resident · 1 Hz heartbeat & run timer',
                        'Resident · 1 Hz 系统心跳与对局计时',
                      ),
                      metric: _controller.clockRunning
                          ? (_controller.campusPlaySeconds > 0
                              ? context.choose(
                                  '${_controller.irqCalls} ticks · ${_formatShortDuration(_controller.campusPlaySeconds)}',
                                  '${_controller.irqCalls} 次 · ${_formatShortDuration(_controller.campusPlaySeconds)}',
                                )
                              : context.choose(
                                  '${_controller.irqCalls} ticks',
                                  '${_controller.irqCalls} 次心跳',
                                ))
                          : context.choose('Waiting', '等待启动'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _IsolateRow extends StatelessWidget {
  const _IsolateRow({
    required this.rowKey,
    required this.icon,
    required this.accent,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.metric,
  });

  final Key rowKey;
  final IconData icon;
  final Color accent;
  final Color tint;
  final String title;
  final String subtitle;
  final String metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: rowKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: gameInk,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: softInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            metric,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
