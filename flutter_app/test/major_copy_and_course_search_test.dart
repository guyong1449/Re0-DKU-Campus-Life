import 'package:dku_amcs_os_simulator/domain/engine/major_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('course search matches code and both localized titles', () {
    expect(courseMatchesQuery('CS101', 'COMPSCI 101'), isTrue);
    expect(courseMatchesQuery('CS101', '计算机科学导论'), isTrue);
    expect(courseMatchesQuery('CS101', 'Introduction to Computer Science'),
        isTrue);
    expect(courseMatchesQuery('CS101', 'visual china'), isFalse);
    expect(courseIdsForDivision('arts_humanities'), contains('GCHINA108'));
  });

  test('physical education is zero credit and does not consume the cap', () {
    expect(courseCredits('PE101'), 0);
    expect(selectedCourseCredits(const ['MATH105', 'CS101', 'PE101']), 8);
    expect(selectedCourseCredits(const ['PE101']), 0);
  });
}
