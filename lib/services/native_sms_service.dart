import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NativeSmsResult {
  final bool sent;
  final bool isUnsupportedPlatform;
  final String? errorMessage;

  const NativeSmsResult({
    required this.sent,
    this.isUnsupportedPlatform = false,
    this.errorMessage,
  });
}

/// Offline-first native Android SIM SMS bridge using `SmsManager` via `MethodChannel`.
/// Requires zero cloud API keys (no Twilio) and works over the cellular GSM network without internet.
class NativeSmsService {
  NativeSmsService._();
  static final NativeSmsService instance = NativeSmsService._();

  static const MethodChannel _channel = MethodChannel('com.example.splash_app/sms');

  bool get isAndroidSupported => !kIsWeb && Platform.isAndroid;

  /// Sends an SMS directly through the device's SIM card using Android `SmsManager`.
  Future<NativeSmsResult> sendSms({
    required String phoneNumber,
    required String message,
  }) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleanPhone.isEmpty || message.trim().isEmpty) {
      return const NativeSmsResult(
        sent: false,
        errorMessage: 'Valid phone number and message are required.',
      );
    }

    if (!isAndroidSupported) {
      return const NativeSmsResult(
        sent: false,
        isUnsupportedPlatform: true,
        errorMessage: 'Native cellular SMS is only available on Android devices.',
      );
    }

    try {
      final ok = await _channel.invokeMethod<bool>('sendSms', {
        'phoneNumber': cleanPhone,
        'message': message.trim(),
      });
      return NativeSmsResult(sent: ok ?? false);
    } on PlatformException catch (e) {
      debugPrint('[NativeSmsService] PlatformException: ${e.code} - ${e.message}');
      return NativeSmsResult(
        sent: false,
        errorMessage: e.message ?? 'Could not send SMS via SIM card.',
      );
    } catch (e) {
      debugPrint('[NativeSmsService] Error sending SMS: $e');
      return NativeSmsResult(
        sent: false,
        errorMessage: e.toString(),
      );
    }
  }
}
