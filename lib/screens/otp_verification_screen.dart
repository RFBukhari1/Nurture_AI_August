import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final AuthService authService;
  final Future<void> Function() onVerified;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.onVerified,
    this.authService = const AuthService(),
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(6, (_) => FocusNode());
  bool _isVerifying = false;
  bool _isResending = false;
  int _secondsRemaining = 30;
  Timer? _timer;

  String get _otp => _otpControllers.map((controller) => controller.text).join();

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsRemaining = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  /// Handles input changes for each OTP digit box.
  ///
  /// - Moves focus forward when a digit is entered.
  /// - Moves focus backward when a digit is deleted (backspace).
  void _onOtpDigitChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      // Digit entered — move to next box.
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      // Backspace on empty box — move to previous box.
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) {
      _showError('Please enter all 6 digits of the OTP.');
      return;
    }

    setState(() => _isVerifying = true);

    try {
      final isValid = await widget.authService.verifyOtp(
        widget.phoneNumber,
        _otp,
      );

      if (!mounted) return;

      if (!isValid) {
        _showError('The OTP is incorrect. Please check the code and try again.');
        setState(() => _isVerifying = false);
        return;
      }

      Navigator.of(context).pop();
      await widget.onVerified();
    } on AuthException catch (e) {
      if (!mounted) return;

      setState(() => _isVerifying = false);
      _showError(e.userFriendlyMessage);
    } catch (_) {
      if (!mounted) return;

      setState(() => _isVerifying = false);
      _showError('Verification failed. Please try again.');
    }
  }

  Future<void> _resendOtp() async {
    if (_secondsRemaining > 0 || _isResending) return;

    setState(() => _isResending = true);

    try {
      await widget.authService.sendOtp(widget.phoneNumber);

      if (!mounted) return;

      setState(() => _isResending = false);
      _startCountdown();

      // Clear the old OTP input.
      for (final controller in _otpControllers) {
        controller.clear();
      }
      _focusNodes[0].requestFocus();

      _showSuccess('A new OTP has been sent.');
    } on AuthException catch (e) {
      if (!mounted) return;

      setState(() => _isResending = false);
      _showError(e.userFriendlyMessage);
    } catch (_) {
      if (!mounted) return;

      setState(() => _isResending = false);
      _showError('We couldn\u2019t send the OTP. Please try again.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC6A73),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF2C3E2D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2C3E2D)),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'enter verification code',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C3E2D),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We sent a 6-digit OTP to ${widget.phoneNumber}.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF6B726E),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 45,
                  height: 52,
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _focusNodes[index],
                    autofocus: index == 0,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFFE2DBD0),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF2C3E2D),
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (value) => _onOtpDigitChanged(index, value),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isVerifying ? null : _verifyOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC6A73),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isVerifying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'verify otp',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: _secondsRemaining == 0 && !_isResending
                    ? _resendOtp
                    : null,
                child: Text(
                  _isResending
                      ? 'sending new otp...'
                      : _secondsRemaining == 0
                          ? 'resend otp'
                          : 'resend otp in 00:${_secondsRemaining.toString().padLeft(2, '0')}',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFFDC6A73),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
