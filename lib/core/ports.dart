import 'models.dart';

/// Everything that touches the phone hardware or OS sits behind these small
/// interfaces so the SOS logic can be tested without a device.

class LocationResult {
  const LocationResult(this.kind, [this.snapshot]);
  final LocationKind kind;
  final LocationSnapshot? snapshot;
}

abstract class LocationSource {
  /// Never throws for "normal" failures; returns a [LocationKind] instead.
  Future<LocationResult> acquire();
}

class BatteryReading {
  const BatteryReading(this.percent, this.observedAt);
  final int percent;
  final DateTime observedAt;
}

abstract class BatterySource {
  Future<BatteryReading?> read();
}

abstract class MessageLauncher {
  /// Opens the system SMS composer pre-filled. Returns true if the composer
  /// was handed to Android. It does NOT mean the SMS was sent.
  Future<bool> openSms(List<String> phones, String body);

  /// Opens the dialer pre-filled (no CALL_PHONE permission needed).
  Future<bool> dial(String number);
}

/// Local audible alert while an SOS is active (PRD 5.5 step 6). Best effort:
/// depends on the phone's alarm volume and whether the app is still running.
abstract class Siren {
  /// Returns true when a sound or vibration actually started.
  Future<bool> start();
  Future<void> stop();
}

/// One accelerometer reading with gravity removed.
class AccelSample {
  const AccelSample(this.x, this.y, this.z, this.at);
  final double x;
  final double y;
  final double z;
  final DateTime at;
}

/// Foreground-only accelerometer stream for the shake SOS trigger.
abstract class AccelSource {
  Stream<AccelSample> samples();
}

abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}
