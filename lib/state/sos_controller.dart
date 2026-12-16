import 'package:flutter/foundation.dart';

import '../core/models.dart';
import '../core/ports.dart';
import '../core/repositories.dart';
import '../core/sos_engine.dart';

class SosController extends ChangeNotifier {
  SosController({
    required SosRepository repository,
    required LocationSource location,
    required BatterySource battery,
    required MessageLauncher launcher,
    Siren? siren,
  }) {
    _engine = SosEngine(
      repository: repository,
      location: location,
      battery: battery,
      launcher: launcher,
      siren: siren,
      onChange: notifyListeners,
    );
  }

  late final SosEngine _engine;

  SosState get state => _engine.state;

  Future<void> trigger({
    required SosTrigger trigger,
    required List<EmergencyContact> contacts,
    String? userName,
    bool sirenEnabled = true,
    Duration? repeatEvery,
    int maxRepeats = 6,
  }) => _engine.trigger(
    trigger: trigger,
    contacts: contacts,
    userName: userName,
    sirenEnabled: sirenEnabled,
    repeatEvery: repeatEvery,
    maxRepeats: maxRepeats,
  );

  Future<void> cancel() => _engine.cancel();
  Future<bool> reopenComposer() => _engine.reopenComposer();
  Future<bool> markSafe() => _engine.markSafe();
  void dismiss() => _engine.dismiss();

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}
