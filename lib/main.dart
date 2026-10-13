import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/home_dashboard_screen.dart';
import 'services/app_language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AppLanguageService.instance.init();
  runApp(const NurtureApp());
}

/// Custom scroll behavior enabling mouse and touch drag scrolling globally.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

class NurtureApp extends StatelessWidget {
  const NurtureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        return MaterialApp(
          title: 'Nurture App',
          debugShowCheckedModeBanner: false,
          scrollBehavior: AppScrollBehavior(),
          locale: AppLanguageService.instance.currentLocale,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFECE7DF),
            scrollbarTheme: ScrollbarThemeData(
              thumbColor: WidgetStateProperty.all(
                const Color(0xFF829474).withValues(alpha: 0.6),
              ),
              radius: const Radius.circular(8),
              thickness: WidgetStateProperty.all(5),
              interactive: true,
            ),
            textTheme: isUrdu
                ? GoogleFonts.notoNastaliqUrduTextTheme(
                    Theme.of(context).textTheme,
                  )
                : GoogleFonts.plusJakartaSansTextTheme(
                    Theme.of(context).textTheme,
                  ),
          ),
          builder: (context, child) {
            return Directionality(
              textDirection: AppLanguageService.instance.textDirection,
              child: child!,
            );
          },
          home: const AuthGate(),
        );
      },
    );
  }
}

/// Authentication State Gateway:
/// - Listens to FirebaseAuth.instance.authStateChanges()
/// - If authenticated: lands directly on HomeDashboardScreen
/// - If not authenticated: lands on SplashScreen
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFFAF6EE),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF829474),
              ),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const HomeDashboardScreen();
        }

        return const SplashScreen();
      },
    );
  }
}
