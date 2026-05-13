// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Agriverse';

  @override
  String get farmBright => 'Farm Bright.';

  @override
  String get harvestRight => 'Harvest Right.';

  @override
  String get login => 'LOGIN';

  @override
  String get signUp => 'SIGN UP';

  @override
  String get signIn => 'Sign In';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get haveAccount => 'Have an account? ';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get farmer => 'FARMER';

  @override
  String get consumer => 'CONSUMER';

  @override
  String get enterValidPhone => 'Enter valid 10-digit number';

  @override
  String get pleaseEnterPassword => 'Please enter a password.';

  @override
  String get enterValidPhoneNumber => 'Enter a valid 10-digit phone number';

  @override
  String get pleaseEnterEmail => 'Please enter an email.';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get noUserFound => 'No user found.';

  @override
  String get incorrectPassword => 'Incorrect password.';

  @override
  String get invalidEmailFormat => 'Invalid email format.';

  @override
  String get accountAlreadyExists => 'Account already exists.';

  @override
  String get passwordTooWeak => 'Password is too weak.';

  @override
  String get invalidEmail => 'Invalid email.';

  @override
  String get signupFailed => 'Signup failed. Try again.';

  @override
  String get settings => 'SETTINGS';

  @override
  String get profile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get logout => 'Logout';

  @override
  String get home => 'Home';

  @override
  String get monitoring => 'Monitoring';

  @override
  String get irrigation => 'Irrigation';

  @override
  String get monitor => 'Monitor';

  @override
  String get hiFarmer => 'Hi Farmer 👨‍🌾';

  @override
  String get currentField => 'Current Field:';

  @override
  String field(int number) {
    return 'Field $number';
  }

  @override
  String get today => 'Today';

  @override
  String moisture(String value) {
    return 'Moisture: $value%';
  }

  @override
  String humidity(String value) {
    return 'Humidity: $value%';
  }

  @override
  String get myFields => 'My Fields';

  @override
  String get pestScan => 'Pest Scan';

  @override
  String get cropGuide => 'Crop Guide';

  @override
  String get pestDisease => 'Pest & Disease';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिंदी';

  @override
  String get nepali => 'नेपाली';

  @override
  String get pestDetection => 'Pest Detection';

  @override
  String get photo => 'Photo';

  @override
  String get video => 'Video';

  @override
  String get stop => 'Stop';

  @override
  String get aiDetectionResult => 'AI Detection Result';

  @override
  String get pestDiseaseLabel => 'Pest / Disease:';

  @override
  String get severity => 'Severity:';

  @override
  String get organicRemedy => 'Organic Remedy:';

  @override
  String get awaitingImage => 'Awaiting image...';

  @override
  String get back => 'BACK';

  @override
  String get fertilizer => 'Fertilizer';

  @override
  String get cropIntelligence => 'Crop Intelligence';

  @override
  String get crop => 'Crop';

  @override
  String get growthStage => 'Growth Stage';

  @override
  String get healthStatus => 'Health Status';

  @override
  String get estimatedHarvest => 'Estimated Harvest';

  @override
  String get growthProgress => 'Growth Progress';

  @override
  String get idealVsCurrent => 'Ideal vs Current';

  @override
  String get recommendedIrrigation => 'Recommended Irrigation';

  @override
  String get bestPractices => 'Best Practices';

  @override
  String get waterNow => 'Water Now';

  @override
  String get fertilizerPlan => 'Fertilizer Plan';

  @override
  String get pestDiseases => 'Pest & Diseases';

  @override
  String get cause => 'Cause:';

  @override
  String get effect => 'Effect:';

  @override
  String get realTimeMonitoring => 'Real-Time Monitoring';

  @override
  String get liveSensorValues => 'Live sensor values updating automatically';

  @override
  String get temperature => 'Temperature';

  @override
  String get soilPh => 'Soil pH';

  @override
  String get status => 'Status:';

  @override
  String get low => 'Low';

  @override
  String get high => 'High';

  @override
  String get good => 'Good';

  @override
  String get hot => 'Hot';

  @override
  String get cold => 'Cold';

  @override
  String get normal => 'Normal';

  @override
  String get optimal => 'Optimal';

  @override
  String get unbalanced => 'Unbalanced';

  @override
  String get npkLevelStatus => 'NPK Level Status';

  @override
  String get openCropIntelligence => 'Open Crop Intelligence';

  @override
  String get soilMoisture => 'Soil Moisture (%)';

  @override
  String get temperatureCelsius => 'Temperature (°C)';

  @override
  String get humidityPercent => 'Humidity (%)';

  @override
  String get npkLevels => 'NPK Levels';

  @override
  String get irrigationControls => 'Irrigation Controls';

  @override
  String get pumpStatus => 'Pump Status';

  @override
  String get autoMode => 'Auto Mode';

  @override
  String get addWateringTime => 'Add Watering Time';

  @override
  String get alerts => 'Alerts';

  @override
  String get lastUpdated => 'Last Updated:';

  @override
  String get todaysAlerts => 'TODAY\'S ALERTS';

  @override
  String get yesterday => 'YESTERDAY';

  @override
  String get highTemperature => 'High Temperature';

  @override
  String get lowMoistureDetected => 'Low Moisture Detected';

  @override
  String get irrigationComplete => 'Irrigation Complete';

  @override
  String get pumpTurnedOn => 'Pump Turned ON';
}
