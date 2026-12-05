import 'package:flutter/material.dart';

import '../theme.dart';

const campusSeasonPlanOptions = <String, (String, String)>{
  'want_gpa': ('好想满绩……', '学业收益 +20%'),
  'grind_hard': ('卷起卷起', '技术收益 +25%'),
  'play_hard': ('耍起耍起', '人际收益 +25%'),
  'make_money': ('搞钱搞钱', '金钱收益 ×1.5'),
  'take_rest': ('休息休息', '精力消耗 -15%，休息额外 +8'),
  'bored_of_routine': ('对一成不变的每一天感到厌倦了！', '活跃 IF Stage 2 触发率 95%'),
};

class CampusSeasonPlanDialog extends StatelessWidget {
  const CampusSeasonPlanDialog({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('下一期，把重心放在哪？', style: campusHeading),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final entry in campusSeasonPlanOptions.entries)
                ListTile(
                  key: ValueKey('season-plan-${entry.key}'),
                  title: Text(entry.value.$1),
                  subtitle: Text(entry.value.$2),
                  onTap: () {
                    onSelected(entry.key);
                    Navigator.pop(context, entry.key);
                  },
                ),
            ],
          ),
        ),
      );
}
