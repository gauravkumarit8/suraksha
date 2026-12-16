import 'package:flutter/widgets.dart';

import '../core/repositories.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repo);
  final SettingsRepository _repo;

  String _userName = '';
  String? _localeCode;
  bool _sirenEnabled = true;
  int _sosRepeatMinutes = 10;
  bool _shakeEnabled = false;

  String get userName => _userName;

  /// Local siren during an SOS (PRD 5.5 step 6).
  bool get sirenEnabled => _sirenEnabled;

  /// Minutes between repeat messages while an SOS is active. 0 = off.
  int get sosRepeatMinutes => _sosRepeatMinutes;
  Duration? get sosRepeatInterval =>
      _sosRepeatMinutes <= 0 ? null : Duration(minutes: _sosRepeatMinutes);

  /// Shake-three-times trigger; only works while the app is open.
  bool get shakeEnabled => _shakeEnabled;

  /// null = follow the phone's language.
  Locale? get locale => _localeCode == null ? null : Locale(_localeCode!);
  String? get localeCode => _localeCode;

  Future<void> load() async {
    _userName = await _repo.loadName();
    _localeCode = await _repo.loadLocaleCode();
    _sirenEnabled = await _repo.loadSirenEnabled();
    _sosRepeatMinutes = await _repo.loadSosRepeatMinutes();
    _shakeEnabled = await _repo.loadShakeEnabled();
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name.trim();
    notifyListeners();
    await _repo.saveName(_userName);
  }

  Future<void> setLocaleCode(String? code) async {
    _localeCode = code;
    notifyListeners();
    await _repo.saveLocaleCode(code);
  }

  Future<void> setSirenEnabled(bool enabled) async {
    _sirenEnabled = enabled;
    notifyListeners();
    await _repo.saveSirenEnabled(enabled);
  }

  Future<void> setSosRepeatMinutes(int minutes) async {
    _sosRepeatMinutes = minutes < 0 ? 0 : minutes;
    notifyListeners();
    await _repo.saveSosRepeatMinutes(_sosRepeatMinutes);
  }

  Future<void> setShakeEnabled(bool enabled) async {
    _shakeEnabled = enabled;
    notifyListeners();
    await _repo.saveShakeEnabled(enabled);
  }
}
