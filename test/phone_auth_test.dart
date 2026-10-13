import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:splash_app/services/auth_service.dart';

void main() {
  group('AuthService Phone Number Normalization & Validation Tests', () {
    test('Normalizes Pakistani numbers starting with 03xx to +923xx', () {
      expect(AuthService.normalizePhoneNumber('03001234567'), equals('+923001234567'));
      expect(AuthService.normalizePhoneNumber('0321-9876543'), equals('+923219876543'));
      expect(AuthService.normalizePhoneNumber('0345 123 4567'), equals('+923451234567'));
    });

    test('Normalizes 10-digit Pakistani numbers starting with 3xx to +923xx', () {
      expect(AuthService.normalizePhoneNumber('3001234567'), equals('+923001234567'));
      expect(AuthService.normalizePhoneNumber('321 9876543'), equals('+923219876543'));
    });

    test('Normalizes numbers with international 00 prefix to + prefix', () {
      expect(AuthService.normalizePhoneNumber('00923001234567'), equals('+923001234567'));
      expect(AuthService.normalizePhoneNumber('0015551234567'), equals('+15551234567'));
    });

    test('Does not duplicate country code if already starting with +92', () {
      expect(AuthService.normalizePhoneNumber('+923001234567'), equals('+923001234567'));
      expect(AuthService.normalizePhoneNumber('+92 300 1234567'), equals('+923001234567'));
      expect(AuthService.normalizePhoneNumber('+92-321-9876543'), equals('+923219876543'));
    });

    test('Handles other international numbers correctly', () {
      expect(AuthService.normalizePhoneNumber('+1 (555) 234-5678'), equals('+15552345678'));
      expect(AuthService.normalizePhoneNumber('+44 7911 123456'), equals('+447911123456'));
    });

    test('Validates E.164 phone formats accurately', () {
      expect(AuthService.isValidE164('+923001234567'), isTrue);
      expect(AuthService.isValidE164('+15551234567'), isTrue);
      expect(AuthService.isValidE164('+447911123456'), isTrue);

      // Invalid formats
      expect(AuthService.isValidE164('03001234567'), isFalse, reason: 'Must have leading +');
      expect(AuthService.isValidE164('+0123456789'), isFalse, reason: 'Cannot start with 0 after +');
      expect(AuthService.isValidE164('+12'), isFalse, reason: 'Too short for E.164');
      expect(AuthService.isValidE164('+12345678901234567'), isFalse, reason: 'Too long (>15 digits)');
      expect(AuthService.isValidE164(''), isFalse);
      expect(AuthService.isValidE164('abc'), isFalse);
    });
  });

  group('AuthService Friendly Error Messages for Phone Auth', () {
    test('Returns friendly message for invalid-phone-number', () {
      final ex = FirebaseAuthException(code: 'invalid-phone-number');
      final msg = AuthService.getFriendlyErrorMessage(ex);
      expect(msg, contains('invalid'));
      expect(msg, contains('+92'));
    });

    test('Returns friendly message for invalid-verification-code', () {
      final ex = FirebaseAuthException(code: 'invalid-verification-code');
      final msg = AuthService.getFriendlyErrorMessage(ex);
      expect(msg, contains('6-digit'));
      expect(msg, contains('incorrect'));
    });

    test('Returns friendly message for session-expired and code-expired', () {
      final ex1 = FirebaseAuthException(code: 'session-expired');
      expect(AuthService.getFriendlyErrorMessage(ex1), contains('expired'));

      final ex2 = FirebaseAuthException(code: 'code-expired');
      expect(AuthService.getFriendlyErrorMessage(ex2), contains('expired'));
    });

    test('Returns friendly message for quota-exceeded', () {
      final ex = FirebaseAuthException(code: 'quota-exceeded');
      final msg = AuthService.getFriendlyErrorMessage(ex);
      expect(msg, contains('SMS quota exceeded'));
    });

    test('Returns friendly message for operation-not-allowed', () {
      final ex = FirebaseAuthException(code: 'operation-not-allowed');
      final msg = AuthService.getFriendlyErrorMessage(ex);
      expect(msg, contains('Phone Authentication is disabled'));
    });

    test('Returns friendly message for captcha-check-failed and unauthorized-domain', () {
      final ex1 = FirebaseAuthException(code: 'captcha-check-failed');
      expect(AuthService.getFriendlyErrorMessage(ex1), contains('reCAPTCHA'));

      final ex2 = FirebaseAuthException(code: 'unauthorized-domain');
      expect(AuthService.getFriendlyErrorMessage(ex2), contains('domain is not authorized'));
    });
  });
}
