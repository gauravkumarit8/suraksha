import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/dependencies.dart';
import '../../core/message_composer.dart';
import '../../core/models.dart';
import '../l10n_x.dart';
import '../widgets/suraksha_card.dart';

/// Shows the SOS events saved on this phone. Nothing here is invented: every
/// row is a stored event, and the status wording matches what the app can
/// actually know (for example "message ready" is never shown as "sent").
class SosHistoryScreen extends StatefulWidget {
  const SosHistoryScreen({super.key});

  @override
  State<SosHistoryScreen> createState() => _SosHistoryScreenState();
}

class _SosHistoryScreenState extends State<SosHistoryScreen> {
  late Future<List<SosEvent>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final repo = context.read<AppDependencies>().sosRepository;
    _future = repo.loadAll();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: SafeArea(
        child: FutureBuilder<List<SosEvent>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final events = snapshot.data ?? const <SosEvent>[];
            if (events.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.historyEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                final repo = context.read<AppDependencies>().sosRepository;
                final fresh = await repo.loadAll();
                if (mounted) setState(() => _future = Future.value(fresh));
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  for (final e in events) _HistoryCard(event: e),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.event});
  final SosEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final triggerText = switch (event.trigger) {
      SosTrigger.longPress => l10n.historyTriggerLongPress,
      SosTrigger.safeWalkTimeout => l10n.historyTriggerSafeWalk,
      SosTrigger.shake => l10n.historyTriggerShake,
    };

    final statusText = switch (event.status) {
      SosStatus.countdown => l10n.historyStatusCountdown,
      SosStatus.running => l10n.historyStatusRunning,
      SosStatus.composerOpened => l10n.historyStatusComposerOpened,
      SosStatus.composerFailed => l10n.historyStatusComposerFailed,
      SosStatus.noContacts => l10n.historyStatusNoContacts,
      SosStatus.cancelled => l10n.historyStatusCancelled,
      SosStatus.safe => l10n.historyStatusSafe,
    };

    final (IconData icon, String locationText) = _locationLine(context, event);

    return SurakshaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  formatDateTime(event.startedAt),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${l10n.historyTriggerLabel(triggerText)} · $statusText'),
          const SizedBox(height: 4),
          Text(locationText, style: theme.textTheme.bodyMedium),
          if (event.contactCount > 0)
            Text(
              l10n.historyContacts(event.contactCount),
              style: theme.textTheme.bodyMedium,
            ),
          if (event.repeatCount > 0)
            Text(
              l10n.historyRepeats(event.repeatCount),
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }

  (IconData, String) _locationLine(BuildContext context, SosEvent e) {
    final l10n = context.l10n;
    switch (e.locationKind) {
      case LocationKind.live:
        return (
          Icons.my_location,
          l10n.locLive((e.location?.accuracyMeters ?? 0).round()),
        );
      case LocationKind.lastKnown:
        return (
          Icons.location_searching,
          e.location == null
              ? l10n.locUnavailable
              : l10n.locLastKnown(formatClock(e.location!.capturedAt)),
        );
      case LocationKind.permissionDenied:
        return (Icons.location_disabled, l10n.locDenied);
      case LocationKind.serviceDisabled:
        return (Icons.location_off, l10n.locServiceOff);
      case LocationKind.unavailable:
      case null:
        return (Icons.location_off, l10n.locUnavailable);
    }
  }
}
