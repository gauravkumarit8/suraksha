import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/ports.dart';
import 'package:suraksha/core/repositories.dart';
import 'package:suraksha/core/stores.dart';
import 'package:suraksha/state/settings_controller.dart';
import 'package:suraksha/state/shake_controller.dart';

class _FakeAccel implements AccelSource {
  final controller = StreamController<AccelSample>.broadcast();
  int listens = 0;

  @override
  Stream<AccelSample> samples() {
    listens++;
    return controller.stream;
  }
}

Future<SettingsController> _settings(bool shakeOn) async {
  final s = SettingsController(SettingsRepository(MemoryKeyValueStore()));
  await s.load();
  await s.setShakeEnabled(shakeOn);
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('does not listen while the setting is off', () async {
    final settings = await _settings(false);
    final accel = _FakeAccel();
    final c = ShakeController(
      source: accel,
      settings: settings,
      onTrigger: () {},
    );
    expect(c.isListening, isFalse);
    expect(accel.listens, equals(0));
    c.dispose();
  });

  test('listens when enabled and fires after three shakes', () async {
    final settings = await _settings(true);
    final accel = _FakeAccel();
    var fired = 0;
    final c = ShakeController(
      source: accel,
      settings: settings,
      onTrigger: () => fired++,
    );
    expect(c.isListening, isTrue);

    final t0 = DateTime.now();
    for (var i = 0; i < 3; i++) {
      accel.controller.add(
        AccelSample(20, 0, 0, t0.add(Duration(milliseconds: i * 500))),
      );
    }
    await Future<void>.delayed(Duration.zero);
    expect(fired, equals(1));

    // The controller resets the detector after firing, so a fresh burst of
    // three shakes can trigger again once the app is back at home.
    for (var i = 0; i < 3; i++) {
      accel.controller.add(
        AccelSample(20, 0, 0, t0.add(Duration(seconds: 3 + i))),
      );
    }
    await Future<void>.delayed(Duration.zero);
    expect(fired, equals(2));
    c.dispose();
  });

  test('background stops listening and foreground resumes', () async {
    final settings = await _settings(true);
    final accel = _FakeAccel();
    final c = ShakeController(
      source: accel,
      settings: settings,
      onTrigger: () {},
    );
    c.setForeground(false);
    expect(c.isListening, isFalse);
    c.setForeground(true);
    expect(c.isListening, isTrue);
    c.dispose();
  });

  test('turning the setting off stops the sensor stream', () async {
    final settings = await _settings(true);
    final accel = _FakeAccel();
    final c = ShakeController(
      source: accel,
      settings: settings,
      onTrigger: () {},
    );
    expect(c.isListening, isTrue);
    await settings.setShakeEnabled(false);
    expect(c.isListening, isFalse);
    c.dispose();
  });

  test('sensor error marks the feature unavailable and stops listening', () async {
    final settings = await _settings(true);
    final accel = _FakeAccel();
    final c = ShakeController(
      source: accel,
      settings: settings,
      onTrigger: () {},
    );
    expect(c.sensorUnavailable, isFalse);
    accel.controller.addError(StateError('no accelerometer'));
    await Future<void>.delayed(Duration.zero);
    expect(c.sensorUnavailable, isTrue);
    expect(c.isListening, isFalse);
    c.dispose();
  });
}
