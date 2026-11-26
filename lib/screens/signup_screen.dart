import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/app_language_service.dart';
import '../services/auth_service.dart';
import '../widgets/language_toggle_pill.dart';
import 'home_dashboard_screen.dart';
import 'initial_questionnaire_screen.dart';
import 'login_screen.dart';
import 'otp_verification_screen.dart';

/// Screen: Create Your Account / Sign Up Screen
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _phoneController =
      TextEditingController(text: "+92 ");
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isPhoneSelected = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeDashboardScreen(),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your name",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please agree to the Terms of Service & Privacy Policy.",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (_isPhoneSelected) {
      await _handlePhoneSignUp(name);
    } else {
      await _handleEmailSignUp(name);
    }
  }

  Future<void> _handlePhoneSignUp(String name) async {
    final phoneNumber = _phoneController.text.trim();

    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your phone number (+92...)",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await AuthService.instance.sendPhoneOtp(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => OtpVerificationScreen(
              phoneNumber: phoneNumber,
              isSignUp: true,
              userName: name,
              initialVerificationId: verificationId,
              initialResendToken: resendToken,
            ),
          ),
        );
      },
      onVerificationCompleted: (credential) async {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        try {
          await AuthService.instance.signInWithPhoneCredential(
            credential,
            name: name,
            isSignUp: true,
          );
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const InitialQuestionnaireScreen(),
              ),
            );
          }
        } catch (_) {}
      },
      onVerificationFailed: (e) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            content: Text(
              AuthService.getFriendlyErrorMessage(e),
              style: GoogleFonts.plusJakartaSans(color: Colors.white),
            ),
          ),
        );
      },
      onCodeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  Future<void> _handleEmailSignUp(String name) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your email address",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please create a password",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Password must be at least 6 characters long",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please confirm your password",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Passwords do not match. Please check and try again.",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.instance.signUpWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFF2C3E2D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Account created! Welcome to NurtureAI 🌸",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const InitialQuestionnaireScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            AuthService.getFriendlyErrorMessage(e),
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE); // Off-white cream background
    const textColor = Color(0xFF2C3E2D); // Deep forest olive green text

    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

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
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: backgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // LAYER 1: Top-Right Sage & Pink Watercolor Vector Artwork (signup_top_right_vector.png)
              Positioned(
                top: 0,
                right: 0,
                width: 250,
                height: 320,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/signup_top_right_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // LAYER 2: Scaled UP Bottom-Right Sage & Pink Watercolor Hill & Leaf Vector Artwork (signup_bottom_right_vector.png)
              Positioned(
                bottom: 0,
                right: 0,
                width: 280,
                height: 340,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/signup_bottom_right_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // LAYER 3: Bottom-Left Sage Hill Vector Artwork (login_bottom_left_vector.png)
              Positioned(
                bottom: 0,
                left: 0,
                width: 220,
                height: 200,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/login_bottom_left_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomLeft,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // LAYER 5: Main Content (Fits 100% inside 1 Screen Without Scrolling)
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),

                        // Top Bar: Back Button & Language Toggle Pill
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _navigateBackToHome,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.06),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: textColor,
                                  size: 18,
                                ),
                              ),
                            ),
                            const LanguageTogglePill(isDarkHeader: false),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Header Title: "create your\naccount 🌸"
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isUrdu ? "نیا اکاؤنٹ بنائیں" : "create your",
                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                          height: 1.8,
                                        )
                                      : GoogleFonts.cormorantGaramond(
                                          fontSize: 30,
                                          fontWeight: FontWeight.bold,
                                          height: 1.0,
                                          color: textColor,
                                          letterSpacing: -0.3,
                                        ),
                                ),
                                Row(
                                  children: [
                                    if (!isUrdu)
                                      Text(
                                        "account",
                                        style: GoogleFonts.cormorantGaramond(
                                          fontSize: 30,
                                          fontWeight: FontWeight.bold,
                                          height: 1.0,
                                          color: textColor,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                    const SizedBox(width: 6),
                                    const Text("🌸", style: TextStyle(fontSize: 17)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Subtitle: "Start your journey\ntowards a better you."
                        Text(
                          isUrdu
                              ? "ایک بہتر اور پُرسکون زندگی کا آغاز کریں۔"
                              : "Start your journey\ntowards a better you.",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: textColor.withValues(alpha: 0.85),
                                  height: 1.8,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                  color: textColor.withValues(alpha: 0.85),
                                ),
                        ),

                        const SizedBox(height: 12),

                        // Phone / Email Segmented Switcher
                        Container(
                          width: double.infinity,
                          height: 42,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: const [0.0, 0.65, 1.0],
                              colors: [
                                const Color(0xFFF0E3CC).withValues(alpha: 0.85),
                                const Color(0xFFFAF3E6).withValues(alpha: 0.75),
                                const Color(0xFFFAF6EE).withValues(alpha: 0.35),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.82),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _isPhoneSelected = true;
                                    });
                                  },
                                  child: Container(
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      color: _isPhoneSelected
                                          ? const Color(0xFFDC6A73)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(19),
                                      boxShadow: _isPhoneSelected
                                          ? [
                                              BoxShadow(
                                                color: const Color(0xFFDC6A73)
                                                    .withValues(alpha: 0.30),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.smartphone_outlined,
                                            size: 16,
                                            color: _isPhoneSelected
                                                ? Colors.white
                                                : const Color(0xFF6B726E),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            isUrdu ? "فون" : "Phone",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 11.5,
                                                    fontWeight: _isPhoneSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: _isPhoneSelected
                                                        ? Colors.white
                                                        : const Color(0xFF6B726E),
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 13,
                                                    fontWeight: _isPhoneSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: _isPhoneSelected
                                                        ? Colors.white
                                                        : const Color(0xFF6B726E),
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _isPhoneSelected = false;
                                    });
                                  },
                                  child: Container(
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      color: !_isPhoneSelected
                                          ? const Color(0xFFDC6A73)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(19),
                                      boxShadow: !_isPhoneSelected
                                          ? [
                                              BoxShadow(
                                                color: const Color(0xFFDC6A73)
                                                    .withValues(alpha: 0.30),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.mail_outline_rounded,
                                            size: 16,
                                            color: !_isPhoneSelected
                                                ? Colors.white
                                                : const Color(0xFF6B726E),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            isUrdu ? "ای میل" : "Email",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 11.5,
                                                    fontWeight: !_isPhoneSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: !_isPhoneSelected
                                                        ? Colors.white
                                                        : const Color(0xFF6B726E),
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 13,
                                                    fontWeight: !_isPhoneSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: !_isPhoneSelected
                                                        ? Colors.white
                                                        : const Color(0xFF6B726E),
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // STYLE 2 SOFT CREAM GRADIENT VEIL SIGN UP FORM CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: const [0.0, 0.65, 1.0],
                              colors: [
                                const Color(0xFFF0E3CC).withValues(alpha: 0.94),
                                const Color(0xFFFAF3E6).withValues(alpha: 0.85),
                                const Color(0xFFFAF6EE).withValues(alpha: 0.35),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.80),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 16,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Field 1: "full name"
                              Text(
                                isUrdu ? "پورا نام" : "full name",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                        height: 1.7,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                              ),
                              const SizedBox(height: 5),
                              TextField(
                                controller: _nameController,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  color: textColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText: isUrdu ? "آپ کا نام" : "your name",
                                  hintStyle: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          color: const Color(0xFFA5ACA8),
                                          fontSize: 12,
                                          height: 1.6,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          color: const Color(0xFFA5ACA8),
                                          fontSize: 13.5,
                                        ),
                                  prefixIcon: const Icon(
                                    Icons.person_outline_rounded,
                                    color: Color(0xFF5A665E),
                                    size: 18,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.65),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.90),
                                      width: 1.0,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: textColor,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Field 2: "phone number" or "email address"
                              Text(
                                isUrdu
                                    ? (_isPhoneSelected ? "فون نمبر" : "ای میل ایڈریس")
                                    : (_isPhoneSelected ? "phone number" : "email address"),
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                        height: 1.7,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                              ),
                              const SizedBox(height: 5),
                              TextField(
                                key: ValueKey<bool>(_isPhoneSelected),
                                controller: _isPhoneSelected
                                    ? _phoneController
                                    : _emailController,
                                keyboardType: _isPhoneSelected
                                    ? TextInputType.phone
                                    : TextInputType.emailAddress,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  color: textColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText: _isPhoneSelected
                                      ? "+92 300 1234567"
                                      : "name@example.com",
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFFA5ACA8),
                                    fontSize: 13.5,
                                  ),
                                  prefixIcon: Icon(
                                    _isPhoneSelected
                                        ? Icons.smartphone_outlined
                                        : Icons.mail_outline_rounded,
                                    color: const Color(0xFF5A665E),
                                    size: 18,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.65),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.90),
                                      width: 1.0,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: textColor,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              // If Email is selected: show Password and Confirm Password fields
                              if (!_isPhoneSelected) ...[
                                const SizedBox(height: 12),
                                Text(
                                  isUrdu ? "پاس ورڈ" : "password",
                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                          height: 1.7,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                ),
                                const SizedBox(height: 5),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    color: textColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "••••••••",
                                    hintStyle: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFA5ACA8),
                                      fontSize: 13.5,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                      color: Color(0xFF5A665E),
                                      size: 18,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: const Color(0xFF5A665E),
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(alpha: 0.65),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                      horizontal: 14,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.90),
                                        width: 1.0,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                        color: textColor,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),
                                Text(
                                  isUrdu ? "پاس ورڈ کی تصدیق" : "confirm password",
                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                          height: 1.7,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                ),
                                const SizedBox(height: 5),
                                TextField(
                                  controller: _confirmPasswordController,
                                  obscureText: _obscureConfirmPassword,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    color: textColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "••••••••",
                                    hintStyle: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFA5ACA8),
                                      fontSize: 13.5,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.lock_reset_rounded,
                                      color: Color(0xFF5A665E),
                                      size: 18,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureConfirmPassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: const Color(0xFF5A665E),
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        });
                                      },
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(alpha: 0.65),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                      horizontal: 14,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.90),
                                        width: 1.0,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                        color: textColor,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 6),

                              // Helper text
                              Row(
                                children: [
                                  const Text("🌱 ", style: TextStyle(fontSize: 11)),
                                  Expanded(
                                    child: Text(
                                      isUrdu
                                          ? (_isPhoneSelected
                                              ? "ہم تصدیق کے لیے ایس ایم ایس کوڈ بھیجیں گے"
                                              : "حفاظت کے لیے کم از کم 6 حروف لکھیں")
                                          : (_isPhoneSelected
                                              ? "we'll send you an SMS OTP to verify"
                                              : "use at least 6 characters for security"),
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF5A7258),
                                              height: 1.6,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF5A7258),
                                            ),
                                    ),
                                  ),
                                ],
                              ),

                            const SizedBox(height: 10),

                            // Checkbox Row: Terms of Service & Privacy Policy
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _agreeToTerms = !_agreeToTerms;
                                });
                              },
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    margin: const EdgeInsets.only(top: 1),
                                    decoration: BoxDecoration(
                                      color: _agreeToTerms
                                          ? const Color(0xFF768E71)
                                          : Colors.white.withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: _agreeToTerms
                                            ? const Color(0xFF768E71)
                                            : Colors.white.withValues(alpha: 0.95),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: _agreeToTerms
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 13,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        text: isUrdu ? "میں " : "I agree to the ",
                                        style: isUrdu
                                            ? GoogleFonts.notoNastaliqUrdu(
                                                fontSize: 11,
                                                color: const Color(0xFF2C3E2D),
                                                fontWeight: FontWeight.w500,
                                                height: 1.6,
                                              )
                                            : GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: const Color(0xFF2C3E2D),
                                                fontWeight: FontWeight.w500,
                                              ),
                                        children: [
                                          TextSpan(
                                            text: isUrdu ? "سروس کی شرائط" : "Terms of Service",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 11,
                                                    color: const Color(0xFFDC6A73),
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    color: const Color(0xFFDC6A73),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                          ),
                                          TextSpan(
                                            text: isUrdu ? " اور " : " and ",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 11,
                                                    color: const Color(0xFF2C3E2D),
                                                    fontWeight: FontWeight.w500,
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    color: const Color(0xFF2C3E2D),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                          ),
                                          TextSpan(
                                            text: isUrdu ? "پرائیویسی پالیسی" : "Privacy Policy",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 11,
                                                    color: const Color(0xFFDC6A73),
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    color: const Color(0xFFDC6A73),
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                          ),
                                          TextSpan(
                                            text: isUrdu ? " سے متفق ہوں۔" : ".",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 11,
                                                    color: const Color(0xFF2C3E2D),
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 11.5,
                                                    color: const Color(0xFF2C3E2D),
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Primary Action Button: "send otp ->" OR "create account ->"
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleSignUp,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFDC6A73),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  shadowColor:
                                      const Color(0xFFDC6A73).withValues(alpha: 0.25),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.0,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            isUrdu
                                                ? (_isPhoneSelected ? "کوڈ بھیجیں" : "اکاؤنٹ بنائیں")
                                                : (_isPhoneSelected ? "send otp" : "create account"),
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                          ),
                                          const SizedBox(width: 6),
                                          Icon(
                                            isUrdu ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Footer Link: "already have an account? log in"
                            Center(
                              child: GestureDetector(
                                onTap: _navigateToLogin,
                                child: RichText(
                                  text: TextSpan(
                                    text: isUrdu ? "پہلے سے اکاؤنٹ موجود ہے؟ " : "already have an account? ",
                                    style: isUrdu
                                        ? GoogleFonts.notoNastaliqUrdu(
                                            fontSize: 11.5,
                                            color: const Color(0xFF6B726E),
                                            fontWeight: FontWeight.w500,
                                            height: 1.6,
                                          )
                                        : GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: const Color(0xFF6B726E),
                                            fontWeight: FontWeight.w500,
                                          ),
                                    children: [
                                      TextSpan(
                                        text: isUrdu ? "لاگ اِن کریں" : "log in",
                                        style: isUrdu
                                            ? GoogleFonts.notoNastaliqUrdu(
                                                fontSize: 11.5,
                                                color: const Color(0xFFDC6A73),
                                                fontWeight: FontWeight.bold,
                                                height: 1.6,
                                              )
                                            : GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                color: const Color(0xFFDC6A73),
                                                fontWeight: FontWeight.bold,
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          ],
        ),
        ),
      ),
    );
      },
    );
  }
}