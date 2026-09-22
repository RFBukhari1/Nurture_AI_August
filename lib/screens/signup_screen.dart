import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import 'home_dashboard_screen.dart';
import 'login_screen.dart';
import 'otp_verification_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController(text: "+92 300 1234567");
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  final AuthService _authService = AuthService();

  bool _isPhoneSelected = true;
  bool _isLoading = false;
  bool _agreeToTerms = true;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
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

  void _handleSignUp() async {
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

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name.')),
      );
      return;
    }

    if (!_isPhoneSelected) {
      if (_passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a password.')),
        );
        return;
      }
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match.')),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isPhoneSelected) {
        final phone = _phoneController.text.trim();
        await _authService.sendPhoneOtp(
          phoneNumber: phone,
          codeSent: (verificationId) {
            if (mounted) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OtpVerificationScreen(
                    identifier: phone,
                    name: _nameController.text.trim(),
                    verificationId: verificationId,
                  ),
                ),
              );
            }
          },
          verificationFailed: (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Verification failed: ${e.message}')),
              );
            }
          },
        );
      } else {
        final email = _emailController.text.trim();
        await _authService.signUpWithEmailAndPassword(
          name: _nameController.text.trim(),
          email: email,
          password: _passwordController.text,
        );
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
              // BACKGROUND ARTWORK - Adapted from Login
              Positioned(
                top: 0,
                right: 0,
                width: 240,
                height: 290,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/signup_top_right_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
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
              Positioned(
                bottom: 0,
                right: 0,
                width: 170,
                height: 160,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/signup_bottom_right_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // MAIN CONTENT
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
                                      "account",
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

                        // Subtitle
                        Text(
                          "Start your journey\ntowards a better you.",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            color: textColor.withValues(alpha: 0.85),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // TOP CONTINUOUS SEGMENTED BUTTON: Phone & Email
                        Container(
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF8F5),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: const Color(0xFFE2DBD0),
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

                        // WHITE ROUNDED FORM CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Field: "full name"
                              Text(
                                "full name",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _nameController,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  color: textColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText: "your name",
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFFA5ACA8),
                                    fontSize: 13.5,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.person_outline_rounded,
                                    color: Color(0xFF5A665E),
                                    size: 19,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFFAF8F5),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 18,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFEEE8DF),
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

                              const SizedBox(height: 16),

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
                                  fillColor: const Color(0xFFFAF8F5),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 18,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFEEE8DF),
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

                              if (!_isPhoneSelected) ...[
                                const SizedBox(height: 16),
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
                                  obscureText: !_isPasswordVisible,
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
                                        _isPasswordVisible
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: const Color(0xFF8A938F),
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFFAF8F5),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 18,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: const BorderSide(color: textColor, width: 1.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "confirm password",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _confirmPasswordController,
                                  obscureText: !_isConfirmPasswordVisible,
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
                                        _isConfirmPasswordVisible
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: const Color(0xFF8A938F),
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                        });
                                      },
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFFAF8F5),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 18,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(24),
                                      borderSide: const BorderSide(color: textColor, width: 1.5),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 16),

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

                              const SizedBox(height: 20),

                              // Primary Action Button: "sign up ->" (Matches Login)
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _handleSignUp,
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
                                              _isPhoneSelected ? "send otp" : "create account",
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
                                  const Expanded(
                                    child: Divider(color: Color(0xFFEBE5DB), thickness: 1),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                    child: Text(
                                      "or continue with",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF8C9590),
                                      ),
                                    ),
                                  ),
                                  const Expanded(
                                    child: Divider(color: Color(0xFFEBE5DB), thickness: 1),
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
                                    onTap: () {},
                                  ),
                                  const SizedBox(width: 16),

                                  // Apple Button
                                  _buildSocialButton(
                                    child: const Icon(
                                      Icons.apple_rounded,
                                      color: textColor,
                                      size: 22,
                                    ),
                                    onTap: () {},
                                  ),
                                  const SizedBox(width: 16),

                                  // Leaf Guest Button
                                  _buildSocialButton(
                                    child: const Icon(
                                      Icons.eco_outlined,
                                      color: Color(0xFF536E52),
                                      size: 20,
                                    ),
                                    onTap: () {},
                                  ),
                                ],
                              ),

                              const SizedBox(height: 22),

                              // Footer Link: "already have an account? log in"
                              Center(
                                child: GestureDetector(
                                  onTap: _navigateToLogin,
                                  child: RichText(
                                    text: TextSpan(
                                      text: "already have an account? ",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        color: const Color(0xFF6B726E),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "log in",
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
          color: const Color(0xFFFAF8F5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEEE8DF)),
        ),
        child: Center(child: child),
      ),
    );
  }
}

