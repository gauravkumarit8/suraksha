import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/safe_walk_engine.dart';

const _contact = EmergencyContact(
  id: '1',
  name: 'Maa',
  phone: '+919876543210',
  priority: 0,
);

void main() {
  test('times out only after the end time and notifies once', () {
    var now = DateTime(2026, 12, 16, 20, 0);
    var timeouts = 0;
    final engine = SafeWalkEngine(
      onChange: () {},
      onTimeout: (_) => timeouts++,
      now: () => now,
      tickEvery: const Duration(hours: 1),
    );
    engine.start(
      duration: const Duration(minutes: 15),
      contact: _contact,
      destination: '  Park Street ',
    );
    expect(engine.state.destination, equals('Park Street'));
    expect(engine.remaining.inMinutes, equals(15));

    now = now.add(const Duration(minutes: 14));
    engine.tick();
    expect(engine.state.phase, equals(SafeWalkPhase.active));
    expect(timeouts, equals(0));

    now = now.add(const Duration(minutes: 2));
    engine.tick();
    expect(engine.state.phase, equals(SafeWalkPhase.timedOut));
    expect(timeouts, equals(1));

    engine.tick();
    expect(timeouts, equals(1));
    engine.dispose();
  });

  test('extend pushes the end time out', () {
    var now = DateTime(2026, 12, 16, 20, 0);
    final engine = SafeWalkEngine(
      onChange: () {},
      onTimeout: (_) {},
      now: () => now,
      tickEvery: const Duration(hours: 1),
    );
    engine.start(duration: const Duration(minutes: 15), contact: _contact);
    engine.extend(const Duration(minutes: 15));
    expect(engine.remaining.inMinutes, equals(30));
    engine.dispose();
  });

  test('finishing safely prevents any timeout alert', () {
    var now = DateTime(2026, 12, 16, 20, 0);
    var timeouts = 0;
    final engine = SafeWalkEngine(
      onChange: () {},
      onTimeout: (_) => timeouts++,
      now: () => now,
      tickEvery: const Duration(hours: 1),
    );
    engine.start(duration: const Duration(minutes: 15), contact: _contact);
    engine.finishSafely();
    now = now.add(const Duration(hours: 1));
    engine.tick();
    expect(engine.state.phase, equals(SafeWalkPhase.idle));
    expect(timeouts, equals(0));
    engine.dispose();
  });

  test('cannot start a second walk while one is active', () {
    final now = DateTime(2026, 12, 16, 20, 0);
    final engine = SafeWalkEngine(
      onChange: () {},
      onTimeout: (_) {},
      now: () => now,
      tickEvery: const Duration(hours: 1),
    );
    engine.start(duration: const Duration(minutes: 15), contact: _contact);
    engine.start(duration: const Duration(minutes: 60), contact: _contact);
    expect(engine.remaining.inMinutes, equals(15));
    engine.dispose();
  });
}
