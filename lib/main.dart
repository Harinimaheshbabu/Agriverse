import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'package:agriverse/firebase_options.dart';

import 'services/language_service.dart';
import 'routes/app_routes.dart';
import 'theme/theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Correct Firebase Initialization - Check if already initialized
  // #region agent log
  try {
    // Check if Firebase is already initialized (prevents duplicate app error)
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await _agentLog(
        hypothesisId: 'H1',
        location: 'main.dart:main',
        message: 'Firebase init success',
        data: {'platformOptions': DefaultFirebaseOptions.currentPlatform.toString()},
      );
    } else {
      // Firebase already initialized (e.g., during hot reload)
      print('Firebase already initialized, using existing app');
    }
  } catch (e, st) {
    // If error is duplicate app, ignore it (happens during hot reload)
    if (e.toString().contains('duplicate-app')) {
      print('Firebase app already exists (hot reload), continuing...');
    } else {
      await _agentLog(
        hypothesisId: 'H1',
        location: 'main.dart:main',
        message: 'Firebase init failed',
        data: {'error': e.toString(), 'stack': st.toString()},
      );
      rethrow;
    }
  }
  // #endregion

  runApp(const AgriverseApp());
}

class AgriverseApp extends StatelessWidget {
  const AgriverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LanguageService(),
      child: Consumer<LanguageService>(
        builder: (context, languageService, _) {
          return MaterialApp(
            title: 'Agriverse',
            debugShowCheckedModeBanner: false,

            theme: AppTheme.lightTheme,

            locale: languageService.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('hi'),
              Locale('ne'),
            ],

            initialRoute: AppRoutes.splash,
            routes: AppRoutes.routes,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}

// #region agent log
Future<void> _agentLog({
  required String hypothesisId,
  required String location,
  required String message,
  required Map<String, dynamic> data,
}) async {
  final payload = {
    'sessionId': 'debug-session',
    'runId': 'initial',
    'hypothesisId': hypothesisId,
    'location': location,
    'message': message,
    'data': data,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  };

  try {
    final file = File(r'e:\agriverse_new\.cursor\debug.log');
    await file.writeAsString('${jsonEncode(payload)}\n',
        mode: FileMode.append, flush: true);
  } catch (_) {
    // Swallow logging errors to avoid impacting runtime
  }
}
// #endregion
