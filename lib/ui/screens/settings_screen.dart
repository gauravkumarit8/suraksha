import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/dependencies.dart';
import '../../config/app_info.dart';
import '../../state/settings_controller.dart';
import '../l10n_x.dart';
import '../widgets/suraksha_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: context.read<SettingsController>().userName,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsController>();

    // Language names are shown in their own language on purpose.
    final languages = <(String?, String)>[
      (null, l10n.languageSystem),
      ('en', 'English'),
      ('hi', 'हिन्दी'),
      ('bn', 'বাংলা'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.yourName,
                helperText: l10n.yourNameHelp,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () async {
                  await settings.setUserName(_name.text);
                  if (mounted) _snack(l10n.saved);
                },
                child: Text(l10n.save),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (code, label) in languages)
                  ChoiceChip(
                    label: Text(label),
                    selected: settings.localeCode == code,
                    onSelected: (_) => settings.setLocaleCode(code),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsSiren),
              subtitle: Text(l10n.settingsSirenHelp),
              value: settings.sirenEnabled,
              onChanged: (v) => settings.setSirenEnabled(v),
            ),
            const SizedBox(height: 8),
            SurakshaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.goodToKnowTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.goodToKnowBody),
                ],
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.delete_forever),
              label: Text(l10n.eraseData),
              onPressed: () async {
                final deps = context.read<AppDependencies>();
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(ctx.l10n.eraseConfirmTitle),
                    content: Text(ctx.l10n.eraseConfirmBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(ctx.l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(ctx.l10n.eraseData),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                await deps.eraseAll();
                _name.clear();
                if (mounted) _snack(l10n.erased);
              },
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                '${l10n.versionLabel(appVersion)} · ${l10n.madeInKolkata}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
