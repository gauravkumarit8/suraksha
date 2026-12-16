import 'dart:convert';

import 'models.dart';
import 'ports.dart';

/// What we remember about a running Safe Walk, so it survives the app being
/// closed, killed by Android, or the phone restarting.
class SafeWalkSnapshot {
  const SafeWalkSnapshot({
    required this.endsAt,
    required this.contact,
    this.destination,
  });

  final DateTime endsAt;
  final EmergencyContact contact;
  final String? destination;

  Map<String, dynamic> toJson() => {
    'endsAt': endsAt.toIso8601String(),
    'destination': destination,
    'contact': contact.toJson(),
  };

  factory SafeWalkSnapshot.fromJson(Map<String, dynamic> json) =>
      SafeWalkSnapshot(
        endsAt: DateTime.parse(json['endsAt'] as String),
        destination: json['destination'] as String?,
        contact: EmergencyContact.fromJson(
          Map<String, dynamic>.from(json['contact'] as Map),
        ),
      );
}

class SafeWalkRepository {
  SafeWalkRepository(this._store);
  final KeyValueStore _store;

  static const storageKey = 'safe_walk_v1';

  /// Returns null when nothing is saved or the data is unreadable.
  Future<SafeWalkSnapshot?> load() async {
    try {
      final raw = await _store.read(storageKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return SafeWalkSnapshot.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> save(SafeWalkSnapshot snapshot) =>
      _store.write(storageKey, jsonEncode(snapshot.toJson()));

  Future<void> clear() => _store.delete(storageKey);
}
