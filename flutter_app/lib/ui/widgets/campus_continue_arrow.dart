import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart';

class CampusContinueArrow extends StatelessWidget {
  const CampusContinueArrow({
    super.key,
    required this.onPressed,
    this.tooltip,
    this.icon = Icons.arrow_forward_rounded,
  });

  final VoidCallback? onPressed;
  final String? tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        tooltip: tooltip ?? context.choose('Continue', '继续'),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(48),
          backgroundColor: seafoam.withValues(alpha: .12),
          foregroundColor: seafoam,
          disabledBackgroundColor: const Color(0xffeeedeb),
          disabledForegroundColor: const Color(0xffa6a6a6),
        ),
        icon: Icon(icon),
      );
}
