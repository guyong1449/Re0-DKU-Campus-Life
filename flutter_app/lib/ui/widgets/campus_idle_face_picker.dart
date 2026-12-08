import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../campus_audio.dart';
import '../theme.dart';

class CampusIdleFacePicker extends StatelessWidget {
  const CampusIdleFacePicker({
    super.key,
    required this.appearance,
    required this.keyPrefix,
    required this.onSelected,
  });

  final CampusAppearance appearance;
  final String keyPrefix;
  final ValueChanged<CampusPortraitFrame> onSelected;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Default Expression',
            style: TextStyle(
              color: softInk,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            key: ValueKey('$keyPrefix-picker'),
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final entry in appearance.look.idleFaceChoices.entries)
                  _option(entry.key, entry.value.$1),
              ],
            ),
          ),
        ],
      );

  Widget _option(CampusPortraitFrame frame, String label) {
    final selected = appearance.preferredIdleFace == frame;
    final radius = BorderRadius.circular(10);
    return Material(
      color: selected ? Color.lerp(panelInk, seafoam, .20) : surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: selected ? BorderSide.none : const BorderSide(color: cardLine),
      ),
      child: InkWell(
        key: ValueKey('$keyPrefix:${frame.name}'),
        borderRadius: radius,
        onTap: () {
          CampusAudio.playSoftTap();
          onSelected(frame);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? seafoam : gameInk,
            ),
          ),
        ),
      ),
    );
  }
}
