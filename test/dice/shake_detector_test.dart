import 'package:flutter_dice/dice/shake_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late ShakeDetector detector;

  setUp(() {
    now = DateTime(2026, 1, 1);
    detector = ShakeDetector(clock: () => now);
  });

  test('ignores a phone lying still (about 1 g)', () {
    expect(detector.onReading(0, 0, 9.81), isFalse);
  });

  test('ignores gentle movement', () {
    expect(detector.onReading(5, 5, 12), isFalse);
  });

  test('detects a hard shake', () {
    expect(detector.onReading(20, 15, 15), isTrue);
  });

  test('one physical shake triggers only once during the cooldown', () {
    expect(detector.onReading(30, 0, 0), isTrue);
    now = now.add(const Duration(milliseconds: 200));
    expect(detector.onReading(30, 0, 0), isFalse);
    now = now.add(const Duration(milliseconds: 500));
    expect(detector.onReading(30, 0, 0), isFalse);
  });

  test('can trigger again after the cooldown', () {
    expect(detector.onReading(30, 0, 0), isTrue);
    now = now.add(const Duration(milliseconds: 801));
    expect(detector.onReading(30, 0, 0), isTrue);
  });

  test('threshold is configurable', () {
    final sensitive = ShakeDetector(thresholdG: 1.2, clock: () => now);
    expect(sensitive.onReading(0, 0, 14), isTrue);
  });
}
