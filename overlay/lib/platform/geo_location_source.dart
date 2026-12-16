import 'package:geolocator/geolocator.dart';

import '../core/models.dart';
import '../core/ports.dart';

DateTime _timeOf(Object? t) => t is DateTime ? t : DateTime.now();

/// Gets a fresh GPS fix, falling back to the last known position (clearly
/// flagged). It never shows a permission prompt: during an emergency the
/// prompt would only get in the way, so permission is requested earlier from
/// the home screen with an explanation.
class GeolocatorLocationSource implements LocationSource {
  @override
  Future<LocationResult> acquire() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return const LocationResult(LocationKind.permissionDenied);
    }

    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (serviceOn) {
      try {
        final p = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 10),
          ),
        );
        return LocationResult(
          LocationKind.live,
          LocationSnapshot(
            latitude: p.latitude,
            longitude: p.longitude,
            accuracyMeters: p.accuracy,
            capturedAt: _timeOf(p.timestamp),
            isLastKnown: false,
          ),
        );
      } catch (_) {
        // fall through to last known
      }
    }

    try {
      final p = await Geolocator.getLastKnownPosition();
      if (p != null) {
        return LocationResult(
          LocationKind.lastKnown,
          LocationSnapshot(
            latitude: p.latitude,
            longitude: p.longitude,
            accuracyMeters: p.accuracy,
            capturedAt: _timeOf(p.timestamp),
            isLastKnown: true,
          ),
        );
      }
    } catch (_) {}

    return LocationResult(
      serviceOn ? LocationKind.unavailable : LocationKind.serviceDisabled,
    );
  }
}

enum LocationPermissionState { granted, denied, deniedForever }

/// Used by the home screen (with a rationale dialog shown first).
class LocationPermissionService {
  Future<LocationPermissionState> status() async =>
      _map(await Geolocator.checkPermission());

  Future<LocationPermissionState> request() async =>
      _map(await Geolocator.requestPermission());

  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  LocationPermissionState _map(LocationPermission p) {
    switch (p) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionState.granted;
      case LocationPermission.deniedForever:
        return LocationPermissionState.deniedForever;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return LocationPermissionState.denied;
    }
  }
}
