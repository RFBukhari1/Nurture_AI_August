import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';

import '../services/auth_service.dart';
import 'home_dashboard_screen.dart';
import 'login_screen.dart';
import 'otp_verification_screen.dart';

/// Sign Up Screen
///
/// Registration flow:
/// 1. User enters phone number and name.
/// 2. Firebase sends a real SMS OTP.
/// 3. User enters OTP on OtpVerificationScreen.
/// 4. Firebase verifies the OTP.
/// 5. User information is saved in Firestore.
/// 6. User is taken to the Home Dashboard.
///
/// Note:
/// Firebase Phone Authentication uses the phone number + OTP.
/// The password field is retained because it is part of the
/// current UI design, but it is not used for authentication.
class SignUpScreen extends StatefulWidget {
  final AuthService authService;

  const SignUpScreen({
    super.key,
    this.authService = const AuthService(),
  });

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = true;
  bool _isLoading = false;
  bool _isEmailAuth = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // NAVIGATION
  // ------------------------------------------------------------

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const HomeDashboardScreen(),
        ),
      );
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  // ------------------------------------------------------------
  // SIGN UP
  // ------------------------------------------------------------

  Future<void> _handleSignUp() async {
    FocusScope.of(context).unfocus();

    // Check terms and conditions.
    if (!_agreeToTerms) {
      _showError(
        'Please agree to the Terms of Service & Privacy Policy.',
      );
      return;
    }

    // Validate name.
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter your name.');
      return;
    }

    if (name.length < 2) {
      _showError('Please enter a valid name.');
      return;
    }

    // Validate phone number.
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
      // Send REAL Firebase SMS OTP.
      await widget.authService.sendOtp(normalizedPhone);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // Open OTP verification screen.
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) {
            return OtpVerificationScreen(
              phoneNumber: normalizedPhone,
              authService: widget.authService,
              onVerified: () async {
                await _completeRegistration(
                  name: name,
                  phoneNumber: normalizedPhone,
                );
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

      _showError(
        'Something went wrong. Please try again.',
      );
    }
  }

  // ------------------------------------------------------------
  // SIGN UP: EMAIL
  // ------------------------------------------------------------

  Future<void> _handleEmailSignUp() async {
    FocusScope.of(context).unfocus();

    if (!_agreeToTerms) {
      _showError('Please agree to the Terms of Service & Privacy Policy.');
      return;
    }

    final name = _nameController.text.trim();
    if (name.isEmpty || name.length < 2) {
      _showError('Please enter a valid name.');
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address.');
      return;
    }

    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password.isEmpty || password.length < 6) {
      _showError('Password must be at least 6 characters.');
      return;
    }

    if (password != confirmPassword) {
      _showError('Passwords do not match.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.authService.registerWithEmail(
        email: email,
        password: password,
      );

      if (!mounted) return;

      await _completeRegistration(
        name: name,
        email: email,
        authMethod: 'email',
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
  // SAVE USER TO FIRESTORE
  // ------------------------------------------------------------

  Future<void> _completeRegistration({
    required String name,
    String? phoneNumber,
    String? email,
    String authMethod = 'phone',
  }) async {
    try {
      // Save user profile to Firestore via AuthService.
      // This creates the users/{uid} document with the
      // complete schema: uid, name, phoneNumber, email, authMethod, createdAt, updatedAt.
      await widget.authService.saveUserProfile(
        name: name,
        phoneNumber: phoneNumber,
        email: email,
        authMethod: authMethod,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF2C3E2D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(
            'Account created! Welcome to Nurture 🌸',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const HomeDashboardScreen(),
        ),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;

      _showError(e.userFriendlyMessage);
    } on FirebaseException catch (e) {
      if (!mounted) return;

      _showError(AuthException(e.code).userFriendlyMessage);
    } catch (e) {
      if (!mounted) return;

      _showError(
        'Account verified, but your profile could not be saved. '
        'Please try again.',
      );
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
  // UI
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE);
    const textColor = Color(0xFF2C3E2D);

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
              // ------------------------------------------------
              // TOP RIGHT ARTWORK
              // ------------------------------------------------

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

              // ------------------------------------------------
              // BOTTOM RIGHT ARTWORK
              // ------------------------------------------------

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

              // ------------------------------------------------
              // BOTTOM LEFT ARTWORK
              // ------------------------------------------------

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

              // ------------------------------------------------
              // BACK BUTTON
              // ------------------------------------------------

              Positioned(
                top: 42,
                left: 22,
                child: GestureDetector(
                  onTap: _navigateBackToHome,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: textColor,
                      size: 16,
                    ),
                  ),
                ),
              ),

              // ------------------------------------------------
              // MAIN CONTENT
              // ------------------------------------------------

              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    22,
                    52,
                    22,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // ------------------------------------------------
                      // HEADER
                      // ------------------------------------------------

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
                            style:
                                GoogleFonts.cormorantGaramond(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                              color: textColor,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '🌸',
                            style: TextStyle(fontSize: 17),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Start your journey\ntowards a better you.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color:
                              textColor.withValues(alpha: 0.85),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ------------------------------------------------
                      // FORM CARD
                      // ------------------------------------------------

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            _buildToggle(textColor),
                            const SizedBox(height: 18),
                            
                            // ------------------------------------------------
                            // FULL NAME (Shared)
                            // ------------------------------------------------
                            Text(
                              'full name',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textColor,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'your name',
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
                                  borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: textColor, width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 9),

                            if (!_isEmailAuth) _buildPhoneForm(textColor) else _buildEmailForm(textColor),

                            const SizedBox(height: 10),

                            // ------------------------------------------------
                            // LOGIN LINK
                            // ------------------------------------------------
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
            ],
          ),
        ),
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
          'phone number',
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
            hintText: '+92 300 1234567',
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
            contentPadding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Text('🌱 ', style: TextStyle(fontSize: 10.5)),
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
        const SizedBox(height: 12),
        _buildTermsCheckbox(textColor),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSignUp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC6A73),
              disabledBackgroundColor: const Color(0xFFE5A5AA),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'sign up',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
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
          'email',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: 'you@example.com',
            hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFFA5ACA8),
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.email_outlined,
              color: Color(0xFF5A665E),
              size: 18,
            ),
            filled: true,
            fillColor: const Color(0xFFFAF8F5),
            contentPadding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'create password',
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
            hintText: '••••••••',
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
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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
            contentPadding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'confirm password',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: '••••••••',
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
                _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: const Color(0xFF5A665E),
                size: 18,
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
            filled: true,
            fillColor: const Color(0xFFFAF8F5),
            contentPadding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: textColor, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildTermsCheckbox(textColor),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleEmailSignUp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C3E2D), // Deep green for email registration
              disabledBackgroundColor: const Color(0xFF2C3E2D).withValues(alpha: 0.6),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'sign up',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsCheckbox(Color textColor) {
    return GestureDetector(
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
              color: _agreeToTerms ? const Color(0xFF768E71) : Colors.white,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: _agreeToTerms ? const Color(0xFF768E71) : const Color(0xFFC7C0B5),
                width: 1.5,
              ),
            ),
            child: _agreeToTerms ? const Icon(Icons.check_rounded, size: 13, color: Colors.white) : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                text: 'I agree to the ',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: textColor,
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
                      color: textColor,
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
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}