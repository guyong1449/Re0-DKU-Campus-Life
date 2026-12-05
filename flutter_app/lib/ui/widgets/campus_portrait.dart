import 'package:flutter/material.dart';

import '../../domain/engine/campus_expression.dart';
import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../theme.dart';

class CampusPortrait extends StatelessWidget {
  const CampusPortrait({
    super.key,
    required this.size,
    required this.appearance,
    this.expression,
  });

  final double size;
  final CampusAppearance appearance;
  final CampusExpression? expression;

  @override
  Widget build(BuildContext context) {
    final look = appearance.look;
    final frame = appearance.frameFor(expression);
    return Image.asset(
      look.asset(frame),
      key: ValueKey('wata-face:${look.name}:${frame.name}'),
      width: size,
      height: size,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
  }
}

Future<CampusAppearance?> chooseCampusAppearance(
  BuildContext context,
  CampusAppearance current, {
  required bool starting,
}) =>
    Navigator.of(context).push<CampusAppearance>(
      MaterialPageRoute<CampusAppearance>(
        fullscreenDialog: true,
        builder: (_) => _CampusWardrobe(initial: current, starting: starting),
      ),
    );

class _CampusWardrobe extends StatefulWidget {
  const _CampusWardrobe({required this.initial, required this.starting});

  final CampusAppearance initial;
  final bool starting;

  @override
  State<_CampusWardrobe> createState() => _CampusWardrobeState();
}

class _CampusWardrobeState extends State<_CampusWardrobe> {
  late CampusAppearance _appearance = widget.initial;
  late bool _women = _appearance.look.isWoman;
  late CampusPortraitTheme _theme = _appearance.look.theme;
  _WardrobeReaction _sample = _WardrobeReaction.idle;

  @override
  Widget build(BuildContext context) {
    final look = _appearance.look;
    final face = _sample.face;
    final frame = _appearance.frameFor(face);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final looks = CampusPortraitLook.values
        .where((look) => look.isWoman == _women && look.theme == _theme)
        .toList();
    return Scaffold(
      key: const ValueKey('wardrobe-page'),
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(context.choose('Appearance', '造型'))),
      body: ListView(
        children: [
          ColoredBox(
            key: const ValueKey('wardrobe-preview'),
            color: panelLift,
            child: Center(
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: CampusPortrait(
                  key: ValueKey((look, frame)),
                  size: 174,
                  appearance: _appearance,
                  expression: face,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(context.choose(look.english, look.chinese),
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  TextButton(
                    onPressed: () async {
                      final selected = await _showExpressions(
                          context, look, _appearance.frameFor());
                      if (selected == null || !mounted) return;
                      setState(() {
                        _appearance = _appearance.withPortrait(look, selected);
                        _sample = _WardrobeReaction.idle;
                      });
                    },
                    child: Text(context.choose('Expressions (8)', '表情差分（8）')),
                  ),
                ]),
                DropdownButtonFormField<_WardrobeReaction>(
                  key: const ValueKey('wardrobe-reaction'),
                  value: _sample,
                  decoration: InputDecoration(
                    labelText:
                        context.choose('Preview a stat change', '数值表情预览'),
                    isDense: true,
                  ),
                  items: [
                    for (final reaction in _WardrobeReaction.values)
                      DropdownMenuItem(
                        value: reaction,
                        child: Text(
                            context.choose(reaction.english, reaction.chinese)),
                      )
                  ],
                  onChanged: (value) => setState(() => _sample = value!),
                ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, children: [
                  for (final women in [false, true])
                    ChoiceChip(
                      label: Text(women
                          ? context.choose('Women', '女生')
                          : context.choose('Men', '男生')),
                      selected: _women == women,
                      onSelected: (_) => setState(() => _women = women),
                    ),
                ]),
                Wrap(spacing: 8, children: [
                  for (final theme in CampusPortraitTheme.values)
                    ChoiceChip(
                      label: Text(context.choose(theme.english, theme.chinese)),
                      selected: _theme == theme,
                      onSelected: (_) => setState(() => _theme = theme),
                    ),
                ]),
                const SizedBox(height: 8),
                LayoutBuilder(builder: (context, bounds) {
                  const spacing = 8.0;
                  final columns = bounds.maxWidth >= 480 ? 4 : 3;
                  final tile =
                      (bounds.maxWidth - spacing * (columns - 1)) / columns;
                  return Wrap(spacing: spacing, runSpacing: spacing, children: [
                    for (final candidate in looks)
                      SizedBox(
                        width: tile,
                        child: _PortraitChoice(
                          key: ValueKey('wardrobe-look:${candidate.name}'),
                          look: candidate,
                          frame: candidate.frameFor(CampusExpression.neutral),
                          label: context.choose(
                              candidate.english, candidate.chinese),
                          selected: look == candidate,
                          onTap: () => setState(() {
                            if (_appearance.look != candidate) {
                              _appearance = _appearance.withPortrait(candidate);
                              _sample = _WardrobeReaction.idle;
                            }
                          }),
                        ),
                      ),
                  ]);
                }),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: FilledButton(
          onPressed: () => Navigator.pop(
              context, _appearance.withPortrait(look, _appearance.frameFor())),
          child: Text(widget.starting
              ? context.choose('Start campus life', '开始校园生活')
              : context.choose('Save my look', '保存造型')),
        ),
      ),
    );
  }
}

class _PortraitChoice extends StatelessWidget {
  const _PortraitChoice({
    super.key,
    required this.look,
    required this.frame,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final CampusPortraitLook look;
  final CampusPortraitFrame frame;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : panelLift,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(children: [
            CampusPortrait(
                appearance:
                    CampusAppearance(portraitLook: look, portraitFrame: frame),
                size: 82),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium),
            ),
          ]),
        ),
      ),
    );
  }
}

Future<CampusPortraitFrame?> _showExpressions(
  BuildContext context,
  CampusPortraitLook look,
  CampusPortraitFrame current,
) =>
    showModalBottomSheet<CampusPortraitFrame>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .72,
        child: GridView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 126,
          ),
          children: [
            for (final frame in CampusPortraitFrame.values)
              _PortraitChoice(
                key: ValueKey('wardrobe-frame:${frame.name}'),
                look: look,
                frame: frame,
                label: frame.name.toUpperCase(),
                selected: current == frame,
                onTap: () => Navigator.pop(context, frame),
              ),
          ],
        ),
      ),
    );

enum _WardrobeReaction {
  idle('Resting expression', '常驻表情', {}),
  gain('Coursework +10', '学业 +10', {'academic': 10}),
  progress('Research +4', '科研 +4', {'research': 4}),
  social('Peer support +7', '同伴支持 +7', {'life': 7}),
  rest('Energy +3', '精力 +3', {'energy': 3}),
  tired('Energy −3', '精力 −3', {'energy': -3}),
  loss('Coursework −6', '学业 −6', {'academic': -6});

  const _WardrobeReaction(this.english, this.chinese, this.changes);
  final String english;
  final String chinese;
  final Map<String, int> changes;

  CampusExpression? get face =>
      this == idle ? null : campusDeltaExpression(changes);
}
