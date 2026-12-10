part of 'campus_dashboard_hud.dart';

class _CampusBuffChip extends StatelessWidget {
  const _CampusBuffChip({
    super.key,
    required this.content,
    required this.stat,
  });

  final Widget content;
  final String stat;

  @override
  Widget build(BuildContext context) {
    return CampusTag.stat(
      stat: stat,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: content,
    );
  }
}

String _formatHudMult(double value) {
  final s = value.toStringAsFixed(2);
  return '×${s.endsWith('0') ? s.substring(0, s.length - 1) : s}';
}
