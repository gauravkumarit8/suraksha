import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/dependencies.dart';
import '../../config/theme.dart';
import '../../core/message_composer.dart';
import '../../core/models.dart';
import '../../core/sos_engine.dart';
import '../../state/sos_controller.dart';
import '../l10n_x.dart';
import '../widgets/suraksha_card.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  /// True while the SOS screen is on top, so it is never pushed twice.
  static bool isOpen = false;

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  @override
  void initState() {
    super.initState();
    SosScreen.isOpen = true;
  }

  @override
  void dispose() {
    SosScreen.isOpen = false;
    super.dispose();
  }

  void _finish() {
    context.read<SosController>().dismiss();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sos = context.watch<SosController>();
    final s = sos.state;
    final messenger = context.read<AppDependencies>().messenger;

    Widget body;
    switch (s.phase) {
      case SosPhase.idle:
        body = Center(
          child: FilledButton(onPressed: _finish, child: Text(l10n.done)),
        );
      case SosPhase.countdown:
        body = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.sosCountdownTitle(s.secondsLeft),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: SurakshaColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(64, 72),
                backgroundColor: SurakshaColors.text,
              ),
              onPressed: () => sos.cancel(),
              child: Text(l10n.sosCancelFalseAlarm),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.call),
              label: Text(l10n.call112),
              onPressed: () => messenger.dial('112'),
            ),
          ],
        );
      case SosPhase.cancelled:
        body = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.sosCancelledTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _finish, child: Text(l10n.done)),
          ],
        );
      case SosPhase.running:
      case SosPhase.finished:
        body = _Progress(state: s, controller: sos, onDone: _finish);
    }

    return PopScope(
      canPop: !s.isActive,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitle),
          automaticallyImplyLeading: !s.isActive,
        ),
        body: SafeArea(
          child: Padding(padding: const EdgeInsets.all(16), child: body),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.state,
    required this.controller,
    required this.onDone,
  });
  final SosState state;
  final SosController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final messenger = context.read<AppDependencies>().messenger;
    final e = state.event;
    final finished = state.phase == SosPhase.finished;

    String? headline;
    String? note;
    if (finished && e != null) {
      switch (e.status) {
        case SosStatus.composerOpened:
          headline = l10n.sosFinishedTitle;
          note = l10n.sosFinishedNote;
        case SosStatus.safe:
          headline = l10n.sosMarkedSafe;
        case SosStatus.noContacts:
          headline = l10n.sosNoContacts;
        case SosStatus.composerFailed:
          headline = l10n.sosComposerFailed;
        default:
          break;
      }
    } else {
      headline = l10n.sosWorkingTitle;
    }

    return ListView(
      children: [
        if (headline != null)
          Text(headline, style: Theme.of(context).textTheme.headlineSmall),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(note, style: Theme.of(context).textTheme.bodyLarge),
          ),
        const SizedBox(height: 12),
        SurakshaCard(
          child: Column(
            children: [
              for (final id in SosStepId.values) _StepRow(id: id, state: state),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (finished && e != null && e.contactCount > 0)
          OutlinedButton.icon(
            icon: const Icon(Icons.sms),
            label: Text(l10n.openMessageAgain),
            onPressed: () => controller.reopenComposer(),
          ),
        if (finished && e != null && e.status != SosStatus.safe) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: SurakshaColors.success,
              minimumSize: const Size(64, 64),
            ),
            icon: const Icon(Icons.check_circle),
            label: Text(l10n.imSafe),
            onPressed: () async {
              final ok = await controller.markSafe();
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(SnackBar(content: Text(l10n.sosSafeReady)));
              }
            },
          ),
        ],
        const SizedBox(height: 12),
        // Always available, so the person can start or stop it by hand.
        if (controller.sirenOn)
          FilledButton.tonalIcon(
            icon: const Icon(Icons.volume_off),
            label: Text(l10n.turnSirenOff),
            onPressed: () => controller.toggleSiren(),
          )
        else
          OutlinedButton.icon(
            icon: const Icon(Icons.volume_up),
            label: Text(l10n.turnSirenOn),
            onPressed: () => controller.toggleSiren(),
          ),
        if (controller.sirenOn)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.sirenIsOn,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.call),
          label: Text(l10n.call112),
          onPressed: () => messenger.dial('112'),
        ),
        if (finished) ...[
          const SizedBox(height: 12),
          FilledButton(onPressed: onDone, child: Text(l10n.done)),
        ],
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.id, required this.state});
  final SosStepId id;
  final SosState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = state.stepStatus(id);
    final e = state.event;

    final title = switch (id) {
      SosStepId.saved => l10n.sosStepSaved,
      SosStepId.location => l10n.sosStepLocation,
      SosStepId.battery => l10n.sosStepBattery,
      SosStepId.message => l10n.sosStepMessage,
      SosStepId.composer => l10n.sosStepComposer,
    };

    final statusText = switch (status) {
      StepStatus.pending => l10n.statusPending,
      StepStatus.inProgress => l10n.statusWorking,
      StepStatus.done => l10n.statusDone,
      StepStatus.skipped => l10n.statusSkipped,
      StepStatus.failed => l10n.statusFailed,
    };

    // Icon AND text, never colour alone (PRD accessibility rule).
    final icon = switch (status) {
      StepStatus.pending => Icons.radio_button_unchecked,
      StepStatus.inProgress => Icons.hourglass_top,
      StepStatus.done => Icons.check_circle,
      StepStatus.skipped => Icons.remove_circle_outline,
      StepStatus.failed => Icons.error_outline,
    };

    String? detail;
    if (e != null &&
        id == SosStepId.location &&
        (status == StepStatus.done || status == StepStatus.failed)) {
      detail = switch (e.locationKind) {
        LocationKind.live => l10n.locLive(
          (e.location?.accuracyMeters ?? 0).round(),
        ),
        LocationKind.lastKnown =>
          e.location == null
              ? l10n.locUnavailable
              : l10n.locLastKnown(formatClock(e.location!.capturedAt)),
        LocationKind.permissionDenied => l10n.locDenied,
        LocationKind.serviceDisabled => l10n.locServiceOff,
        _ => l10n.locUnavailable,
      };
    } else if (e != null && id == SosStepId.battery) {
      if (status == StepStatus.done && e.batteryPercent != null) {
        detail = l10n.batteryValue(e.batteryPercent!);
      } else if (status == StepStatus.skipped) {
        detail = l10n.batteryUnavailable;
      }
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 28),
      title: Text(title),
      subtitle: Text(detail == null ? statusText : '$statusText · $detail'),
    );
  }
}
