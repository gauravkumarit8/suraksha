import '../core/models.dart';
import '../core/ports.dart';
import '../core/repositories.dart';
import '../core/safe_walk_store.dart';
import '../platform/battery_source.dart';
import '../platform/geo_location_source.dart';
import '../platform/siren.dart';
import '../platform/secure_store.dart';
import '../platform/url_launcher_messenger.dart';
import '../platform/walk_reminder.dart';
import '../state/contacts_controller.dart';
import '../state/safe_walk_controller.dart';
import '../state/settings_controller.dart';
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
    required this.walkReminder,
  });

  final KeyValueStore store;
  final ContactsController contacts;
  final SettingsController settings;
  final SosController sos;
  final SafeWalkController safeWalk;
  final LocationPermissionService locationPermission;
  final MessageLauncher messenger;
  final SosRepository sosRepository;
  final LocalNotificationWalkReminder walkReminder;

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
      siren: AudioplayersSiren(),
      sirenEnabled: () => settings.sirenEnabled,
    );

    final walkReminder = LocalNotificationWalkReminder();
    late final SafeWalkController safeWalk;
    safeWalk = SafeWalkController(
      repository: SafeWalkRepository(store),
      reminder: walkReminder,
      onTimeout: (finished) {
        final contact = finished.contact;
        AppNavigator.showSos();
        sos.trigger(
          trigger: SosTrigger.safeWalkTimeout,
          contacts: contact == null ? contacts.contacts : [contact],
          userName: settings.userName,
        );
      },
    );

    await Future.wait([contacts.load(), settings.load()]);

    return AppDependencies._(
      store: store,
      contacts: contacts,
      settings: settings,
      sos: sos,
      safeWalk: safeWalk,
      locationPermission: LocationPermissionService(),
      messenger: messenger,
      sosRepository: sosRepo,
      walkReminder: walkReminder,
    );
  }

  /// Wipes everything this app stored on the phone.
  Future<void> eraseAll() async {
    await eraseAllLocalData(store);
    await contacts.load();
    await settings.load();
  }
}
