import 'package:flutter/foundation.dart';

import '../core/models.dart';
import '../core/ports.dart';
import '../core/safe_walk_engine.dart';
import '../core/safe_walk_store.dart';

class SafeWalkController extends ChangeNotifier {
  SafeWalkController({
    required void Function(SafeWalkState) onTimeout,
    SafeWalkRepository? repository,
    WalkReminder? reminder,
  }) {
    _engine = SafeWalkEngine(
      onChange: notifyListeners,
      onTimeout: onTimeout,
      repository: repository,
      reminder: reminder,
    );
  }

  late final SafeWalkEngine _engine;

  SafeWalkState get state => _engine.state;
  Duration get remaining => _engine.remaining;

  void start({
    required Duration duration,
    required EmergencyContact contact,
    String? destination,
  }) => _engine.start(
    duration: duration,
    contact: contact,
    destination: destination,
  );

  void extend(Duration by) => _engine.extend(by);
  void finishSafely() => _engine.finishSafely();
  void acknowledgeTimeout() => _engine.acknowledgeTimeout();

  /// Call on app start and whenever the app returns to the foreground.
  Future<void> onAppResumed() => _engine.onAppResumed();

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}
