import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_copy_config.dart';
import '../../domain/engine/campus_spark_engine.dart';
import '../../domain/models/campus_spark_context.dart';
import '../language.dart';
import '../theme.dart';

Future<void> showCampusSparkBreakdownDialog(
    BuildContext context, CampusSparkBreakdown breakdown) {
  String factor(double value) => CampusSparkEngine.sparkMultiplierLabel(value);
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const ValueKey('campus-spark-breakdown-dialog'),
      scrollable: true,
      backgroundColor: panelInk,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: cardLine),
      ),
      title: Text(
        dialog.choose('${CampusTerms.spark} breakdown', '${CampusTerms.spark} 拆解'),
        style: campusHeading.copyWith(color: sparkAccent, fontSize: 17),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, source) in breakdown.sources.indexed)
            if (source.amount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(dialog.choose(source.en, source.zh))),
                    const SizedBox(width: 12),
                    Text(index == 0
                        ? '×${factor(source.amount)}'
                        : '+${factor(source.amount)}×'),
                  ],
                ),
              ),
          const Divider(color: cardLine),
          Row(
            children: [
              Expanded(child: Text(dialog.choose('Total', '总计'))),
              const SizedBox(width: 12),
              Text(
                '×${factor(breakdown.totalMultiplier)}',
                key: const ValueKey('campus-spark-breakdown-total'),
                style: const TextStyle(
                  color: sparkAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(),
          child: const Text(CampusTerms.close),
        ),
      ],
    ),
  );
}
