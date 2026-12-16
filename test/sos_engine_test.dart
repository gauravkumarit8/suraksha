import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/ports.dart';
import 'package:suraksha/core/repositories.dart';
import 'package:suraksha/core/sos_engine.dart';
import 'package:suraksha/core/stores.dart';

class _LoggingStore extends MemoryKeyValueStore {
  _LoggingStore(this.log);
  final List<String> log;
  @override
  Future<void> write(String key, String value) {
    log.add('write:$key');
    return super.write(key, value);
  }
}

class _FakeLocation implements LocationSource {
  _FakeLocation(this.log, {this.result, this.throws = false});
  final List<String> log;
  final LocationResult? result;
  final bool throws;
  @override
  Future<LocationResult> acquire() async {
    log.add('location');
    if (throws) throw StateError('gps exploded');
    return result ?? const LocationResult(LocationKind.unavailable);
  }
}

class _FakeBattery implements BatterySource {
  _FakeBattery(this.reading);
  final BatteryReading? reading;
  @override
  Future<BatteryReading?> read() async => reading;
}

class _FakeLauncher implements MessageLauncher {
  _FakeLauncher({this.opens = true});
  final bool opens;
  final List<List<String>> phones = [];
  final List<String> bodies = [];
  @override
  Future<bool> openSms(List<String> p, String body) async {
    phones.add(p);
    bodies.add(body);
    return opens;
  }

  @override
  Future<bool> dial(String number) async => true;
}

const _contact = EmergencyContact(
  id: '1',
  name: 'Maa',
  phone: '+919876543210',
  priority: 0,
);

final _fix = DateTime(2026, 12, 16, 14, 5);

({
  SosEngine engine,
  _FakeLauncher launcher,
  SosRepository repo,
  List<String> log,
})
_build({
  LocationResult? location,
  bool locationThrows = false,
  bool opens = true,
}) {
  final log = <String>[];
  final repo = SosRepository(_LoggingStore(log));
  final launcher = _FakeLauncher(opens: opens);
  final engine = SosEngine(
    repository: repo,
    location: _FakeLocation(log, result: location, throws: locationThrows),
    battery: _FakeBattery(BatteryReading(37, _fix)),
    launcher: launcher,
    onChange: () {},
    now: () => DateTime(2026, 12, 16, 14, 6),
  );
  return (engine: engine, launcher: launcher, repo: repo, log: log);
}

void main() {
  test('persists the SOS before touching location', () async {
    final t = _build(
      location: LocationResult(
        LocationKind.live,
        LocationSnapshot(
          latitude: 22.5,
          longitude: 88.3,
          accuracyMeters: 10,
          capturedAt: _fix,
          isLastKnown: false,
        ),
      ),
    );
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      userName: 'Riya',
      cancelWindow: Duration.zero,
    );
    expect(
      t.log.indexOf('write:sos_events_v1') < t.log.indexOf('location'),
      isTrue,
    );
  });

  test('happy path opens the composer once and never claims "sent"', () async {
    final t = _build(
      location: LocationResult(
        LocationKind.lastKnown,
        LocationSnapshot(
          latitude: 22.5,
          longitude: 88.3,
          capturedAt: _fix,
          isLastKnown: true,
        ),
      ),
    );
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      userName: 'Riya',
      cancelWindow: Duration.zero,
    );
    final s = t.engine.state;
    expect(s.phase, equals(SosPhase.finished));
    expect(s.event!.status, equals(SosStatus.composerOpened));
    expect(s.event!.locationKind, equals(LocationKind.lastKnown));
    expect(s.event!.batteryPercent, equals(37));
    expect(t.launcher.phones.length, equals(1));
    expect(t.launcher.phones.first, equals(['+919876543210']));
    expect(t.launcher.bodies.first, contains('LAST KNOWN'));
    expect(s.stepStatus(SosStepId.composer), equals(StepStatus.done));
    final saved = await t.repo.loadAll();
    expect(saved.length, equals(1));
    expect(saved.first.status, equals(SosStatus.composerOpened));
  });

  test('no contacts: nothing launched, state says so', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: const [],
      cancelWindow: Duration.zero,
    );
    expect(t.engine.state.event!.status, equals(SosStatus.noContacts));
    expect(t.launcher.phones.isEmpty, isTrue);
    expect(
      t.engine.state.stepStatus(SosStepId.message),
      equals(StepStatus.failed),
    );
    expect(
      t.engine.state.stepStatus(SosStepId.composer),
      equals(StepStatus.skipped),
    );
  });

  test('location failure does not stop the alert', () async {
    final t = _build(locationThrows: true);
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
    );
    expect(
      t.engine.state.event!.locationKind,
      equals(LocationKind.unavailable),
    );
    expect(t.launcher.bodies.first, contains('Location: not available.'));
    expect(
      t.engine.state.stepStatus(SosStepId.location),
      equals(StepStatus.failed),
    );
  });

  test('permission denied still sends a message without location', () async {
    final t = _build(
      location: const LocationResult(LocationKind.permissionDenied),
    );
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
    );
    expect(
      t.engine.state.event!.locationKind,
      equals(LocationKind.permissionDenied),
    );
    expect(t.launcher.bodies.length, equals(1));
  });

  test('composer failure is reported honestly', () async {
    final t = _build(opens: false);
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
    );
    expect(t.engine.state.event!.status, equals(SosStatus.composerFailed));
    expect(t.engine.state.event!.composerOpened, isFalse);
    expect(
      t.engine.state.stepStatus(SosStepId.composer),
      equals(StepStatus.failed),
    );
  });

  test('cancel inside the window sends nothing', () async {
    final t = _build();
    await t.engine.trigger(trigger: SosTrigger.longPress, contacts: [_contact]);
    expect(t.engine.state.phase, equals(SosPhase.countdown));
    await t.engine.cancel();
    expect(t.engine.state.phase, equals(SosPhase.cancelled));
    expect(t.launcher.phones.isEmpty, isTrue);
    final saved = await t.repo.loadAll();
    expect(saved.first.status, equals(SosStatus.cancelled));
    t.engine.dispose();
  });

  test('a second trigger while active is ignored', () async {
    final t = _build();
    await t.engine.trigger(trigger: SosTrigger.longPress, contacts: [_contact]);
    await t.engine.trigger(trigger: SosTrigger.longPress, contacts: [_contact]);
    final saved = await t.repo.loadAll();
    expect(saved.length, equals(1));
    await t.engine.cancel();
    t.engine.dispose();
  });

  test('markSafe prepares a separate follow-up message', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      userName: 'Riya',
      cancelWindow: Duration.zero,
    );
    final ok = await t.engine.markSafe();
    expect(ok, isTrue);
    expect(t.launcher.bodies.length, equals(2));
    expect(t.launcher.bodies.last, contains('Riya is safe now'));
    expect(t.engine.state.event!.status, equals(SosStatus.safe));
    expect(t.engine.state.event!.composerOpened, isTrue);
  });

  test('history is capped and newest first', () async {
    final repo = SosRepository(MemoryKeyValueStore(), maxEvents: 3);
    for (var i = 0; i < 5; i++) {
      await repo.upsert(
        SosEvent(
          id: 'e$i',
          trigger: SosTrigger.longPress,
          startedAt: DateTime(2026, 1, 1, 0, i),
          status: SosStatus.composerOpened,
          contactCount: 1,
        ),
      );
    }
    final all = await repo.loadAll();
    expect(all.length, equals(3));
    expect(all.first.id, equals('e4'));
  });

  test('corrupted storage never crashes loading', () async {
    final store = MemoryKeyValueStore();
    await store.write('sos_events_v1', '{not json');
    await store.write('contacts_v1', '[1,2,3]');
    expect((await SosRepository(store).loadAll()).isEmpty, isTrue);
    expect((await ContactRepository(store).load()).isEmpty, isTrue);
  });

  test('contacts round trip', () async {
    final repo = ContactRepository(MemoryKeyValueStore());
    await repo.save([_contact]);
    final loaded = await repo.load();
    expect(loaded.length, equals(1));
    expect(loaded.first.phone, equals('+919876543210'));
  });
}
