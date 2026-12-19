// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Suraksha';

  @override
  String get sosButtonLabel => 'SOS';

  @override
  String get sosHoldHint => 'Press and hold for 1 second to send an SOS';

  @override
  String get sosTapNote => 'A quick tap does not send anything.';

  @override
  String get call112 => 'Call 112';

  @override
  String get call112Note =>
      'Opens the phone dialer. Press the call button there.';

  @override
  String get setupTitle => 'Finish setup';

  @override
  String get setupAddContact => 'Add an emergency contact';

  @override
  String get setupAddName => 'Add your name';

  @override
  String get setupAllowLocation => 'Allow location for SOS';

  @override
  String get locationRationaleTitle => 'Share your location in an emergency?';

  @override
  String get locationRationaleBody =>
      'Suraksha uses your location only when you send an SOS or start a Safe Walk, so your contacts can find you. You can change this any time in Android settings.';

  @override
  String get allow => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String get locationBlocked =>
      'Location is blocked for Suraksha. Open Android settings to allow it.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get contactsTitle => 'Emergency contacts';

  @override
  String contactsSubtitle(int count) {
    return '$count added';
  }

  @override
  String get addContact => 'Add contact';

  @override
  String get contactName => 'Name';

  @override
  String get contactPhone => 'Mobile number';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get contactsEmpty =>
      'No emergency contacts yet. Add someone who can help you.';

  @override
  String get errorNameRequired => 'Please enter a name.';

  @override
  String get errorInvalidPhone => 'Enter a valid mobile number.';

  @override
  String get errorDuplicate => 'This number is already added.';

  @override
  String errorLimitReached(int max) {
    return 'You can add up to $max contacts for now.';
  }

  @override
  String removeContactTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get homeSafeWalkSubtitle => 'Walk with a safety timer';

  @override
  String get safeWalkTitle => 'Safe Walk';

  @override
  String get safeWalkIntro =>
      'Set a timer. If you do not mark yourself safe before it ends, Suraksha starts an SOS to your chosen contact.';

  @override
  String get safeWalkDuration => 'How long will you be walking?';

  @override
  String minutesOption(int count) {
    return '$count min';
  }

  @override
  String get safeWalkDestination => 'Destination (optional)';

  @override
  String get safeWalkChooseContact => 'Who should be alerted?';

  @override
  String get safeWalkStart => 'Start Safe Walk';

  @override
  String get safeWalkNeedContact => 'Add an emergency contact first.';

  @override
  String get safeWalkActiveTitle => 'Safe Walk in progress';

  @override
  String get safeWalkTimeLeft => 'Time left';

  @override
  String safeWalkGoingTo(String destination) {
    return 'Going to $destination';
  }

  @override
  String safeWalkAlerting(String name) {
    return 'Will alert $name';
  }

  @override
  String get safeWalkImSafe => 'I reached safely';

  @override
  String get safeWalkExtend => 'Add 15 minutes';

  @override
  String get safeWalkKeepOpen =>
      'Keep Suraksha open during your walk. This early version cannot raise the alert if Android closes the app.';

  @override
  String get safeWalkTimedOut => 'Time is up. An SOS has been started.';

  @override
  String safeWalkBanner(String time) {
    return 'Safe Walk active · $time left';
  }

  @override
  String sosCountdownTitle(int seconds) {
    return 'Sending SOS in $seconds';
  }

  @override
  String get sosCancelFalseAlarm => 'Cancel – false alarm';

  @override
  String get sosWorkingTitle => 'Preparing your SOS';

  @override
  String get sosStepSaved => 'SOS saved on this phone';

  @override
  String get sosStepLocation => 'Location';

  @override
  String get sosStepBattery => 'Battery';

  @override
  String get sosStepMessage => 'Message prepared';

  @override
  String get sosStepComposer => 'Messaging app opened';

  @override
  String get statusPending => 'Waiting';

  @override
  String get statusWorking => 'Working…';

  @override
  String get statusDone => 'Done';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get statusFailed => 'Not available';

  @override
  String locLive(int meters) {
    return 'Current location, accuracy about $meters m';
  }

  @override
  String locLastKnown(String time) {
    return 'Last known location from $time. It may be out of date.';
  }

  @override
  String get locUnavailable => 'Location not available';

  @override
  String get locDenied => 'Location permission is off';

  @override
  String get locServiceOff => 'Location is turned off on this phone';

  @override
  String batteryValue(int percent) {
    return '$percent% battery';
  }

  @override
  String get batteryUnavailable => 'Battery level not available';

  @override
  String get sosFinishedTitle => 'Your SOS message is ready';

  @override
  String get sosFinishedNote =>
      'Press Send in your messaging app. Suraksha cannot confirm that the message was sent or delivered.';

  @override
  String get sosNoContacts =>
      'No emergency contacts are set. Call 112 or add a contact.';

  @override
  String get sosComposerFailed =>
      'Could not open a messaging app. Call 112 or contact someone directly.';

  @override
  String get openMessageAgain => 'Open message again';

  @override
  String get imSafe => 'I am safe';

  @override
  String get sosSafeReady =>
      'Safe message ready. Press Send in your messaging app.';

  @override
  String get sosMarkedSafe => 'Marked as safe';

  @override
  String get done => 'Done';

  @override
  String get sosCancelledTitle => 'SOS cancelled';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameHelp => 'Used in SOS messages';

  @override
  String get saved => 'Saved';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone default';

  @override
  String get eraseData => 'Erase data on this phone';

  @override
  String get eraseConfirmTitle => 'Erase all data?';

  @override
  String get eraseConfirmBody =>
      'This removes your name, contacts and SOS history from this phone.';

  @override
  String get erased => 'Data erased';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get madeInKolkata => 'Made in Kolkata';

  @override
  String get goodToKnowTitle => 'Good to know';

  @override
  String get goodToKnowBody =>
      'Suraksha helps you reach your family quickly, but it does not replace emergency services. Messages need mobile service and can be delayed or fail. Location depends on GPS and phone settings.';

  @override
  String get walkReminderTitle => 'Are you safe?';

  @override
  String get walkReminderBody =>
      'Your Safe Walk time is up. Open Suraksha now. An SOS message will be prepared unless you cancel.';

  @override
  String get reminderRationaleTitle => 'Remind you when time is up?';

  @override
  String get reminderRationaleBody =>
      'Suraksha can show a notification when your Safe Walk ends, even if the app is closed. Without it, nothing happens until you open the app again.';

  @override
  String get homeHealthSubtitle => 'Check settings that keep alerts working';

  @override
  String get healthTitle => 'Keep Suraksha working';

  @override
  String get healthIntro =>
      'Some phones stop apps in the background to save battery. These checks help Suraksha work when you need it.';

  @override
  String get healthLocation => 'Location permission';

  @override
  String get healthNotifications => 'Notifications';

  @override
  String get healthOk => 'On';

  @override
  String get healthNeedsAttention => 'Needs attention';

  @override
  String get healthBatteryTitle => 'Battery settings for your phone';

  @override
  String get healthStepsNote =>
      'Menu names differ between phone models and Android versions.';

  @override
  String get healthStepsGeneric =>
      'Settings → Apps → Suraksha → Battery → choose Unrestricted (or No restrictions).';

  @override
  String get healthStepsXiaomi =>
      'Settings → Apps → Manage apps → Suraksha → turn on Autostart, then Battery saver → No restrictions.';

  @override
  String get healthStepsSamsung =>
      'Settings → Apps → Suraksha → Battery → Unrestricted. Also turn off Put unused apps to sleep for Suraksha.';

  @override
  String get healthStepsVivoOppo =>
      'Settings → Battery (or App battery management) → Suraksha → allow background activity. Also allow Auto-launch or Autostart for Suraksha if you see it.';

  @override
  String get settingsSiren => 'Loud siren during SOS';

  @override
  String get settingsSirenHelp =>
      'Plays a loud alarm when an SOS starts. Turn it off if making noise could put you at risk.';

  @override
  String get sirenIsOn => 'Siren is on';

  @override
  String get turnSirenOff => 'Turn siren off';

  @override
  String get turnSirenOn => 'Turn siren on';
}
