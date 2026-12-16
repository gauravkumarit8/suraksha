import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/ports.dart';
import 'package:suraksha/core/repositories.dart';
import 'package:suraksha/core/sos_engine.dart';
import 'package:suraksha/core/stores.dart';

class _FakeLocation implements LocationSource {
  _FakeLocation(this.result);
  LocationResult result;
  int calls = 0;
  @override
  Future<LocationResult> acquire() async {
    calls++;
    return result;
  }
}

class _FakeBattery implements BatterySource {
  _FakeBattery(this.reading);
  BatteryReading? reading;
  @override
  Future<BatteryReading?> read() async => reading;
}

class _FakeLauncher implements MessageLauncher {
  _FakeLauncher({this.opens = true});
  bool opens;
  final List<String> bodies = [];
  @override
  Future<bool> openSms(List<String> phones, String body) async {
    bodies.add(body);
    return opens;
  }

  @override
  Future<bool> dial(String number) async => true;
}

class _FakeSiren implements Siren {
  int starts = 0;
  int stops = 0;
  bool throwOnStart = false;
  bool startsOk = true;
  @override
  Future<bool> start() async {
    starts++;
    if (throwOnStart) throw StateError('no alarm');
    return startsOk;
  }

  @override
  Future<void> stop() async {
    stops++;
  }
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
  _FakeSiren siren,
  _FakeLocation location,
  _FakeBattery battery,
  SosRepository repo,
})
_build({bool opens = true, bool sirenThrows = false, bool sirenWorks = true}) {
  final repo = SosRepository(MemoryKeyValueStore());
  final launcher = _FakeLauncher(opens: opens);
  final siren = _FakeSiren()
    ..throwOnStart = sirenThrows
    ..startsOk = sirenWorks;
  final location = _FakeLocation(
    LocationResult(
      LocationKind.live,
      LocationSnapshot(
        latitude: 22.5,
        longitude: 88.3,
        accuracyMeters: 12,
        capturedAt: _fix,
        isLastKnown: false,
      ),
    ),
  );
  final battery = _FakeBattery(BatteryReading(40, _fix));
  final engine = SosEngine(
    repository: repo,
    location: location,
    battery: battery,
    launcher: launcher,
    siren: siren,
    onChange: () {},
    now: () => DateTime(2026, 12, 16, 14, 6),
  );
  return (
    engine: engine,
    launcher: launcher,
    siren: siren,
    location: location,
    battery: battery,
    repo: repo,
  );
}

void main() {
  test('siren starts with the alert and stops on markSafe', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      sirenEnabled: true,
    );
    expect(t.siren.starts, equals(1));
    expect(t.engine.state.sirenOn, isTrue);

    final ok = await t.engine.markSafe();
    expect(ok, isTrue);
    expect(t.siren.stops, equals(1));
    expect(t.engine.state.sirenOn, isFalse);
  });

  test('siren setting off means no start', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      sirenEnabled: false,
    );
    expect(t.siren.starts, equals(0));
    expect(t.engine.state.sirenOn, isFalse);
  });

  test('siren failure does not stop the alert', () async {
    final t = _build(sirenThrows: true);
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      sirenEnabled: true,
    );
    expect(t.launcher.bodies.length, equals(1));
    expect(t.engine.state.event!.status, equals(SosStatus.composerOpened));
    expect(t.engine.state.sirenOn, isFalse);
  });

  test('siren that reports it could not start is not shown as playing', () async {
    final t = _build(sirenWorks: false);
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      sirenEnabled: true,
    );
    expect(t.siren.starts, equals(1));
    expect(t.engine.state.sirenOn, isFalse);
    expect(t.launcher.bodies.length, equals(1));
  });

  test('dismiss stops the siren', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
    );
    t.engine.dismiss();
    await Future<void>.delayed(Duration.zero);
    expect(t.siren.stops, greaterThanOrEqualTo(1));
  });

  test('repeat message opens again after the interval with a reminder', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      userName: 'Riya',
      cancelWindow: Duration.zero,
      repeatEvery: const Duration(milliseconds: 40),
    );
    expect(t.engine.state.nextRepeatAt, isNotNull);
    expect(t.launcher.bodies.length, equals(1));

    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(t.launcher.bodies.length, greaterThanOrEqualTo(2));
    expect(t.launcher.bodies[1], contains('SOS REMINDER 1'));
    expect(t.engine.state.event!.repeatCount, greaterThanOrEqualTo(1));
    expect(t.location.calls, greaterThanOrEqualTo(2));

    // Marking safe stops further repeats.
    await t.engine.markSafe();
    final countAtSafe = t.launcher.bodies.length;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(t.launcher.bodies.length, equals(countAtSafe));
    expect(t.engine.state.nextRepeatAt, isNull);
    t.engine.dispose();
  });

  test('repeats are rate limited by maxRepeats', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      repeatEvery: const Duration(milliseconds: 25),
      maxRepeats: 2,
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    // 1 initial message + 2 repeats.
    expect(t.launcher.bodies.length, equals(3));
    expect(t.engine.state.event!.repeatCount, equals(2));
    expect(t.engine.state.nextRepeatAt, isNull);
    t.engine.dispose();
  });

  test('no repeat when there are no contacts', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: const [],
      cancelWindow: Duration.zero,
      repeatEvery: const Duration(milliseconds: 30),
    );
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(t.launcher.bodies, isEmpty);
    expect(t.engine.state.nextRepeatAt, isNull);
  });

  test('repeat failure is recorded and stops repeating', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      repeatEvery: const Duration(milliseconds: 30),
    );
    t.launcher.opens = false;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(t.engine.state.event!.status, equals(SosStatus.composerFailed));
    expect(t.engine.state.event!.repeatCount, equals(0));
    expect(t.engine.state.nextRepeatAt, isNull);
  });

  test('a repeat with no fresh location keeps the original location', () async {
    final t = _build();
    await t.engine.trigger(
      trigger: SosTrigger.longPress,
      contacts: [_contact],
      cancelWindow: Duration.zero,
      repeatEvery: const Duration(milliseconds: 30),
    );
    expect(t.engine.state.event!.locationKind, equals(LocationKind.live));
    t.location.result = const LocationResult(LocationKind.unavailable);
    t.battery.reading = null;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(t.launcher.bodies.length, greaterThanOrEqualTo(2));
    final e = t.engine.state.event!;
    expect(e.locationKind, equals(LocationKind.live));
    expect(e.location, isNotNull);
    expect(e.batteryPercent, equals(40));
    t.engine.dispose();
  });

  test('shake trigger and repeat count round-trip through storage', () async {
    final repo = SosRepository(MemoryKeyValueStore());
    await repo.upsert(
      SosEvent(
        id: 's1',
        trigger: SosTrigger.shake,
        startedAt: _fix,
        status: SosStatus.composerOpened,
        contactCount: 1,
        repeatCount: 2,
      ),
    );
    final loaded = await repo.loadAll();
    expect(loaded.single.trigger, equals(SosTrigger.shake));
    expect(loaded.single.repeatCount, equals(2));
  });
}
