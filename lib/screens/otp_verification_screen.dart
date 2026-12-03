import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/app_language_service.dart';
import '../services/auth_service.dart';
import '../widgets/language_toggle_pill.dart';

/// Phone OTP Verification Screen using Android's offline cellular `SmsManager`
/// (with clean fallback notice when testing on Web or devices without a SIM).
class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String expectedOtp;
  final bool smsDispatched;
  final String? smsFallbackReason;
  final bool isSignUp;
  final String? userName;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.expectedOtp,
    required this.smsDispatched,
    this.smsFallbackReason,
    this.isSignUp = false,
    this.userName,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  late String _activeOtp;
  late bool _smsDispatched;
  String? _fallbackReason;
  bool _isResending = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _activeOtp = widget.expectedOtp;
    _smsDispatched = widget.smsDispatched;
    _fallbackReason = widget.smsFallbackReason;
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verify() {
    final entered = _otpController.text.trim();
    if (entered.length != 6) {
      setState(() => _errorText = 'Please enter the 6-digit verification code.');
      return;
    }
    if (entered != _activeOtp) {
      setState(() => _errorText = 'Incorrect code. Please check your SMS and try again.');
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _resendOtp() async {
    if (_isResending) return;
    setState(() {
      _isResending = true;
      _errorText = null;
    });
    try {
      final res = await AuthService.instance.sendNativeSmsOtp(widget.phoneNumber);
      if (!mounted) return;
      setState(() {
        _activeOtp = res.code;
        _smsDispatched = res.smsResult.sent;
        _fallbackReason = res.smsResult.errorMessage;
        _isResending = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          width: 340,
          backgroundColor: const Color(0xFF2C3E2D),
          behavior: SnackBarBehavior.floating,
          content: Text(
            res.smsResult.sent
                ? 'Verification code resent via SIM SMS!'
                : 'New verification code generated.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorText = AuthService.getFriendlyErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        return Scaffold(
          backgroundColor: const Color(0xFFFAF6EE),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C3E2D)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: LanguageTogglePill(isDarkHeader: false),
              ),
            ],
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFF849467).withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.sms_rounded,
                        size: 34,
                        color: Color(0xFF2C3E2D),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isUrdu ? 'فون نمبر کی تصدیق' : 'Verify Your Phone',
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2C3E2D),
                            )
                          : GoogleFonts.cormorantGaramond(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2C3E2D),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _smsDispatched
                          ? (isUrdu
                              ? '${widget.phoneNumber} پر سم کے ذریعے 6 ہندسوں کا کوڈ بھیجا گیا ہے'
                              : 'We sent a 6-digit SMS code via your SIM to ${widget.phoneNumber}')
                          : (isUrdu
                              ? '${widget.phoneNumber} کے لیے 6 ہندسوں کا تصدیقی کوڈ درج کریں'
                              : 'Enter the 6-digit verification code for ${widget.phoneNumber}'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: const Color(0xFF5A665E),
                        height: 1.45,
                      ),
                    ),
                    if (!_smsDispatched) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0E3CC).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF849467).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          '${_fallbackReason ?? "SIM SMS unavailable on this device."}\nDemo / Fallback Code: $_activeOtp',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 8,
                        color: const Color(0xFF2C3E2D),
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '• • • • • •',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(
                            color: const Color(0xFF849467).withValues(alpha: 0.4),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFF2C3E2D),
                            width: 1.6,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _verify(),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _errorText!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFDC6A73),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _verify,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C3E2D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          isUrdu ? 'تصدیق کریں' : 'Verify & Continue',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _isResending ? null : _resendOtp,
                      child: Text(
                        _isResending
                            ? 'Sending...'
                            : (isUrdu ? 'کوڈ دوبارہ بھیجیں' : 'Resend Code via SMS'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4A7250),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
