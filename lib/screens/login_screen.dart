import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import 'home_dashboard_screen.dart';
import 'otp_verification_screen.dart';
import 'signup_screen.dart';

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
  final AuthService authService;

  const LoginScreen({
    super.key,
    this.authService = const AuthService(),
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isEmailAuth = false; // Toggle between phone and email auth
  bool _obscurePassword = true;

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

  // ------------------------------------------------------------
  // LOGIN: SEND OTP
  // ------------------------------------------------------------

  Future<void> _handleSendOtp() async {
    FocusScope.of(context).unfocus();

    // Validate the phone number using the existing AuthService method.
    final normalizedPhone =
        widget.authService.normalizePakistaniPhoneNumber(
      _phoneController.text,
    );

    if (normalizedPhone == null) {
      _showError(
        _phoneController.text.trim().isEmpty
            ? 'Please enter your phone number.'
            : 'Please enter a valid Pakistani phone number.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Send a REAL Firebase SMS OTP.
      await widget.authService.sendOtp(normalizedPhone);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // Navigate to the existing OtpVerificationScreen.
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) {
            return OtpVerificationScreen(
              phoneNumber: normalizedPhone,
              authService: widget.authService,
              onVerified: () async {
                await _completeLogin();
              },
            );
          },
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showFirebaseError(e.code);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showError('Something went wrong. Please try again.');
    }
  }

  // ------------------------------------------------------------
  // LOGIN: POST-OTP VERIFICATION
  // ------------------------------------------------------------

  Future<void> _completeLogin() async {
    try {
      // Check whether the authenticated user has a Firestore profile.
      final isRegistered =
          await widget.authService.isRegisteredUser();

      if (!mounted) return;

      if (isRegistered) {
        // User exists in Firestore — login successful.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF2C3E2D),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Text(
              'Welcome back! You are now logged in 🌸',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const HomeDashboardScreen(),
          ),
          (route) => false,
        );
      } else {
        // Phone authenticated but no NurtureAI account exists.
        // Sign out and redirect to sign up.
        await widget.authService.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC6A73),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Text(
              'This phone number is not registered. Please create an account first.',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
              ),
            ),
          ),
        );

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const SignUpScreen(),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showError(
        'Login verification failed. Please try again.',
      );
    }
  }

  // ------------------------------------------------------------
  // LOGIN: EMAIL
  // ------------------------------------------------------------

  Future<void> _handleEmailLogin() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address.');
      return;
    }

    if (password.isEmpty) {
      _showError('Please enter your password.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.authService.loginWithEmail(
        email: email,
        password: password,
      );

      if (!mounted) return;

      final isRegistered = await widget.authService.isRegisteredUser();

      if (!mounted) return;

      if (isRegistered) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF2C3E2D),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Text(
              'Welcome back! You are now logged in \uD83C\uDF38',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const HomeDashboardScreen(),
          ),
          (route) => false,
        );
      } else {
        await widget.authService.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC6A73),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Text(
              'This email is not registered with a NurtureAI profile. Please create an account first.',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
              ),
            ),
          ),
        );

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const SignUpScreen(),
          ),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      _showFirebaseError(e.code);
    } catch (e) {
      if (!mounted) return;
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address to reset your password.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.authService.sendPasswordResetEmail(email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF2C3E2D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(
            'Password reset email sent. Please check your inbox.',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      _showFirebaseError(e.code);
    } catch (e) {
      if (!mounted) return;
      _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // FIREBASE ERROR HANDLING
  // ------------------------------------------------------------

  void _showFirebaseError(String code) {
    _showError(
      AuthException(code).userFriendlyMessage,
    );
  }

  // ------------------------------------------------------------
  // ERROR SNACKBAR
  // ------------------------------------------------------------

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
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // NAVIGATION
  // ------------------------------------------------------------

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

              // LAYER 4: Top Header Navigation Bar with Back Button
              Positioned(
                top: 45,
                left: 24,
                right: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button to Home Dashboard
                    GestureDetector(
                      onTap: _navigateBackToHome,
                      child: Container(
                        width: 40,
                        height: 40,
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
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // LAYER 5: Main Content (Header Text & Login Form Card)
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 58),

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

                      const SizedBox(height: 22),

                      // WHITE ROUNDED LOGIN FORM CARD (Matching Reference Image Exact Scaling)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 22,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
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
                            _buildToggle(textColor),
                            const SizedBox(height: 20),
                            if (!_isEmailAuth) _buildPhoneForm(textColor) else _buildEmailForm(textColor),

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
                                // TODO: Implement Google Sign-In when required.
                                _buildSocialButton(
                                  child: Text(
                                    "G",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF4285F4),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // TODO: Implement Apple Sign-In when required.
                                _buildSocialButton(
                                  child: const Icon(
                                    Icons.apple_rounded,
                                    color: textColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // TODO: Implement guest/leaf login when required.
                                _buildSocialButton(
                                  child: const Icon(
                                    Icons.eco_outlined,
                                    color: Color(0xFF536E52),
                                    size: 20,
                                  ),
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
                                      color: const Color(0xFF6B726E),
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

  Widget _buildToggle(Color textColor) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEE8DF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isEmailAuth = false),
              child: Container(
                decoration: BoxDecoration(
                  color: !_isEmailAuth ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: !_isEmailAuth
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  "Phone",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: !_isEmailAuth ? FontWeight.bold : FontWeight.w500,
                    color: !_isEmailAuth ? textColor : const Color(0xFFA5ACA8),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isEmailAuth = true),
              child: Container(
                decoration: BoxDecoration(
                  color: _isEmailAuth ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _isEmailAuth
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  "Email",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: _isEmailAuth ? FontWeight.bold : FontWeight.w500,
                    color: _isEmailAuth ? textColor : const Color(0xFFA5ACA8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneForm(Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "phone number",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: "+92 300 1234567",
            hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFFA5ACA8),
              fontSize: 13.5,
            ),
            prefixIcon: const Icon(
              Icons.smartphone_outlined,
              color: Color(0xFF5A665E),
              size: 19,
            ),
            filled: true,
            fillColor: const Color(0xFFFAF8F5),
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
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSendOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC6A73),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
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
                        "send otp",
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
      ],
    );
  }

  Widget _buildEmailForm(Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "email",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: "you@example.com",
            hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFFA5ACA8),
              fontSize: 13.5,
            ),
            prefixIcon: const Icon(
              Icons.email_outlined,
              color: Color(0xFF5A665E),
              size: 19,
            ),
            filled: true,
            fillColor: const Color(0xFFFAF8F5),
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
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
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
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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
            fillColor: const Color(0xFFFAF8F5),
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
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: _isLoading ? null : _handleForgotPassword,
            child: Text(
              "forgot password?",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFDC6A73),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleEmailLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C3E2D), // Deep green for email login
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              shadowColor: const Color(0xFF2C3E2D).withValues(alpha: 0.25),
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
                : Text(
                    "login",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
