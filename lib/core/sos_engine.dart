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
    this.nextRepeatAt,
    this.sirenOn = false,
  });

  final SosPhase phase;
  final int secondsLeft;
  final SosEvent? event;

  /// How many of [SosStepId.values] have been resolved.
  final int completedSteps;

  /// When the next repeat message will be opened, if repeating is on.
  final DateTime? nextRepeatAt;

  /// True while the local siren is (or was last) playing.
  final bool sirenOn;

  bool get isActive => phase == SosPhase.countdown || phase == SosPhase.running;

  SosState copyWith({
    SosPhase? phase,
    int? secondsLeft,
    SosEvent? event,
    int? completedSteps,
    DateTime? nextRepeatAt,
    bool clearNextRepeat = false,
    bool? sirenOn,
  }) => SosState(
    phase: phase ?? this.phase,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    event: event ?? this.event,
    completedSteps: completedSteps ?? this.completedSteps,
    nextRepeatAt: clearNextRepeat ? null : (nextRepeatAt ?? this.nextRepeatAt),
    sirenOn: sirenOn ?? this.sirenOn,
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
/// Then optional siren (6) and optional repeat every N minutes while the person
/// has not marked themselves safe.
///
/// Nothing here claims an SMS was sent; the best we can know is that the
/// composer was handed to Android.
class SosEngine {
  SosEngine({
    required SosRepository repository,
    required LocationSource location,
    required BatterySource battery,
    required MessageLauncher launcher,
    Siren? siren,
    required void Function() onChange,
    DateTime Function()? now,
    Duration locationTimeout = const Duration(seconds: 12),
  }) : _repo = repository,
       _location = location,
       _battery = battery,
       _launcher = launcher,
       _siren = siren,
       _onChange = onChange,
       _now = now ?? DateTime.now,
       _locationTimeout = locationTimeout;

  final SosRepository _repo;
  final LocationSource _location;
  final BatterySource _battery;
  final MessageLauncher _launcher;
  final Siren? _siren;
  final void Function() _onChange;
  final DateTime Function() _now;
  final Duration _locationTimeout;

  SosState _state = const SosState();
  SosState get state => _state;

  Timer? _timer;
  Timer? _repeatTimer;
  bool _repeating = false;
  bool _disposed = false;
  int _counter = 0;
  List<String> _phones = const [];
  String? _userName;
  String? _body;

  // Options captured at trigger time so Settings changes apply to the next SOS.
  bool _sirenEnabled = true;
  Duration? _repeatEvery;
  int _maxRepeats = 6;

  void _update(SosState s) {
    if (_disposed) return;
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
    bool sirenEnabled = true,
    Duration? repeatEvery,
    int maxRepeats = 6,
  }) async {
    if (_state.isActive) return;

    _repeatTimer?.cancel();
    _repeatTimer = null;
    _repeating = false;
    _phones = contacts.map((c) => c.phone).toList();
    _userName = userName;
    _body = null;
    _sirenEnabled = sirenEnabled;
    _repeatEvery = repeatEvery;
    _maxRepeats = maxRepeats;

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
        sirenOn: false,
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

    // 6. Local audible alert (best effort, user setting).
    await _startSiren();

    // 7. Repeats, only when a message was actually handed to the composer.
    if (event.status == SosStatus.composerOpened) {
      _armRepeat();
    }
  }

  Future<void> _startSiren() async {
    final siren = _siren;
    if (siren == null || !_sirenEnabled) return;
    try {
      final started = await siren.start();
      if (started && !_disposed) {
        _update(_state.copyWith(sirenOn: true));
      }
    } catch (_) {
      // No siren available; the alert still happened.
    }
  }

  Future<void> _stopSiren() async {
    final siren = _siren;
    if (siren == null || !_state.sirenOn) return;
    try {
      await siren.stop();
    } catch (_) {}
    if (_state.sirenOn) {
      _update(_state.copyWith(sirenOn: false));
    }
  }

  void _cancelRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    if (_state.nextRepeatAt != null) {
      _update(_state.copyWith(clearNextRepeat: true));
    }
  }

  void _armRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    if (_repeating) return;
    if (_state.event?.status == SosStatus.safe) {
      if (_state.nextRepeatAt != null) {
        _update(_state.copyWith(clearNextRepeat: true));
      }
      return;
    }
    final every = _repeatEvery;
    final event = _state.event;
    if (every == null ||
        every <= Duration.zero ||
        event == null ||
        _phones.isEmpty ||
        event.repeatCount >= _maxRepeats) {
      if (_state.nextRepeatAt != null) {
        _update(_state.copyWith(clearNextRepeat: true));
      }
      return;
    }
    _update(_state.copyWith(nextRepeatAt: _now().add(every)));
    _repeatTimer = Timer(every, () {
      _repeatTimer = null;
      unawaited(_repeatOnce());
    });
  }

  /// Opens the message again with fresh location/battery data. Rate-limited by
  /// [_maxRepeats] and stops on any sign that the emergency is over.
  Future<void> _repeatOnce() async {
    final event = _state.event;
    if (event == null) return;
    if (_state.phase != SosPhase.running &&
        _state.phase != SosPhase.finished) {
      return;
    }
    if (event.status != SosStatus.composerOpened) return;
    if (event.repeatCount >= _maxRepeats || _phones.isEmpty) return;
    _repeating = true;

    LocationResult loc;
    try {
      loc = await _location.acquire().timeout(_locationTimeout);
    } catch (_) {
      loc = const LocationResult(LocationKind.unavailable);
    }
    BatteryReading? battery;
    try {
      battery = await _battery.read();
    } catch (_) {
      battery = null;
    }

    // The person may have marked themselves safe while location was loading.
    final beforeSend = _state.event;
    if (beforeSend == null || beforeSend.status != SosStatus.composerOpened) {
      _repeating = false;
      _cancelRepeat();
      return;
    }

    final next = beforeSend.repeatCount + 1;
    final body = composeSosMessage(
      userName: _userName,
      now: _now(),
      location: loc.snapshot,
      batteryPercent: battery?.percent,
      batteryObservedAt: battery?.observedAt,
      repeatNumber: next,
    );

    var opened = false;
    try {
      opened = await _launcher.openSms(_phones, body);
    } catch (_) {
      opened = false;
    }

    _repeating = false;
    final current = _state.event;
    if (current == null || current.status == SosStatus.safe) {
      _cancelRepeat();
      return;
    }

    // Keep the original location/battery if this round could not get a fresh
    // one, so a failed repeat never downgrades good data to "unavailable".
    final updated = current.copyWith(
      repeatCount: opened ? next : current.repeatCount,
      locationKind: (opened && loc.snapshot != null)
          ? loc.kind
          : current.locationKind,
      location: (opened && loc.snapshot != null)
          ? loc.snapshot
          : current.location,
      batteryPercent: (opened && battery != null)
          ? battery.percent
          : current.batteryPercent,
      batteryObservedAt: (opened && battery != null)
          ? battery.observedAt
          : current.batteryObservedAt,
      status: opened ? current.status : SosStatus.composerFailed,
    );
    _update(_state.copyWith(event: updated));
    await _persist(updated);

    if (opened) {
      _armRepeat();
    } else {
      _cancelRepeat();
    }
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

  /// Marks the event safe, stops the siren/repeats and prepares a separate
  /// follow-up message. An SMS cannot be recalled, so this is a new message,
  /// not a cancellation.
  Future<bool> markSafe() async {
    final current = _state.event;
    if (current == null || current.status == SosStatus.cancelled) return false;
    _cancelRepeat();
    await _stopSiren();
    final updated = _state.event!.copyWith(status: SosStatus.safe);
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
    _timer?.cancel();
    _timer = null;
    _cancelRepeat();
    unawaited(_stopSiren());
    _update(const SosState());
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _repeatTimer?.cancel();
    _repeatTimer = null;
    final siren = _siren;
    if (siren != null && _state.sirenOn) {
      unawaited(siren.stop());
    }
  }
}
