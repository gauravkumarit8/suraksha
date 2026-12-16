import 'dart:async';
import 'dart:convert';

import 'models.dart';
import 'ports.dart';

const _contactsKey = 'contacts_v1';
const _sosKey = 'sos_events_v1';
const _nameKey = 'profile_name_v1';
const _localeKey = 'locale_v1';
const _sirenKey = 'siren_enabled_v1';
const _repeatKey = 'sos_repeat_minutes_v1';
const _shakeKey = 'shake_enabled_v1';

/// Runs jobs one after another so read-modify-write cycles never interleave.
class _Serial {
  Future<void> _tail = Future<void>.value();

  Future<T> run<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        completer.complete(await job());
      } catch (e, s) {
        completer.completeError(e, s);
      }
    });
    return completer.future;
  }
}

List<Map<String, dynamic>> _decodeList(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  } catch (_) {
    // A corrupted store must never crash the emergency flow.
    return const [];
  }
}

class ContactRepository {
  ContactRepository(this._store);
  final KeyValueStore _store;
  final _Serial _serial = _Serial();

  Future<List<EmergencyContact>> load() async {
    final raw = await _store.read(_contactsKey);
    final out = <EmergencyContact>[];
    for (final m in _decodeList(raw)) {
      try {
        out.add(EmergencyContact.fromJson(m));
      } catch (_) {
        // skip malformed entry
      }
    }
    out.sort((a, b) => a.priority.compareTo(b.priority));
    return out;
  }

  Future<void> save(List<EmergencyContact> contacts) => _serial.run(
    () => _store.write(
      _contactsKey,
      jsonEncode(contacts.map((c) => c.toJson()).toList()),
    ),
  );
}

class SosRepository {
  SosRepository(this._store, {this.maxEvents = 50});
  final KeyValueStore _store;
  final int maxEvents;
  final _Serial _serial = _Serial();

  /// Newest first.
  Future<List<SosEvent>> loadAll() async {
    final raw = await _store.read(_sosKey);
    final out = <SosEvent>[];
    for (final m in _decodeList(raw)) {
      try {
        out.add(SosEvent.fromJson(m));
      } catch (_) {
        // skip malformed entry
      }
    }
    return out;
  }

  Future<void> upsert(SosEvent event) => _serial.run(() async {
    final all = await loadAll();
    all.removeWhere((e) => e.id == event.id);
    all.insert(0, event);
    final capped = all.take(maxEvents).toList();
    await _store.write(
      _sosKey,
      jsonEncode(capped.map((e) => e.toJson()).toList()),
    );
  });

  Future<void> clear() => _serial.run(() => _store.delete(_sosKey));
}

class SettingsRepository {
  SettingsRepository(this._store);
  final KeyValueStore _store;

  Future<String> loadName() async => (await _store.read(_nameKey)) ?? '';
  Future<void> saveName(String name) => _store.write(_nameKey, name.trim());

  /// null means "follow the phone's language".
  Future<String?> loadLocaleCode() => _store.read(_localeKey);
  Future<void> saveLocaleCode(String? code) =>
      code == null ? _store.delete(_localeKey) : _store.write(_localeKey, code);

  /// Local audible siren during an SOS. On by default.
  Future<bool> loadSirenEnabled() async =>
      (await _store.read(_sirenKey)) != 'false';
  Future<void> saveSirenEnabled(bool value) =>
      _store.write(_sirenKey, value ? 'true' : 'false');

  /// Minutes between repeat messages while an SOS is active. 0 = off.
  /// Default matches the PRD proposal: every 10 minutes.
  Future<int> loadSosRepeatMinutes() async {
    final raw = await _store.read(_repeatKey);
    final parsed = raw == null ? null : int.tryParse(raw);
    return parsed == null || parsed < 0 ? 10 : parsed;
  }

  Future<void> saveSosRepeatMinutes(int minutes) =>
      _store.write(_repeatKey, minutes.toString());

  /// Shake-three-times trigger. Off by default: it only works while the app is
  /// open and should be an explicit choice.
  Future<bool> loadShakeEnabled() async =>
      (await _store.read(_shakeKey)) == 'true';
  Future<void> saveShakeEnabled(bool value) =>
      _store.write(_shakeKey, value ? 'true' : 'false');

  Future<void> clear() async {
    await _store.delete(_nameKey);
    await _store.delete(_localeKey);
    await _store.delete(_sirenKey);
    await _store.delete(_repeatKey);
    await _store.delete(_shakeKey);
  }
}

/// Removes every key this app owns.
Future<void> eraseAllLocalData(KeyValueStore store) async {
  for (final k in [
    _contactsKey,
    _sosKey,
    _nameKey,
    _localeKey,
    _sirenKey,
    _repeatKey,
    _shakeKey,
    'safe_walk_v1', // SafeWalkRepository.storageKey
  ]) {
    await store.delete(k);
  }
}
