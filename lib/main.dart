import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/home_dashboard_screen.dart';
import 'repositories/initial_questionnaire_repository.dart';
import 'services/app_language_service.dart';
import 'services/baby_growth_service.dart';
import 'services/journal_service.dart';
import 'services/local_storage_service.dart';
import 'services/medicine_service.dart';
import 'services/notification_service.dart';
import 'services/profile_photo_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await LocalStorageService.instance.initialize();
  await AppLanguageService.instance.init();
  await NotificationService.instance.initialize();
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
          navigatorKey: NotificationService.navigatorKey,
          title: 'Nurture App',
          debugShowCheckedModeBanner: false,
          scrollBehavior: AppScrollBehavior(),
          locale: AppLanguageService.instance.currentLocale,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFECE7DF),
            snackBarTheme: SnackBarThemeData(
              behavior: SnackBarBehavior.floating,
              width: 350,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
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
              child: Container(
                color: const Color(0xFFF7F1E3),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: child!,
                  ),
                ),
              ),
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
/// - If authenticated: opens user-isolated Hive boxes, syncs pending data, lands on HomeDashboardScreen
/// - If not authenticated: isolates/closes prior user boxes, lands on SplashScreen
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _previousUid;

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

        final user = snapshot.data;
        if (user != null) {
          if (_previousUid != user.uid) {
            if (_previousUid != null) {
              LocalStorageService.instance.onUserSignOut(_previousUid!);
            }
            _previousUid = user.uid;
            // Strictly clear all in-memory user caches before loading new account data
            JournalService.instance.resetForAccountSwitch();
            ProfilePhotoService.instance.resetForAccountSwitch();
            BabyGrowthService.instance.resetForAccountSwitch();
            MedicineService.instance.resetForAccountSwitch();
            SqliteInitialQuestionnaireRepository.clearMemoryCache();
            LocalStorageService.instance.openUserBoxes(user.uid).then((_) {
              LocalStorageService.instance.syncPendingData(user.uid);
              NotificationService.instance.rescheduleAllForUser(user.uid);
            });
          }
          return const HomeDashboardScreen();
        } else {
          if (_previousUid != null) {
            final oldUid = _previousUid!;
            _previousUid = null;
            LocalStorageService.instance.onUserSignOut(oldUid);
            NotificationService.instance.cancelAllReminders();
            JournalService.instance.resetForAccountSwitch();
            ProfilePhotoService.instance.resetForAccountSwitch();
            BabyGrowthService.instance.resetForAccountSwitch();
            MedicineService.instance.resetForAccountSwitch();
            SqliteInitialQuestionnaireRepository.clearMemoryCache();
          }
        }

        return const SplashScreen();
      },
    );
  }
}
