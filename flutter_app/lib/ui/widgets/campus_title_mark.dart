import 'package:flutter/material.dart';

import '../language.dart';

class CampusTitleMark extends StatelessWidget {
  const CampusTitleMark({super.key});

  static const _ink = Color(0xff17131b);
  static const _violet = Color(0xff7765a9);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: context.gameTitle,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 7),
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: _ink,
                            fontFamily: 'CampusTitle',
                            fontSize: 78,
                            fontWeight: FontWeight.w900,
                            height: 1,
                            letterSpacing: -5,
                          ),
                          children: [
                            TextSpan(
                                text: 'Re', style: TextStyle(color: _violet)),
                            TextSpan(text: ':'),
                            TextSpan(
                              text: 'DKU',
                              style: TextStyle(
                                fontSize: 66,
                                letterSpacing: -3,
                              ),
                            ),
                          ],
                        ),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 4,
                      child: Row(
                        children: [
                          _AccentStroke(),
                          SizedBox(width: 4),
                          _AccentStroke()
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 38),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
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
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 20),
              child: Text(
                context.gameTitle,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: _ink,
                  fontFamily: 'CampusTitle',
                  fontSize: context.isChinese ? 24 : 27,
                  fontWeight: FontWeight.w900,
                  height: 1.12,
                  letterSpacing: -.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentStroke extends StatelessWidget {
  const _AccentStroke();

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -.57,
        child: const ColoredBox(
          color: CampusTitleMark._ink,
          child: SizedBox(width: 5, height: 11),
        ),
      );
}
