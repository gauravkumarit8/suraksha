import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/oem.dart';
import '../../core/ports.dart';
import '../../platform/device_info.dart';
import '../../platform/geo_location_source.dart';
import '../l10n_x.dart';
import '../widgets/suraksha_card.dart';

/// Shows what Suraksha needs to keep working, and how to stop the phone's
/// battery manager from closing it.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen>
    with WidgetsBindingObserver {
  bool? _locationOk;
  bool? _notificationsOk;
  OemGroup _oem = OemGroup.generic;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    readManufacturer().then((m) {
      if (mounted) setState(() => _oem = oemGroupFor(m));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final loc = await context.read<LocationPermissionService>().status();
    final notif = await context.read<WalkReminder>().isAllowed();
    if (!mounted) return;
    setState(() {
      _locationOk = loc == LocationPermissionState.granted;
      _notificationsOk = notif;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = switch (_oem) {
      OemGroup.xiaomi => l10n.healthStepsXiaomi,
      OemGroup.samsung => l10n.healthStepsSamsung,
      OemGroup.vivoOppo => l10n.healthStepsVivoOppo,
      OemGroup.generic => l10n.healthStepsGeneric,
    };
    final needsFix = _locationOk == false || _notificationsOk == false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.healthIntro,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            SurakshaCard(
              child: Column(
                children: [
                  _StatusRow(label: l10n.healthLocation, ok: _locationOk),
                  _StatusRow(
                    label: l10n.healthNotifications,
                    ok: _notificationsOk,
                  ),
                  if (needsFix)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: OutlinedButton(
                        onPressed: () => context
                            .read<LocationPermissionService>()
                            .openSettings(),
                        child: Text(l10n.openSettings),
                      ),
                    ),
                ],
              ),
            ),
            SurakshaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.healthBatteryTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(steps, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text(
                    l10n.healthStepsNote,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context
                        .read<LocationPermissionService>()
                        .openSettings(),
                    child: Text(l10n.openSettings),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.ok});
  final String label;
  final bool? ok;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Icon AND words, never colour alone.
    final icon = ok == true ? Icons.check_circle : Icons.error_outline;
    final text = ok == null
        ? l10n.statusWorking
        : (ok! ? l10n.healthOk : l10n.healthNeedsAttention);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 28),
      title: Text(label),
      subtitle: Text(text),
    );
  }
}
