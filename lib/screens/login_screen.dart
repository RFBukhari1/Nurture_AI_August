import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'signup_screen.dart';
import 'otp_verification_screen.dart';
import '../services/auth_service.dart';

/// Screen: Welcome Back / Log In Screen
/// Recreates Reference Image UI with 100% pixel-perfect accuracy:
/// - Top-right floral & watercolor artwork (login_top_right_vector.png).
/// - Bottom-left sage watercolor artwork (login_bottom_left_vector.png).
/// - Bottom-right pink hill & botanical branch artwork (login_bottom_right_vector.png).
/// - Header: "welcome\nback 🌸", "It's good to have\nyou here again."
/// - Rounded white login card with "phone number" input field (+92 300 1234567).
/// - Coral pink "send otp ->" button with interactive OTP modal.
/// - "or continue with" divider and social login buttons (Google, Apple, Leaf).
/// - "don't have an account? sign up" footer link.
/// - Interactive back button navigating to Home Dashboard screen.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController =
      TextEditingController(text: "+92 300 1234567");
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPhoneSelected = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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

  Future<void> _handlePrimaryAction() async {
    if (_isPhoneSelected) {
      await _handleSendPhoneOtp();
    } else {
      await _handleEmailLogin();
    }
  }

  Future<void> _handleSendPhoneOtp() async {
    final rawNumber = _phoneController.text.trim();

    if (rawNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your phone number (e.g., 03001234567 or +923001234567)",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );
      return;
    }

    final normalizedPhone = AuthService.normalizePhoneNumber(rawNumber);
    if (!AuthService.isValidE164(normalizedPhone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter a valid phone number (e.g., 03001234567 or +923001234567)",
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
      phoneNumber: normalizedPhone,
      onCodeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => OtpVerificationScreen(
              phoneNumber: normalizedPhone,
              isSignUp: false,
              initialVerificationId: verificationId,
              initialResendToken: resendToken,
              webConfirmationResult: AuthService.instance.webConfirmationResult,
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
            isSignUp: false,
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

  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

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
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC6A73),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Please enter your password",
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
      await AuthService.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF2C3E2D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Welcome back! Logged in successfully 🌸",
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
        ),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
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
  }

  void _showForgotPasswordDialog() {
    final resetController = TextEditingController(text: _emailController.text.trim());
    bool isResetting = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Forgot Password? 🌸",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2C3E2D),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enter your registered email and we'll send you a link to reset your password.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF6B726E),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: resetController,
                keyboardType: TextInputType.emailAddress,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF2C3E2D),
                ),
                decoration: InputDecoration(
                  hintText: "name@example.com",
                  prefixIcon: const Icon(
                    Icons.mail_outline_rounded,
                    color: Color(0xFF5A665E),
                    size: 18,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 14,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF2C3E2D),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isResetting ? null : () => Navigator.pop(dialogCtx),
              child: Text(
                "Cancel",
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF6B726E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isResetting
                  ? null
                  : () async {
                      final email = resetController.text.trim();
                      if (email.isEmpty) {
                        return;
                      }
                      setDialogState(() {
                        isResetting = true;
                      });
                      try {
                        await AuthService.instance.sendPasswordResetEmail(email: email);
                        if (!dialogCtx.mounted) return;
                        Navigator.pop(dialogCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF2C3E2D),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            content: Text(
                              "Password reset link sent to $email 🌸",
                              style: GoogleFonts.plusJakartaSans(color: Colors.white),
                            ),
                          ),
                        );
                      } catch (err) {
                        setDialogState(() {
                          isResetting = false;
                        });
                        if (!dialogCtx.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFFDC6A73),
                            behavior: SnackBarBehavior.floating,
                            content: Text(
                              AuthService.getFriendlyErrorMessage(err),
                              style: GoogleFonts.plusJakartaSans(color: Colors.white),
                            ),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC6A73),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isResetting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      "Send Reset Link",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSignUpModal() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SignUpScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE); // Off-white cream background
    const textColor = Color(0xFF2C3E2D); // Deep forest olive green text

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
              // LAYER 1: Top-Right Pink & Green Watercolor Vector Artwork (login_top_right_vector.png)
              Positioned(
                top: 0,
                right: 0,
                width: 240,
                height: 290,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/login_top_right_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // LAYER 2: Bottom-Left Sage Green Watercolor Hill Vector Artwork (login_bottom_left_vector.png)
              Positioned(
                bottom: 0,
                left: 0,
                width: 180,
                height: 160,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/login_bottom_left_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomLeft,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // LAYER 3: Bottom-Right Pink Watercolor Hill & Leaf Vector Artwork (login_bottom_right_vector.png)
              Positioned(
                bottom: 0,
                right: 0,
                width: 170,
                height: 160,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/login_bottom_right_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // LAYER 5: Main Content (Header Text & Login Form Card)
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),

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
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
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
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Header Title: "welcome\nback 🌸"
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "welcome",
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  height: 1.05,
                                  color: textColor,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    "back",
                                    style: GoogleFonts.cormorantGaramond(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      height: 1.05,
                                      color: textColor,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text("🌸", style: TextStyle(fontSize: 18)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Subtitle: "It's good to have\nyou here again."
                      Text(
                        "It's good to have\nyou here again.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: textColor.withValues(alpha: 0.85),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TOP CONTINUOUS SEGMENTED BUTTON: Phone & Email (1 continuous button with 2 parts)
                      Container(
                        height: 48,
                        padding: const EdgeInsets.all(4),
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
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.82),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Left Part: Phone
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  if (!_isPhoneSelected) {
                                    setState(() {
                                      _isPhoneSelected = true;
                                    });
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                  decoration: BoxDecoration(
                                    color: _isPhoneSelected
                                        ? const Color(0xFFDC6A73)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(21),
                                    boxShadow: _isPhoneSelected
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFFDC6A73)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.smartphone_outlined,
                                          size: 18,
                                          color: _isPhoneSelected
                                              ? Colors.white
                                              : const Color(0xFF6B726E),
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          "Phone",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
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

                            // Right Part: Email
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  if (_isPhoneSelected) {
                                    setState(() {
                                      _isPhoneSelected = false;
                                    });
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                  decoration: BoxDecoration(
                                    color: !_isPhoneSelected
                                        ? const Color(0xFFDC6A73)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(21),
                                    boxShadow: !_isPhoneSelected
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFFDC6A73)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.mail_outline_rounded,
                                          size: 18,
                                          color: !_isPhoneSelected
                                              ? Colors.white
                                              : const Color(0xFF6B726E),
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          "Email",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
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

                      // STYLE 2 SOFT CREAM GRADIENT VEIL LOGIN FORM CARD
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 22,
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
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.80),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Field: "phone number" or "email address"
                            Text(
                              _isPhoneSelected ? "phone number" : "email address",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 6),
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
                                  size: 19,
                                ),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.65),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 18,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.90),
                                    width: 1.0,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(
                                    color: textColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),

                            // If Email selected: Show Password Field & Forgot Password Link
                            if (!_isPhoneSelected) ...[
                              const SizedBox(height: 14),
                              Text(
                                "password",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 6),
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
                                    size: 19,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: const Color(0xFF5A665E),
                                      size: 19,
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
                                    vertical: 14,
                                    horizontal: 18,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.90),
                                      width: 1.0,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(
                                      color: textColor,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: _showForgotPasswordDialog,
                                  child: Text(
                                    "Forgot Password?",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: const Color(0xFFDC6A73),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 18),

                            // Primary Action Button: "send otp ->" OR "log in ->" (Pill-shaped)
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handlePrimaryAction,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFDC6A73), // Coral pink button color
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  shadowColor: const Color(0xFFDC6A73).withValues(alpha: 0.25),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.2,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            _isPhoneSelected ? "send otp" : "log in",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 17,
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Divider: "or continue with"
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: const Color(0xFF849467).withValues(alpha: 0.25),
                                    thickness: 1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                  child: Text(
                                    "or continue with",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF6B726E),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: const Color(0xFF849467).withValues(alpha: 0.25),
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Social Buttons (Google, Apple, Leaf)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Google Button
                                _buildSocialButton(
                                  child: Text(
                                    "G",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF4285F4),
                                    ),
                                  ),
                                  onTap: _handlePrimaryAction,
                                ),
                                const SizedBox(width: 16),

                                // Apple Button
                                _buildSocialButton(
                                  child: const Icon(
                                    Icons.apple_rounded,
                                    color: textColor,
                                    size: 22,
                                  ),
                                  onTap: _handlePrimaryAction,
                                ),
                                const SizedBox(width: 16),

                                // Leaf Guest Button
                                _buildSocialButton(
                                  child: const Icon(
                                    Icons.eco_outlined,
                                    color: Color(0xFF536E52),
                                    size: 20,
                                  ),
                                  onTap: _handlePrimaryAction,
                                ),
                              ],
                            ),

                            const SizedBox(height: 22),

                            // Footer Link: "don't have an account? sign up"
                            Center(
                              child: GestureDetector(
                                onTap: _showSignUpModal,
                                child: RichText(
                                  text: TextSpan(
                                    text: "don't have an account? ",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: const Color(0xFF5A665E),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: "sign up",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          color: const Color(0xFFDC6A73), // Coral pink link color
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
  }

  Widget _buildSocialButton({required Widget child, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.40),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.0,
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}
