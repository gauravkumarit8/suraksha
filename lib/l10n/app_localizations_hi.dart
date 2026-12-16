// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Suraksha';

  @override
  String get sosButtonLabel => 'SOS';

  @override
  String get sosHoldHint => 'SOS भेजने के लिए बटन को 1 सेकंड तक दबाकर रखें';

  @override
  String get sosTapNote => 'जल्दी से छूने पर कुछ नहीं भेजा जाएगा।';

  @override
  String get call112 => '112 पर कॉल करें';

  @override
  String get call112Note => 'फ़ोन डायलर खुलेगा। वहाँ कॉल बटन दबाएँ।';

  @override
  String get setupTitle => 'सेटअप पूरा करें';

  @override
  String get setupAddContact => 'आपातकालीन संपर्क जोड़ें';

  @override
  String get setupAddName => 'अपना नाम जोड़ें';

  @override
  String get setupAllowLocation => 'SOS के लिए लोकेशन की अनुमति दें';

  @override
  String get locationRationaleTitle => 'आपात स्थिति में अपनी लोकेशन साझा करें?';

  @override
  String get locationRationaleBody =>
      'सुरक्षा आपकी लोकेशन केवल तब इस्तेमाल करता है जब आप SOS भेजते हैं या सेफ वॉक शुरू करते हैं, ताकि आपके संपर्क आपको ढूँढ सकें। आप इसे कभी भी Android सेटिंग्स में बदल सकते हैं।';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get locationBlocked =>
      'सुरक्षा के लिए लोकेशन बंद है। अनुमति देने के लिए Android सेटिंग्स खोलें।';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get contactsTitle => 'आपातकालीन संपर्क';

  @override
  String contactsSubtitle(int count) {
    return '$count जोड़े गए';
  }

  @override
  String get addContact => 'संपर्क जोड़ें';

  @override
  String get contactName => 'नाम';

  @override
  String get contactPhone => 'मोबाइल नंबर';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get contactsEmpty =>
      'अभी कोई आपातकालीन संपर्क नहीं है। ऐसा व्यक्ति जोड़ें जो आपकी मदद कर सके।';

  @override
  String get errorNameRequired => 'कृपया नाम दर्ज करें।';

  @override
  String get errorInvalidPhone => 'सही मोबाइल नंबर दर्ज करें।';

  @override
  String get errorDuplicate => 'यह नंबर पहले से जुड़ा है।';

  @override
  String errorLimitReached(int max) {
    return 'अभी आप अधिकतम $max संपर्क जोड़ सकते हैं।';
  }

  @override
  String removeContactTitle(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get homeSafeWalkSubtitle => 'सेफ्टी टाइमर के साथ चलें';

  @override
  String get safeWalkTitle => 'सेफ वॉक';

  @override
  String get safeWalkIntro =>
      'टाइमर सेट करें। अगर टाइमर खत्म होने से पहले आप खुद को सुरक्षित चिह्नित नहीं करते, तो सुरक्षा आपके चुने हुए संपर्क को SOS भेजना शुरू करेगा।';

  @override
  String get safeWalkDuration => 'आप कितनी देर चलेंगे?';

  @override
  String minutesOption(int count) {
    return '$count मिनट';
  }

  @override
  String get safeWalkDestination => 'गंतव्य (वैकल्पिक)';

  @override
  String get safeWalkChooseContact => 'किसे सूचित किया जाए?';

  @override
  String get safeWalkStart => 'सेफ वॉक शुरू करें';

  @override
  String get safeWalkNeedContact => 'पहले एक आपातकालीन संपर्क जोड़ें।';

  @override
  String get safeWalkActiveTitle => 'सेफ वॉक जारी है';

  @override
  String get safeWalkTimeLeft => 'बचा हुआ समय';

  @override
  String safeWalkGoingTo(String destination) {
    return '$destination जा रहे हैं';
  }

  @override
  String safeWalkAlerting(String name) {
    return '$name को सूचित किया जाएगा';
  }

  @override
  String get safeWalkImSafe => 'मैं सुरक्षित पहुँच गया/गई';

  @override
  String get safeWalkExtend => '15 मिनट बढ़ाएँ';

  @override
  String get safeWalkKeepOpen =>
      'चलते समय सुरक्षा ऐप खुला रखें। इस शुरुआती संस्करण में अगर Android ऐप बंद कर दे तो अलर्ट नहीं जाएगा।';

  @override
  String get safeWalkTimedOut => 'समय पूरा हुआ। SOS शुरू कर दिया गया है।';

  @override
  String safeWalkBanner(String time) {
    return 'सेफ वॉक चालू · $time बाकी';
  }

  @override
  String sosCountdownTitle(int seconds) {
    return '$seconds सेकंड में SOS भेजा जाएगा';
  }

  @override
  String get sosCancelFalseAlarm => 'रद्द करें – गलती से दबा';

  @override
  String get sosWorkingTitle => 'आपका SOS तैयार हो रहा है';

  @override
  String get sosStepSaved => 'SOS इस फ़ोन में सहेजा गया';

  @override
  String get sosStepLocation => 'लोकेशन';

  @override
  String get sosStepBattery => 'बैटरी';

  @override
  String get sosStepMessage => 'संदेश तैयार';

  @override
  String get sosStepComposer => 'मैसेजिंग ऐप खुला';

  @override
  String get statusPending => 'प्रतीक्षा';

  @override
  String get statusWorking => 'चल रहा है…';

  @override
  String get statusDone => 'पूरा';

  @override
  String get statusSkipped => 'छोड़ा गया';

  @override
  String get statusFailed => 'उपलब्ध नहीं';

  @override
  String locLive(int meters) {
    return 'वर्तमान लोकेशन, सटीकता लगभग $meters मी';
  }

  @override
  String locLastKnown(String time) {
    return '$time की आखिरी ज्ञात लोकेशन। यह पुरानी हो सकती है।';
  }

  @override
  String get locUnavailable => 'लोकेशन उपलब्ध नहीं';

  @override
  String get locDenied => 'लोकेशन की अनुमति बंद है';

  @override
  String get locServiceOff => 'इस फ़ोन में लोकेशन बंद है';

  @override
  String batteryValue(int percent) {
    return '$percent% बैटरी';
  }

  @override
  String get batteryUnavailable => 'बैटरी स्तर उपलब्ध नहीं';

  @override
  String get sosFinishedTitle => 'आपका SOS संदेश तैयार है';

  @override
  String get sosFinishedNote =>
      'अपने मैसेजिंग ऐप में भेजें दबाएँ। सुरक्षा यह पुष्टि नहीं कर सकता कि संदेश भेजा गया या पहुँचा।';

  @override
  String get sosNoContacts =>
      'कोई आपातकालीन संपर्क नहीं है। 112 पर कॉल करें या संपर्क जोड़ें।';

  @override
  String get sosComposerFailed =>
      'मैसेजिंग ऐप नहीं खुल सका। 112 पर कॉल करें या किसी से सीधे संपर्क करें।';

  @override
  String get openMessageAgain => 'संदेश फिर से खोलें';

  @override
  String get imSafe => 'मैं सुरक्षित हूँ';

  @override
  String get sosSafeReady =>
      'सुरक्षित होने का संदेश तैयार है। अपने मैसेजिंग ऐप में भेजें दबाएँ।';

  @override
  String get sosMarkedSafe => 'सुरक्षित चिह्नित';

  @override
  String get done => 'ठीक है';

  @override
  String get sosCancelledTitle => 'SOS रद्द किया गया';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get yourName => 'आपका नाम';

  @override
  String get yourNameHelp => 'SOS संदेशों में इस्तेमाल होता है';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get language => 'भाषा';

  @override
  String get languageSystem => 'फ़ोन की डिफ़ॉल्ट';

  @override
  String get eraseData => 'इस फ़ोन का डेटा मिटाएँ';

  @override
  String get eraseConfirmTitle => 'सारा डेटा मिटाएँ?';

  @override
  String get eraseConfirmBody =>
      'इससे आपका नाम, संपर्क और SOS इतिहास इस फ़ोन से हट जाएगा।';

  @override
  String get erased => 'डेटा मिटाया गया';

  @override
  String versionLabel(String version) {
    return 'संस्करण $version';
  }

  @override
  String get madeInKolkata => 'कोलकाता में बना';

  @override
  String get goodToKnowTitle => 'जानने योग्य बातें';

  @override
  String get goodToKnowBody =>
      'सुरक्षा आपको परिवार तक जल्दी पहुँचने में मदद करता है, लेकिन यह आपातकालीन सेवाओं का विकल्प नहीं है। संदेशों के लिए मोबाइल सेवा चाहिए और वे देर से पहुँच सकते हैं या विफल हो सकते हैं। लोकेशन GPS और फ़ोन की सेटिंग्स पर निर्भर करती है।';

  @override
  String get historyTitle => 'SOS इतिहास';

  @override
  String get historyEmpty => 'अभी कोई SOS नहीं। आपके शुरू किए गए इवेंट इस फ़ोन में सहेजे जाते हैं।';

  @override
  String historyTriggerLabel(String trigger) {
    return 'किस कारण से: $trigger';
  }

  @override
  String get historyTriggerLongPress => 'SOS बटन';

  @override
  String get historyTriggerSafeWalk => 'सेफ वॉक का समय पूरा होना';

  @override
  String get historyTriggerShake => 'फ़ोन हिलाना';

  @override
  String get historyStatusCountdown => 'काउंटडाउन, भेजा नहीं गया';

  @override
  String get historyStatusRunning => 'तैयार हो रहा है';

  @override
  String get historyStatusComposerOpened => 'संदेश तैयार, भेजा जाना पुष्ट नहीं';

  @override
  String get historyStatusComposerFailed => 'मैसेजिंग ऐप नहीं खुला';

  @override
  String get historyStatusNoContacts => 'कोई संपर्क नहीं जोड़ा गया';

  @override
  String get historyStatusCancelled => 'भेजने से पहले रद्द';

  @override
  String get historyStatusSafe => 'सुरक्षित चिह्नित';

  @override
  String historyContacts(int count) {
    return 'संपर्क: $count';
  }

  @override
  String historyRepeats(int count) {
    return 'दोहराए गए संदेश: $count';
  }

  @override
  String get sosSettingsTitle => 'SOS विकल्प';

  @override
  String get sosSirenTitle => 'SOS चालू रहने पर सायरन';

  @override
  String get sosSirenSubtitle => 'जब तक आप सुरक्षित चिह्नित नहीं करते, अलार्म ध्वनि बजती है और फ़ोन थरथराता है। ऐप खुला रहना चाहिए।';

  @override
  String get sosRepeatTitle => 'संदेश दोहराएँ';

  @override
  String get sosRepeatSubtitle => 'जब तक आप सुरक्षित नहीं हैं, इस समय-अंतराल पर संपर्कों को याद दिलाने वाला संदेश खुलता है।';

  @override
  String get sosRepeatOff => 'बंद';

  @override
  String sosRepeatEvery(int minutes) {
    return 'हर $minutes मिनट';
  }

  @override
  String get sosRepeatLimitNote => '6 संदेशों के बाद या आपके सुरक्षित चिह्नित करते ही दोहराव रुक जाता है। हर दोहराव में भी भेजें दबाना होता है।';

  @override
  String get shakeTitle => 'SOS शुरू करने के लिए 3 बार हिलाएँ';

  @override
  String get shakeSubtitle => 'यह तभी काम करता है जब सुरक्षा स्क्रीन पर खुला हो। 5 सेकंड की रद्द करने वाली स्क्रीन फिर भी आती है, इसलिए टकराने से कुछ नहीं भेजा जाता।';

  @override
  String get shakeUnsupported => 'इस फ़ोन में मोशन सेंसर नहीं लगता।';

  @override
  String sosRepeatNext(String time) {
    return 'अगला दोहराया संदेश $time पर';
  }

  @override
  String get sosSirenOn => 'सायरन बज रहा है। रोकने के लिए सुरक्षित चिह्नित करें।';

  @override
  String get homeHistorySubtitle => 'इस फ़ोन में सहेजे गए SOS इवेंट';
}
