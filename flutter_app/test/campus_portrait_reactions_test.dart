import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_portrait_reactions.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every welcome smile has both asset sizes and the default is m16-f', () {
    const look = CampusPortraitLook.m16;
    expect(look.welcomeSmileFrame, CampusPortraitFrame.f);
    expect(campusReactionFrame(look, CampusExpression.smile),
        CampusPortraitFrame.f);
    expect(campusReactionFrame(look, CampusExpression.laugh),
        CampusPortraitFrame.g);
    expect(
        look.welcomeSmileFrame, isNot(look.frameFor(CampusExpression.neutral)));
    for (final look in CampusPortraitLook.values) {
      expect(File(look.asset(look.welcomeSmileFrame)).existsSync(), isTrue);
      expect(
          File(look.resultAsset(look.welcomeSmileFrame)).existsSync(), isTrue);
    }
  });

  test('all authored expression aliases are reachable in their story context',
      () {
    final reached = <CampusExpression>{};
    for (final scene in [
      'lab',
      'date',
      'campus',
      'competition-game',
      'rival',
      'crisis'
    ]) {
      for (final beat in CampusFaceBeat.values) {
        for (var seed = 0; seed < 30; seed++) {
          reached.add(campusReactionFace(scene, '', beat, seed));
        }
      }
    }
    expect(reached, CampusExpression.values.toSet());
    for (final look in CampusPortraitLook.values) {
      for (final expression in reached) {
        final frame = campusReactionFrame(look, expression);
        expect(File(look.asset(frame)).existsSync(), isTrue,
            reason: '${look.name}/${expression.name}');
        expect(File(look.resultAsset(frame)).existsSync(), isTrue,
            reason: '${look.name}/${expression.name} result crop');
      }
    }
  });
}
