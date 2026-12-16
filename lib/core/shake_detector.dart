import 'dart:math' as math;

/// Pure logic for the "shake three times" SOS trigger (PRD 5.5 P1).
///
/// Deliberately simple so it can run while the app is in the foreground without
/// draining the battery: a shake is a jump in acceleration (gravity removed)
/// above [threshold], at most one counted every [gap], and three shakes within
/// [window] fire [onTrigger] once. After firing it stays quiet until [reset] is
/// called, so one shake burst cannot start several SOS flows.
class ShakeDetector {
  ShakeDetector({
    required this.onTrigger,
    this.threshold = 14,
    this.gap = const Duration(milliseconds: 300),
    this.window = const Duration(seconds: 2),
  });

  /// Acceleration magnitude (m/s^2, gravity removed) that counts as a shake.
  /// Normal hand movement and walking stay far below this.
  final double threshold;

  /// Minimum time between two counted shakes. Debounces one physical shake
  /// that crosses the threshold on several samples.
  final Duration gap;

  /// All three shakes must happen inside this window.
  final Duration window;

  final void Function() onTrigger;

  final List<DateTime> _hits = [];
  DateTime? _lastCountedAt;
  bool _fired = false;
  bool _armed = true;

  /// True after three shakes fired the trigger, until [reset] is called.
  bool get hasFired => _fired;

  /// Feeds one accelerometer reading with gravity removed.
  void addSample({
    required double x,
    required double y,
    required double z,
    required DateTime at,
  }) {
    if (_fired || !_armed) return;

    final magnitude = math.sqrt(x * x + y * y + z * z);
    if (magnitude < threshold) return;

    final last = _lastCountedAt;
    if (last != null && at.difference(last) < gap) return;
    _lastCountedAt = at;

    _hits.add(at);
    _hits.removeWhere((t) => at.difference(t) > window);
    if (_hits.length >= 3) {
      _fired = true;
      _hits.clear();
      onTrigger();
    }
  }

  /// Stops watching (e.g. the app went to the background). Shake SOS is only
  /// offered while the app is open.
  void pause() => _armed = false;

  void resume() => _armed = true;

  /// Forgets partial shakes and lets the detector fire again.
  void reset() {
    _hits.clear();
    _lastCountedAt = null;
    _fired = false;
  }
}
