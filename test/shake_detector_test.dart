import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/shake_detector.dart';

void main() {
  final t0 = DateTime(2026, 12, 16, 18, 0);

  ShakeDetector detector(void Function() onTrigger, {double threshold = 14}) =>
      ShakeDetector(onTrigger: onTrigger, threshold: threshold);

  test('three strong shakes inside the window fire once', () {
    var fired = 0;
    final d = detector(() => fired++);
    d.addSample(x: 0, y: 0, z: 0, at: t0); // calm
    d.addSample(x: 20, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 100)));
    d.addSample(x: 0, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 400)));
    d.addSample(x: 0, y: 22, z: 0, at: t0.add(const Duration(milliseconds: 500)));
    d.addSample(x: 0, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 800)));
    d.addSample(x: 0, y: 0, z: -18, at: t0.add(const Duration(milliseconds: 900)));
    expect(fired, equals(1));
    expect(d.hasFired, isTrue);

    // More shaking after firing must not trigger again until reset().
    d.addSample(x: 25, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 1400)));
    d.addSample(x: 25, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 1800)));
    d.addSample(x: 25, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 2200)));
    expect(fired, equals(1));
  });

  test('normal movement never fires', () {
    var fired = 0;
    final d = detector(() => fired++);
    for (var i = 0; i < 40; i++) {
      // Gentle walking-like movement, well below the threshold.
      d.addSample(x: 2, y: 3, z: 4, at: t0.add(Duration(milliseconds: i * 100)));
    }
    expect(fired, equals(0));
  });

  test('three shakes spread wider than the window do not fire', () {
    var fired = 0;
    final d = detector(() => fired++);
    d.addSample(x: 20, y: 0, z: 0, at: t0);
    d.addSample(x: 20, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 900)));
    d.addSample(x: 20, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 3500)));
    expect(fired, equals(0));
  });

  test('samples inside the debounce gap count once', () {
    var fired = 0;
    final d = detector(() => fired++);
    // One physical shake produces several high samples within 300 ms.
    for (var i = 0; i < 6; i++) {
      d.addSample(
        x: 30,
        y: 0,
        z: 0,
        at: t0.add(Duration(milliseconds: i * 30)),
      );
    }
    // First real shake counted once inside the burst.
    expect(d.hasFired, isFalse);
    // Second real shake later -> still only 2 counted -> no trigger.
    d.addSample(x: 30, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 500)));
    expect(fired, equals(0));

    // Third real shake -> triggers.
    d.addSample(x: 30, y: 0, z: 0, at: t0.add(const Duration(milliseconds: 900)));
    expect(fired, equals(1));
  });

  test('paused detector ignores movement, resume keeps working', () {
    var fired = 0;
    final d = detector(() => fired++);
    d.pause();
    for (var i = 0; i < 3; i++) {
      d.addSample(
        x: 25,
        y: 0,
        z: 0,
        at: t0.add(Duration(milliseconds: i * 500)),
      );
    }
    expect(fired, equals(0));

    d.resume();
    d.addSample(x: 25, y: 0, z: 0, at: t0.add(const Duration(seconds: 4)));
    d.addSample(x: 25, y: 0, z: 0, at: t0.add(const Duration(seconds: 5)));
    d.addSample(x: 25, y: 0, z: 0, at: t0.add(const Duration(seconds: 6)));
    expect(fired, equals(1));
  });

  test('reset lets it fire again after a previous trigger', () {
    var fired = 0;
    final d = detector(() => fired++);
    for (var i = 0; i < 3; i++) {
      d.addSample(x: 25, y: 0, z: 0, at: t0.add(Duration(milliseconds: i * 500)));
    }
    expect(fired, equals(1));
    d.reset();
    expect(d.hasFired, isFalse);
    for (var i = 0; i < 3; i++) {
      d.addSample(x: 25, y: 0, z: 0, at: t0.add(Duration(seconds: 5 + i)));
    }
    expect(fired, equals(2));
  });
}
