import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'otp_verification_screen.dart';
import 'signup_screen.dart';
import '../services/app_language_service.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';
import '../widgets/language_toggle_pill.dart';

/// Screen: Welcome Back / Log In Screen
///
/// Supports two login methods:
/// - Phone number + Password (via Cloud Function custom token — no SMS OTP)
/// - Email address + Password (native Firebase Authentication)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController =
      TextEditingController(text: '+92');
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
      await _handlePhoneLogin();
    } else {
      await _handleEmailLogin();
    }
  }

  // ---------------------------------------------------------------------------
  // Phone + Password Login
  // ---------------------------------------------------------------------------
  Future<void> _handlePhoneLogin() async {
    final phoneNumber = _phoneController.text.trim();
    final password = _passwordController.text;

    if (phoneNumber.isEmpty || phoneNumber == '+92') {
      _showError('Please enter your phone number (e.g. +923001234567).');
      return;
    }

    if (password.isEmpty) {
      _showError('Please enter your password.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Send 6-digit OTP via Android offline SmsManager before completing login
      final otpBundle = await AuthService.instance.sendNativeSmsOtp(phoneNumber);
      if (!mounted) return;
      setState(() => _isLoading = false);

      final verified = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            phoneNumber: otpBundle.normalizedPhone,
            expectedOtp: otpBundle.code,
            smsDispatched: otpBundle.smsResult.sent,
            smsFallbackReason: otpBundle.smsResult.errorMessage,
            isSignUp: false,
          ),
        ),
      );
      if (verified != true || !mounted) return;

      setState(() => _isLoading = true);

      // 2. Complete Firebase Phone + Password Sign-In
      await AuthService.instance.loginWithPhoneAndPassword(
        phoneNumber: otpBundle.normalizedPhone,
        password: password,
      );

      if (!mounted) return;
      final currentUid = FirebaseAuth.instance.currentUser?.uid;
      if (currentUid != null) {
        await LocalStorageService.instance.setInitialQuestionnaireCompleted(currentUid, completed: true);
      }
      _showSuccess('Welcome back! Logged in successfully 🌸');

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
  // Email + Password Login
  // ---------------------------------------------------------------------------
  Future<void> _handleEmailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty) {
      _showError('Please enter your email address.');
      return;
    }

    if (password.isEmpty) {
      _showError('Please enter your password.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;
      final currentUid = FirebaseAuth.instance.currentUser?.uid;
      if (currentUid != null) {
        await LocalStorageService.instance.setInitialQuestionnaireCompleted(currentUid, completed: true);
      }
      _showSuccess('Welcome back! Logged in successfully 🌸');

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
  // Forgot Password Dialog (email accounts only)
  // ---------------------------------------------------------------------------
  void _showForgotPasswordDialog() {
    final resetController =
        TextEditingController(text: _emailController.text.trim());
    bool isResetting = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            'Forgot Password? 🌸',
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
                  hintText: 'name@example.com',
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
                'Cancel',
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
                      if (email.isEmpty) return;
                      setDialogState(() => isResetting = true);
                      try {
                        await AuthService.instance
                            .sendPasswordResetEmail(email: email);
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
                              'Password reset link sent to $email 🌸',
                              style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white),
                            ),
                          ),
                        );
                      } catch (err) {
                        setDialogState(() => isResetting = false);
                        if (!dialogCtx.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFFDC6A73),
                            behavior: SnackBarBehavior.floating,
                            content: Text(
                              AuthService.getFriendlyErrorMessage(err),
                              style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white),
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
                      'Send Reset Link',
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
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE);
    const textColor = Color(0xFF2C3E2D);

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
              // Top-Right Artwork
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

              // Bottom-Left Artwork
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

              // Bottom-Right Artwork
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

              // Main Content
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                            const LanguageTogglePill(isDarkHeader: false),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Header
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? 'دوبارہ خوش آمدید' : 'welcome',
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                      height: 1.8,
                                    )
                                  : GoogleFonts.cormorantGaramond(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      height: 1.05,
                                      color: textColor,
                                      letterSpacing: -0.3,
                                    ),
                            ),
                            Row(
                              children: [
                                if (!isUrdu)
                                  Text(
                                    'back',
                                    style: GoogleFonts.cormorantGaramond(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      height: 1.05,
                                      color: textColor,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                const Text('🌸', style: TextStyle(fontSize: 18)),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Text(
                          isUrdu
                              ? "آپ کو یہاں دوبارہ دیکھ کر بہت اچھا لگا۔"
                              : "It's good to have\nyou here again.",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: textColor.withValues(alpha: 0.85),
                                  height: 1.8,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                  color: textColor.withValues(alpha: 0.85),
                                ),
                        ),

                        const SizedBox(height: 20),

                        // Segmented Switcher: Phone | Email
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
                              // Phone tab
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    if (!_isPhoneSelected) {
                                      setState(() {
                                        _isPhoneSelected = true;
                                        _passwordController.clear();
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                            isUrdu ? 'فون' : 'Phone',
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 12,
                                                    fontWeight: _isPhoneSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: _isPhoneSelected
                                                        ? Colors.white
                                                        : const Color(0xFF6B726E),
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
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

                              // Email tab
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    if (_isPhoneSelected) {
                                      setState(() {
                                        _isPhoneSelected = false;
                                        _passwordController.clear();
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                            isUrdu ? 'ای میل' : 'Email',
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 12,
                                                    fontWeight: !_isPhoneSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w600,
                                                    color: !_isPhoneSelected
                                                        ? Colors.white
                                                        : const Color(0xFF6B726E),
                                                    height: 1.6,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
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

                        // Login Form Card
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
                              // Phone number OR email field label
                              Text(
                                isUrdu
                                    ? (_isPhoneSelected
                                        ? 'فون نمبر'
                                        : 'ای میل ایڈریس')
                                    : (_isPhoneSelected
                                        ? 'phone number'
                                        : 'email address'),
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
                                      ? '+92 300 1234567'
                                      : 'name@example.com',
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
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 18,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.90),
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

                              // Password field — shown for BOTH phone and email
                              const SizedBox(height: 14),
                              Text(
                                isUrdu ? 'پاس ورڈ' : 'password',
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
                                  hintText: '••••••••',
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
                                  fillColor:
                                      Colors.white.withValues(alpha: 0.65),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 18,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide(
                                      color:
                                          Colors.white.withValues(alpha: 0.90),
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

                              // Forgot Password — email only
                              if (!_isPhoneSelected) ...[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: GestureDetector(
                                    onTap: _showForgotPasswordDialog,
                                    child: Text(
                                      isUrdu ? 'پاس ورڈ بھول گئے؟' : 'Forgot Password?',
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 11,
                                              color: const Color(0xFFDC6A73),
                                              fontWeight: FontWeight.w600,
                                              height: 1.6,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: const Color(0xFFDC6A73),
                                              fontWeight: FontWeight.w600,
                                            ),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 18),

                              // Log In Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed:
                                      _isLoading ? null : _handlePrimaryAction,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDC6A73),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    shadowColor: const Color(0xFFDC6A73)
                                        .withValues(alpha: 0.25),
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              isUrdu ? 'لاگ اِن کریں' : 'log in',
                                              style: isUrdu
                                                  ? GoogleFonts.notoNastaliqUrdu(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                      height: 1.6,
                                                    )
                                                  : GoogleFonts.plusJakartaSans(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              isUrdu ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 17,
                                            ),
                                          ],
                                        ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: const Color(0xFF849467)
                                          .withValues(alpha: 0.25),
                                      thickness: 1,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0),
                                    child: Text(
                                      isUrdu ? 'یا اس کے ساتھ لاگ اِن کریں' : 'or continue with',
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF6B726E),
                                              height: 1.6,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF6B726E),
                                            ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: const Color(0xFF849467)
                                          .withValues(alpha: 0.25),
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // Social Buttons (decorative)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildSocialButton(
                                    child: Text(
                                      'G',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF4285F4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  _buildSocialButton(
                                    child: const Icon(
                                      Icons.apple_rounded,
                                      color: textColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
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

                              // Sign Up Link
                              Center(
                                child: GestureDetector(
                                  onTap: _showSignUpModal,
                                  child: RichText(
                                    text: TextSpan(
                                      text: isUrdu ? "اکاؤنٹ نہیں ہے؟ " : "don't have an account? ",
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 12,
                                              color: const Color(0xFF5A665E),
                                              fontWeight: FontWeight.w500,
                                              height: 1.7,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              color: const Color(0xFF5A665E),
                                              fontWeight: FontWeight.w500,
                                            ),
                                      children: [
                                        TextSpan(
                                          text: isUrdu ? 'نیا اکاؤنٹ بنائیں' : 'sign up',
                                          style: isUrdu
                                              ? GoogleFonts.notoNastaliqUrdu(
                                                  fontSize: 12,
                                                  color: const Color(0xFFDC6A73),
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.7,
                                                )
                                              : GoogleFonts.plusJakartaSans(
                                                  fontSize: 13,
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

  Widget _buildSocialButton({required Widget child}) {
    return Container(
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
    );
  }
}
