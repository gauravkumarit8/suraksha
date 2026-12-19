// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'message_composer.dart';
import 'models.dart';
import 'ports.dart';
import 'repositories.dart';

enum SosPhase { idle, countdown, running, finished, cancelled }

enum SosStepId { saved, location, battery, message, composer }

enum StepStatus { pending, inProgress, done, skipped, failed }

class SosState {
  const SosState({
    this.phase = SosPhase.idle,
    this.secondsLeft = 0,
    this.event,
    this.completedSteps = 0,
  });

  final SosPhase phase;
  final int secondsLeft;
  final SosEvent? event;

  /// How many of [SosStepId.values] have been resolved.
  final int completedSteps;

  bool get isActive => phase == SosPhase.countdown || phase == SosPhase.running;

  SosState copyWith({
    SosPhase? phase,
    int? secondsLeft,
    SosEvent? event,
    int? completedSteps,
  }) => SosState(
    phase: phase ?? this.phase,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    event: event ?? this.event,
    completedSteps: completedSteps ?? this.completedSteps,
  );

  StepStatus stepStatus(SosStepId id) {
    final e = event;
    if (e == null) return StepStatus.pending;
    final index = SosStepId.values.indexOf(id);
    if (index < completedSteps) return _resolved(id, e);
    if (index == completedSteps && phase == SosPhase.running) {
      return StepStatus.inProgress;
    }
    return StepStatus.pending;
  }

  StepStatus _resolved(SosStepId id, SosEvent e) {
    switch (id) {
      case SosStepId.saved:
        return StepStatus.done;
      case SosStepId.location:
        return (e.locationKind == LocationKind.live ||
                e.locationKind == LocationKind.lastKnown)
            ? StepStatus.done
            : StepStatus.failed;
      case SosStepId.battery:
        return e.batteryPercent != null ? StepStatus.done : StepStatus.skipped;
      case SosStepId.message:
        return e.contactCount > 0 ? StepStatus.done : StepStatus.failed;
      case SosStepId.composer:
        if (e.contactCount == 0) return StepStatus.skipped;
        return e.composerOpened ? StepStatus.done : StepStatus.failed;
    }
  }
}

/// Runs the PRD's SOS sequence. Order matters:
/// 1. persist locally  2. location  3. battery  4. compose  5. open composer.
/// Nothing here claims an SMS was sent; the best we can know is that the
/// composer was handed to Android.
class SosEngine {
  SosEngine({
    required SosRepository repository,
    required LocationSource location,
    required BatterySource battery,
    required MessageLauncher launcher,
    required void Function() onChange,
    SirenPlayer? siren,
    bool Function()? sirenEnabled,
    DateTime Function()? now,
    Duration locationTimeout = const Duration(seconds: 12),
  }) : _repo = repository,
       _location = location,
       _battery = battery,
       _launcher = launcher,
       _onChange = onChange,
       _siren = siren,
       _sirenEnabled = sirenEnabled,
       _now = now ?? DateTime.now,
       _locationTimeout = locationTimeout;

  final SosRepository _repo;
  final LocationSource _location;
  final BatterySource _battery;
  final MessageLauncher _launcher;
  final void Function() _onChange;
  final SirenPlayer? _siren;
  final bool Function()? _sirenEnabled;
  final DateTime Function() _now;
  final Duration _locationTimeout;

  SosState _state = const SosState();
  SosState get state => _state;

  Timer? _timer;
  bool _sirenOn = false;

  /// True while the siren is sounding.
  bool get sirenOn => _sirenOn;

  Future<void> _setSiren(bool on) async {
    final siren = _siren;
    if (siren == null || _sirenOn == on) return;
    _sirenOn = on;
    _onChange();
    try {
      if (on) {
        await siren.start();
      } else {
        await siren.stop();
      }
    } catch (_) {
      // If the siren cannot start, say so (sirenOn goes back to false).
      _sirenOn = !on;
      _onChange();
    }
  }

  /// Lets the person start or stop the siren by hand during an SOS.
  Future<void> toggleSiren() => _setSiren(!_sirenOn);
  int _counter = 0;
  List<String> _phones = const [];
  String? _userName;
  String? _body;

  void _update(SosState s) {
    _state = s;
    _onChange();
  }

  Future<void> _persist(SosEvent e) async {
    try {
      await _repo.upsert(e);
    } catch (_) {
      // Storage trouble must never stop an emergency alert.
    }
  }

  /// Starts an SOS. Ignored if one is already counting down or running.
  Future<void> trigger({
    required SosTrigger trigger,
    required List<EmergencyContact> contacts,
    String? userName,
    Duration cancelWindow = const Duration(seconds: 5),
  }) async {
    if (_state.isActive) return;

    _phones = contacts.map((c) => c.phone).toList();
    _userName = userName;
    _body = null;

    final event = SosEvent(
      id: 'sos-${_now().microsecondsSinceEpoch}-${_counter++}',
      trigger: trigger,
      startedAt: _now(),
      status: SosStatus.countdown,
      contactCount: contacts.length,
    );

    _update(
      SosState(
        phase: SosPhase.countdown,
        secondsLeft: cancelWindow.inSeconds,
        event: event,
        completedSteps: 0,
      ),
    );

    // 1. Persist BEFORE anything that depends on network or hardware.
    await _persist(event);
    // The person may have cancelled while the event was being saved.
    if (_state.phase != SosPhase.countdown) return;
    _update(_state.copyWith(completedSteps: 1));

    if (cancelWindow <= Duration.zero) {
      await _run();
      return;
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = _state.secondsLeft - 1;
      if (left <= 0) {
        t.cancel();
        _timer = null;
        unawaited(_run());
      } else {
        _update(_state.copyWith(secondsLeft: left));
      }
    });
  }

  /// Cancels during the false-alarm window only.
  Future<void> cancel() async {
    if (_state.phase != SosPhase.countdown) return;
    _timer?.cancel();
    _timer = null;
    final e = _state.event!.copyWith(status: SosStatus.cancelled);
    _update(
      SosState(
        phase: SosPhase.cancelled,
        event: e,
        completedSteps: _state.completedSteps,
      ),
    );
    await _persist(e);
  }

  Future<void> _run() async {
    var event = _state.event!.copyWith(status: SosStatus.running);
    _update(SosState(phase: SosPhase.running, event: event, completedSteps: 1));
    await _persist(event);

    // Siren (only if the person turned it on in Settings).
    if (_sirenEnabled?.call() ?? false) unawaited(_setSiren(true));

    // 2. Location (never prompts for permission mid-emergency).
    LocationResult loc;
    try {
      loc = await _location.acquire().timeout(_locationTimeout);
    } catch (_) {
      loc = const LocationResult(LocationKind.unavailable);
    }
    event = event.copyWith(locationKind: loc.kind, location: loc.snapshot);
    _update(_state.copyWith(event: event, completedSteps: 2));
    await _persist(event);

    // 3. Battery.
    BatteryReading? battery;
    try {
      battery = await _battery.read();
    } catch (_) {
      battery = null;
    }
    event = event.copyWith(
      batteryPercent: battery?.percent,
      batteryObservedAt: battery?.observedAt,
    );
    _update(_state.copyWith(event: event, completedSteps: 3));
    await _persist(event);

    // 4. Compose.
    _body = composeSosMessage(
      userName: _userName,
      now: _now(),
      location: event.location,
      batteryPercent: event.batteryPercent,
      batteryObservedAt: event.batteryObservedAt,
    );
    _update(_state.copyWith(completedSteps: 4));

    // 5. Hand over to the SMS composer (user presses Send).
    if (_phones.isEmpty) {
      event = event.copyWith(status: SosStatus.noContacts);
    } else {
      var opened = false;
      try {
        opened = await _launcher.openSms(_phones, _body!);
      } catch (_) {
        opened = false;
      }
      event = event.copyWith(
        status: opened ? SosStatus.composerOpened : SosStatus.composerFailed,
        composerOpened: opened,
      );
    }
    _update(
      SosState(phase: SosPhase.finished, event: event, completedSteps: 5),
    );
    await _persist(event);
  }

  Future<bool> reopenComposer() async {
    final body = _body;
    if (body == null || _phones.isEmpty) return false;
    try {
      return await _launcher.openSms(_phones, body);
    } catch (_) {
      return false;
    }
  }

  /// Marks the event safe and prepares a separate follow-up message.
  /// An SMS cannot be recalled, so this is a new message, not a cancellation.
  Future<bool> markSafe() async {
    final current = _state.event;
    if (current == null || current.status == SosStatus.cancelled) return false;
    unawaited(_setSiren(false));
    final updated = current.copyWith(status: SosStatus.safe);
    _update(_state.copyWith(event: updated));
    await _persist(updated);
    if (_phones.isEmpty) return false;
    try {
      return await _launcher.openSms(
        _phones,
        composeSafeMessage(userName: _userName, now: _now()),
      );
    } catch (_) {
      return false;
    }
  }

  /// Returns to idle after the person has seen the result.
  void dismiss() {
    if (_state.isActive) return;
    unawaited(_setSiren(false));
    _timer?.cancel();
    _timer = null;
    _update(const SosState());
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    final siren = _siren;
    if (siren != null && _sirenOn) unawaited(siren.stop());
  }
}
