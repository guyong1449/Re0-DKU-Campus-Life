import 'package:dku_amcs_os_simulator/ui/widgets/campus_sprite_expression.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scene beat changes the default face without widening the eyes', () {
    const calm = CampusSpriteExpression.calm;
    for (var variant = 0; variant < 3; variant++) {
      expect(campusSceneExpressionBeat(calm, seconds: 0, variant: variant), calm);
      final face = campusSceneExpressionBeat(calm, seconds: .72, variant: variant);
      expect(face, anyOf(CampusSpriteExpression.smirk, CampusSpriteExpression.bright));
      expect(CampusSpriteEyeMotion().sample(.72, face, allowWide: true), isNull);
      expect(campusSceneExpressionBeat(calm, seconds: 1.4, variant: variant), calm);
    }
    expect(campusSceneExpressionBeat(calm, seconds: .3, variant: 0, cutProgress: .4),
        CampusSpriteExpression.smirk);
  });

  test('ordinary surprise leaves the eye size alone', () {
    final eyes = CampusSpriteEyeMotion();
    expect(eyes.sample(0, CampusSpriteExpression.surprise), isNull);
    expect(eyes.sample(.3, CampusSpriteExpression.squeeze), isNull);
    expect(eyes.isRecovering, isFalse);
  });

  for (final next in CampusSpriteExpression.values
      .where((face) => face != CampusSpriteExpression.surprise)) {
    test('wide eyes pass through normal before ${next.name}', () {
      final eyes = CampusSpriteEyeMotion();
      expect(eyes.sample(0, CampusSpriteExpression.surprise, allowWide: true)?.width, 3.56);
      expect(eyes.sample(.10, next)?.width, 3.56);
      final halfway = eyes.sample(.15, next)!;
      expect(halfway.width, inInclusiveRange(2.77, 3.55));
      final normal = eyes.sample(.28, next)!;
      expect((normal.width, normal.height, normal.y), (2.76, 2.76, -33));
      final small = eyes.sample(.415, next)!;
      expect(small.height, lessThan(normal.height));
      expect(eyes.sample(.7, next), isNull);
    });
  }

  test('each actor has an independent track and a reset clock clears it', () {
    final player = CampusSpriteEyeMotion();
    final companion = CampusSpriteEyeMotion();
    player.sample(1, CampusSpriteExpression.surprise, allowWide: true);
    expect(companion.sample(1.1, CampusSpriteExpression.tired), isNull);
    expect(player.sample(1.1, CampusSpriteExpression.tired), isNotNull);
    expect(player.sample(0, CampusSpriteExpression.tired), isNull);
  });
}
