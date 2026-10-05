import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/models/baby_tracking_models.dart';
import 'package:splash_app/screens/baby_growth_screen.dart';

void main() {
  group('WHO Growth Standards & Models', () {
    test('calculatePercentile returns appropriate WHO percentiles', () {
      // Month 0 (Birth): P50 weight is 3.3 kg
      final birthP50 = WhoGrowthStandards.calculatePercentile(
          0, 3.3, GrowthMetric.weight);
      expect(birthP50, inInclusiveRange(45, 55));

      // Month 7: P50 length is 69.2 cm
      final m7LengthP50 = WhoGrowthStandards.calculatePercentile(
          7, 69.2, GrowthMetric.length);
      expect(m7LengthP50, inInclusiveRange(45, 55));

      // Month 7: Head circ 44.0 cm is around 50th percentile
      final m7HcPct = WhoGrowthStandards.calculatePercentile(
          7, 44.0, GrowthMetric.headCircumference);
      expect(m7HcPct, inInclusiveRange(45, 55));
    });

    test('BabyGrowthRecord computes percentiles correctly', () {
      final record = BabyGrowthRecord(
        month: 7,
        date: DateTime.now(),
        weightKg: 8.3,
        lengthCm: 69.2,
        headCircumferenceCm: 43.9,
      );
      expect(record.weightPercentile, inInclusiveRange(45, 55));
      expect(record.lengthPercentile, inInclusiveRange(45, 55));
      expect(record.headCircumferencePercentile, inInclusiveRange(45, 55));
    });

    test('FeedingSession formats side and time properly', () {
      final now = DateTime(2026, 10, 5, 14, 30);
      final bfSession = FeedingSession(
        id: 'feed-1',
        type: FeedingType.breastfeeding,
        startTime: now,
        durationMinutes: 18,
        breastfeedingSide: BreastfeedingSide.right,
      );
      expect(bfSession.sideDisplay, contains('Right Breast (18 min)'));
      expect(bfSession.timeFormatted, '2:30 PM');

      final bottleSession = FeedingSession(
        id: 'feed-2',
        type: FeedingType.bottle,
        startTime: now,
        durationMinutes: 15,
        bottleAmountMl: 120,
        bottleContent: BottleContent.formula,
      );
      expect(bottleSession.sideDisplay, contains('120 ml (Formula)'));
    });
  });

  group('Tracking Screen (BabyGrowthScreen) Widget Tests', () {
    testWidgets('renders Tracking screen with Routine and Infant segments and reference sections',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(),
        ),
      );
      await tester.pump();

      // 1. Verify Top Header & Segmented Pill
      expect(find.text("Tracking"), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      expect(find.text("Routine"), findsOneWidget);
      expect(find.text("Infant"), findsOneWidget);

      // 2. Verify Hero Weight Percentile Card
      expect(find.text("Weight Percentile"), findsOneWidget);
      expect(find.text("Log Growth"), findsOneWidget);

      // 3. Verify Growth History Section
      expect(find.text("Growth History"), findsOneWidget);
      expect(find.text("Weight Update"), findsWidgets);

      // 4. Verify Recent Feedings Section
      expect(find.text("Recent Feedings"), findsOneWidget);
      expect(find.text("No feeding logs yet"), findsOneWidget);
      expect(find.text("Log New Feeding"), findsOneWidget);

      // 5. Verify Developmental Milestones Section
      expect(find.text("Developmental Milestones"), findsOneWidget);
      expect(find.text("Social Smile"), findsOneWidget);
      expect(find.text("Head Control"), findsOneWidget);
      expect(find.text("Rolling Over"), findsOneWidget);
    });

    testWidgets('switches to Routine tab and displays medicine tracking',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(),
        ),
      );
      await tester.pump();

      // Tap "Routine" segment
      await tester.tap(find.text("Routine"));
      await tester.pumpAndSettle();

      // Verify Routine & Medicine content
      expect(find.text("Calcium Tablet • 8:00 PM"), findsOneWidget);
      expect(find.text("Daily Medications & Supplements"), findsOneWidget);
      expect(find.text("Iron Tablet"), findsOneWidget);
      expect(find.text("Calcium Tablet"), findsOneWidget);
      expect(find.text("Vitamin D Drops"), findsOneWidget);

      // Tap on Iron Tablet to toggle
      await tester.tap(find.text("Iron Tablet"));
      await tester.pump();
    });

    testWidgets('toggles developmental milestone checkbox',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(),
        ),
      );
      await tester.pump();

      // Drag list up to make milestone visible
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

      expect(find.text("Social Smile"), findsOneWidget);

      // Tap on Social Smile milestone card
      await tester.tap(find.text("Social Smile"));
      await tester.pumpAndSettle();

      // Checkmark icon appears
      expect(find.byIcon(Icons.check_rounded), findsWidgets);
    });

    testWidgets('opens Log Growth dialog from hero card',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(),
        ),
      );
      await tester.pump();

      // Tap "+ Log Growth" button inside Hero Card
      await tester.tap(find.text("Log Growth"));
      await tester.pumpAndSettle();

      // Verify bottom sheet modal opened
      expect(find.text("Log Growth Update"), findsOneWidget);
      expect(find.text("Infant Weight"), findsOneWidget);
      expect(find.text("Infant Length"), findsOneWidget);
      expect(find.text("Head Circumference"), findsOneWidget);
      expect(find.text("Save Measurement"), findsOneWidget);
    });

    testWidgets('opens Log New Feeding dialog from Recent Feedings card',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(),
        ),
      );
      await tester.pump();

      // Tap "Log New Feeding" button
      await tester.tap(find.text("Log New Feeding"));
      await tester.pumpAndSettle();

      // Verify modal sheet
      expect(find.text("Log New Feeding"), findsWidgets);
      expect(find.text("Breastfeeding"), findsWidgets);
      expect(find.text("Bottle"), findsWidgets);
      expect(find.text("Save Feeding Session"), findsOneWidget);
    });
  });
}
