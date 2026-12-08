import 'package:flutter/material.dart';

import '../theme.dart';

class CampusStepProgress extends StatelessWidget {
  const CampusStepProgress({
    super.key,
    required this.steps,
    required this.current,
  });

  final int steps;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
        spacing: 7,
        children: [
          for (var index = 0; index < steps; index++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 6,
                decoration: BoxDecoration(
                  color: index <= current ? seafoam : cardLine,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
        ],
      );
}
