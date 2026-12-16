import '../core/models.dart';
import '../core/ports.dart';
import '../core/repositories.dart';
import '../core/safe_walk_store.dart';
import '../core/sos_engine.dart';
import '../platform/accel_source.dart';
import '../platform/android_siren.dart';
import '../platform/battery_source.dart';
import '../platform/geo_location_source.dart';
import '../platform/secure_store.dart';
import '../platform/url_launcher_messenger.dart';
import '../state/contacts_controller.dart';
import '../state/safe_walk_controller.dart';
import '../state/settings_controller.dart';
import '../state/shake_controller.dart';
import '../state/sos_controller.dart';
import 'app_navigator.dart';

/// Builds and owns every long-lived object. No service locator, no magic.
class AppDependencies {
  AppDependencies._({
    required this.store,
    required this.contacts,
    required this.settings,
    required this.sos,
    required this.safeWalk,
    required this.locationPermission,
    required this.messenger,
    required this.sosRepository,
    required this.shake,
  });

  final KeyValueStore store;
  final ContactsController contacts;
  final SettingsController settings;
  final SosController sos;
  final SafeWalkController safeWalk;
  final LocationPermissionService locationPermission;
  final MessageLauncher messenger;
  final SosRepository sosRepository;
  final ShakeController shake;

  static Future<AppDependencies> create() async {
    final store = SecureKeyValueStore();
    final messenger = UrlLauncherMessenger();
    final sosRepo = SosRepository(store);

    final contacts = ContactsController(ContactRepository(store));
    final settings = SettingsController(SettingsRepository(store));
    final sos = SosController(
      repository: sosRepo,
      location: GeolocatorLocationSource(),
      battery: BatteryPlusSource(),
      launcher: messenger,
      siren: MethodChannelSiren(),
    );

    void triggerSos(SosTrigger trigger, List<EmergencyContact> targets) {
      AppNavigator.showSos();
      sos.trigger(
        trigger: trigger,
        contacts: targets,
        userName: settings.userName,
        sirenEnabled: settings.sirenEnabled,
        repeatEvery: settings.sosRepeatInterval,
      );
    }

    late final SafeWalkController safeWalk;
    safeWalk = SafeWalkController(
      repository: SafeWalkRepository(store),
      onTimeout: (finished) {
        final contact = finished.contact;
        triggerSos(
          SosTrigger.safeWalkTimeout,
          contact == null ? contacts.contacts : [contact],
        );
      },
    );

    await Future.wait([contacts.load(), settings.load()]);

    final shake = ShakeController(
      source: EventChannelAccelSource(),
      settings: settings,
      onTrigger: () {
        // Only from the normal home state: not while an SOS is counting down,
        // running, finished or cancelled on screen.
        if (sos.state.phase != SosPhase.idle) return;
        triggerSos(SosTrigger.shake, contacts.contacts);
      },
    );

    return AppDependencies._(
      store: store,
      contacts: contacts,
      settings: settings,
      sos: sos,
      safeWalk: safeWalk,
      locationPermission: LocationPermissionService(),
      messenger: messenger,
      sosRepository: sosRepo,
      shake: shake,
    );
  }

  /// Wipes everything this app stored on the phone.
  Future<void> eraseAll() async {
    await eraseAllLocalData(store);
    await contacts.load();
    await settings.load();
  }
}
