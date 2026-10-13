import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import 'home_dashboard_screen.dart';

/// Screen: OTP / SMS Verification Code Screen
///
/// Features:
/// - Exclusively used for Phone SMS Authentication
/// - Real Firebase Phone OTP verification across Web & Android
/// - 6-digit input boxes with auto-focus traversal
/// - Real cooldown timer with Firebase Resend code capability
/// - User-friendly error banners
/// - Seamless Firestore profile synchronization & navigation to Home
class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final bool isSignUp;
  final String? userName;
  final String? initialVerificationId;
  final int? initialResendToken;
  final ConfirmationResult? webConfirmationResult;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.isSignUp = false,
    this.userName,
    this.initialVerificationId,
    this.initialResendToken,
    this.webConfirmationResult,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  String? _verificationId;
  int? _resendToken;
  ConfirmationResult? _webConfirmationResult;

  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMessage;

  int _secondsRemaining = 60;
  Timer? _timer;

  static const Color primaryGreen = Color(0xFF2C3E2D);
  static const Color accentRose = Color(0xFFDC6A73);
  static const Color linenBackground = Color(0xFFFAF6EE);

  @override
  void initState() {
    super.initState();
    _verificationId = widget.initialVerificationId;
    _resendToken = widget.initialResendToken;
    _webConfirmationResult =
        widget.webConfirmationResult ?? AuthService.instance.webConfirmationResult;

    _controllers = List.generate(6, (_) => TextEditingController());
    _focusNodes = List.generate(6, (_) => FocusNode());

    _startCooldownTimer();

    // If opened without verificationId and without Web confirmation, trigger send
    if (_verificationId == null && _webConfirmationResult == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _resendCode();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCooldownTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = 60;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  String _getEnteredOtp() {
    return _controllers.map((c) => c.text.trim()).join();
  }

  Future<void> _handleVerify() async {
    final code = _getEnteredOtp();
    if (code.length < 6) {
      setState(() {
        _errorMessage = 'Please enter the complete 6-digit verification code.';
      });
      return;
    }

    if (_verificationId == null && _webConfirmationResult == null) {
      setState(() {
        _errorMessage =
            'Verification session expired. Please tap "Resend Code".';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      await AuthService.instance.verifyPhoneOtp(
        verificationId: _verificationId ?? '',
        smsCode: code,
        name: widget.userName,
        isSignUp: widget.isSignUp,
        webConfirmation: _webConfirmationResult,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: primaryGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            widget.isSignUp
                ? "Account created & verified! Welcome to NurtureAI 🌸"
                : "Welcome back! Verification successful 🌸",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      // Navigate to Home Dashboard and clear backstack
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = AuthService.getFriendlyErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _resendCode() async {
    if (_secondsRemaining > 0 || _isResending) return;

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      await AuthService.instance.sendPhoneOtp(
        phoneNumber: widget.phoneNumber,
        forceResendingToken: _resendToken,
        onCodeSent: (newVerificationId, newResendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = newVerificationId;
            _resendToken = newResendToken;
            _webConfirmationResult = AuthService.instance.webConfirmationResult;
            _isResending = false;
          });
          _startCooldownTimer();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: primaryGreen,
              behavior: SnackBarBehavior.floating,
              content: Text(
                'A new verification code was sent to ${widget.phoneNumber}',
                style: GoogleFonts.plusJakartaSans(color: Colors.white),
              ),
            ),
          );
        },
        onVerificationCompleted: (credential) async {
          try {
            await AuthService.instance.signInWithPhoneCredential(
              credential,
              name: widget.userName,
              isSignUp: widget.isSignUp,
            );
            if (mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const HomeDashboardScreen(),
                ),
                (route) => false,
              );
            }
          } catch (_) {}
        },
        onVerificationFailed: (e) {
          if (!mounted) return;
          setState(() {
            _isResending = false;
            _errorMessage = AuthService.getFriendlyErrorMessage(e);
          });
        },
        onCodeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = AuthService.getFriendlyErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerText =
        '00:${_secondsRemaining.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: const Color(0xFFECE7DF),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 430,
            maxHeight: 932,
          ),
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: linenBackground,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: primaryGreen,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Header
                  Text(
                    "Verify Your Code 📱",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),

                  const SizedBox(height: 10),

                  RichText(
                    text: TextSpan(
                      text: "We sent a 6-digit SMS verification code to:\n",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: const Color(0xFF6B726E),
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: widget.phoneNumber,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Error message banner if any
                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBEBEB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFF0B4B8)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: accentRose,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFF942831),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 6 Digit Code Input Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 48,
                        height: 56,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          autofocus: index == 0,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                          decoration: InputDecoration(
                            counterText: "",
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.zero,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2DBD0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: primaryGreen,
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (val) {
                            if (val.isNotEmpty && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (val.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                            if (_getEnteredOtp().length == 6) {
                              _handleVerify();
                            }
                          },
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 28),

                  // Resend Code row with countdown timer
                  Center(
                    child: _isResending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accentRose,
                            ),
                          )
                        : GestureDetector(
                            onTap: _secondsRemaining == 0 ? _resendCode : null,
                            child: RichText(
                              text: TextSpan(
                                text: _secondsRemaining > 0
                                    ? "Resend code in "
                                    : "Didn't receive code? ",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: const Color(0xFF6B726E),
                                  fontWeight: FontWeight.w500,
                                ),
                                children: [
                                  TextSpan(
                                    text: _secondsRemaining > 0
                                        ? timerText
                                        : "Resend Code",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: _secondsRemaining > 0
                                          ? accentRose
                                          : primaryGreen,
                                      fontWeight: FontWeight.bold,
                                      decoration: _secondsRemaining == 0
                                          ? TextDecoration.underline
                                          : TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 36),

                  // Verify Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isVerifying ? null : _handleVerify,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentRose,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: _isVerifying
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Verify & Continue",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
