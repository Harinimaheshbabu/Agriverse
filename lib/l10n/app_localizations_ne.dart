// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'एग्रीभर्स';

  @override
  String get farmBright => 'उज्ज्वल खेती गर्नुहोस्।';

  @override
  String get harvestRight => 'सही फसल काट्नुहोस्।';

  @override
  String get login => 'लगइन';

  @override
  String get signUp => 'साइन अप';

  @override
  String get signIn => 'साइन इन';

  @override
  String get email => 'इमेल';

  @override
  String get phone => 'फोन';

  @override
  String get phoneNumber => 'फोन नम्बर';

  @override
  String get password => 'पासवर्ड';

  @override
  String get dontHaveAccount => 'खाता छैन? ';

  @override
  String get haveAccount => 'खाता छ? ';

  @override
  String get continueAsGuest => 'अतिथिको रूपमा जारी राख्नुहोस्';

  @override
  String get farmer => 'किसान';

  @override
  String get consumer => 'उपभोक्ता';

  @override
  String get enterValidPhone => 'वैध १० अंकको नम्बर प्रविष्ट गर्नुहोस्';

  @override
  String get pleaseEnterPassword => 'कृपया पासवर्ड प्रविष्ट गर्नुहोस्।';

  @override
  String get enterValidPhoneNumber =>
      'वैध १० अंकको फोन नम्बर प्रविष्ट गर्नुहोस्';

  @override
  String get pleaseEnterEmail => 'कृपया इमेल प्रविष्ट गर्नुहोस्।';

  @override
  String get loginFailed => 'लगइन असफल';

  @override
  String get noUserFound => 'कुनै प्रयोगकर्ता फेला परेन।';

  @override
  String get incorrectPassword => 'गलत पासवर्ड।';

  @override
  String get invalidEmailFormat => 'अमान्य इमेल ढाँचा।';

  @override
  String get accountAlreadyExists => 'खाता पहिले नै अवस्थित छ।';

  @override
  String get passwordTooWeak => 'पासवर्ड धेरै कमजोर छ।';

  @override
  String get invalidEmail => 'अमान्य इमेल।';

  @override
  String get signupFailed => 'साइन अप असफल। पुनः प्रयास गर्नुहोस्।';

  @override
  String get settings => 'सेटिङहरू';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get notifications => 'सूचनाहरू';

  @override
  String get helpSupport => 'मद्दत र समर्थन';

  @override
  String get logout => 'लगआउट';

  @override
  String get home => 'घर';

  @override
  String get monitoring => 'निगरानी';

  @override
  String get irrigation => 'सिंचाई';

  @override
  String get monitor => 'मोनिटर';

  @override
  String get hiFarmer => 'नमस्ते किसान 👨‍🌾';

  @override
  String get currentField => 'हालको खेत:';

  @override
  String field(int number) {
    return 'खेत $number';
  }

  @override
  String get today => 'आज';

  @override
  String moisture(String value) {
    return 'नमी: $value%';
  }

  @override
  String humidity(String value) {
    return 'आर्द्रता: $value%';
  }

  @override
  String get myFields => 'मेरा खेतहरू';

  @override
  String get pestScan => 'कीट स्क्यान';

  @override
  String get cropGuide => 'बाली गाइड';

  @override
  String get pestDisease => 'कीट र रोग';

  @override
  String get language => 'भाषा';

  @override
  String get selectLanguage => 'भाषा छान्नुहोस्';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिंदी';

  @override
  String get nepali => 'नेपाली';

  @override
  String get pestDetection => 'कीट पहिचान';

  @override
  String get photo => 'फोटो';

  @override
  String get video => 'भिडियो';

  @override
  String get stop => 'रोक्नुहोस्';

  @override
  String get aiDetectionResult => 'AI पहिचान परिणाम';

  @override
  String get pestDiseaseLabel => 'कीट / रोग:';

  @override
  String get severity => 'गम्भीरता:';

  @override
  String get organicRemedy => 'जैविक उपचार:';

  @override
  String get awaitingImage => 'छवि प्रतीक्षा गर्दै...';

  @override
  String get back => 'फिर्ता';

  @override
  String get fertilizer => 'उर्वरक';

  @override
  String get cropIntelligence => 'बाली बुद्धिमत्ता';

  @override
  String get crop => 'बाली';

  @override
  String get growthStage => 'विकास चरण';

  @override
  String get healthStatus => 'स्वास्थ्य स्थिति';

  @override
  String get estimatedHarvest => 'अनुमानित फसल';

  @override
  String get growthProgress => 'विकास प्रगति';

  @override
  String get idealVsCurrent => 'आदर्श बनाम हालको';

  @override
  String get recommendedIrrigation => 'सिफारिस गरिएको सिंचाई';

  @override
  String get bestPractices => 'उत्तम प्रथाहरू';

  @override
  String get waterNow => 'अहिले पानी दिनुहोस्';

  @override
  String get fertilizerPlan => 'उर्वरक योजना';

  @override
  String get pestDiseases => 'कीट र रोग';

  @override
  String get cause => 'कारण:';

  @override
  String get effect => 'प्रभाव:';

  @override
  String get realTimeMonitoring => 'रीयल-टाइम निगरानी';

  @override
  String get liveSensorValues => 'लाइभ सेंसर मान स्वचालित रूपमा अपडेट हुँदैछ';

  @override
  String get temperature => 'तापक्रम';

  @override
  String get soilPh => 'माटोको pH';

  @override
  String get status => 'स्थिति:';

  @override
  String get low => 'कम';

  @override
  String get high => 'उच्च';

  @override
  String get good => 'राम्रो';

  @override
  String get hot => 'तातो';

  @override
  String get cold => 'चिसो';

  @override
  String get normal => 'सामान्य';

  @override
  String get optimal => 'इष्टतम';

  @override
  String get unbalanced => 'असंतुलित';

  @override
  String get npkLevelStatus => 'NPK स्तर स्थिति';

  @override
  String get openCropIntelligence => 'बाली बुद्धिमत्ता खोल्नुहोस्';

  @override
  String get soilMoisture => 'माटोको नमी (%)';

  @override
  String get temperatureCelsius => 'तापक्रम (°C)';

  @override
  String get humidityPercent => 'आर्द्रता (%)';

  @override
  String get npkLevels => 'NPK स्तर';

  @override
  String get irrigationControls => 'सिंचाई नियन्त्रण';

  @override
  String get pumpStatus => 'पम्प स्थिति';

  @override
  String get autoMode => 'स्वचालित मोड';

  @override
  String get addWateringTime => 'पानी दिने समय थप्नुहोस्';

  @override
  String get alerts => 'अलर्टहरू';

  @override
  String get lastUpdated => 'अन्तिम अपडेट:';

  @override
  String get todaysAlerts => 'आजका अलर्टहरू';

  @override
  String get yesterday => 'हिजो';

  @override
  String get highTemperature => 'उच्च तापक्रम';

  @override
  String get lowMoistureDetected => 'कम नमी पत्ता लाग्यो';

  @override
  String get irrigationComplete => 'सिंचाई पूर्ण';

  @override
  String get pumpTurnedOn => 'पम्प चालू भयो';
}
