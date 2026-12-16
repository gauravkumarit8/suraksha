import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/ports.dart';
import '../core/shake_detector.dart';
import 'settings_controller.dart';

/// Connects the accelerometer stream to the shake-three-times SOS trigger.
///
/// Only listens while BOTH conditions hold:
///  * the person switched "Shake to start SOS" on in Settings, and
///  * the app is in the foreground.
/// That keeps battery use at zero when the feature is off and matches the
/// PRD's "initially support only while app/session is active" limitation.
class ShakeController extends ChangeNotifier with WidgetsBindingObserver {
  ShakeController({
    required AccelSource source,
    required SettingsController settings,
    required void Function() onTrigger,
  }) : _source = source,
       _settings = settings {
    _detector = ShakeDetector(
      onTrigger: () {
        onTrigger();
        // One shake burst starts at most one SOS; the person must shake again
        // for the next one (and the app ignores shakes while an SOS is open).
        _detector.reset();
      },
    );
    _foreground = _isResumed;
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_sync);
    _sync();
  }

  final AccelSource _source;
  final SettingsController _settings;
  late final ShakeDetector _detector;

  StreamSubscription<AccelSample>? _sub;
  bool _foreground = true;
  bool _disposed = false;

  /// True when the sensor stream reported an error (no accelerometer, or the
  /// channel is missing on this build).
  bool _sensorUnavailable = false;
  bool get sensorUnavailable => _sensorUnavailable;

  /// True while actually listening to the accelerometer.
  bool get isListening => _sub != null;

  bool get _isResumed {
    final state = WidgetsBinding.instance.lifecycleState;
    // No lifecycle event yet (first launch) counts as foreground.
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setForeground(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      setForeground(false);
    }
  }

  /// Used by the lifecycle observer; exposed for tests.
  @visibleForTesting
  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final shouldListen = _settings.shakeEnabled && _foreground;
    if (shouldListen && _sub == null) {
      _detector.reset();
      try {
        _sub = _source.samples().listen(
          (s) => _detector.addSample(x: s.x, y: s.y, z: s.z, at: s.at),
          onError: (_) {
            // A phone without an accelerometer just does not shake-trigger.
            _markUnavailable();
          },
        );
      } catch (_) {
        _markUnavailable();
      }
    } else if (!shouldListen && _sub != null) {
      _stop();
    }
  }

  void _markUnavailable() {
    _stop();
    if (_disposed) return;
    if (!_sensorUnavailable) {
      _sensorUnavailable = true;
      notifyListeners();
    }
  }

  void _stop() {
    final sub = _sub;
    _sub = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_sync);
    _stop();
    super.dispose();
  }
}
