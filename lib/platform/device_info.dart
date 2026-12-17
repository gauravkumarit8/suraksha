import 'package:device_info_plus/device_info_plus.dart';

/// Phone maker name (e.g. "Xiaomi"), or an empty string if unknown.
Future<String> readManufacturer() async {
  try {
    final info = await DeviceInfoPlugin().androidInfo;
    return info.manufacturer;
  } catch (_) {
    return '';
  }
}
