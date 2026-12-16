enum SosTrigger { longPress, safeWalkTimeout, shake }

enum SosStatus {
  countdown,
  running,
  composerOpened,
  composerFailed,
  noContacts,
  cancelled,
  safe,
}

enum LocationKind {
  live,
  lastKnown,
  unavailable,
  permissionDenied,
  serviceDisabled,
}

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.priority,
  });

  final String id;
  final String name;

  /// E.164 formatted number.
  final String phone;
  final int priority;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'priority': priority,
  };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        priority: (json['priority'] as num?)?.toInt() ?? 0,
      );
}

class LocationSnapshot {
  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    required this.isLastKnown,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final DateTime capturedAt;
  final bool isLastKnown;

  /// Plain Google Maps link. Needs no API key and works in any SMS app.
  String get mapsLink =>
      'https://maps.google.com/?q=${latitude.toStringAsFixed(5)},${longitude.toStringAsFixed(5)}';

  Map<String, dynamic> toJson() => {
    'lat': latitude,
    'lng': longitude,
    'acc': accuracyMeters,
    'at': capturedAt.toIso8601String(),
    'lastKnown': isLastKnown,
  };

  factory LocationSnapshot.fromJson(Map<String, dynamic> json) =>
      LocationSnapshot(
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lng'] as num).toDouble(),
        accuracyMeters: (json['acc'] as num?)?.toDouble(),
        capturedAt: DateTime.parse(json['at'] as String),
        isLastKnown: json['lastKnown'] as bool? ?? false,
      );
}

class SosEvent {
  const SosEvent({
    required this.id,
    required this.trigger,
    required this.startedAt,
    required this.status,
    required this.contactCount,
    this.composerOpened = false,
    this.repeatCount = 0,
    this.locationKind,
    this.location,
    this.batteryPercent,
    this.batteryObservedAt,
  });

  final String id;
  final SosTrigger trigger;
  final DateTime startedAt;
  final SosStatus status;
  final int contactCount;

  /// How many follow-up repeat messages were opened for this event.
  final int repeatCount;

  /// True once the system SMS composer was handed to Android. This is NOT
  /// proof that the message was sent or delivered.
  final bool composerOpened;
  final LocationKind? locationKind;
  final LocationSnapshot? location;
  final int? batteryPercent;
  final DateTime? batteryObservedAt;

  SosEvent copyWith({
    SosStatus? status,
    bool? composerOpened,
    int? repeatCount,
    LocationKind? locationKind,
    LocationSnapshot? location,
    int? batteryPercent,
    DateTime? batteryObservedAt,
  }) => SosEvent(
    id: id,
    trigger: trigger,
    startedAt: startedAt,
    status: status ?? this.status,
    contactCount: contactCount,
    composerOpened: composerOpened ?? this.composerOpened,
    repeatCount: repeatCount ?? this.repeatCount,
    locationKind: locationKind ?? this.locationKind,
    location: location ?? this.location,
    batteryPercent: batteryPercent ?? this.batteryPercent,
    batteryObservedAt: batteryObservedAt ?? this.batteryObservedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'trigger': trigger.name,
    'startedAt': startedAt.toIso8601String(),
    'status': status.name,
    'contactCount': contactCount,
    'composerOpened': composerOpened,
    'repeats': repeatCount,
    'locationKind': locationKind?.name,
    'location': location?.toJson(),
    'battery': batteryPercent,
    'batteryAt': batteryObservedAt?.toIso8601String(),
  };

  factory SosEvent.fromJson(Map<String, dynamic> json) => SosEvent(
    id: json['id'] as String,
    trigger: _enumByName(
      SosTrigger.values,
      json['trigger'],
      SosTrigger.longPress,
    ),
    startedAt: DateTime.parse(json['startedAt'] as String),
    status: _enumByName(SosStatus.values, json['status'], SosStatus.running),
    contactCount: (json['contactCount'] as num?)?.toInt() ?? 0,
    composerOpened: json['composerOpened'] as bool? ?? false,
    repeatCount: (json['repeats'] as num?)?.toInt() ?? 0,
    locationKind: json['locationKind'] == null
        ? null
        : _enumByName(
            LocationKind.values,
            json['locationKind'],
            LocationKind.unavailable,
          ),
    location: json['location'] == null
        ? null
        : LocationSnapshot.fromJson(
            Map<String, dynamic>.from(json['location'] as Map),
          ),
    batteryPercent: (json['battery'] as num?)?.toInt(),
    batteryObservedAt: json['batteryAt'] == null
        ? null
        : DateTime.parse(json['batteryAt'] as String),
  );
}
