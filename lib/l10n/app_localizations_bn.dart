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
  String get walkReminderTitle => 'আপনি কি নিরাপদ?';

  @override
  String get walkReminderBody =>
      'আপনার সেফ ওয়াকের সময় শেষ। এখনই সুরক্ষা খুলুন। বাতিল না করলে SOS বার্তা তৈরি হবে।';

  @override
  String get reminderRationaleTitle => 'সময় শেষ হলে মনে করিয়ে দেব?';

  @override
  String get reminderRationaleBody =>
      'সেফ ওয়াক শেষ হলে সুরক্ষা অ্যাপ বন্ধ থাকলেও নোটিফিকেশন দেখাতে পারে। এটি ছাড়া অ্যাপ আবার না খোলা পর্যন্ত কিছুই হবে না।';

  @override
  String get homeHealthSubtitle => 'সতর্কতা সচল রাখার সেটিংস দেখুন';

  @override
  String get healthTitle => 'সুরক্ষা সচল রাখুন';

  @override
  String get healthIntro =>
      'কিছু ফোন ব্যাটারি বাঁচাতে ব্যাকগ্রাউন্ডে অ্যাপ বন্ধ করে দেয়। এই যাচাইগুলো প্রয়োজনের সময় সুরক্ষা চালু রাখতে সাহায্য করে।';

  @override
  String get healthLocation => 'লোকেশনের অনুমতি';

  @override
  String get healthNotifications => 'নোটিফিকেশন';

  @override
  String get healthOk => 'চালু';

  @override
  String get healthNeedsAttention => 'মনোযোগ দিন';

  @override
  String get healthBatteryTitle => 'আপনার ফোনের ব্যাটারি সেটিংস';

  @override
  String get healthStepsNote =>
      'মেনুর নাম ফোনের মডেল ও Android সংস্করণ অনুযায়ী আলাদা হতে পারে।';

  @override
  String get healthStepsGeneric =>
      'সেটিংস → অ্যাপস → সুরক্ষা → ব্যাটারি → আনরেস্ট্রিক্টেড (বা কোনো নিষেধাজ্ঞা নেই) বেছে নিন।';

  @override
  String get healthStepsXiaomi =>
      'সেটিংস → অ্যাপস → অ্যাপ ম্যানেজ → সুরক্ষা → অটোস্টার্ট চালু করুন, তারপর ব্যাটারি সেভার → কোনো নিষেধাজ্ঞা নেই।';

  @override
  String get healthStepsSamsung =>
      'সেটিংস → অ্যাপস → সুরক্ষা → ব্যাটারি → আনরেস্ট্রিক্টেড। এছাড়া সুরক্ষার জন্য অব্যবহৃত অ্যাপ ঘুম পাড়ান বন্ধ করুন।';

  @override
  String get healthStepsVivoOppo =>
      'সেটিংস → ব্যাটারি (বা অ্যাপ ব্যাটারি ম্যানেজমেন্ট) → সুরক্ষা → ব্যাকগ্রাউন্ড কার্যকলাপের অনুমতি দিন। দেখতে পেলে সুরক্ষার জন্য অটো-লঞ্চ বা অটোস্টার্টও চালু করুন।';

  @override
  String get settingsSiren => 'SOS-এর সময় জোরালো সাইরেন';

  @override
  String get settingsSirenHelp =>
      'SOS শুরু হলে জোরালো অ্যালার্ম বাজায়। শব্দ করলে আপনার ঝুঁকি হতে পারলে এটি বন্ধ রাখুন।';

  @override
  String get sirenIsOn => 'সাইরেন চালু আছে';

  @override
  String get turnSirenOff => 'সাইরেন বন্ধ করুন';

  @override
  String get turnSirenOn => 'সাইরেন চালু করুন';
}
