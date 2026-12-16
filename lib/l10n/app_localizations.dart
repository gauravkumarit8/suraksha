import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Suraksha'**
  String get appTitle;

  /// No description provided for @sosButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButtonLabel;

  /// No description provided for @sosHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Press and hold for 1 second to send an SOS'**
  String get sosHoldHint;

  /// No description provided for @sosTapNote.
  ///
  /// In en, this message translates to:
  /// **'A quick tap does not send anything.'**
  String get sosTapNote;

  /// No description provided for @call112.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get call112;

  /// No description provided for @call112Note.
  ///
  /// In en, this message translates to:
  /// **'Opens the phone dialer. Press the call button there.'**
  String get call112Note;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get setupTitle;

  /// No description provided for @setupAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add an emergency contact'**
  String get setupAddContact;

  /// No description provided for @setupAddName.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get setupAddName;

  /// No description provided for @setupAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location for SOS'**
  String get setupAllowLocation;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your location in an emergency?'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Suraksha uses your location only when you send an SOS or start a Safe Walk, so your contacts can find you. You can change this any time in Android settings.'**
  String get locationRationaleBody;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for Suraksha. Open Android settings to allow it.'**
  String get locationBlocked;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @contactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get contactsTitle;

  /// No description provided for @contactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String contactsSubtitle(int count);

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get contactPhone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @contactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No emergency contacts yet. Add someone who can help you.'**
  String get contactsEmpty;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get errorNameRequired;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number.'**
  String get errorInvalidPhone;

  /// No description provided for @errorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This number is already added.'**
  String get errorDuplicate;

  /// No description provided for @errorLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} contacts for now.'**
  String errorLimitReached(int max);

  /// No description provided for @removeContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeContactTitle(String name);

  /// No description provided for @homeSafeWalkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Walk with a safety timer'**
  String get homeSafeWalkSubtitle;

  /// No description provided for @safeWalkTitle.
  ///
  /// In en, this message translates to:
  /// **'Safe Walk'**
  String get safeWalkTitle;

  /// No description provided for @safeWalkIntro.
  ///
  /// In en, this message translates to:
  /// **'Set a timer. If you do not mark yourself safe before it ends, Suraksha starts an SOS to your chosen contact.'**
  String get safeWalkIntro;

  /// No description provided for @safeWalkDuration.
  ///
  /// In en, this message translates to:
  /// **'How long will you be walking?'**
  String get safeWalkDuration;

  /// No description provided for @minutesOption.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesOption(int count);

  /// No description provided for @safeWalkDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination (optional)'**
  String get safeWalkDestination;

  /// No description provided for @safeWalkChooseContact.
  ///
  /// In en, this message translates to:
  /// **'Who should be alerted?'**
  String get safeWalkChooseContact;

  /// No description provided for @safeWalkStart.
  ///
  /// In en, this message translates to:
  /// **'Start Safe Walk'**
  String get safeWalkStart;

  /// No description provided for @safeWalkNeedContact.
  ///
  /// In en, this message translates to:
  /// **'Add an emergency contact first.'**
  String get safeWalkNeedContact;

  /// No description provided for @safeWalkActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Safe Walk in progress'**
  String get safeWalkActiveTitle;

  /// No description provided for @safeWalkTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get safeWalkTimeLeft;

  /// No description provided for @safeWalkGoingTo.
  ///
  /// In en, this message translates to:
  /// **'Going to {destination}'**
  String safeWalkGoingTo(String destination);

  /// No description provided for @safeWalkAlerting.
  ///
  /// In en, this message translates to:
  /// **'Will alert {name}'**
  String safeWalkAlerting(String name);

  /// No description provided for @safeWalkImSafe.
  ///
  /// In en, this message translates to:
  /// **'I reached safely'**
  String get safeWalkImSafe;

  /// No description provided for @safeWalkExtend.
  ///
  /// In en, this message translates to:
  /// **'Add 15 minutes'**
  String get safeWalkExtend;

  /// No description provided for @safeWalkKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep Suraksha open during your walk. This early version cannot raise the alert if Android closes the app.'**
  String get safeWalkKeepOpen;

  /// No description provided for @safeWalkTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Time is up. An SOS has been started.'**
  String get safeWalkTimedOut;

  /// No description provided for @safeWalkBanner.
  ///
  /// In en, this message translates to:
  /// **'Safe Walk active · {time} left'**
  String safeWalkBanner(String time);

  /// No description provided for @sosCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending SOS in {seconds}'**
  String sosCountdownTitle(int seconds);

  /// No description provided for @sosCancelFalseAlarm.
  ///
  /// In en, this message translates to:
  /// **'Cancel – false alarm'**
  String get sosCancelFalseAlarm;

  /// No description provided for @sosWorkingTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing your SOS'**
  String get sosWorkingTitle;

  /// No description provided for @sosStepSaved.
  ///
  /// In en, this message translates to:
  /// **'SOS saved on this phone'**
  String get sosStepSaved;

  /// No description provided for @sosStepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get sosStepLocation;

  /// No description provided for @sosStepBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get sosStepBattery;

  /// No description provided for @sosStepMessage.
  ///
  /// In en, this message translates to:
  /// **'Message prepared'**
  String get sosStepMessage;

  /// No description provided for @sosStepComposer.
  ///
  /// In en, this message translates to:
  /// **'Messaging app opened'**
  String get sosStepComposer;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusPending;

  /// No description provided for @statusWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get statusWorking;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get statusSkipped;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get statusFailed;

  /// No description provided for @locLive.
  ///
  /// In en, this message translates to:
  /// **'Current location, accuracy about {meters} m'**
  String locLive(int meters);

  /// No description provided for @locLastKnown.
  ///
  /// In en, this message translates to:
  /// **'Last known location from {time}. It may be out of date.'**
  String locLastKnown(String time);

  /// No description provided for @locUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location not available'**
  String get locUnavailable;

  /// No description provided for @locDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off'**
  String get locDenied;

  /// No description provided for @locServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone'**
  String get locServiceOff;

  /// No description provided for @batteryValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% battery'**
  String batteryValue(int percent);

  /// No description provided for @batteryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Battery level not available'**
  String get batteryUnavailable;

  /// No description provided for @sosFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your SOS message is ready'**
  String get sosFinishedTitle;

  /// No description provided for @sosFinishedNote.
  ///
  /// In en, this message translates to:
  /// **'Press Send in your messaging app. Suraksha cannot confirm that the message was sent or delivered.'**
  String get sosFinishedNote;

  /// No description provided for @sosNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No emergency contacts are set. Call 112 or add a contact.'**
  String get sosNoContacts;

  /// No description provided for @sosComposerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open a messaging app. Call 112 or contact someone directly.'**
  String get sosComposerFailed;

  /// No description provided for @openMessageAgain.
  ///
  /// In en, this message translates to:
  /// **'Open message again'**
  String get openMessageAgain;

  /// No description provided for @imSafe.
  ///
  /// In en, this message translates to:
  /// **'I am safe'**
  String get imSafe;

  /// No description provided for @sosSafeReady.
  ///
  /// In en, this message translates to:
  /// **'Safe message ready. Press Send in your messaging app.'**
  String get sosSafeReady;

  /// No description provided for @sosMarkedSafe.
  ///
  /// In en, this message translates to:
  /// **'Marked as safe'**
  String get sosMarkedSafe;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @sosCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS cancelled'**
  String get sosCancelledTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Used in SOS messages'**
  String get yourNameHelp;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone default'**
  String get languageSystem;

  /// No description provided for @eraseData.
  ///
  /// In en, this message translates to:
  /// **'Erase data on this phone'**
  String get eraseData;

  /// No description provided for @eraseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase all data?'**
  String get eraseConfirmTitle;

  /// No description provided for @eraseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your name, contacts and SOS history from this phone.'**
  String get eraseConfirmBody;

  /// No description provided for @erased.
  ///
  /// In en, this message translates to:
  /// **'Data erased'**
  String get erased;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @madeInKolkata.
  ///
  /// In en, this message translates to:
  /// **'Made in Kolkata'**
  String get madeInKolkata;

  /// No description provided for @goodToKnowTitle.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get goodToKnowTitle;

  /// No description provided for @goodToKnowBody.
  ///
  /// In en, this message translates to:
  /// **'Suraksha helps you reach your family quickly, but it does not replace emergency services. Messages need mobile service and can be delayed or fail. Location depends on GPS and phone settings.'**
  String get goodToKnowBody;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS history'**

  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No SOS yet. Events you start are saved on this phone.'**

  String get historyEmpty;

  /// No description provided for @historyTriggerLabel.
  ///
  /// In en, this message translates to:
  /// **'Started by: {trigger}'**

  String historyTriggerLabel(String trigger);

  /// No description provided for @historyTriggerLongPress.
  ///
  /// In en, this message translates to:
  /// **'SOS button'**

  String get historyTriggerLongPress;

  /// No description provided for @historyTriggerSafeWalk.
  ///
  /// In en, this message translates to:
  /// **'Safe Walk timeout'**

  String get historyTriggerSafeWalk;

  /// No description provided for @historyTriggerShake.
  ///
  /// In en, this message translates to:
  /// **'Phone shake'**

  String get historyTriggerShake;

  /// No description provided for @historyStatusCountdown.
  ///
  /// In en, this message translates to:
  /// **'countdown, not sent'**

  String get historyStatusCountdown;

  /// No description provided for @historyStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'preparing'**

  String get historyStatusRunning;

  /// No description provided for @historyStatusComposerOpened.
  ///
  /// In en, this message translates to:
  /// **'message ready, not confirmed sent'**

  String get historyStatusComposerOpened;

  /// No description provided for @historyStatusComposerFailed.
  ///
  /// In en, this message translates to:
  /// **'messaging app did not open'**

  String get historyStatusComposerFailed;

  /// No description provided for @historyStatusNoContacts.
  ///
  /// In en, this message translates to:
  /// **'no contacts set'**

  String get historyStatusNoContacts;

  /// No description provided for @historyStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled before sending'**

  String get historyStatusCancelled;

  /// No description provided for @historyStatusSafe.
  ///
  /// In en, this message translates to:
  /// **'marked safe'**

  String get historyStatusSafe;

  /// No description provided for @historyContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts: {count}'**

  String historyContacts(int count);

  /// No description provided for @historyRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeat messages: {count}'**

  String historyRepeats(int count);

  /// No description provided for @sosSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS options'**

  String get sosSettingsTitle;

  /// No description provided for @sosSirenTitle.
  ///
  /// In en, this message translates to:
  /// **'Siren while SOS is active'**

  String get sosSirenTitle;

  /// No description provided for @sosSirenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plays the alarm sound and vibrates until you mark yourself safe. Needs the app to stay open.'**

  String get sosSirenSubtitle;

  /// No description provided for @sosRepeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat message'**

  String get sosRepeatTitle;

  /// No description provided for @sosRepeatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens a reminder message to your contacts on this schedule while you are not safe.'**

  String get sosRepeatSubtitle;

  /// No description provided for @sosRepeatOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**

  String get sosRepeatOff;

  /// No description provided for @sosRepeatEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min'**

  String sosRepeatEvery(int minutes);

  /// No description provided for @sosRepeatLimitNote.
  ///
  /// In en, this message translates to:
  /// **'Repeats stop after 6 messages or as soon as you mark yourself safe. Each repeat also needs you to press Send.'**

  String get sosRepeatLimitNote;

  /// No description provided for @shakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shake 3 times to start SOS'**

  String get shakeTitle;

  /// No description provided for @shakeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Works only while Suraksha is open on screen. The 5-second cancel screen still appears, so a bump does not send anything.'**

  String get shakeSubtitle;

  /// No description provided for @shakeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone does not seem to have a motion sensor.'**

  String get shakeUnsupported;

  /// No description provided for @sosRepeatNext.
  ///
  /// In en, this message translates to:
  /// **'Next repeat message at {time}'**

  String sosRepeatNext(String time);

  /// No description provided for @sosSirenOn.
  ///
  /// In en, this message translates to:
  /// **'Siren is playing. Mark yourself safe to stop it.'**

  String get sosSirenOn;

  /// No description provided for @homeHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'SOS events saved on this phone'**

  String get homeHistorySubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
