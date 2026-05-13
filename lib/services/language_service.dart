import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Language Service to manage app language
class LanguageService extends ChangeNotifier {
  static const String _languageKey = 'app_language';
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LanguageService() {
    _loadLanguage();
  }

  /// Load saved language preference
  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_languageKey);
      if (languageCode != null) {
        _locale = Locale(languageCode);
        notifyListeners();
      }
    } catch (e) {
      // If shared_preferences is not available, use default
      _locale = const Locale('en');
    }
  }

  /// Change app language
  Future<void> setLanguage(Locale locale) async {
    if (_locale == locale) return;
    
    _locale = locale;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, locale.languageCode);
    } catch (e) {
      // If shared_preferences is not available, continue without saving
    }
  }

  /// Get available languages
  static List<Locale> get supportedLocales => [
    const Locale('en'),
    const Locale('hi'),
    const Locale('ne'),
  ];
}





