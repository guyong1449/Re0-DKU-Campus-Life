import 'package:flutter/material.dart';

import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/engine/campus_item_sources.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_item_icon.dart';

class CampusItemSourcesButton extends StatelessWidget {
  const CampusItemSourcesButton({super.key, required this.run});
  final CampusRun run;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        key: const ValueKey('campus-item-sources'),
        icon: const Icon(Icons.explore_outlined, size: 17),
        label: Text(context.choose('Where to find items', '道具从哪拿')),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(context.choose('Where to find items', '道具从哪拿')),
            scrollable: true,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.choose(
                    'Shop stock rotates weekly. Daily activities can give each listed reward once per week.',
                    '小卖部每周轮换。下面这些日常道具，每件每周可领一次。')),
                const SizedBox(height: 12),
                for (final source in campusDailyItemSources.values)
                  _item(context, source, daily: true),
                const Divider(height: 22),
                Text(context.choose('Not sold in the shop', '小卖部不出售'),
                    style: campusHeading.copyWith(fontSize: 14)),
                const SizedBox(height: 7),
                for (final source in campusStoryItemSources)
                  _item(context, source),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.choose('Close', '关闭')),
              ),
            ],
          ),
        ),
      );

  Widget _item(BuildContext context, CampusItemSource source,
      {bool daily = false}) {
    final item = campusItemsById[source.itemId];
    if (item == null) return const SizedBox.shrink();
    final collected = daily
        ? !campusCanClaimDailyDrop(run, item.id)
        : run.ownedItemIds.contains(item.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CampusItemIcon.product(item.id, size: 25),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.choose(item.nameEn, item.nameZh),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(context.choose(source.en, source.zh)),
                if (collected)
                  Text(
                    daily
                        ? context.choose('Collected this week', '本周已领')
                        : context.choose('Owned', '已拥有'),
                    style: const TextStyle(color: seafoam),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
