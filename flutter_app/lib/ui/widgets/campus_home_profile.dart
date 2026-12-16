import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/campus_balance_config.dart' show campusRouteTrait;
import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_portrait.dart';
import 'campus_character_fx_palette.dart';
import 'campus_event_scene.dart' show CampusMiniWalk;

export 'campus_portrait.dart' show CampusHalfPortrait;

class CampusHomeProfile extends StatelessWidget {
  const CampusHomeProfile({
    super.key,
    required this.run,
    required this.catalog,
    required this.name,
    required this.appearance,
    this.onEdit,
    this.onEditCourses,
    this.activityRoute,
  });

  final CampusRun run;
  final GameCatalog? catalog;
  final String? activityRoute;
  final String name;
  final CampusAppearance appearance;
  final VoidCallback? onEdit;
  final VoidCallback? onEditCourses;

  @override
  Widget build(BuildContext context) {
    final state = run;
    final inGame = activityRoute != null;
    final route = campusRouteTrait(state.goal, state.traitId);
    final chineseLabels = context.isChinese;
    final session = state.sessionIndex;
    final year = state.campusActivityYear;
    final fall = state.campusActivityFall;
    final yearZh = const ['一', '二', '三'][year - 1];
    final courses = state.enrolledCourseIds.toSet();
    final week = state.totalWeekPlayed;
    final gpa = catalog == null ? null : campusGpa(catalog!, state);
    final credits = formatCourseCredits(selectedCourseCredits(courses));

    final triad = campusAppearanceFxTriad(appearance);
    final charColor = triad.first;
    final charSecondary = triad[1];
    final charTertiary = triad.length > 2 ? triad[2] : charSecondary;
    final charHighlight = triad.length > 3 ? triad[3] : charSecondary;
    final charAccent = Color.lerp(charColor, gameInk, 0.22)!;
    const progressStyle = TextStyle(
      fontSize: 12.5,
      color: gameInk,
      fontWeight: FontWeight.w500,
    );
    return CampusAccentCard(
      key: ValueKey(inGame
          ? 'campus-avatar-status-summary'
          : 'campus-home-character-profile'),
      accent: charColor,
      fill: surfacePanel,
      borderColor: Color.lerp(cardLine, charColor, 0.32)!,
      radius: 14,
      padding: EdgeInsets.zero,
      child: LayoutBuilder(builder: (context, constraints) {
        final portraitSize = inGame
            ? (constraints.maxWidth * .36).clamp(0.0, 150.0)
            : (constraints.maxWidth * .38).clamp(108.0, 170.0);
        final portraitHeight = portraitSize * 1.10;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: CampusEditorialBackdrop(
                    primary: charColor,
                    secondary: charSecondary,
                    tertiary: charTertiary,
                    highlight: charHighlight,
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(
                              name.trim().isEmpty ? 'Alex' : name.trim(),
                              key: inGame
                                  ? const ValueKey('campus-status-summary')
                                  : null,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: campusHeading.copyWith(fontSize: 19),
                            ),
                          ),
                          if (onEdit != null)
                            IconButton(
                              key: ValueKey(inGame
                                  ? 'campus-status-edit-profile'
                                  : 'campus-home-edit-profile'),
                              tooltip:
                                  chineseLabels ? '编辑人物档案' : 'Edit profile',
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              constraints: const BoxConstraints(
                                  minWidth: 30, minHeight: 30),
                              visualDensity: VisualDensity.compact,
                              iconSize: 15,
                              onPressed: onEdit,
                              icon: Icon(Icons.edit_outlined,
                                  color: charAccent),
                            ),
                        ]),
                        Container(
                          width: 72,
                          height: 1.5,
                          margin: const EdgeInsets.only(top: 2, bottom: 7),
                          decoration: BoxDecoration(
                            color: charColor.withValues(alpha: 0.36),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        if (inGame) ...[
                          Text(
                            chineseLabels
                                ? majorPack(state.majorId).nameZh
                                : majorPack(state.majorId).nameEn,
                            key: const ValueKey('campus-status-major'),
                            style: const TextStyle(
                                color: gameInk, fontSize: 12.5,
                                fontWeight: FontWeight.w800, height: 1.25),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: route == null
                                ? null
                                : () => showDialog<void>(
                                      context: context,
                                      builder: (dialog) => AlertDialog(
                                        title: Text(route.nameEn, style: campusHeading),
                                        content: Text(context.choose(
                                            route.effectSummaryEn, route.effectSummaryZh)),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(dialog),
                                            child: Text(context.choose('Close', '关闭')),
                                          ),
                                        ],
                                      ),
                                    ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(activityRoute!,
                                key: const ValueKey('campus-status-route'),
                                style: TextStyle(
                                  color: route == null ? softInk : seafoam,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  decoration: route == null ? null : TextDecoration.underline,
                                  decorationColor: seafoam,
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          Text(
                            context.choose(
                              'Year $year · ${fall ? 'Fall' : 'Spring'} · S$session',
                              '大$yearZh · ${fall ? '秋季' : '春季'} · S$session',
                            ),
                            style: progressStyle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Week $week · GPA ${gpa?.toStringAsFixed(2) ?? '—'}',
                            style: progressStyle,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsetsDirectional.only(end: 6),
                            decoration: BoxDecoration(
                              color: charColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              chineseLabels
                                  ? '在读课程 · $credits 学分'
                                  : 'Current courses · $credits cr',
                              key: ValueKey(inGame
                                  ? 'campus-status-courses'
                                  : 'campus-home-course-heading'),
                              style: TextStyle(
                                color: charAccent,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          if (onEditCourses != null)
                            IconButton(
                              key: ValueKey(inGame
                                  ? 'campus-status-edit-courses'
                                  : 'campus-home-edit-courses'),
                              enableFeedback: false,
                              tooltip:
                                  chineseLabels ? '编辑在读课程' : 'Edit courses',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                  width: 26, height: 26),
                              visualDensity: VisualDensity.compact,
                              iconSize: 14,
                              onPressed: onEditCourses,
                              icon: Icon(Icons.edit_outlined,
                                  color: charAccent),
                            ),
                        ]),
                        if (courses.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 3,
                            children: [
                              for (final id in courses)
                                Text(
                                  courseCode(id),
                                  key: ValueKey('home-course-$id'),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color.lerp(charColor, gameInk, 0.50)!,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: CampusHalfPortrait(
                    key: inGame ? const ValueKey('campus-status-portrait') : null,
                    size: portraitSize,
                    appearance: appearance,
                  ),
                ),
              ],
            ),
            if (!inGame)
              PositionedDirectional(
                end: portraitSize - 2,
                bottom: portraitHeight - 128,
                child: IgnorePointer(
                  child: CampusMiniWalk(
                    key: const ValueKey('campus-home-profile-sprite'),
                    appearance: appearance,
                    cue: state.seed,
                    portraitMode: true,
                    triangularRoam: true,
                    roamWidth: 68,
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class CampusEditorialBackdrop extends CustomPainter {
  const CampusEditorialBackdrop({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.highlight,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final primaryHsl = HSLColor.fromColor(primary);
    final brightAccent = primaryHsl
        .withSaturation((primaryHsl.saturation + 0.14).clamp(0.58, 0.94))
        .withLightness((primaryHsl.lightness + 0.08).clamp(0.52, 0.72))
        .toColor();
    final deepAccent = primaryHsl
        .withSaturation((primaryHsl.saturation + 0.18).clamp(0.62, 0.94))
        .withLightness((primaryHsl.lightness - 0.18).clamp(0.28, 0.44))
        .toColor();

    // 1. Subtle ruled stationery lines across the left text column
    final rulePaint = Paint()
      ..color = brightAccent.withValues(alpha: 0.11)
      ..strokeWidth = 0.85;
    for (double y = 34; y < size.height - 14; y += 22) {
      canvas.drawLine(Offset(14, y), Offset(size.width * 0.56, y), rulePaint);
    }

    // 2. Multi-tone dot-matrix accent block in the upper-center with deep punctuations
    final dotOriginX = size.width * 0.42;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 5; col++) {
        final isDeepAccentDot =
            (row == 0 && col == 4) || (row == 2 && col == 2);
        final dotColor = isDeepAccentDot
            ? deepAccent.withValues(alpha: 0.56)
            : (row + col).isEven
                ? brightAccent.withValues(alpha: 0.28)
                : secondary.withValues(alpha: 0.26);
        canvas.drawCircle(
          Offset(dotOriginX + col * 8.5, 15.0 + row * 8.5),
          isDeepAccentDot ? 1.55 : 1.2,
          Paint()..color = dotColor,
        );
      }
    }

    // 3. Luminous multi-tone geometric arcs behind the right portrait area
    final arcCenter = Offset(size.width * 0.80, size.height * 0.56);
    final baseR = math.min(size.width * 0.30, size.height * 0.64);
    canvas.drawCircle(
      arcCenter,
      baseR * 0.88,
      Paint()..color = brightAccent.withValues(alpha: 0.11),
    );
    canvas.drawCircle(
      arcCenter,
      baseR * 1.02,
      Paint()
        ..color = brightAccent.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
    canvas.drawCircle(
      arcCenter + const Offset(-4, -3),
      baseR * 1.18,
      Paint()
        ..color = secondary.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawArc(
      Rect.fromCircle(center: arcCenter + const Offset(-2, -1), radius: baseR * 1.30),
      math.pi * 0.88,
      math.pi * 0.68,
      false,
      Paint()
        ..color = tertiary.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
    // Deep jewel node perched on the outer arc
    final arcNode = arcCenter +
        Offset(math.cos(math.pi * 1.14) * baseR * 1.18 - 4,
            math.sin(math.pi * 1.14) * baseR * 1.18 - 3);
    canvas.drawCircle(
      arcNode,
      2.3,
      Paint()..color = deepAccent.withValues(alpha: 0.72),
    );

    // 4. Bright + deep-saturated editorial 4-point stars, diamonds & micro-dots
    drawCampusFxStar(
      canvas,
      Offset(size.width * 0.56, 20),
      4.8,
      Paint()..color = brightAccent.withValues(alpha: 0.72),
    );
    drawCampusFxStar(
      canvas,
      Offset(size.width * 0.64, 14),
      3.0,
      Paint()..color = deepAccent.withValues(alpha: 0.78),
    );
    drawCampusFxStar(
      canvas,
      Offset(size.width * 0.50, 44),
      3.3,
      Paint()..color = highlight.withValues(alpha: 0.76),
    );
    void drawDiamond(Offset center, double d, Color color) {
      final path = Path()
        ..moveTo(center.dx, center.dy - d)
        ..lineTo(center.dx + d * 0.72, center.dy)
        ..lineTo(center.dx, center.dy + d)
        ..lineTo(center.dx - d * 0.72, center.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    drawDiamond(
      Offset(size.width * 0.61, 33),
      3.1,
      secondary.withValues(alpha: 0.66),
    );
    drawDiamond(
      Offset(size.width * 0.54, 34),
      2.2,
      tertiary.withValues(alpha: 0.64),
    );
    canvas.drawCircle(
      Offset(size.width * 0.66, 26),
      1.8,
      Paint()..color = deepAccent.withValues(alpha: 0.70),
    );

    // 5. Crisp editorial corner bracket at top-right in deep saturated accent
    final bracketPaint = Paint()
      ..color = deepAccent.withValues(alpha: 0.56)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final bx = size.width - 11;
    canvas.drawLine(Offset(bx - 13, 10), Offset(bx, 10), bracketPaint);
    canvas.drawLine(Offset(bx, 10), Offset(bx, 23), bracketPaint);
    canvas.drawCircle(
      Offset(bx - 5, 15),
      1.7,
      Paint()..color = tertiary.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant CampusEditorialBackdrop old) =>
      old.primary != primary ||
      old.secondary != secondary ||
      old.tertiary != tertiary ||
      old.highlight != highlight;
}
