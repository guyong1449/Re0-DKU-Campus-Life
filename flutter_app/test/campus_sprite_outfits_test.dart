import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_actor_profile.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_color_wheel_picker.dart';

void main() {
  testWidgets('Saved outfits draw distinct player and contact previews',
      (tester) async {
    final npc = campusPersonStyle(null, 'peer:maya');
    final players = <String>{};
    final contacts = <String>{};
    Future<String> render(Widget sprite) async {
      final key = GlobalKey();
      await tester
          .pumpWidget(Center(child: RepaintBoundary(key: key, child: sprite)));
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes =
            await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return base64Encode(bytes!.buffer.asUint8List());
      }))!;
    }

    const styles = {
      'rugby',
      'varsity',
      'track',
      'argyle',
      'overalls',
      'daisyDress',
      'trench',
      'labCoat'
    };
    expect(campusSpriteClothesOptions.map((entry) => entry.$1),
        containsAll(styles));
    // An unknown name draws the default outfit and catches silent fallbacks.
    for (final id in ['unknown', ...styles]) {
      final data = {
        'clothes': id,
        'shirtColorHex': 0xff465986,
        'collarColorHex': 0xffdd8833
      };
      final player = CampusSpriteCustomization.tryFromJson(data)!;
      final contact = CampusContactSpriteOverride.fromJson(data)!;
      final savedPlayer =
          CampusSpriteCustomization.tryFromJson(player.toJson());
      final savedContact =
          CampusContactSpriteOverride.fromJson(contact.toJson());
      expect(savedPlayer!.toJson(), containsPair('clothes', id));
      expect(savedContact!.toJson(), containsPair('clothes', id));
      expect(savedPlayer, player);
      expect(savedContact, contact);
      expect(
          players.add(await render(CampusPlayerSpritePreview(
              appearance: const CampusAppearance(),
              spriteOverride: savedPlayer))),
          isTrue,
          reason: id);
      expect(
          contacts.add(await render(CampusContactAvatar(CampusBond.friendship,
              npc: npc.withSpriteOverride(savedContact)))),
          isTrue,
          reason: id);
    }
  });
}
