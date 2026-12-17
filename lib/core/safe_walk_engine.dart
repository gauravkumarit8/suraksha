// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'models.dart';
import 'ports.dart';
import 'safe_walk_store.dart';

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

/// Safe Walk timer.
///
/// The walk is saved to storage, so if Android closes the app the walk is
/// picked up again by [onAppResumed] the next time the app opens. If the end
/// time has already passed by then, [onTimeout] fires straight away.
///
/// Honest limit: nothing can run while the app is closed. Until the person
/// reopens the app (or a notification brings them back), no alert starts.
class SafeWalkEngine {
  SafeWalkEngine({
    required void Function() onChange,
    required void Function(SafeWalkState finished) onTimeout,
    SafeWalkRepository? repository,
    WalkReminder? reminder,
    DateTime Function()? now,
    Duration tickEvery = const Duration(seconds: 1),
  }) : _onChange = onChange,
       _onTimeout = onTimeout,
       _repo = repository,
       _reminder = reminder,
       _now = now ?? DateTime.now,
       _tickEvery = tickEvery;

  final void Function() _onChange;
  final void Function(SafeWalkState finished) _onTimeout;
  final SafeWalkRepository? _repo;
  final WalkReminder? _reminder;
  final DateTime Function() _now;
  final Duration _tickEvery;

  SafeWalkState _state = const SafeWalkState();
  SafeWalkState get state => _state;
  Timer? _timer;

  // Storage jobs run strictly one after another.
  Future<void> _io = Future<void>.value();

  /// Completes when all pending storage writes are done (used by tests).
  Future<void> flush() => _io;

  void _enqueue(Future<void> Function() job) {
    _io = _io.then((_) async {
      try {
        await job();
      } catch (_) {
        // Storage trouble must never break the timer.
      }
    });
  }

  void _save() {
    final repo = _repo;
    final contact = _state.contact;
    final end = _state.endsAt;
    if (repo == null || contact == null || end == null) return;
    final snap = SafeWalkSnapshot(
      endsAt: end,
      contact: contact,
      destination: _state.destination,
    );
    _enqueue(() => repo.save(snap));
  }

  void _clearSaved() {
    final repo = _repo;
    if (repo == null) return;
    _enqueue(repo.clear);
  }

  void _remind() {
    final reminder = _reminder;
    final end = _state.endsAt;
    if (reminder == null || end == null) return;
    _enqueue(() => reminder.schedule(end));
  }

  void _unremind() {
    final reminder = _reminder;
    if (reminder == null) return;
    _enqueue(reminder.cancel);
  }

  Duration get remaining => _state.remaining(_now());

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_tickEvery, (_) => tick());
  }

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
    _save();
    _remind();
    _startTimer();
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
    _save();
    _remind();
    _onChange();
  }

  void finishSafely() {
    _timer?.cancel();
    _timer = null;
    _state = const SafeWalkState();
    _clearSaved();
    _unremind();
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
    // The SOS flow owns the alert from here; forget the saved walk so a
    // restart can never raise the same alert twice.
    _clearSaved();
    _unremind();
    _onChange();
    _onTimeout(_state);
  }

  /// Call when the app opens or returns to the foreground.
  Future<void> onAppResumed() {
    if (_state.isActive) {
      tick();
      return Future<void>.value();
    }
    return restore();
  }

  /// Picks up a walk that was saved before the app was closed.
  Future<void> restore() async {
    final repo = _repo;
    if (repo == null || _state.isActive) return;
    final snap = await repo.load();
    if (snap == null || _state.isActive) return;

    if (_now().isBefore(snap.endsAt)) {
      _state = SafeWalkState(
        phase: SafeWalkPhase.active,
        endsAt: snap.endsAt,
        destination: snap.destination,
        contact: snap.contact,
      );
      _remind();
      _startTimer();
      _onChange();
    } else {
      _state = SafeWalkState(
        phase: SafeWalkPhase.timedOut,
        endsAt: snap.endsAt,
        destination: snap.destination,
        contact: snap.contact,
      );
      _clearSaved();
      _unremind();
      _onChange();
      _onTimeout(_state);
    }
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
