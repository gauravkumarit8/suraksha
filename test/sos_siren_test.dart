import 'package:flutter_test/flutter_test.dart';
import 'package:suraksha/core/models.dart';
import 'package:suraksha/core/ports.dart';
import 'package:suraksha/core/repositories.dart';
import 'package:suraksha/core/sos_engine.dart';
import 'package:suraksha/core/stores.dart';

class _Loc implements LocationSource {
  @override
  Future<LocationResult> acquire() async =>
      const LocationResult(LocationKind.unavailable);
}

class _Bat implements BatterySource {
  @override
  Future<BatteryReading?> read() async => null;
}

class _Msg implements MessageLauncher {
  @override
  Future<bool> openSms(List<String> p, String b) async => true;
  @override
  Future<bool> dial(String n) async => true;
}

class _Siren implements SirenPlayer {
  _Siren({this.failStart = false});
  final bool failStart;
  final List<String> calls = [];
  @override
  Future<void> start() async {
    calls.add('start');
    if (failStart) throw StateError('no audio');
  }

  @override
  Future<void> stop() async => calls.add('stop');
}

const _c = EmergencyContact(
  id: '1',
  name: 'Maa',
  phone: '+919876543210',
  priority: 0,
);

SosEngine _engine(_Siren siren, {required bool enabled}) => SosEngine(
  repository: SosRepository(MemoryKeyValueStore()),
  location: _Loc(),
  battery: _Bat(),
  launcher: _Msg(),
  siren: siren,
  sirenEnabled: () => enabled,
  onChange: () {},
);

Future<void> _run(SosEngine e) => e.trigger(
  trigger: SosTrigger.longPress,
  contacts: [_c],
  cancelWindow: Duration.zero,
);

void main() {
  test('siren starts with the SOS when it is turned on in Settings', () async {
    final s = _Siren();
    final e = _engine(s, enabled: true);
    await _run(e);
    expect(s.calls, equals(['start']));
    expect(e.sirenOn, isTrue);
    e.dispose();
  });

  test('siren stays silent when it is off in Settings', () async {
    final s = _Siren();
    final e = _engine(s, enabled: false);
    await _run(e);
    expect(s.calls.isEmpty, isTrue);
    expect(e.sirenOn, isFalse);
  });

  test('a false alarm cancelled in the window never makes noise', () async {
    final s = _Siren();
    final e = _engine(s, enabled: true);
    await e.trigger(trigger: SosTrigger.longPress, contacts: [_c]);
    await e.cancel();
    expect(s.calls.isEmpty, isTrue);
    e.dispose();
  });

  test('the person can start and stop it by hand', () async {
    final s = _Siren();
    final e = _engine(s, enabled: false);
    await _run(e);
    await e.toggleSiren();
    expect(e.sirenOn, isTrue);
    await e.toggleSiren();
    expect(e.sirenOn, isFalse);
    expect(s.calls, equals(['start', 'stop']));
  });

  test('"I am safe" stops the siren', () async {
    final s = _Siren();
    final e = _engine(s, enabled: true);
    await _run(e);
    await e.markSafe();
    expect(e.sirenOn, isFalse);
    expect(s.calls, equals(['start', 'stop']));
  });

  test('closing the SOS screen stops the siren', () async {
    final s = _Siren();
    final e = _engine(s, enabled: true);
    await _run(e);
    e.dismiss();
    expect(e.sirenOn, isFalse);
    expect(s.calls.last, equals('stop'));
  });

  test(
    'if audio fails the SOS carries on and the siren reads as off',
    () async {
      final s = _Siren(failStart: true);
      final e = _engine(s, enabled: true);
      await _run(e);
      await Future<void>.delayed(Duration.zero);
      expect(e.sirenOn, isFalse);
      expect(e.state.event!.status, equals(SosStatus.composerOpened));
    },
  );

  test(
    'the setting is off by default, saved, and erased with the data',
    () async {
      final store = MemoryKeyValueStore();
      final repo = SettingsRepository(store);
      expect(await repo.loadSirenEnabled(), isFalse);
      await repo.saveSirenEnabled(true);
      expect(await repo.loadSirenEnabled(), isTrue);
      await eraseAllLocalData(store);
      expect(await repo.loadSirenEnabled(), isFalse);
    },
  );
}
