import 'package:flutter/material.dart';

// Screens
import '../screens/splash_screen.dart';
import '../screens/sign_up_page.dart';
import '../screens/sign_in_page.dart';
import '../screens/farmer_details_page.dart';
import '../screens/field_setup_page.dart';
import '../screens/dashboard_page.dart';
import '../screens/monitoring_page.dart';
import '../screens/monitoring_irrigation_page.dart';
import '../screens/crop_intelligence_page.dart';
import '../screens/pest_detection_page.dart';
import '../screens/fertilizer_page.dart';
import '../screens/alerts_page.dart';
import '../screens/settings_page.dart';

class AppRoutes {
  // -------------------------
  // ROUTE NAMES
  // -------------------------
  static const String splash = '/splash';
  static const String signUp = '/signUp';
  static const String signIn = '/signIn';
  static const String farmerDetails = '/farmerDetails';
  static const String fieldSetup = '/fieldSetup';
  static const String dashboard = '/dashboard';
  static const String monitoring = '/monitoring';
  static const String irrigation = '/irrigation';
  static const String cropIntelligence = '/cropIntelligence';
  static const String fertilizer = '/fertilizer';
  static const String pest = '/pest';
  static const String alerts = '/alerts';
  static const String settings = '/settings';

  // -------------------------
  // SIMPLE ROUTES
  // -------------------------
  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    signUp: (_) => const SignUpScreen(),
    signIn: (_) => const SignInPage(),
    dashboard: (_) => const DashboardPage(),
    monitoring: (_) => const MonitoringPage(),
    irrigation: (_) => const MonitoringIrrigationScreen(),
    cropIntelligence: (_) => const CropIntelligencePage(),
    fertilizer: (_) => const FertilizerPage(),
    pest: (_) => const PestDetectionPage(),
    alerts: (_) => const AlertsPage(),
    settings: (_) => const SettingsPage(),
  };

  // -------------------------
  // ROUTE ARGUMENTS
  // -------------------------
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {

      case farmerDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => FarmerDetailsScreen(
            phoneFromLogin: args?["phone"] ?? "",
          ),
        );

      case fieldSetup:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => FieldSetupScreen(
            fieldCount: args?["fieldCount"] ?? 1,
          ),
        );

      default:
        return null;
    }
  }
}
