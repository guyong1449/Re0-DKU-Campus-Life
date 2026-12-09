import 'package:flutter/material.dart';
import '../theme.dart';

class CampusPaper extends StatelessWidget {
  const CampusPaper(
      {super.key, required this.child, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: panelInk,
          border: Border.all(color: const Color(0xffc7caba), width: 1.2),
          borderRadius: BorderRadius.circular(17),
          boxShadow: const [
            BoxShadow(color: Color(0x28667255), offset: Offset(0, 3))
          ],
        ),
        child: child,
      );
}
