// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'models.dart';

enum SafeWalkPhase { idle, active, timedOut }

class SafeWalkState {
  const SafeWalkState({
    this.phase = SafeWalkPhase.idle,
    this.endsAt,
    this.destination,
    this.contact,
  });

  final SafeWalkPhase phase;
  final DateTime? endsAt;
  final String? destination;
  final EmergencyContact? contact;

  bool get isActive => phase == SafeWalkPhase.active;

  Duration remaining(DateTime now) {
    final end = endsAt;
    if (end == null) return Duration.zero;
    final d = end.difference(now);
    return d.isNegative ? Duration.zero : d;
  }
}

/// Foreground-only timer for the first release. If Android kills the app the
/// timeout will NOT fire; a foreground service is planned for the next sprint.
class SafeWalkEngine {
  SafeWalkEngine({
    required void Function() onChange,
    required void Function(SafeWalkState finished) onTimeout,
    DateTime Function()? now,
    Duration tickEvery = const Duration(seconds: 1),
  }) : _onChange = onChange,
       _onTimeout = onTimeout,
       _now = now ?? DateTime.now,
       _tickEvery = tickEvery;

  final void Function() _onChange;
  final void Function(SafeWalkState finished) _onTimeout;
  final DateTime Function() _now;
  final Duration _tickEvery;

  SafeWalkState _state = const SafeWalkState();
  SafeWalkState get state => _state;
  Timer? _timer;

  Duration get remaining => _state.remaining(_now());

  void start({
    required Duration duration,
    required EmergencyContact contact,
    String? destination,
  }) {
    if (_state.isActive) return;
    final dest = destination?.trim();
    _state = SafeWalkState(
      phase: SafeWalkPhase.active,
      endsAt: _now().add(duration),
      destination: (dest == null || dest.isEmpty) ? null : dest,
      contact: contact,
    );
    _timer?.cancel();
    _timer = Timer.periodic(_tickEvery, (_) => tick());
    _onChange();
  }

  void extend(Duration by) {
    if (!_state.isActive) return;
    _state = SafeWalkState(
      phase: SafeWalkPhase.active,
      endsAt: _state.endsAt!.add(by),
      destination: _state.destination,
      contact: _state.contact,
    );
    _onChange();
  }

  void finishSafely() {
    _timer?.cancel();
    _timer = null;
    _state = const SafeWalkState();
    _onChange();
  }

  /// Called by the internal timer; public so tests can drive it.
  void tick() {
    if (!_state.isActive) return;
    if (_now().isBefore(_state.endsAt!)) {
      _onChange();
      return;
    }
    _timer?.cancel();
    _timer = null;
    _state = SafeWalkState(
      phase: SafeWalkPhase.timedOut,
      endsAt: _state.endsAt,
      destination: _state.destination,
      contact: _state.contact,
    );
    _onChange();
    _onTimeout(_state);
  }

  void acknowledgeTimeout() {
    if (_state.phase != SafeWalkPhase.timedOut) return;
    _state = const SafeWalkState();
    _onChange();
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
