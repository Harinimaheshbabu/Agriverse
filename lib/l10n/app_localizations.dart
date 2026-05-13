import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ne.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ne'),
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Agriverse'**
  String get appTitle;

  /// Splash screen tagline part 1
  ///
  /// In en, this message translates to:
  /// **'Farm Bright.'**
  String get farmBright;

  /// Splash screen tagline part 2
  ///
  /// In en, this message translates to:
  /// **'Harvest Right.'**
  String get harvestRight;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'LOGIN'**
  String get login;

  /// Sign up button text
  ///
  /// In en, this message translates to:
  /// **'SIGN UP'**
  String get signUp;

  /// Sign in link text
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// Email label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Phone label
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// Phone number input hint
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// Password input hint
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Sign up prompt text
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// Sign in prompt text
  ///
  /// In en, this message translates to:
  /// **'Have an account? '**
  String get haveAccount;

  /// Continue as guest link
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// Farmer role label
  ///
  /// In en, this message translates to:
  /// **'FARMER'**
  String get farmer;

  /// Consumer role label
  ///
  /// In en, this message translates to:
  /// **'CONSUMER'**
  String get consumer;

  /// Phone validation error
  ///
  /// In en, this message translates to:
  /// **'Enter valid 10-digit number'**
  String get enterValidPhone;

  /// Password required error
  ///
  /// In en, this message translates to:
  /// **'Please enter a password.'**
  String get pleaseEnterPassword;

  /// Phone number validation error
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit phone number'**
  String get enterValidPhoneNumber;

  /// Email required error
  ///
  /// In en, this message translates to:
  /// **'Please enter an email.'**
  String get pleaseEnterEmail;

  /// Login error message
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// User not found error
  ///
  /// In en, this message translates to:
  /// **'No user found.'**
  String get noUserFound;

  /// Wrong password error
  ///
  /// In en, this message translates to:
  /// **'Incorrect password.'**
  String get incorrectPassword;

  /// Invalid email error
  ///
  /// In en, this message translates to:
  /// **'Invalid email format.'**
  String get invalidEmailFormat;

  /// Email already in use error
  ///
  /// In en, this message translates to:
  /// **'Account already exists.'**
  String get accountAlreadyExists;

  /// Weak password error
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get passwordTooWeak;

  /// Invalid email error
  ///
  /// In en, this message translates to:
  /// **'Invalid email.'**
  String get invalidEmail;

  /// Signup error message
  ///
  /// In en, this message translates to:
  /// **'Signup failed. Try again.'**
  String get signupFailed;

  /// Settings page title
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settings;

  /// Profile settings option
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Notifications settings option
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Help and support option
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// Logout option
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Home navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Monitoring navigation label
  ///
  /// In en, this message translates to:
  /// **'Monitoring'**
  String get monitoring;

  /// Irrigation navigation label
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get irrigation;

  /// Monitor navigation label
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get monitor;

  /// Dashboard greeting
  ///
  /// In en, this message translates to:
  /// **'Hi Farmer 👨‍🌾'**
  String get hiFarmer;

  /// Current field label
  ///
  /// In en, this message translates to:
  /// **'Current Field:'**
  String get currentField;

  /// Field label with number
  ///
  /// In en, this message translates to:
  /// **'Field {number}'**
  String field(int number);

  /// Today label
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Moisture reading
  ///
  /// In en, this message translates to:
  /// **'Moisture: {value}%'**
  String moisture(String value);

  /// Humidity reading
  ///
  /// In en, this message translates to:
  /// **'Humidity: {value}%'**
  String humidity(String value);

  /// My fields feature title
  ///
  /// In en, this message translates to:
  /// **'My Fields'**
  String get myFields;

  /// Pest scan feature title
  ///
  /// In en, this message translates to:
  /// **'Pest Scan'**
  String get pestScan;

  /// Crop guide feature title
  ///
  /// In en, this message translates to:
  /// **'Crop Guide'**
  String get cropGuide;

  /// Pest and disease feature title
  ///
  /// In en, this message translates to:
  /// **'Pest & Disease'**
  String get pestDisease;

  /// Language settings option
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language selection dialog title
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Hindi language name
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get hindi;

  /// Nepali language name
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get nepali;

  /// Pest detection page title
  ///
  /// In en, this message translates to:
  /// **'Pest Detection'**
  String get pestDetection;

  /// Photo button label
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// Video button label
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// Stop button label
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// AI detection result section title
  ///
  /// In en, this message translates to:
  /// **'AI Detection Result'**
  String get aiDetectionResult;

  /// Pest/disease label
  ///
  /// In en, this message translates to:
  /// **'Pest / Disease:'**
  String get pestDiseaseLabel;

  /// Severity label
  ///
  /// In en, this message translates to:
  /// **'Severity:'**
  String get severity;

  /// Organic remedy label
  ///
  /// In en, this message translates to:
  /// **'Organic Remedy:'**
  String get organicRemedy;

  /// Awaiting image message
  ///
  /// In en, this message translates to:
  /// **'Awaiting image...'**
  String get awaitingImage;

  /// Back button label
  ///
  /// In en, this message translates to:
  /// **'BACK'**
  String get back;

  /// Fertilizer button label
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get fertilizer;

  /// Crop intelligence page title
  ///
  /// In en, this message translates to:
  /// **'Crop Intelligence'**
  String get cropIntelligence;

  /// Crop label
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// Growth stage label
  ///
  /// In en, this message translates to:
  /// **'Growth Stage'**
  String get growthStage;

  /// Health status label
  ///
  /// In en, this message translates to:
  /// **'Health Status'**
  String get healthStatus;

  /// Estimated harvest label
  ///
  /// In en, this message translates to:
  /// **'Estimated Harvest'**
  String get estimatedHarvest;

  /// Growth progress label
  ///
  /// In en, this message translates to:
  /// **'Growth Progress'**
  String get growthProgress;

  /// Ideal vs current section title
  ///
  /// In en, this message translates to:
  /// **'Ideal vs Current'**
  String get idealVsCurrent;

  /// Recommended irrigation button
  ///
  /// In en, this message translates to:
  /// **'Recommended Irrigation'**
  String get recommendedIrrigation;

  /// Best practices button
  ///
  /// In en, this message translates to:
  /// **'Best Practices'**
  String get bestPractices;

  /// Water now button
  ///
  /// In en, this message translates to:
  /// **'Water Now'**
  String get waterNow;

  /// Fertilizer plan button
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Plan'**
  String get fertilizerPlan;

  /// Pest and diseases page title
  ///
  /// In en, this message translates to:
  /// **'Pest & Diseases'**
  String get pestDiseases;

  /// Cause label
  ///
  /// In en, this message translates to:
  /// **'Cause:'**
  String get cause;

  /// Effect label
  ///
  /// In en, this message translates to:
  /// **'Effect:'**
  String get effect;

  /// Real-time monitoring page title
  ///
  /// In en, this message translates to:
  /// **'Real-Time Monitoring'**
  String get realTimeMonitoring;

  /// Live sensor values message
  ///
  /// In en, this message translates to:
  /// **'Live sensor values updating automatically'**
  String get liveSensorValues;

  /// Temperature label
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// Soil pH label
  ///
  /// In en, this message translates to:
  /// **'Soil pH'**
  String get soilPh;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get status;

  /// Low status
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// High status
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// Good status
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// Hot status
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get hot;

  /// Cold status
  ///
  /// In en, this message translates to:
  /// **'Cold'**
  String get cold;

  /// Normal status
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// Optimal status
  ///
  /// In en, this message translates to:
  /// **'Optimal'**
  String get optimal;

  /// Unbalanced status
  ///
  /// In en, this message translates to:
  /// **'Unbalanced'**
  String get unbalanced;

  /// NPK level status title
  ///
  /// In en, this message translates to:
  /// **'NPK Level Status'**
  String get npkLevelStatus;

  /// Open crop intelligence button
  ///
  /// In en, this message translates to:
  /// **'Open Crop Intelligence'**
  String get openCropIntelligence;

  /// Soil moisture graph title
  ///
  /// In en, this message translates to:
  /// **'Soil Moisture (%)'**
  String get soilMoisture;

  /// Temperature graph title
  ///
  /// In en, this message translates to:
  /// **'Temperature (°C)'**
  String get temperatureCelsius;

  /// Humidity graph title
  ///
  /// In en, this message translates to:
  /// **'Humidity (%)'**
  String get humidityPercent;

  /// NPK levels graph title
  ///
  /// In en, this message translates to:
  /// **'NPK Levels'**
  String get npkLevels;

  /// Irrigation controls section title
  ///
  /// In en, this message translates to:
  /// **'Irrigation Controls'**
  String get irrigationControls;

  /// Pump status label
  ///
  /// In en, this message translates to:
  /// **'Pump Status'**
  String get pumpStatus;

  /// Auto mode label
  ///
  /// In en, this message translates to:
  /// **'Auto Mode'**
  String get autoMode;

  /// Add watering time button
  ///
  /// In en, this message translates to:
  /// **'Add Watering Time'**
  String get addWateringTime;

  /// Alerts page title
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// Last updated label
  ///
  /// In en, this message translates to:
  /// **'Last Updated:'**
  String get lastUpdated;

  /// Today's alerts section title
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S ALERTS'**
  String get todaysAlerts;

  /// Yesterday section title
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterday;

  /// High temperature alert
  ///
  /// In en, this message translates to:
  /// **'High Temperature'**
  String get highTemperature;

  /// Low moisture alert
  ///
  /// In en, this message translates to:
  /// **'Low Moisture Detected'**
  String get lowMoistureDetected;

  /// Irrigation complete alert
  ///
  /// In en, this message translates to:
  /// **'Irrigation Complete'**
  String get irrigationComplete;

  /// Pump turned on alert
  ///
  /// In en, this message translates to:
  /// **'Pump Turned ON'**
  String get pumpTurnedOn;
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
      <String>['en', 'hi', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
