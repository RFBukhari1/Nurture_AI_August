import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized language & localization service per Clinical Protocol
/// Supports instantaneous global switching between English and Urdu (Nastaliq)
/// with full bidirectional layout (LTR / RTL) support.
class AppLanguageService extends ChangeNotifier {
  static const String _prefKey = 'app_language';
  static final AppLanguageService instance = AppLanguageService._internal();

  AppLanguageService._internal() {
    _loadSavedLanguage();
  }

  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;
  bool get isUrdu => _currentLocale.languageCode == 'ur';
  TextDirection get textDirection => isUrdu ? TextDirection.rtl : TextDirection.ltr;

  /// Initializes and loads saved language from SharedPreferences.
  Future<void> init() async {
    await _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefKey);
      if (code == 'ur') {
        _currentLocale = const Locale('ur');
        notifyListeners();
      } else if (code == 'en') {
        _currentLocale = const Locale('en');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[AppLanguageService] Failed to load saved language: $e');
    }
  }

  /// Sets language explicitly ('en' or 'ur').
  Future<void> setLanguage(String languageCode) async {
    if (_currentLocale.languageCode == languageCode) return;
    _currentLocale = Locale(languageCode);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, languageCode);
    } catch (e) {
      debugPrint('[AppLanguageService] Failed to persist language: $e');
    }
  }

  /// Toggles between English and Urdu.
  Future<void> toggleLanguage() async {
    if (isUrdu) {
      await setLanguage('en');
    } else {
      await setLanguage('ur');
    }
  }
}
