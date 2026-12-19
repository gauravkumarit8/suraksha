import 'package:flutter/widgets.dart';

import '../core/repositories.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repo);
  final SettingsRepository _repo;

  String _userName = '';
  String? _localeCode;
  bool _notificationsAsked = false;
  bool _sirenEnabled = false;

  bool get sirenEnabled => _sirenEnabled;

  bool get notificationsAsked => _notificationsAsked;

  String get userName => _userName;

  /// null = follow the phone's language.
  Locale? get locale => _localeCode == null ? null : Locale(_localeCode!);
  String? get localeCode => _localeCode;

  Future<void> load() async {
    _userName = await _repo.loadName();
    _localeCode = await _repo.loadLocaleCode();
    _notificationsAsked = await _repo.loadNotificationsAsked();
    _sirenEnabled = await _repo.loadSirenEnabled();
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim();
    notifyListeners();
    await _repo.saveName(_userName);
  }

  Future<void> setSirenEnabled(bool on) async {
    _sirenEnabled = on;
    notifyListeners();
    await _repo.saveSirenEnabled(on);
  }

  Future<void> markNotificationsAsked() async {
    _notificationsAsked = true;
    await _repo.saveNotificationsAsked();
  }

  Future<void> setLocaleCode(String? code) async {
    _localeCode = code;
    notifyListeners();
    await _repo.saveLocaleCode(code);
  }
}
