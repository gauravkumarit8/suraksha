import 'package:flutter/foundation.dart';

import '../core/contact_rules.dart';
import '../core/models.dart';
import '../core/phone.dart';
import '../core/repositories.dart';

class ContactsController extends ChangeNotifier {
  ContactsController(this._repo);
  final ContactRepository _repo;

  List<EmergencyContact> _contacts = const [];
  List<EmergencyContact> get contacts => _contacts;

  Future<void> load() async {
    _contacts = await _repo.load();
    notifyListeners();
  }

  /// Returns null on success, otherwise what was wrong.
  Future<ContactError?> add(String name, String phone) async {
    final error = validateNewContact(
      name: name,
      phone: phone,
      existing: _contacts,
    );
    if (error != null) return error;
    final contact = EmergencyContact(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phone: normalizePhone(phone)!,
      priority: _contacts.length,
    );
    _contacts = [..._contacts, contact];
    notifyListeners();
    await _repo.save(_contacts);
    return null;
  }

  Future<void> remove(String id) async {
    final kept = _contacts.where((c) => c.id != id).toList();
    _contacts = [
      for (var i = 0; i < kept.length; i++)
        EmergencyContact(
          id: kept[i].id,
          name: kept[i].name,
          phone: kept[i].phone,
          priority: i,
        ),
    ];
    notifyListeners();
    await _repo.save(_contacts);
  }
}
