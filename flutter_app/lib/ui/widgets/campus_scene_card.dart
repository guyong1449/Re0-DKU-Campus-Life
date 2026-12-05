import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import 'campus_portrait.dart';

class CampusSceneCard extends StatelessWidget {
  const CampusSceneCard({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.message,
    required this.appearance,
    required this.expression,
    this.eventId,
    this.palette,
    this.trailing,
  });

  final IconData icon;
  final Widget? trailing;
  final String eyebrow;
  final String title;
  final String message;
  final CampusAppearance appearance;
  final CampusExpression? expression;
  final String? eventId;
  final (Color, Color)? palette;

  static const _radius = BorderRadius.all(Radius.circular(20));
  static const _ink = Color(0xff2c2940);
  static const _paper = Color(0xfff8f1de);

  (Color, Color) get _colors => switch (eventId) {
        'demoLab' ||
        'gpuAuction' ||
        'lab' ||
        'baseline' ||
        'data' ||
        'archive' ||
        'mentor' ||
        'desk' ||
        'cloudHold' ||
        'hackSprint' ||
        'work' =>
          (const Color(0xffebe3f4), const Color(0xff5d4b80)),
        'shuttle' ||
        'travel' ||
        'band' ||
        'music' ||
        'micEncore' ||
        'cultureBooth' ||
        'cultureAfterparty' ||
        'exhibit' ||
        'expo' ||
        'farewell' ||
        'online' ||
        'diceThesis' ||
        'clubWelcome' ||
        'clubShowcase' =>
          (const Color(0xffe2ecf7), const Color(0xff3e5678)),
        'washer' ||
        'washerUnion' ||
        'dryer' ||
        'ac' ||
        'boardLost' ||
        'posterBlank' ||
        'lessonOffline' ||
        'makeupReview' ||
        'group' =>
          (const Color(0xfff4e6dd), const Color(0xff785241)),
        'canteen' || 'dumplingAlibi' || 'takeout' || 'dinner' || 'family' => (
            const Color(0xfff8edda),
            const Color(0xff74582f)
          ),
        'dateInvite' || 'dateWalk' => (
            const Color(0xfff5e1ed),
            const Color(0xff813d63)
          ),
        _ => (const Color(0xffe4eedf), const Color(0xff3c654d)),
      };

  @override
  Widget build(BuildContext context) {
    final (sceneColor, accent) = palette ?? _colors;
    final outline = Color.lerp(sceneColor, accent, .25)!;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration:
          const BoxDecoration(color: _paper, borderRadius: _radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: _radius,
        border: Border.all(color: outline),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final portraitSize =
            (constraints.maxWidth * .39).clamp(98.0, 158.0).toDouble();
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                key: const ValueKey('campus-scene-header'),
                color: sceneColor,
                child:
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 13, 5, 10),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(icon, size: 17, color: accent),
                            const SizedBox(width: 6),
                            Flexible(
                                child: Text(eyebrow,
                                    style: TextStyle(
                                        color: accent,
                                        fontSize: 12,
                                        height: 1.2,
                                        fontWeight: FontWeight.w400))),
                          ]),
                          const SizedBox(height: 5),
                          Text(title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(
                                      color: _ink,
                                      fontSize: 22,
                                      letterSpacing: .1,
                                      height: 1.25)),
                        ]),
                  )),
                  Stack(alignment: Alignment.bottomCenter, children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: portraitSize * .07),
                      child: SizedBox.square(
                          dimension: portraitSize * .82,
                          child: const DecoratedBox(
                              decoration: BoxDecoration(
                                  color: Color(0x80ffffff),
                                  shape: BoxShape.circle))),
                    ),
                    CampusPortrait(
                        size: portraitSize,
                        appearance: appearance,
                        expression: expression),
                  ]),
                  const SizedBox(width: 7),
                ]),
              ),
              Builder(builder: (outerContext) {
                final body = message.isNotEmpty
                    ? message
                    : outerContext.choose(
                        'A quiet corner of campus, waiting for you to drop by.',
                        '校园里的一个小角落，等着你顺路拐过去看看。');
                if (body.isEmpty && trailing == null) {
                  return const SizedBox.shrink();
                }
                return Padding(
                    padding: const EdgeInsets.fromLTRB(14, 9, 8, 7),
                    child: LayoutBuilder(builder: (context, bounds) {
                      final note = Text(body,
                          style: const TextStyle(
                              color: _ink, height: 1.32, fontSize: 14));
                      if (trailing == null) return note;
                      if (MediaQuery.textScalerOf(context).scale(14) > 21 ||
                          bounds.maxWidth < 340) {
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              note,
                              Align(
                                  alignment: Alignment.centerRight,
                                  child: trailing)
                            ]);
                      }
                      return Row(children: [
                        Expanded(child: note),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                            constraints:
                                BoxConstraints(maxWidth: bounds.maxWidth * .4),
                            child: trailing)
                      ]);
                    }));
                  }),
            ]);
      }),
    );
  }
}
