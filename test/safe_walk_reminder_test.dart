import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/oem.dart';
import 'package:suraksha/core/ports.dart';
import 'package:suraksha/core/safe_walk_engine.dart';
import 'package:suraksha/core/safe_walk_store.dart';
import 'package:suraksha/core/stores.dart';

class _FakeReminder implements WalkReminder {
  final List<String> calls = [];
  @override
  Future<bool> isAllowed() async => true;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedule(DateTime at) async =>
      calls.add('schedule:${at.minute}');
  @override
  Future<void> cancel() async => calls.add('cancel');
}

const _contact = EmergencyContact(
  id: '1',
  name: 'Maa',
  phone: '+919876543210',
  priority: 0,
);

void main() {
  final t0 = DateTime(2026, 12, 16, 20, 0);

  SafeWalkEngine build(
    _FakeReminder r,
    DateTime Function() now, {
    SafeWalkRepository? repo,
    void Function(SafeWalkState)? onTimeout,
  }) => SafeWalkEngine(
    onChange: () {},
    onTimeout: onTimeout ?? (_) {},
    reminder: r,
    repository: repo,
    now: now,
    tickEvery: const Duration(hours: 1),
  );

  test('start schedules the reminder for the end time', () async {
    final r = _FakeReminder();
    final e = build(r, () => t0);
    e.start(duration: const Duration(minutes: 15), contact: _contact);
    await e.flush();
    expect(r.calls, equals(['schedule:15']));
    e.dispose();
  });

  test('extend moves the reminder, finishing cancels it', () async {
    final r = _FakeReminder();
    final e = build(r, () => t0);
    e.start(duration: const Duration(minutes: 15), contact: _contact);
    e.extend(const Duration(minutes: 15));
    e.finishSafely();
    await e.flush();
    expect(r.calls, equals(['schedule:15', 'schedule:30', 'cancel']));
    e.dispose();
  });

  test('timeout inside the app cancels the pending reminder', () async {
    final r = _FakeReminder();
    var now = t0;
    var alerts = 0;
    final e = build(r, () => now, onTimeout: (_) => alerts++);
    e.start(duration: const Duration(minutes: 15), contact: _contact);
    now = now.add(const Duration(minutes: 16));
    e.tick();
    await e.flush();
    expect(alerts, equals(1));
    expect(r.calls.last, equals('cancel'));
    e.dispose();
  });

  test('restoring a running walk re-schedules the reminder', () async {
    final store = MemoryKeyValueStore();
    final repo = SafeWalkRepository(store);
    final first = build(_FakeReminder(), () => t0, repo: repo);
    first.start(duration: const Duration(minutes: 15), contact: _contact);
    await first.flush();
    first.dispose();

    final r = _FakeReminder();
    final second = build(
      r,
      () => t0.add(const Duration(minutes: 5)),
      repo: SafeWalkRepository(store),
    );
    await second.onAppResumed();
    await second.flush();
    expect(r.calls, equals(['schedule:15']));
    second.dispose();
  });

  test('phone makers are grouped for battery guidance', () {
    expect(oemGroupFor('Xiaomi'), equals(OemGroup.xiaomi));
    expect(oemGroupFor('POCO'), equals(OemGroup.xiaomi));
    expect(oemGroupFor('samsung'), equals(OemGroup.samsung));
    expect(oemGroupFor('vivo'), equals(OemGroup.vivoOppo));
    expect(oemGroupFor('realme'), equals(OemGroup.vivoOppo));
    expect(oemGroupFor('Google'), equals(OemGroup.generic));
    expect(oemGroupFor(''), equals(OemGroup.generic));
  });
}
