import 'package:battery_plus/battery_plus.dart';

import '../core/ports.dart';

class BatteryPlusSource implements BatterySource {
  final Battery _battery = Battery();

  @override
  Future<BatteryReading?> read() async {
    try {
      final level = await _battery.batteryLevel;
      return BatteryReading(level, DateTime.now());
    } catch (_) {
      return null;
    }
  }
}
