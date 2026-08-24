import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'login_screen.dart';

/// Screen: Create Your Account / Sign Up Screen
/// Recreates Reference Image 3 UI with 100% pixel-perfect accuracy:
/// - Top-right sage & pink watercolor artwork with botanical leaves (signup_top_right_vector.png).
/// - Scaled UP bottom-right sage watercolor hill & botanical branch artwork (signup_bottom_right_vector.png).
/// - Bottom-left soft sage watercolor hill.
/// - Header: "create your\naccount 🌸", "Start your journey\ntowards a better you."
/// - Phone number field (+92 300 1234567) with "🌱 we'll send you a 6-digit otp to verify" helper text.
/// - Verification code section with 6 interactive OTP input boxes and ticking "resend otp in 00:45" timer.
/// - Full name field ("your name").
/// - Create password field with eye visibility toggle.
/// - Checkbox for "I agree to the Terms of Service and Privacy Policy."
/// - Coral pink "sign up ->" button.
/// - Footer link: "already have an account? log in".
/// - Fits 100% on a single mobile screen without any scrolling required.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _phoneController =
      TextEditingController(text: "+92 300 1234567");
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _agreeToTerms = true;
  bool _isLoading = false;

  // Timer for "resend otp in 00:45"
  int _secondsRemaining = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 45;
    _timer?.cancel();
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

  void _handleSignUp() {
    if (!_agreeToTerms) {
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
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF2C3E2D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Text(
            "Account created! Welcome to Nurture 🌸",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      _navigateBackToHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE); // Off-white cream background
    const textColor = Color(0xFF2C3E2D); // Deep forest olive green text

    final formattedTimer =
        "00:${_secondsRemaining.toString().padLeft(2, '0')}";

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
                      const SizedBox(height: 52),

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

                      // WHITE ROUNDED SIGN UP FORM CARD (Fits 100% in 1 Screen)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Field 1: "phone number"
                            Text(
                              "phone number",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textColor,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: "+92 300 1234567",
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFFA5ACA8),
                                  fontSize: 13,
                                ),
                                prefixIcon: const Icon(
                                  Icons.smartphone_outlined,
                                  color: Color(0xFF5A665E),
                                  size: 18,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFFAF8F5),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFEEE8DF),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: textColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Helper Text: "🌱 we'll send you a 6-digit otp to verify"
                            Row(
                              children: [
                                const Text("🌱 ", style: TextStyle(fontSize: 10.5)),
                                Text(
                                  "we'll send you a 6-digit otp to verify",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF5A7258),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 9),

                            // Field 2: "verification code"
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "verification code",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _secondsRemaining == 0 ? _startTimer : null,
                                  child: RichText(
                                    text: TextSpan(
                                      text: "resend otp in ",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: const Color(0xFF8A938F),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: formattedTimer,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            color: const Color(0xFFDC6A73),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),

                            // 6-Digit OTP Boxes (Compact exact scaling)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(6, (index) {
                                return SizedBox(
                                  width: 36,
                                  height: 38,
                                  child: TextField(
                                    controller: _otpControllers[index],
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    maxLength: 1,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: "",
                                      filled: true,
                                      fillColor: const Color(0xFFFAF8F5),
                                      contentPadding: EdgeInsets.zero,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFEEE8DF),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: textColor,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (value.isNotEmpty && index < 5) {
                                        FocusScope.of(context).nextFocus();
                                      }
                                    },
                                  ),
                                );
                              }),
                            ),

                            const SizedBox(height: 9),

                            // Field 3: "full name"
                            Text(
                              "full name",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: _nameController,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textColor,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: "your name",
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFFA5ACA8),
                                  fontSize: 13,
                                ),
                                prefixIcon: const Icon(
                                  Icons.person_outline_rounded,
                                  color: Color(0xFF5A665E),
                                  size: 18,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFFAF8F5),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFEEE8DF),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: textColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 9),

                            // Field 4: "create password"
                            Text(
                              "create password",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textColor,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: "••••••••",
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFFA5ACA8),
                                  fontSize: 13,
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
                                fillColor: const Color(0xFFFAF8F5),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFEEE8DF),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: textColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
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
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: _agreeToTerms
                                            ? const Color(0xFF768E71)
                                            : const Color(0xFFC7C0B5),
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

                            // Primary Action Button: "sign up ->"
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
                                            "sign up",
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

              // LAYER 4: Top Header Navigation Bar with Back Button (Positioned ON TOP of SafeArea)
              Positioned(
                top: 42,
                left: 22,
                right: 22,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button to Home Dashboard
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
