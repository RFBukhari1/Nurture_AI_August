import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splash_app/localization/app_strings.dart';
import 'package:splash_app/services/app_language_service.dart';
import 'package:splash_app/widgets/language_toggle_pill.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLanguageService.instance.init();
    await AppLanguageService.instance.setLanguage('en');
  });

  group('SRDS §4.3.2 Bilingual Localization & RTL Service', () {
    test('Default language starts as English LTR', () {
      final service = AppLanguageService.instance;
      expect(service.currentLocale.languageCode, equals('en'));
      expect(service.isUrdu, isFalse);
      expect(service.textDirection, equals(TextDirection.ltr));
    });

    test('Switching to Urdu enables RTL TextDirection', () async {
      final service = AppLanguageService.instance;
      await service.setLanguage('ur');

      expect(service.currentLocale.languageCode, equals('ur'));
      expect(service.isUrdu, isTrue);
      expect(service.textDirection, equals(TextDirection.rtl));
    });

    test('toggleLanguage alternates between English and Urdu', () async {
      final service = AppLanguageService.instance;
      expect(service.isUrdu, isFalse);

      await service.toggleLanguage();
      expect(service.isUrdu, isTrue);
      expect(service.textDirection, equals(TextDirection.rtl));

      await service.toggleLanguage();
      expect(service.isUrdu, isFalse);
      expect(service.textDirection, equals(TextDirection.ltr));
    });

    test('AppStrings translates dictionary correctly between English and Urdu', () async {
      final service = AppLanguageService.instance;

      // In English
      await service.setLanguage('en');
      expect(AppStrings.get('nav_home'), equals('Home'));
      expect(AppStrings.get('greeting_title'), equals('How are you today?'));
      expect(AppStrings.get('sos_button'), equals('SOS'));
      expect(AppStrings.get('segment_routine'), equals('Routine'));
      expect(AppStrings.get('segment_infant'), equals('Infant'));

      // In Urdu
      await service.setLanguage('ur');
      expect(AppStrings.get('nav_home'), equals('ہوم'));
      expect(AppStrings.get('greeting_title'), equals('آج آپ کیسی محسوس کر رہی ہیں؟'));
      expect(AppStrings.get('sos_button'), equals('مدد'));
      expect(AppStrings.get('segment_routine'), equals('معمول'));
      expect(AppStrings.get('segment_infant'), equals('شیر خوار'));
    });

    test('Language preference persists across service re-initialization', () async {
      SharedPreferences.setMockInitialValues({'app_language': 'ur'});
      final service = AppLanguageService.instance;
      await service.init();

      expect(service.isUrdu, isTrue);
      expect(service.textDirection, equals(TextDirection.rtl));
      expect(AppStrings.get('clinical_alert_title'), equals('طبی فیصلہ الرٹ'));
    });

    testWidgets('Interactive LanguageTogglePill switches UI text and layout direction on tap', (tester) async {
      final service = AppLanguageService.instance;
      await service.setLanguage('en');

      await tester.pumpWidget(
        ListenableBuilder(
          listenable: service,
          builder: (context, _) {
            return Directionality(
              textDirection: service.textDirection,
              child: MaterialApp(
                home: Scaffold(
                  body: Column(
                    children: [
                      const LanguageTogglePill(isDarkHeader: true),
                      Builder(
                        builder: (ctx) => Text(ctx.tr('greeting_title')),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Initially in English
      expect(find.text('How are you today?'), findsOneWidget);
      expect(find.text('آج آپ کیسی محسوس کر رہی ہیں؟'), findsNothing);

      // Tap on the language toggle pill
      await tester.tap(find.byType(LanguageTogglePill));
      await tester.pumpAndSettle();

      // Now switched to Urdu
      expect(service.isUrdu, isTrue);
      expect(find.text('آج آپ کیسی محسوس کر رہی ہیں؟'), findsOneWidget);
      expect(find.text('How are you today?'), findsNothing);

      // Tap again to switch back to English
      await tester.tap(find.byType(LanguageTogglePill));
      await tester.pumpAndSettle();

      expect(service.isUrdu, isFalse);
      expect(find.text('How are you today?'), findsOneWidget);
    });
  });
}
