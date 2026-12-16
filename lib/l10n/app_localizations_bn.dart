// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Suraksha';

  @override
  String get sosButtonLabel => 'SOS';

  @override
  String get sosHoldHint => 'SOS পাঠাতে বোতামটি ১ সেকেন্ড চেপে ধরে রাখুন';

  @override
  String get sosTapNote => 'শুধু ছুঁলে কিছু পাঠানো হবে না।';

  @override
  String get call112 => '112-এ কল করুন';

  @override
  String get call112Note => 'ফোন ডায়ালার খুলবে। সেখানে কল বোতাম চাপুন।';

  @override
  String get setupTitle => 'সেটআপ সম্পূর্ণ করুন';

  @override
  String get setupAddContact => 'জরুরি যোগাযোগ যোগ করুন';

  @override
  String get setupAddName => 'আপনার নাম যোগ করুন';

  @override
  String get setupAllowLocation => 'SOS-এর জন্য লোকেশনের অনুমতি দিন';

  @override
  String get locationRationaleTitle =>
      'জরুরি অবস্থায় আপনার লোকেশন শেয়ার করবেন?';

  @override
  String get locationRationaleBody =>
      'সুরক্ষা আপনার লোকেশন শুধু তখনই ব্যবহার করে যখন আপনি SOS পাঠান বা সেফ ওয়াক শুরু করেন, যাতে আপনার যোগাযোগরা আপনাকে খুঁজে পায়। আপনি যেকোনো সময় Android সেটিংসে এটি বদলাতে পারেন।';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get notNow => 'এখন নয়';

  @override
  String get locationBlocked =>
      'সুরক্ষার জন্য লোকেশন বন্ধ আছে। অনুমতি দিতে Android সেটিংস খুলুন।';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get contactsTitle => 'জরুরি যোগাযোগ';

  @override
  String contactsSubtitle(int count) {
    return '$countটি যোগ করা হয়েছে';
  }

  @override
  String get addContact => 'যোগাযোগ যোগ করুন';

  @override
  String get contactName => 'নাম';

  @override
  String get contactPhone => 'মোবাইল নম্বর';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get cancel => 'বাতিল করুন';

  @override
  String get remove => 'সরান';

  @override
  String get contactsEmpty =>
      'এখনও কোনো জরুরি যোগাযোগ নেই। এমন কাউকে যোগ করুন যিনি আপনাকে সাহায্য করতে পারবেন।';

  @override
  String get errorNameRequired => 'অনুগ্রহ করে নাম লিখুন।';

  @override
  String get errorInvalidPhone => 'সঠিক মোবাইল নম্বর লিখুন।';

  @override
  String get errorDuplicate => 'এই নম্বরটি আগেই যোগ করা হয়েছে।';

  @override
  String errorLimitReached(int max) {
    return 'এখন আপনি সর্বোচ্চ $maxটি যোগাযোগ যোগ করতে পারবেন।';
  }

  @override
  String removeContactTitle(String name) {
    return '$name-কে সরাবেন?';
  }

  @override
  String get homeSafeWalkSubtitle => 'নিরাপত্তা টাইমার নিয়ে হাঁটুন';

  @override
  String get safeWalkTitle => 'সেফ ওয়াক';

  @override
  String get safeWalkIntro =>
      'টাইমার সেট করুন। টাইমার শেষ হওয়ার আগে নিজেকে নিরাপদ চিহ্নিত না করলে সুরক্ষা আপনার বেছে নেওয়া যোগাযোগকে SOS পাঠানো শুরু করবে।';

  @override
  String get safeWalkDuration => 'আপনি কতক্ষণ হাঁটবেন?';

  @override
  String minutesOption(int count) {
    return '$count মিনিট';
  }

  @override
  String get safeWalkDestination => 'গন্তব্য (ঐচ্ছিক)';

  @override
  String get safeWalkChooseContact => 'কাকে জানানো হবে?';

  @override
  String get safeWalkStart => 'সেফ ওয়াক শুরু করুন';

  @override
  String get safeWalkNeedContact => 'আগে একটি জরুরি যোগাযোগ যোগ করুন।';

  @override
  String get safeWalkActiveTitle => 'সেফ ওয়াক চলছে';

  @override
  String get safeWalkTimeLeft => 'বাকি সময়';

  @override
  String safeWalkGoingTo(String destination) {
    return '$destination-এ যাচ্ছেন';
  }

  @override
  String safeWalkAlerting(String name) {
    return '$name-কে জানানো হবে';
  }

  @override
  String get safeWalkImSafe => 'আমি নিরাপদে পৌঁছেছি';

  @override
  String get safeWalkExtend => '১৫ মিনিট বাড়ান';

  @override
  String get safeWalkKeepOpen =>
      'হাঁটার সময় সুরক্ষা অ্যাপ খোলা রাখুন। এই প্রাথমিক সংস্করণে Android অ্যাপ বন্ধ করে দিলে সতর্কবার্তা যাবে না।';

  @override
  String get safeWalkTimedOut => 'সময় শেষ। SOS শুরু করা হয়েছে।';

  @override
  String safeWalkBanner(String time) {
    return 'সেফ ওয়াক চালু · $time বাকি';
  }

  @override
  String sosCountdownTitle(int seconds) {
    return '$seconds সেকেন্ডে SOS পাঠানো হবে';
  }

  @override
  String get sosCancelFalseAlarm => 'বাতিল করুন – ভুল করে চাপা হয়েছে';

  @override
  String get sosWorkingTitle => 'আপনার SOS তৈরি হচ্ছে';

  @override
  String get sosStepSaved => 'SOS এই ফোনে সংরক্ষিত হয়েছে';

  @override
  String get sosStepLocation => 'লোকেশন';

  @override
  String get sosStepBattery => 'ব্যাটারি';

  @override
  String get sosStepMessage => 'বার্তা তৈরি';

  @override
  String get sosStepComposer => 'মেসেজিং অ্যাপ খোলা হয়েছে';

  @override
  String get statusPending => 'অপেক্ষা';

  @override
  String get statusWorking => 'চলছে…';

  @override
  String get statusDone => 'সম্পন্ন';

  @override
  String get statusSkipped => 'বাদ দেওয়া হয়েছে';

  @override
  String get statusFailed => 'পাওয়া যায়নি';

  @override
  String locLive(int meters) {
    return 'বর্তমান লোকেশন, নির্ভুলতা প্রায় $meters মি';
  }

  @override
  String locLastKnown(String time) {
    return '$time-এর শেষ জানা লোকেশন। এটি পুরোনো হতে পারে।';
  }

  @override
  String get locUnavailable => 'লোকেশন পাওয়া যায়নি';

  @override
  String get locDenied => 'লোকেশনের অনুমতি বন্ধ';

  @override
  String get locServiceOff => 'এই ফোনে লোকেশন বন্ধ আছে';

  @override
  String batteryValue(int percent) {
    return '$percent% ব্যাটারি';
  }

  @override
  String get batteryUnavailable => 'ব্যাটারির মাত্রা পাওয়া যায়নি';

  @override
  String get sosFinishedTitle => 'আপনার SOS বার্তা তৈরি';

  @override
  String get sosFinishedNote =>
      'আপনার মেসেজিং অ্যাপে পাঠান চাপুন। বার্তা পাঠানো বা পৌঁছানো হয়েছে কি না, সুরক্ষা তা নিশ্চিত করতে পারে না।';

  @override
  String get sosNoContacts =>
      'কোনো জরুরি যোগাযোগ নেই। 112-এ কল করুন বা যোগাযোগ যোগ করুন।';

  @override
  String get sosComposerFailed =>
      'মেসেজিং অ্যাপ খোলা যায়নি। 112-এ কল করুন বা সরাসরি কারও সঙ্গে যোগাযোগ করুন।';

  @override
  String get openMessageAgain => 'বার্তাটি আবার খুলুন';

  @override
  String get imSafe => 'আমি নিরাপদ';

  @override
  String get sosSafeReady =>
      'নিরাপদ থাকার বার্তা তৈরি। আপনার মেসেজিং অ্যাপে পাঠান চাপুন।';

  @override
  String get sosMarkedSafe => 'নিরাপদ হিসেবে চিহ্নিত';

  @override
  String get done => 'ঠিক আছে';

  @override
  String get sosCancelledTitle => 'SOS বাতিল করা হয়েছে';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get yourNameHelp => 'SOS বার্তায় ব্যবহার করা হয়';

  @override
  String get saved => 'সংরক্ষিত';

  @override
  String get language => 'ভাষা';

  @override
  String get languageSystem => 'ফোনের ডিফল্ট';

  @override
  String get eraseData => 'এই ফোনের ডেটা মুছুন';

  @override
  String get eraseConfirmTitle => 'সব ডেটা মুছবেন?';

  @override
  String get eraseConfirmBody =>
      'এতে আপনার নাম, যোগাযোগ ও SOS ইতিহাস এই ফোন থেকে মুছে যাবে।';

  @override
  String get erased => 'ডেটা মুছে ফেলা হয়েছে';

  @override
  String versionLabel(String version) {
    return 'সংস্করণ $version';
  }

  @override
  String get madeInKolkata => 'কলকাতায় তৈরি';

  @override
  String get goodToKnowTitle => 'জানা দরকার';

  @override
  String get goodToKnowBody =>
      'সুরক্ষা আপনাকে দ্রুত পরিবারের কাছে পৌঁছাতে সাহায্য করে, কিন্তু এটি জরুরি পরিষেবার বিকল্প নয়। বার্তা পাঠাতে মোবাইল পরিষেবা লাগে এবং তা দেরিতে পৌঁছাতে বা ব্যর্থ হতে পারে। লোকেশন GPS ও ফোনের সেটিংসের উপর নির্ভর করে।';

  @override
  String get historyTitle => 'SOS ইতিহাস';

  @override
  String get historyEmpty => 'এখনও কোনো SOS নেই। আপনি শুরু করা ইভেন্ট এই ফোনে সংরক্ষিত হয়।';

  @override
  String historyTriggerLabel(String trigger) {
    return 'যেভাবে শুরু: $trigger';
  }

  @override
  String get historyTriggerLongPress => 'SOS বোতাম';

  @override
  String get historyTriggerSafeWalk => 'সেফ ওয়াকের সময় শেষ';

  @override
  String get historyTriggerShake => 'ফোন ঝাঁকানো';

  @override
  String get historyStatusCountdown => 'কাউন্টডাউন, পাঠানো হয়নি';

  @override
  String get historyStatusRunning => 'প্রস্তুত হচ্ছে';

  @override
  String get historyStatusComposerOpened => 'বার্তা তৈরি, পাঠানো নিশ্চিত নয়';

  @override
  String get historyStatusComposerFailed => 'মেসেজিং অ্যাপ খোলেনি';

  @override
  String get historyStatusNoContacts => 'কোনো যোগাযোগ যোগ করা হয়নি';

  @override
  String get historyStatusCancelled => 'পাঠানোর আগে বাতিল';

  @override
  String get historyStatusSafe => 'নিরাপদ হিসেবে চিহ্নিত';

  @override
  String historyContacts(int count) {
    return 'যোগাযোগ: $count';
  }

  @override
  String historyRepeats(int count) {
    return 'পুনরাবৃত্ত বার্তা: $count';
  }

  @override
  String get sosSettingsTitle => 'SOS বিকল্প';

  @override
  String get sosSirenTitle => 'SOS চালু থাকলে সাইরেন';

  @override
  String get sosSirenSubtitle => 'আপনি নিরাপদ হিসেবে চিহ্নিত না করা পর্যন্ত অ্যালার্ম বাজে ও ফোন কাঁপে। অ্যাপ খোলা থাকা দরকার।';

  @override
  String get sosRepeatTitle => 'বার্তা পুনরাবৃত্তি';

  @override
  String get sosRepeatSubtitle => 'আপনি নিরাপদ না হওয়া পর্যন্ত এই সময়পর্বে যোগাযোগদের জন্য মনে করিয়ে দেওয়ার বার্তা খোলে।';

  @override
  String get sosRepeatOff => 'বন্ধ';

  @override
  String sosRepeatEvery(int minutes) {
    return 'প্রতি $minutes মিনিটে';
  }

  @override
  String get sosRepeatLimitNote => '৬টি বার্তার পরে বা আপনি নিরাপদ হিসেবে চিহ্নিত করলেই পুনরাবৃত্তি থেমে যায়। প্রতিটি বার্তায় পাঠান চাপতে হয়।';

  @override
  String get shakeTitle => 'SOS শুরু করতে 3 বার ঝাঁকান';

  @override
  String get shakeSubtitle => 'এটি কেবল তখনই কাজ করে যখন সুরক্ষা স্ক্রিনে খোলা থাকে। ৫ সেকেন্ডের বাতিল স্ক্রিন তবুও আসে, তাই ধাক্কা লাগলে কিছু পাঠানো হয় না।';

  @override
  String get shakeUnsupported => 'এই ফোনে মোশন সেন্সর নেই বলে মনে হচ্ছে।';

  @override
  String sosRepeatNext(String time) {
    return 'পরবর্তী পুনরাবৃত্ত বার্তা $time-এ';
  }

  @override
  String get sosSirenOn => 'সাইরেন বাজছে। থামাতে নিরাপদ হিসেবে চিহ্নিত করুন।';

  @override
  String get homeHistorySubtitle => 'এই ফোনে সংরক্ষিত SOS ইভেন্ট';
}
