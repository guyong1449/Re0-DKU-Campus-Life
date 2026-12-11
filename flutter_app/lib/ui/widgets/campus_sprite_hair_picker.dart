import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../campus_audio.dart';
import '../language.dart';
import '../theme.dart';

const campusSpriteHairOptions = <(String, String, String)>[
  ('sideBob', 'Side Bob', '侧分波波'),
  ('roundBob', 'Round Bob', '圆润波波'),
  ('asymBob', 'Asym Bob', '不对称短发'),
  ('waves', 'Wavy Long', '微卷长发'),
  ('straightLong', 'Straight Long', '长直发'),
  ('curledBob', 'Curled Bob', '内扣卷发'),
  ('bluntBob', 'Blunt Bob', '齐刘海短发'),
  ('sideLock', 'Side Lock', '侧束长发'),
  ('slightPart', 'Slight Part', '偏分短发'),
  ('longSweep', 'Long Sweep', '斜刘海短发'),
  ('spikes', 'Spiky', '利落碎发'),
  ('wisps', 'Wispy', '蓬松碎发'),
  ('layers', 'Layered', '层次短发'),
  ('cowlick', 'Cowlick', '呆毛短发'),
  ('neat', 'Neat Short', '清爽短发'),
  ('softPart', 'Soft Part', '柔顺中分'),
  ('shaved', 'Shaved', '极短剃发'),
  ('closeCrop', 'Close Crop', '贴头短发'),
  ('crewCut', 'Crew Cut', '短平头'),
  ('brushedUp', 'Brushed Up', '上梳碎发'),
  ('slickedBack', 'Slicked Back', '后梳短发'),
  ('tuckedBob', 'Tucked Bob', '耳后短发'),
  ('curtainBob', 'Curtain Bob', '齐颌中分'),
  ('curlyCrop', 'Curly Crop', '短卷发'),
  ('looseCurls', 'Loose Curls', '长卷发'),
  ('lowPony', 'Low Ponytail', '低马尾'),
  ('highPony', 'High Ponytail', '高马尾'),
  ('topBun', 'Top Bun', '丸子头'),
  ('sideBraid', 'Side Braid', '侧辫'),
  ('twinTails', 'Twin Tails', '双马尾'),
  ('halfUp', 'Half Up', '半扎长发'),
  ('ribbon', 'Ribbon', '束发缎带'),
  ('oneEye', 'One-eye Fringe', '遮单眼刘海'),
  ('covered', 'Heavy Fringe', '厚刘海'),
];

class CampusSpriteHairPicker extends StatelessWidget {
  const CampusSpriteHairPicker({
    super.key,
    required this.style,
    required this.isWoman,
    required this.onChanged,
    this.previewBuilder,
  });

  final String? style;
  final bool isWoman;
  final ValueChanged<String>? onChanged;
  final Widget Function(String hairId)? previewBuilder;

  @override
  Widget build(BuildContext context) {
    const shared = CampusSpriteHairGroup.shared;
    const buzz = CampusSpriteHairGroup.buzz;
    const long = CampusSpriteHairGroup.long;
    final groups = isWoman ? const [shared, long, buzz] : const [shared, buzz, long];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 3),
            child: Text(
              switch (group) {
                shared => context.choose('Unisex', '中性'),
                buzz => context.choose('Buzz cuts', '寸头'),
                long => context.choose('Long hair', '长发与扎发'),
              },
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (id, en, zh) in campusSpriteHairOptions)
                if (CampusSpriteHairGroup.of(id) == group)
                  if (previewBuilder != null)
                    CampusHairPreviewTile(
                      tooltip: context.choose(en, zh),
                      selected: style == id,
                      onTap: onChanged == null
                          ? null
                          : () {
                              CampusAudio.playSoftTap();
                              onChanged!(id);
                            },
                      child: previewBuilder!(id),
                    )
                  else
                    CampusChoiceChip(
                    label: context.choose(en, zh),
                    selected: style == id,
                    onSelected: onChanged == null ? null : (_) {
                      CampusAudio.playSoftTap();
                      onChanged!(id);
                    },
                  ),
            ],
          ),
        ],
      ],
    );
  }
}

class CampusHairPreviewTile extends StatelessWidget {
  const CampusHairPreviewTile({
    super.key,
    required this.tooltip,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected
            ? Color.lerp(surfaceCard, seafoam, 0.14)
            : surfaceCard,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: 58,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? seafoam.withValues(alpha: 0.72)
                    : borderSubtle,
                width: selected ? 1.4 : 0.9,
              ),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Lightweight warm-paper visual option card: sprite thumbnail on top + 1-line
/// short label underneath (used for outfits, bags, and glasses frames).
class CampusSpriteOptionTile extends StatelessWidget {
  const CampusSpriteOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.tooltip,
    this.width = 68,
    this.previewHeight = 52,
  });

  final String label;
  final String? tooltip;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  final double width;
  final double previewHeight;

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: selected
          ? Color.lerp(surfaceCard, seafoam, 0.14)
          : surfaceCard,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? seafoam.withValues(alpha: 0.72)
                  : borderSubtle,
              width: selected ? 1.3 : 0.9,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: width - 8,
                height: previewHeight,
                child: Center(child: child),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? Color.lerp(seafoam, gameInk, 0.25)
                      : gameInk,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w400,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: card);
    }
    return card;
  }
}

class CampusFacialHairPicker extends StatelessWidget {
  const CampusFacialHairPicker({
    super.key,
    required this.style,
    this.onChanged,
    this.previewBuilder,
  });

  final CampusFacialHair? style;
  final ValueChanged<CampusFacialHair>? onChanged;
  final Widget Function(CampusFacialHair choice)? previewBuilder;

  @override
  Widget build(BuildContext context) {
    final selectedStyle = style ?? CampusFacialHair.none;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final choice in CampusFacialHair.values)
          if (previewBuilder != null)
            CampusSpriteOptionTile(
              key: ValueKey('campus-facial-hair-${choice.name}'),
              label: context.choose(choice.english, choice.chinese),
              selected: choice == selectedStyle,
              width: 64,
              previewHeight: 46,
              onTap: onChanged == null
                  ? null
                  : () {
                      CampusAudio.playSoftTap();
                      onChanged!(choice);
                    },
              child: previewBuilder!(choice),
            )
          else
            CampusChoiceChip(
              key: ValueKey('campus-facial-hair-${choice.name}'),
              label: context.choose(choice.english, choice.chinese),
              selected: choice == selectedStyle,
              onSelected: onChanged == null
                  ? null
                  : (_) {
                      CampusAudio.playSoftTap();
                      onChanged!(choice);
                    },
            ),
      ],
    );
  }
}
