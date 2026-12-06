import 'package:flutter/material.dart';

import '../../domain/engine/campus_requirements.dart';
import '../../domain/engine/major_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_portrait.dart';

class CampusHomeProfile extends StatelessWidget {
  const CampusHomeProfile({
    super.key,
    required this.run,
    required this.catalog,
    required this.name,
    required this.appearance,
  });

  final CampusRun run;
  final GameCatalog catalog;
  final String name;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final state = run;
    final session = state.sessionIndex;
    final year = (session - 1) ~/ 4 + 1;
    final fall = (session - 1) % 4 < 2;
    final yearZh = const ['一', '二', '三', '四'][year - 1];
    final courses = state.enrolledCourseIds.toSet();
    final week = state.totalWeekPlayed;
    final gpa = campusGpa(catalog, state);
    final credits = formatCourseCredits(selectedCourseCredits(courses));

    return Card(
      key: const ValueKey('campus-home-character-profile'),
      color: const Color(0xfff3eee2),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, constraints) {
        final portraitSize = (constraints.maxWidth * .31).clamp(76.0, 130.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 12, 6, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.trim().isEmpty ? 'Alex' : name.trim(),
                      style: campusHeading.copyWith(fontSize: 19),
                    ),
                    Text(context.choose(
                      'Year $year · ${fall ? 'Fall' : 'Spring'} · S$session',
                      '大$yearZh · ${fall ? '秋季' : '春季'} · S$session',
                    )),
                    const SizedBox(height: 6),
                    Text(context.choose(
                      'Week $week · GPA ${gpa?.toStringAsFixed(2) ?? '—'}',
                      '第 $week 周 · GPA ${gpa?.toStringAsFixed(2) ?? '—'}',
                    )),
                    const SizedBox(height: 6),
                    Text(
                      context.choose('Current courses · $credits credits',
                          '在读课程 · $credits 学分'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (courses.isEmpty)
                      Text(context.choose(
                        'No courses selected yet',
                        '还没有选课',
                      )),
                    for (final id in courses)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(context.choose(
                          '${courseTitleEn(id)} · ${formatCourseCredits(courseCredits(id))} cr',
                          '${courseTitleZh(id)} · ${formatCourseCredits(courseCredits(id))} 学分',
                        )),
                      ),
                  ],
                ),
              ),
            ),
            CampusHalfPortrait(size: portraitSize, appearance: appearance),
          ],
        );
      }),
    );
  }
}

class CampusHalfPortrait extends StatelessWidget {
  const CampusHalfPortrait(
      {super.key, required this.size, required this.appearance});

  final double size;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final frame = appearance.frameFor(CampusExpression.neutral);
    final look = appearance.look;
    return SizedBox(
      key: const ValueKey('campus-half-portrait'),
      width: size,
      height: size,
      child: Image.asset(
        'assets/ui/wataokiba/result/${look.name}-${frame.name}.png',
        fit: BoxFit.contain,
        alignment: Alignment.bottomRight,
        excludeFromSemantics: true,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => CampusPortrait(
          size: size,
          appearance: appearance,
          expression: CampusExpression.neutral,
        ),
      ),
    );
  }
}
