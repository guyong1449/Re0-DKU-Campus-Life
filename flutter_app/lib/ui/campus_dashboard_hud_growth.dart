part of 'campus_dashboard_hud.dart';

final _hudNumbers = RegExp(r'\d+(?:\.\d+)?');

String _rollingHudText(String? from, String to, double progress) {
  if (from == null || from == to || progress >= 1) return to;
  final previous = _hudNumbers.allMatches(from).toList();
  if (previous.length != _hudNumbers.allMatches(to).length) return to;
  var index = 0;
  return to.replaceAllMapped(_hudNumbers, (match) {
    final target = match[0]!;
    final a = double.parse(previous[index++][0]!);
    final b = double.parse(target);
    final decimals = target.contains('.') ? target.split('.').last.length : 0;
    return (a + (b - a) * progress).toStringAsFixed(decimals);
  });
}

class _GrowthStat extends StatefulWidget {
  const _GrowthStat(this.stat, this.value, this.fill,
      {super.key,
      this.prefix = '',
      this.suffix = '',
      this.multiplier,
      this.onTap,
      this.semanticActionLabel,
      this.showInfo = false,
      this.subBadge,
      this.lowEnergyWarning = false,
      this.highlightPulse = false});

  final CampusStatMark stat;
  final int value;
  final Color fill;
  Color get accent => stat.color;
  String get label => stat.hudEn;
  final String prefix;
  final String suffix;
  final String? multiplier;
  final VoidCallback? onTap;
  final String? semanticActionLabel;
  final bool showInfo;
  final String? subBadge;
  final bool lowEnergyWarning;
  final bool highlightPulse;

  @override
  State<_GrowthStat> createState() => _GrowthStatState();
}

class _GrowthStatState extends State<_GrowthStat>
    with TickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    animationBehavior: AnimationBehavior.preserve,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    animationBehavior: AnimationBehavior.preserve,
  );
  late int _fromValue = widget.value;
  String? _fromMultiplier;
  String? _fromSuffix;
  bool _secondaryChanged = false;
  int _lastDelta = 0;

  @override
  void initState() {
    super.initState();
    _anim.value = 1.0;
  }

  void _syncPulse() {
    final animate = (widget.lowEnergyWarning || widget.highlightPulse) &&
        TickerMode.of(context);
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!animate && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _GrowthStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
    final secondaryChanged = oldWidget.suffix != widget.suffix ||
        oldWidget.multiplier != widget.multiplier;
    if (oldWidget.value != widget.value || secondaryChanged) {
      _fromValue = oldWidget.value;
      _fromMultiplier = oldWidget.multiplier;
      _fromSuffix = oldWidget.suffix;
      _secondaryChanged = secondaryChanged;
      _lastDelta = widget.value - oldWidget.value;
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tickersEnabled = TickerMode.of(context);
    const cardRadius = BorderRadius.all(Radius.circular(11));
    const warnEdge = Color(0xffd97b29);
    final style = TextStyle(
      fontSize: 11,
      color: widget.accent,
      fontWeight: FontWeight.w800,
    );
    final finalNumber = '${widget.prefix}${widget.value}${widget.suffix}';
    final semanticsLabel = widget.semanticActionLabel ??
        (widget.multiplier == null
            ? '${widget.label} $finalNumber'
            : '${widget.label} ${widget.multiplier} $finalNumber');

    Widget buildTile(int shownValue, double flash, double valueProgress) {
      final suffix = _rollingHudText(_fromSuffix, widget.suffix, valueProgress);
      final multiplier = widget.multiplier == null
          ? null
          : _rollingHudText(_fromMultiplier, widget.multiplier!, valueProgress);
      final number = '${widget.prefix}$shownValue$suffix';
      final gain = _lastDelta > 0 || _secondaryChanged;
      final restingFill = Color.lerp(widget.fill, panelInk, 0.24)!;
      final isWarn = widget.lowEnergyWarning;
      final isHighlight = !isWarn && widget.highlightPulse;
      final warnBorder =
          Color.lerp(warnEdge, flameComboAccent, 0.25 + flash * 0.75)!;
      final bg = isWarn
          ? Color.lerp(restingFill, flameComboAccent, 0.06 + flash * 0.14)!
          : isHighlight
              ? Color.lerp(restingFill, widget.accent, 0.06 + flash * 0.18)!
              : (flash > 0 && gain
              ? Color.lerp(restingFill, widget.accent, flash * 0.24)!
              : restingFill);
      final tile = ClipRRect(
        borderRadius: cardRadius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Container(
              // The highlight must reserve the same space even when invisible.
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: bg,
              child: Row(children: [
                Icon(widget.stat.icon, size: 15, color: widget.accent),
                const SizedBox(width: 5),
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: 4,
                        runSpacing: 1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(widget.label, style: style, maxLines: 1),
                          ),
                          if (multiplier != null)
                            Text(
                              multiplier,
                              style: TextStyle(
                                fontSize: 10,
                                color: widget.accent.withValues(alpha: .78),
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          if (widget.showInfo)
                            Icon(
                              Icons.info_outline_rounded,
                              size: 12,
                              color: widget.accent.withValues(alpha: .78),
                            ),
                        ],
                      ),
                      if (widget.subBadge != null) ...[
                        const SizedBox(height: 1.5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            widget.subBadge!,
                            key: const ValueKey('campus-stat-sub-badge'),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 9.5,
                              color: widget.accent.withValues(alpha: .85),
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  flex: 5,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      number,
                      maxLines: 1,
                      style: style.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ]),
            ),
            if (isHighlight)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const ValueKey('campus-stat-highlight-pulse'),
                    decoration: BoxDecoration(
                      borderRadius: cardRadius,
                      color: widget.accent
                          .withValues(alpha: 0.05 + flash * 0.16),
                    ),
                  ),
                ),
              ),
            if (isWarn)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const ValueKey('campus-energy-overheat-glow'),
                    decoration: BoxDecoration(
                      borderRadius: cardRadius,
                      color: flameComboAccent.withValues(
                          alpha: 0.08 + flash * 0.22),
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: cardRadius,
                    border: Border.all(
                      color: isWarn
                          ? warnBorder.withValues(alpha: 0.55 + flash * 0.45)
                          : isHighlight
                              ? widget.accent
                                  .withValues(alpha: 0.48 + flash * 0.50)
                          : widget.accent
                              .withValues(alpha: math.max(0.16, flash * .78)),
                      width: isWarn
                          ? (1.45 + 0.55 * flash)
                          : isHighlight
                              ? (1.35 + 0.55 * flash)
                          : (flash > 0 ? 1.3 : 0.85),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      if (widget.onTap == null) return tile;
      return Material(
        color: Colors.transparent,
        borderRadius: cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: cardRadius,
          onTap: widget.onTap,
          child: tile,
        ),
      );
    }

    final body = widget.stat == CampusStatMark.energy
        ? (widget.lowEnergyWarning && tickersEnabled
            ? AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final pulseFlash =
                      Curves.easeInOutSine.transform(_pulse.value) * 0.72;
                  return buildTile(widget.value, pulseFlash, 1);
                },
              )
            : buildTile(widget.value, widget.lowEnergyWarning ? 0.35 : 0, 1))
        : AnimatedBuilder(
            animation: Listenable.merge([_anim, _pulse]),
            builder: (context, _) {
              final t = _anim.value;
              final active = (_lastDelta != 0 || _secondaryChanged) && t < 1;
              final rollT = Curves.easeOutCubic.transform((t / 0.32).clamp(0.0, 1.0));
              final shown = active
                  ? (_fromValue + (_lastDelta * rollT)).round()
                  : widget.value;
              final pulseFlash =
                  (widget.lowEnergyWarning || widget.highlightPulse) &&
                          tickersEnabled
                      ? Curves.easeInOutSine.transform(_pulse.value) * 0.72
                      : (widget.highlightPulse ? 0.35 : 0.0);
              final flash = math.max(
                active ? math.sin(math.min(1.0, t / 0.35) * math.pi) : 0.0,
                pulseFlash,
              );
              final floatFade = active
                  ? (1.0 - Curves.easeInOutCubic.transform(((t - 0.58) / 0.42).clamp(0.0, 1.0)))
                  : 0.0;
              final floatDy = active ? -5.0 - Curves.easeOutCubic.transform(t) * 18.0 : 0.0;
              final deltaLabel = _lastDelta > 0
                  ? '+${widget.prefix}$_lastDelta'
                  : '−${widget.prefix}${_lastDelta.abs()}';
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  buildTile(shown, flash, active ? rollT : 1),
                  if (active && _lastDelta != 0 && floatFade > 0.02)
                    PositionedDirectional(
                      end: 4,
                      top: floatDy,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: floatFade.clamp(0.0, 1.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7.5, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: _lastDelta > 0 ? widget.accent : softInk,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 1.5),
                                ),
                              ],
                            ),
                            child: Text(
                              deltaLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );

    return Semantics(
      button: widget.onTap != null,
      label: semanticsLabel,
      excludeSemantics: true,
      child: body,
    );
  }
}
