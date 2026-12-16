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
  String get historyTitle => 'SOS history';

  @override
  String get historyEmpty => 'No SOS yet. Events you start are saved on this phone.';

  @override
  String historyTriggerLabel(String trigger) {
    return 'Started by: $trigger';
  }

  @override
  String get historyTriggerLongPress => 'SOS button';

  @override
  String get historyTriggerSafeWalk => 'Safe Walk timeout';

  @override
  String get historyTriggerShake => 'Phone shake';

  @override
  String get historyStatusCountdown => 'countdown, not sent';

  @override
  String get historyStatusRunning => 'preparing';

  @override
  String get historyStatusComposerOpened => 'message ready, not confirmed sent';

  @override
  String get historyStatusComposerFailed => 'messaging app did not open';

  @override
  String get historyStatusNoContacts => 'no contacts set';

  @override
  String get historyStatusCancelled => 'cancelled before sending';

  @override
  String get historyStatusSafe => 'marked safe';

  @override
  String historyContacts(int count) {
    return 'Contacts: $count';
  }

  @override
  String historyRepeats(int count) {
    return 'Repeat messages: $count';
  }

  @override
  String get sosSettingsTitle => 'SOS options';

  @override
  String get sosSirenTitle => 'Siren while SOS is active';

  @override
  String get sosSirenSubtitle => 'Plays the alarm sound and vibrates until you mark yourself safe. Needs the app to stay open.';

  @override
  String get sosRepeatTitle => 'Repeat message';

  @override
  String get sosRepeatSubtitle => 'Opens a reminder message to your contacts on this schedule while you are not safe.';

  @override
  String get sosRepeatOff => 'Off';

  @override
  String sosRepeatEvery(int minutes) {
    return 'Every $minutes min';
  }

  @override
  String get sosRepeatLimitNote => 'Repeats stop after 6 messages or as soon as you mark yourself safe. Each repeat also needs you to press Send.';

  @override
  String get shakeTitle => 'Shake 3 times to start SOS';

  @override
  String get shakeSubtitle => 'Works only while Suraksha is open on screen. The 5-second cancel screen still appears, so a bump does not send anything.';

  @override
  String get shakeUnsupported => 'This phone does not seem to have a motion sensor.';

  @override
  String sosRepeatNext(String time) {
    return 'Next repeat message at $time';
  }

  @override
  String get sosSirenOn => 'Siren is playing. Mark yourself safe to stop it.';

  @override
  String get homeHistorySubtitle => 'SOS events saved on this phone';
}
