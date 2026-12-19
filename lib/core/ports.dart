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

abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// A reminder shown by the phone's notification system, even if the app is
/// closed. It can only prompt the person; it cannot send anything by itself.
abstract class WalkReminder {
  Future<bool> isAllowed();

  /// Shows Android's notification permission prompt (Android 13+).
  Future<bool> requestPermission();

  /// Replaces any earlier reminder.
  Future<void> schedule(DateTime at);

  Future<void> cancel();
}

/// Loud local alarm used during an SOS. Works with no network.
abstract class SirenPlayer {
  Future<void> start();
  Future<void> stop();
}
