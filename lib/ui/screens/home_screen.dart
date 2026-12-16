import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_navigator.dart';
import '../../app/dependencies.dart';
import '../../core/models.dart';
import '../../core/safe_walk_engine.dart';
import '../../platform/geo_location_source.dart';
import '../../state/contacts_controller.dart';
import '../../state/safe_walk_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/sos_controller.dart';
import '../l10n_x.dart';
import '../widgets/sos_button.dart';
import '../widgets/suraksha_card.dart';
import 'contacts_screen.dart';
import 'safe_walk_screen.dart';
import 'settings_screen.dart';
import 'sos_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  LocationPermissionState? _locPerm;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermission();
    // After the first frame so the SOS screen can be shown if a Safe Walk
    // ended while the app was closed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SafeWalkController>().onAppResumed();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermission();
      context.read<SafeWalkController>().onAppResumed();
    }
  }

  Future<void> _refreshPermission() async {
    final s = await context.read<LocationPermissionService>().status();
    if (mounted) setState(() => _locPerm = s);
  }

  Future<void> _askLocation() async {
    final svc = context.read<LocationPermissionService>();
    if (_locPerm == LocationPermissionState.deniedForever) {
      await svc.openSettings();
      return;
    }
    // Explain first, then show Android's prompt (PRD section 6).
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.locationRationaleTitle),
        content: Text(ctx.l10n.locationRationaleBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.allow),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final result = await svc.request();
    if (mounted) setState(() => _locPerm = result);
  }

  void _startSos() {
    final deps = context.read<AppDependencies>();
    AppNavigator.showSos();
    context.read<SosController>().trigger(
      trigger: SosTrigger.longPress,
      contacts: deps.contacts.contacts,
      userName: deps.settings.userName,
      sirenEnabled: deps.settings.sirenEnabled,
      repeatEvery: deps.settings.sosRepeatInterval,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contacts = context.watch<ContactsController>().contacts;
    final name = context.watch<SettingsController>().userName;
    final walk = context.watch<SafeWalkController>();
    final messenger = context.read<AppDependencies>().messenger;

    final needsLocation =
        _locPerm != null && _locPerm != LocationPermissionState.granted;
    final setupItems = <Widget>[
      if (contacts.isEmpty)
        ListTile(
          leading: const Icon(Icons.person_add_alt_1),
          title: Text(l10n.setupAddContact),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ContactsScreen()),
          ),
        ),
      if (name.isEmpty)
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          title: Text(l10n.setupAddName),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
        ),
      if (needsLocation)
        ListTile(
          leading: const Icon(Icons.my_location),
          title: Text(l10n.setupAllowLocation),
          subtitle: _locPerm == LocationPermissionState.deniedForever
              ? Text(l10n.locationBlocked)
              : null,
          trailing: const Icon(Icons.chevron_right),
          onTap: _askLocation,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (walk.state.phase == SafeWalkPhase.active)
              SurakshaCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SafeWalkScreen(),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_walk),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.safeWalkBanner(_mmss(walk.remaining)),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            if (setupItems.isNotEmpty)
              SurakshaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.setupTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    ...setupItems,
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Center(child: SosButton(onActivated: _startSos)),
            const SizedBox(height: 12),
            Text(
              l10n.sosHoldHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              l10n.sosTapNote,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.call),
              label: Text(l10n.call112),
              onPressed: () => messenger.dial('112'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Text(
                l10n.call112Note,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            SurakshaCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SafeWalkScreen()),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.directions_walk, size: 32),
                title: Text(l10n.safeWalkTitle),
                subtitle: Text(l10n.homeSafeWalkSubtitle),
              ),
            ),
            SurakshaCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ContactsScreen()),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.contacts, size: 32),
                title: Text(l10n.contactsTitle),
                subtitle: Text(l10n.contactsSubtitle(contacts.length)),
              ),
            ),
            SurakshaCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SosHistoryScreen(),
                ),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history, size: 32),
                title: Text(l10n.historyTitle),
                subtitle: Text(l10n.homeHistorySubtitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _mmss(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

// Re-exported so other screens can share the formatter.
String formatRemaining(Duration d) => _mmss(d);
