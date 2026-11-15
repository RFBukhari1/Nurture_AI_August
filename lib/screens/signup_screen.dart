<<<<<<< HEAD
=======
import 'dart:async';
>>>>>>> origin/main
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import 'home_dashboard_screen.dart';
import 'login_screen.dart';
<<<<<<< HEAD

/// Screen: Create Your Account / Sign Up Screen
///
/// Supports two registration methods:
/// - Phone number + Password (via Cloud Function custom token — no SMS OTP)
/// - Email address + Password (native Firebase Authentication)
=======
import 'otp_verification_screen.dart';

/// Screen: Create Your Account / Sign Up Screen
>>>>>>> origin/main
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _phoneController =
<<<<<<< HEAD
      TextEditingController(text: '+92');
=======
      TextEditingController(text: "+92 300 1234567");
>>>>>>> origin/main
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
<<<<<<< HEAD
      _showError('Please enter your name.');
=======
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your name",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
>>>>>>> origin/main
      return;
    }

    if (!_agreeToTerms) {
<<<<<<< HEAD
      _showError('Please agree to the Terms of Service & Privacy Policy.');
=======
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please agree to the Terms of Service & Privacy Policy.",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
>>>>>>> origin/main
      return;
    }

    if (_isPhoneSelected) {
      await _handlePhoneSignUp(name);
    } else {
      await _handleEmailSignUp(name);
    }
  }

<<<<<<< HEAD
  // ---------------------------------------------------------------------------
  // Phone + Password Registration
  // ---------------------------------------------------------------------------
  Future<void> _handlePhoneSignUp(String name) async {
    final phoneNumber = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (phoneNumber.isEmpty || phoneNumber == '+92') {
      _showError('Please enter your phone number (e.g. +923001234567).');
      return;
    }

    if (password.isEmpty) {
      _showError('Please create a password.');
      return;
    }

    if (password.length < 8) {
      _showError('Password must be at least 8 characters long.');
      return;
    }

    if (confirmPassword.isEmpty) {
      _showError('Please confirm your password.');
      return;
    }

    if (password != confirmPassword) {
      _showError('Passwords do not match. Please check and try again.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.instance.registerWithPhoneAndPassword(
        phoneNumber: phoneNumber,
        password: password,
        name: name,
      );

      if (!mounted) return;
      _showSuccess('Account created! Welcome to NurtureAI 🌸');

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError(AuthService.getFriendlyErrorMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Email + Password Registration
  // ---------------------------------------------------------------------------
  Future<void> _handleEmailSignUp(String name) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty) {
      _showError('Please enter your email address.');
=======
  Future<void> _handlePhoneSignUp(String name) async {
    final phoneNumber = _phoneController.text.trim();

    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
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
                builder: (context) => const HomeDashboardScreen(),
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
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your email address",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
>>>>>>> origin/main
      return;
    }

    if (password.isEmpty) {
<<<<<<< HEAD
      _showError('Please create a password.');
      return;
    }

    if (password.length < 8) {
      _showError('Password must be at least 8 characters long.');
=======
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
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
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Password must be at least 6 characters long",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
>>>>>>> origin/main
      return;
    }

    if (confirmPassword.isEmpty) {
<<<<<<< HEAD
      _showError('Please confirm your password.');
=======
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please confirm your password",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
>>>>>>> origin/main
      return;
    }

    if (password != confirmPassword) {
<<<<<<< HEAD
      _showError('Passwords do not match. Please check and try again.');
      return;
    }

    setState(() => _isLoading = true);
=======
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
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
>>>>>>> origin/main

    try {
      await AuthService.instance.signUpWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;
<<<<<<< HEAD
      _showSuccess('Account created! Welcome to NurtureAI 🌸');
=======

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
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
>>>>>>> origin/main

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
<<<<<<< HEAD
      setState(() => _isLoading = false);
      _showError(AuthService.getFriendlyErrorMessage(e));
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC6A73),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
=======
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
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
>>>>>>> origin/main
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    const backgroundColor = Color(0xFFFAF6EE);
    const textColor = Color(0xFF2C3E2D);
=======
    const backgroundColor = Color(0xFFFAF6EE); // Off-white cream background
    const textColor = Color(0xFF2C3E2D); // Deep forest olive green text
>>>>>>> origin/main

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
<<<<<<< HEAD
              // Top-Right Artwork
=======
              // LAYER 1: Top-Right Sage & Pink Watercolor Vector Artwork (signup_top_right_vector.png)
>>>>>>> origin/main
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

<<<<<<< HEAD
              // Bottom-Right Artwork
=======
              // LAYER 2: Scaled UP Bottom-Right Sage & Pink Watercolor Hill & Leaf Vector Artwork (signup_bottom_right_vector.png)
>>>>>>> origin/main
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

<<<<<<< HEAD
              // Bottom-Left Artwork
=======
              // LAYER 3: Bottom-Left Sage Hill Vector Artwork (login_bottom_left_vector.png)
>>>>>>> origin/main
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

<<<<<<< HEAD
              // Main Content
=======
              // LAYER 5: Main Content (Fits 100% inside 1 Screen Without Scrolling)
>>>>>>> origin/main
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

<<<<<<< HEAD
                        // Back Button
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

                        const SizedBox(height: 16),

                        // Header
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'create your',
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                                color: textColor,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  'account',
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    height: 1.0,
                                    color: textColor,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text('🌸',
                                    style: TextStyle(fontSize: 17)),
                              ],
=======
                        // Top Back Button
                        Row(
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
>>>>>>> origin/main
                            ),
                          ],
                        ),

<<<<<<< HEAD
                        const SizedBox(height: 6),

                        Text(
                          'Start your journey\ntowards a better you.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                            color: textColor.withValues(alpha: 0.85),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Segmented Switcher: Phone | Email
=======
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
                                "create your",
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  height: 1.0,
                                  color: textColor,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Row(
                                children: [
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
                        "Start your journey\ntowards a better you.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: textColor.withValues(alpha: 0.85),
                        ),
                      ),

                      const SizedBox(height: 12),

                        // Phone / Email Segmented Switcher
>>>>>>> origin/main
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
<<<<<<< HEAD
                                      _passwordController.clear();
                                      _confirmPasswordController.clear();
=======
>>>>>>> origin/main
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
<<<<<<< HEAD
                                            'Phone',
=======
                                            "Phone",
>>>>>>> origin/main
                                            style: GoogleFonts.plusJakartaSans(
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
<<<<<<< HEAD
                                      _passwordController.clear();
                                      _confirmPasswordController.clear();
=======
>>>>>>> origin/main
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
<<<<<<< HEAD
                                            'Email',
=======
                                            "Email",
>>>>>>> origin/main
                                            style: GoogleFonts.plusJakartaSans(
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

<<<<<<< HEAD
                        // Sign Up Form Card
=======
                        // STYLE 2 SOFT CREAM GRADIENT VEIL SIGN UP FORM CARD
>>>>>>> origin/main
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
<<<<<<< HEAD
                              // Full Name
                              Text(
                                'full name',
=======
                              // Field 1: "full name"
                              Text(
                                "full name",
>>>>>>> origin/main
                                style: GoogleFonts.plusJakartaSans(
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
<<<<<<< HEAD
                                  hintText: 'your name',
=======
                                  hintText: "your name",
>>>>>>> origin/main
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFFA5ACA8),
                                    fontSize: 13.5,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.person_outline_rounded,
                                    color: Color(0xFF5A665E),
                                    size: 18,
                                  ),
                                  filled: true,
<<<<<<< HEAD
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
=======
                                  fillColor: Colors.white.withValues(alpha: 0.65),
                                  contentPadding: const EdgeInsets.symmetric(
>>>>>>> origin/main
                                    vertical: 11,
                                    horizontal: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
<<<<<<< HEAD
                                      color:
                                          Colors.white.withValues(alpha: 0.90),
=======
                                      color: Colors.white.withValues(alpha: 0.90),
>>>>>>> origin/main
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

<<<<<<< HEAD
                              // Phone number OR email field
                              Text(
                                _isPhoneSelected
                                    ? 'phone number'
                                    : 'email address',
=======
                              // Field 2: "phone number" or "email address"
                              Text(
                                _isPhoneSelected ? "phone number" : "email address",
>>>>>>> origin/main
                                style: GoogleFonts.plusJakartaSans(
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
<<<<<<< HEAD
                                      ? '+92 300 1234567'
                                      : 'name@example.com',
=======
                                      ? "+92 300 1234567"
                                      : "name@example.com",
>>>>>>> origin/main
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
<<<<<<< HEAD
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
=======
                                  fillColor: Colors.white.withValues(alpha: 0.65),
                                  contentPadding: const EdgeInsets.symmetric(
>>>>>>> origin/main
                                    vertical: 11,
                                    horizontal: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
<<<<<<< HEAD
                                      color:
                                          Colors.white.withValues(alpha: 0.90),
=======
                                      color: Colors.white.withValues(alpha: 0.90),
>>>>>>> origin/main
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
<<<<<<< HEAD
                              ),

                              // Password field — shown for BOTH methods
                              const SizedBox(height: 12),
                              Text(
                                'password',
                                style: GoogleFonts.plusJakartaSans(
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
                                  hintText: '••••••••',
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
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.90),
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

                              // Confirm Password — shown for BOTH methods
                              const SizedBox(height: 12),
                              Text(
                                'confirm password',
                                style: GoogleFonts.plusJakartaSans(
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
                                  hintText: '••••••••',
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
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 14,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.90),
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

                              const SizedBox(height: 8),
=======
                                ),
                                                      // If Email is selected: show Password and Confirm Password fields
                              if (!_isPhoneSelected) ...[
                                const SizedBox(height: 12),
                                Text(
                                  "password",
                                  style: GoogleFonts.plusJakartaSans(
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
                                  "confirm password",
                                  style: GoogleFonts.plusJakartaSans(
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
>>>>>>> origin/main

                              // Helper text
                              Row(
                                children: [
<<<<<<< HEAD
                                  const Text('🌱 ',
                                      style: TextStyle(fontSize: 11)),
                                  Text(
                                    'use at least 8 characters for security',
=======
                                  const Text("🌱 ", style: TextStyle(fontSize: 11)),
                                  Text(
                                    _isPhoneSelected
                                        ? "we'll send you an SMS OTP to verify"
                                        : "use at least 6 characters for security",
>>>>>>> origin/main
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF5A7258),
                                    ),
                                  ),
                                ],
                              ),

<<<<<<< HEAD
                              const SizedBox(height: 10),

                              // Terms Checkbox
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
                                            : Colors.white
                                                .withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: _agreeToTerms
                                              ? const Color(0xFF768E71)
                                              : Colors.white
                                                  .withValues(alpha: 0.95),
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
                                          text: 'I agree to the ',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            color: const Color(0xFF2C3E2D),
                                            fontWeight: FontWeight.w500,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: 'Terms of Service',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: const Color(0xFFDC6A73),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            TextSpan(
                                              text: ' and ',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: const Color(0xFF2C3E2D),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            TextSpan(
                                              text: 'Privacy Policy',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                color: const Color(0xFFDC6A73),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            TextSpan(
                                              text: '.',
                                              style: GoogleFonts.plusJakartaSans(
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

                              // Create Account Button
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: ElevatedButton(
                                  onPressed:
                                      _isLoading ? null : _handleSignUp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDC6A73),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    shadowColor: const Color(0xFFDC6A73)
                                        .withValues(alpha: 0.25),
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'create account',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                          ],
                                        ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Log In Link
                              Center(
                                child: GestureDetector(
                                  onTap: _navigateToLogin,
                                  child: RichText(
                                    text: TextSpan(
                                      text: 'already have an account? ',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: const Color(0xFF6B726E),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'log in',
                                          style: GoogleFonts.plusJakartaSans(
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
=======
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
                                        text: "I agree to the ",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: const Color(0xFF2C3E2D),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: "Terms of Service",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: const Color(0xFFDC6A73),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: " and ",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: const Color(0xFF2C3E2D),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          TextSpan(
                                            text: "Privacy Policy",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: const Color(0xFFDC6A73),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ".",
                                            style: GoogleFonts.plusJakartaSans(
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
                                            _isPhoneSelected ? "send otp" : "create account",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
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
                                    text: "already have an account? ",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: const Color(0xFF6B726E),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: "log in",
                                        style: GoogleFonts.plusJakartaSans(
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
>>>>>>> origin/main
        ),
      ),
    );
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> origin/main
