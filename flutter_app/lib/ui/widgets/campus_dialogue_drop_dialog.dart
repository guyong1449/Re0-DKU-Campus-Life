import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_item_catalog.dart';
import '../../domain/models/campus_relationship.dart';
import '../language.dart';
import '../theme.dart';
import 'campus_event_contact.dart';
import 'campus_item_bonuses.dart';
import 'campus_item_icon.dart' show CampusProductIcon, campusItemRarityAccent;

Future<void> showCampusDroppedItemsDialog(
  BuildContext context,
  List<(String, int)> drops, {
  CampusEventContact? contact,
}) {
  final items = [
    for (final (id, amount) in drops)
      if (campusItemsById[id] case final item?) (item, amount),
  ];
  if (items.isEmpty) return Future<void>.value();
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-item-drop-dialog'),
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Row(
        children: [
          const Icon(Icons.card_giftcard_rounded, size: 18, color: seafoam),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              dialog.choose('Item obtained', '获得新物品'),
              style: campusHeading.copyWith(fontSize: 15.5),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Builder(builder: (context) {
                final (item, amount) = items[i];
                final accent = campusItemRarityAccent(item.rarity);
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: accent.withValues(alpha: .55),
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CampusProductIcon(item: item, size: 42),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              dialog.choose(item.nameEn, item.nameZh),
                              style: const TextStyle(
                                color: gameInk,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '+$amount',
                            style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            contact == null
                                ? Icons.auto_awesome_outlined
                                : contact.bond == CampusBond.mentor
                                    ? Icons.school_outlined
                                    : Icons.person_outline_rounded,
                            size: 13,
                            color: seafoam,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              contact != null
                                  ? dialog.choose(
                                      'From ${campusContactDisplayName(contact.name, false)}',
                                      '来自 ${campusContactDisplayName(contact.name, true)}',
                                    )
                                  : dialog.choose(
                                      'Campus activity drop',
                                      '校园活动掉落',
                                    ),
                              style: const TextStyle(
                                color: seafoam,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dialog.choose(
                          item.flavorTextEn.isNotEmpty
                              ? item.flavorTextEn
                              : (item.isConsumable
                                  ? 'Consumable · Use from bag'
                                  : 'Passive gear · Equip in bag for ongoing bonuses'),
                          item.flavorTextZh.isNotEmpty
                              ? item.flavorTextZh
                              : (item.isConsumable
                                  ? '消耗品 · 可在背包中使用'
                                  : '装备道具 · 装备后提供持续加成'),
                        ),
                        style: const TextStyle(
                            color: softInk, fontSize: 12, height: 1.4),
                      ),
                      if (item.statModifiers.isNotEmpty ||
                          item.isConsumable) ...[
                        const SizedBox(height: 6),
                        CampusItemBonuses(item: item, compact: true),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('campus-item-drop-continue'),
          onPressed: () => Navigator.of(dialog).pop(),
          child: const Text(CampusTerms.gotIt),
        ),
      ],
    ),
  );
}
