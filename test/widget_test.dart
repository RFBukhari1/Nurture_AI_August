import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/screens/activities_screen.dart';
import 'package:splash_app/screens/progress_dashboard_screen.dart';
import 'package:splash_app/screens/resources_screen.dart';
import 'package:splash_app/screens/splash_screen.dart';
import 'package:splash_app/screens/profile_screen.dart';
import 'package:splash_app/screens/community_screen.dart';
import 'package:splash_app/screens/initial_questionnaire_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.textContaining("Nurture AI").first, findsOneWidget);
  });

  testWidgets('Activities screen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ActivitiesScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining("take a"), findsOneWidget);
    expect(find.textContaining("moment"), findsOneWidget);
    expect(find.text("For You"), findsOneWidget);
    expect(find.text("Explore"), findsOneWidget);
    expect(find.text("Completed"), findsOneWidget);
    expect(find.text("EN"), findsOneWidget);
    expect(find.text("اردو"), findsOneWidget);
  });

  testWidgets('Progress Dashboard screen renders correctly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ProgressDashboardScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining("your"), findsOneWidget);
    expect(find.textContaining("progress").first, findsOneWidget);
    expect(find.textContaining("You are showing up."), findsOneWidget);
    expect(find.text("EPDS Clinical Trend"), findsOneWidget);
    expect(find.text("Questionnaire Result"), findsOneWidget);
  });

  testWidgets('Resources screen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ResourcesScreen(),
      ),
    );

    expect(find.textContaining("helpful"), findsOneWidget);
    expect(find.textContaining("resources"), findsOneWidget);
    expect(find.text("Curated for you."), findsOneWidget);
    expect(find.text("Articles"), findsOneWidget);
    expect(find.text("Videos"), findsOneWidget);
    expect(find.text("Guided Audios"), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(find.text("Self Help"), findsOneWidget);
    expect(find.text("Local Support"), findsOneWidget);
  });

  testWidgets('Profile screen renders correctly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(),
      ),
    );

    expect(find.textContaining("my").first, findsOneWidget);
    expect(find.textContaining("profile"), findsOneWidget);
    expect(find.text("Personal Info"), findsOneWidget);
    expect(find.text("Notifications & Reminders"), findsOneWidget);
    expect(find.text("Privacy & Security"), findsOneWidget);
    expect(find.text("Help & Support"), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    expect(find.text("About NurtureM"), findsOneWidget);
    expect(find.text("log out"), findsOneWidget);
  });

  testWidgets('Initial Questionnaire screen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InitialQuestionnaireScreen(),
      ),
    );

    expect(find.textContaining("initial"), findsOneWidget);
    expect(find.textContaining("questionnaire"), findsOneWidget);
    expect(find.textContaining("I'll ask a few"), findsOneWidget);
    expect(find.text("start conversation"), findsOneWidget);
  });

  testWidgets('Community screen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CommunityScreen(),
      ),
    );

    expect(find.text("community"), findsOneWidget);
    expect(find.text("Supporting each other"), findsOneWidget);
    expect(find.text("Feed"), findsOneWidget);
    expect(find.text("Explore"), findsOneWidget);
    expect(find.text("Me"), findsOneWidget);
  });
}
