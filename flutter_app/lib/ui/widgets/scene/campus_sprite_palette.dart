import 'dart:ui' show Color;

import '../../../domain/models/campus_actor_profile.dart';
import '../../../domain/models/campus_appearance.dart';

// Hair, skin, shirt and collar colors matched to each portrait.
extension CampusSpritePalette on CampusPortraitLook {
  ({Color hair, Color skin, Color shirt, Color collar, Color iris})
      get spritePalette {
    final (:hair, :skin, :shirt, :collar, :iris) =
        campusPortraitPaletteHex(this);
    return (
      hair: Color(hair),
      skin: Color(skin),
      shirt: Color(shirt),
      collar: Color(collar),
      iris: Color(iris),
    );
  }
}
