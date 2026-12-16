import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart' show campusTitleFallback;

class CampusTitleMark extends StatelessWidget {
  const CampusTitleMark({super.key});

  static const maxWidth = 340.0;
  static const _ink = Color(0xff17131b);
  static const _violet = Color(0xff7765a9);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: context.gameTitle,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  style: TextStyle(
                    color: _ink,
                    fontFamily: 'CampusTitle',
                    fontFamilyFallback: campusTitleFallback,
                    fontSize: 78,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    letterSpacing: -5,
                  ),
                  children: [
                    TextSpan(text: 'Re', style: TextStyle(color: _violet)),
                    TextSpan(text: ':'),
                    TextSpan(
                      text: 'DKU',
                      style: TextStyle(fontSize: 66, letterSpacing: -3),
                    ),
                  ],
                ),
                textScaler: TextScaler.noScaling,
              ),
            ),
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'DUKE KUNSHAN UNIVERSITY',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 2.35,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: MediaQuery.textScalerOf(context).scale(5),
              children: [
                for (final phrase in context.gameTitlePhrases)
                  Text(
                    phrase,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _ink,
                      fontFamily: 'CampusTitle',
                      fontFamilyFallback: campusTitleFallback,
                      fontSize: context.isChinese ? 24 : 27,
                      fontWeight: FontWeight.w900,
                      height: 1.12,
                      letterSpacing: -.8,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
