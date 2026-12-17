import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models.dart';
import '../../core/ports.dart';
import '../../core/safe_walk_engine.dart';
import '../../state/contacts_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/safe_walk_controller.dart';
import '../l10n_x.dart';
import '../widgets/suraksha_card.dart';
import 'contacts_screen.dart';
import 'home_screen.dart' show formatRemaining;

class SafeWalkScreen extends StatefulWidget {
  const SafeWalkScreen({super.key});

  @override
  State<SafeWalkScreen> createState() => _SafeWalkScreenState();
}

class _SafeWalkScreenState extends State<SafeWalkScreen> {
  int _minutes = 30;
  String? _contactId;
  final _destination = TextEditingController();

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  Future<void> _start(SafeWalkController walk, EmergencyContact contact) async {
    final reminder = context.read<WalkReminder>();
    final settings = context.read<SettingsController>();
    // Explain first, then show Android's prompt. Asked only once.
    if (!settings.notificationsAsked && !await reminder.isAllowed()) {
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.l10n.reminderRationaleTitle),
          content: Text(ctx.l10n.reminderRationaleBody),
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
      await settings.markNotificationsAsked();
      if (ok == true) await reminder.requestPermission();
    }
    if (!mounted) return;
    walk.start(
      duration: Duration(minutes: _minutes),
      contact: contact,
      destination: _destination.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final walk = context.watch<SafeWalkController>();
    final contacts = context.watch<ContactsController>().contacts;

    Widget body;
    switch (walk.state.phase) {
      case SafeWalkPhase.idle:
        body = _buildSetup(context, walk, contacts);
      case SafeWalkPhase.active:
        body = _buildActive(context, walk);
      case SafeWalkPhase.timedOut:
        body = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.safeWalkTimedOut,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                walk.acknowledgeTimeout();
                Navigator.of(context).pop();
              },
              child: Text(l10n.done),
            ),
          ],
        );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.safeWalkTitle)),
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.all(16), child: body),
      ),
    );
  }

  Widget _buildSetup(
    BuildContext context,
    SafeWalkController walk,
    List<EmergencyContact> contacts,
  ) {
    final l10n = context.l10n;
    if (contacts.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.safeWalkNeedContact,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ContactsScreen()),
            ),
            child: Text(l10n.addContact),
          ),
        ],
      );
    }

    final selected = contacts.firstWhere(
      (c) => c.id == _contactId,
      orElse: () => contacts.first,
    );

    return ListView(
      children: [
        Text(l10n.safeWalkIntro, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 16),
        Text(
          l10n.safeWalkDuration,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: [
            // 1 minute exists only in debug builds, so the timeout is easy to test.
            for (final m in [if (kDebugMode) 1, 15, 30, 60])
              ButtonSegment<int>(value: m, label: Text(l10n.minutesOption(m))),
          ],
          selected: {_minutes},
          onSelectionChanged: (s) => setState(() => _minutes = s.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _destination,
          decoration: InputDecoration(labelText: l10n.safeWalkDestination),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.safeWalkChooseContact,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final c in contacts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              c.id == selected.id
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: Text(c.name),
            subtitle: Text(c.phone),
            onTap: () => setState(() => _contactId = c.id),
          ),
        const SizedBox(height: 8),
        SurakshaCard(
          child: Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.safeWalkKeepOpen)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          icon: const Icon(Icons.directions_walk),
          label: Text(l10n.safeWalkStart),
          onPressed: () => _start(walk, selected),
        ),
      ],
    );
  }

  Widget _buildActive(BuildContext context, SafeWalkController walk) {
    final l10n = context.l10n;
    final s = walk.state;
    return ListView(
      children: [
        Text(
          l10n.safeWalkActiveTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              Text(l10n.safeWalkTimeLeft),
              Text(
                formatRemaining(walk.remaining),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        if (s.destination != null)
          Text(
            l10n.safeWalkGoingTo(s.destination!),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        if (s.contact != null)
          Text(
            l10n.safeWalkAlerting(s.contact!.name),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.check_circle),
          label: Text(l10n.safeWalkImSafe),
          onPressed: () {
            walk.finishSafely();
            Navigator.of(context).pop();
          },
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.add_alarm),
          label: Text(l10n.safeWalkExtend),
          onPressed: () => walk.extend(const Duration(minutes: 15)),
        ),
        const SizedBox(height: 12),
        SurakshaCard(
          child: Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.safeWalkKeepOpen)),
            ],
          ),
        ),
      ],
    );
  }
}
