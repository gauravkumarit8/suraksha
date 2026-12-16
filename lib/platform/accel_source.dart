import 'package:flutter/services.dart';

import '../core/ports.dart';

/// Accelerometer stream from [SensorMethodChannel.kt]. The native side only
/// listens while this stream has a listener, so nothing is sensed when the
/// shake setting is off or the app is in the background.
class EventChannelAccelSource implements AccelSource {
  static const _channel = EventChannel('com.surakshaapp.suraksha/shake');

  @override
  Stream<AccelSample> samples() {
    return _channel.receiveBroadcastStream().map((event) {
      final map = Map<String, dynamic>.from(event as Map);
      return AccelSample(
        (map['x'] as num).toDouble(),
        (map['y'] as num).toDouble(),
        (map['z'] as num).toDouble(),
        DateTime.now(),
      );
    });
  }
}
