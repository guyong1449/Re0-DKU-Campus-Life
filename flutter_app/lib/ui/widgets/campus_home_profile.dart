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

  final CampusRun? run;
  final GameCatalog catalog;
  final String name;
  final CampusAppearance appearance;

  @override
  Widget build(BuildContext context) {
    final state = run;
    final session = state?.sessionIndex ?? 1;
    final year = (session - 1) ~/ 4 + 1;
    final fall = (session - 1) % 4 < 2;
    final yearZh = const ['一', '二', '三', '四'][year - 1];
    final major = majorPack(state?.majorId ?? 'undecided');
    final courses = <String>{...?state?.enrolledCourseIds}.toList();
    final week = state?.totalWeekPlayed ?? 1;
    final gpa = state == null ? null : campusGpa(catalog, state);
    final credits = formatCourseCredits(selectedCourseCredits(courses));

    return Card(
      key: const ValueKey('campus-home-character-profile'),
      color: panelLift,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, constraints) {
        final portraitSize = (constraints.maxWidth * .31).clamp(76.0, 130.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox.square(
              dimension: portraitSize,
              child: CampusPortrait(
                size: portraitSize,
                appearance: appearance,
                resultFraming: true,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(9, 12, 12, 12),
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
                    Text(context.choose(major.nameEn, major.nameZh)),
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
          ],
        );
      }),
    );
  }
}
