import 'package:bravynix_school_erp/core/theme/app_motion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpringCurve', () {
    const spring = SpringCurve();

    test('starts at 0 and ends on exactly 1', () {
      expect(spring.transform(0), 0);
      expect(spring.transform(1), 1);
    });

    test('runs about 6% past its end on the way, as the motion board asks, and comes back', () {
      final samples = [for (var i = 0; i <= 400; i++) spring.transform(i / 400)];
      final highest = samples.reduce((a, b) => a > b ? a : b);
      expect(highest, inInclusiveRange(1.04, 1.08));
      expect(samples.last, 1);
      // All but there at 300 ms, and within 1% from then on.
      expect((samples[300] - 1).abs(), lessThan(0.03));
      expect(samples.skip(300).every((value) => (value - 1).abs() < 0.03), isTrue);
      expect(samples.skip(360).every((value) => (value - 1).abs() < 0.01), isTrue);
    });

    test('a stiffer spring is quicker off the mark', () {
      expect(const SpringCurve(stiffness: 900).transform(0.1), greaterThan(spring.transform(0.1)));
    });

    test('a spring that is damped so much it cannot run past its end is refused', () {
      expect(() => SpringCurve(damping: 100), throwsAssertionError);
    });
  });
}
