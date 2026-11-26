// This file is intentionally left as a stub.
// The OTP verification screen has been removed as part of the
// Phone Number + Password authentication migration.
// Phone authentication now uses Cloud Functions + Custom Token,
// with no SMS OTP required.
//
// This file is kept to prevent any stale route references from
// causing compilation errors. It is not reachable from navigation.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'initial_questionnaire_screen.dart';
import '../services/app_language_service.dart';
import '../widgets/language_toggle_pill.dart';

/// Stub: OTP Verification Screen (deprecated — no longer used).
///
/// Phone authentication now uses Phone Number + Password via
/// Firebase Custom Token. No SMS OTP is sent or verified.
///
/// This widget is kept only as a safety stub and is not
/// referenced in any navigation path.
@Deprecated('OTP authentication has been replaced by phone+password authentication.')
class OtpVerificationScreen extends StatelessWidget {
  final String phoneNumber;
  final bool isSignUp;
  final String? userName;
  final String? initialVerificationId;
  final int? initialResendToken;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.isSignUp = false,
    this.userName,
    this.initialVerificationId,
    this.initialResendToken,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        return Scaffold(
          backgroundColor: const Color(0xFFFAF6EE),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C3E2D)),
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
                  );
                }
              },
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: LanguageTogglePill(isDarkHeader: false),
              ),
            ],
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF2C3E2D),
                    size: 48,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isUrdu ? 'او ٹی پی تصدیق کی اب ضرورت نہیں ہے۔' : 'OTP verification is no longer used.',
                    textAlign: TextAlign.center,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 15,
                            color: const Color(0xFF2C3E2D),
                            fontWeight: FontWeight.w700,
                            height: 1.8,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            color: const Color(0xFF2C3E2D),
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isUrdu
                        ? 'فون سے لاگ اِن اب ایس ایم ایس کے بجائے پاس ورڈ کے ذریعے باآسانی ہو جاتا ہے۔'
                        : 'Phone authentication now uses a password instead of SMS OTP.',
                    textAlign: TextAlign.center,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12.5,
                            color: const Color(0xFF6B726E),
                            height: 1.8,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: const Color(0xFF6B726E),
                          ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => isSignUp
                              ? const InitialQuestionnaireScreen()
                              : const HomeDashboardScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC6A73),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      isUrdu ? 'ہوم اسکرین پر جائیں' : 'Go to Home',
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              height: 1.6,
                            )
                          : GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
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
