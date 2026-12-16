import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/safe_walk_engine.dart';
import 'package:suraksha/core/safe_walk_store.dart';
import 'package:suraksha/core/stores.dart';

const _contact = EmergencyContact(
  id: '1',
  name: 'Maa',
  phone: '+919876543210',
  priority: 0,
);

SafeWalkEngine _engine(
  SafeWalkRepository repo,
  DateTime Function() now,
  void Function(SafeWalkState) onTimeout,
) => SafeWalkEngine(
  onChange: () {},
  onTimeout: onTimeout,
  repository: repo,
  now: now,
  tickEvery: const Duration(hours: 1),
);

void main() {
  final t0 = DateTime(2026, 12, 16, 20, 0);

  test('start saves the walk and finishing safely removes it', () async {
    final repo = SafeWalkRepository(MemoryKeyValueStore());
    final e = _engine(repo, () => t0, (_) {});
    e.start(
      duration: const Duration(minutes: 15),
      contact: _contact,
      destination: 'Park Street',
    );
    await e.flush();
    final snap = await repo.load();
    expect(snap == null, isFalse);
    expect(snap!.destination, equals('Park Street'));
    expect(snap.contact.phone, equals('+919876543210'));
    expect(snap.endsAt, equals(t0.add(const Duration(minutes: 15))));

    e.finishSafely();
    await e.flush();
    expect(await repo.load(), isNull);
    e.dispose();
  });

  test('extend updates the saved end time', () async {
    final repo = SafeWalkRepository(MemoryKeyValueStore());
    final e = _engine(repo, () => t0, (_) {});
    e.start(duration: const Duration(minutes: 15), contact: _contact);
    e.extend(const Duration(minutes: 15));
    await e.flush();
    expect(
      (await repo.load())!.endsAt,
      equals(t0.add(const Duration(minutes: 30))),
    );
    e.dispose();
  });

  test('a walk still running is resumed after the app restarts', () async {
    final store = MemoryKeyValueStore();
    final first = _engine(SafeWalkRepository(store), () => t0, (_) {});
    first.start(duration: const Duration(minutes: 15), contact: _contact);
    await first.flush();
    first.dispose(); // the app is killed

    var timeouts = 0;
    final second = _engine(
      SafeWalkRepository(store),
      () => t0.add(const Duration(minutes: 5)),
      (_) => timeouts++,
    );
    await second.onAppResumed();
    expect(second.state.phase, equals(SafeWalkPhase.active));
    expect(second.remaining.inMinutes, equals(10));
    expect(timeouts, equals(0));
    second.dispose();
  });

  test('a walk that ended while the app was closed alerts once', () async {
    final store = MemoryKeyValueStore();
    final first = _engine(SafeWalkRepository(store), () => t0, (_) {});
    first.start(duration: const Duration(minutes: 15), contact: _contact);
    await first.flush();
    first.dispose();

    final alerted = <String>[];
    final later = t0.add(const Duration(minutes: 40));
    final second = _engine(
      SafeWalkRepository(store),
      () => later,
      (s) => alerted.add(s.contact!.name),
    );
    await second.onAppResumed();
    await second.flush();
    expect(alerted, equals(['Maa']));
    expect(second.state.phase, equals(SafeWalkPhase.timedOut));

    // Opening the app again must not raise the same alert a second time.
    final third = _engine(
      SafeWalkRepository(store),
      () => later,
      (s) => alerted.add('again'),
    );
    await third.onAppResumed();
    expect(alerted.length, equals(1));
    expect(third.state.phase, equals(SafeWalkPhase.idle));
  });

  test('returning to the app after the end time triggers the alert', () async {
    var now = t0;
    var timeouts = 0;
    final e = _engine(
      SafeWalkRepository(MemoryKeyValueStore()),
      () => now,
      (_) => timeouts++,
    );
    e.start(duration: const Duration(minutes: 15), contact: _contact);
    now = now.add(const Duration(minutes: 20)); // timers were frozen
    await e.onAppResumed();
    expect(timeouts, equals(1));
    expect(e.state.phase, equals(SafeWalkPhase.timedOut));
    e.dispose();
  });

  test('unreadable saved data is ignored, not fatal', () async {
    final store = MemoryKeyValueStore();
    await store.write(SafeWalkRepository.storageKey, '{broken');
    final e = _engine(SafeWalkRepository(store), () => t0, (_) {});
    await e.onAppResumed();
    expect(e.state.phase, equals(SafeWalkPhase.idle));
    e.dispose();
  });
}
