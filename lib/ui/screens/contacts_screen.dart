import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/contact_rules.dart';
import '../../state/contacts_controller.dart';
import '../l10n_x.dart';
import '../widgets/suraksha_card.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = context.watch<ContactsController>();
    final contacts = controller.contacts;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contactsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: Text(l10n.addContact),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _AddContactDialog(),
        ),
      ),
      body: SafeArea(
        child: contacts.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.contactsEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  for (final c in contacts)
                    SurakshaCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person, size: 32),
                        title: Text(c.name),
                        subtitle: Text(c.phone),
                        trailing: IconButton(
                          tooltip: l10n.remove,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(
                                  ctx.l10n.removeContactTitle(c.name),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: Text(ctx.l10n.cancel),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: Text(ctx.l10n.remove),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) controller.remove(c.id);
                          },
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _AddContactDialog extends StatefulWidget {
  const _AddContactDialog();

  @override
  State<_AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<_AddContactDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String _message(ContactError e) {
    final l10n = context.l10n;
    switch (e) {
      case ContactError.nameRequired:
        return l10n.errorNameRequired;
      case ContactError.invalidPhone:
        return l10n.errorInvalidPhone;
      case ContactError.duplicate:
        return l10n.errorDuplicate;
      case ContactError.limitReached:
        return l10n.errorLimitReached(maxEmergencyContacts);
    }
  }

  Future<void> _submit() async {
    final error = await context.read<ContactsController>().add(
      _name.text,
      _phone.text,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = _message(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addContact),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.contactName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.contactPhone,
                errorText: _error,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}
