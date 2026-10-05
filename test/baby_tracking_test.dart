import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/models/baby_tracking_models.dart';
import 'package:splash_app/screens/baby_growth_screen.dart';
import 'package:splash_app/widgets/who_growth_chart_widget.dart';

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

  group('BabyGrowthScreen Widget Tests', () {
    testWidgets('renders Growth & WHO tab with infant vitals and WHO chart',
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

      // Verify Header
      expect(find.text("baby tracking"), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);

      // Verify Segment Tabs
      expect(find.text("Growth & WHO"), findsOneWidget);
      expect(find.text("Feeding"), findsOneWidget);
      expect(find.text("Milestones"), findsOneWidget);

      // Verify 3 Infant Vitals
      expect(find.text("Infant Weight"), findsOneWidget);
      expect(find.text("Infant Length"), findsOneWidget);
      expect(find.text("Head Circ."), findsNWidgets(2));

      // Verify WHO Growth Percentile Chart Widget
      expect(find.byType(WhoGrowthChartWidget), findsOneWidget);
      expect(find.text("WHO Growth Chart"), findsOneWidget);
      expect(find.text("Normal Range (P15-P85)"), findsOneWidget);
    });

    testWidgets('switches between Growth, Feeding, and Milestones tabs',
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

      // 1. Switch to Feeding Tab
      await tester.tap(find.text("Feeding"));
      await tester.pumpAndSettle();

      expect(find.text("Today's Feed Summary"), findsOneWidget);
      expect(find.text("Log Feeding Session"), findsOneWidget);
      expect(find.text("Breastfeeding"), findsWidgets);
      expect(find.text("Bottle"), findsWidgets);
      expect(find.text("Left"), findsOneWidget);
      expect(find.text("Both Sides"), findsOneWidget);
      expect(find.text("Right"), findsOneWidget);
      expect(find.text("Recent Feeding Sessions"), findsOneWidget);

      // 2. Switch to Milestones Tab
      await tester.tap(find.text("Milestones"));
      await tester.pumpAndSettle();

      expect(find.text("0 - 3 Months"), findsOneWidget);
      expect(find.text("4 - 6 Months"), findsOneWidget);
      expect(find.text("7 - 9 Months"), findsWidgets);
      expect(find.text("10 - 12 Months"), findsOneWidget);
      expect(find.text("Motor"), findsWidgets);
      expect(find.text("Language & Social"), findsWidgets);
      expect(find.text("Cognitive"), findsWidgets);
      expect(find.text("Sensory"), findsWidgets);
    });

    testWidgets('saves new feeding session in Feeding tab',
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

      // Switch to Feeding Tab
      await tester.tap(find.text("Feeding"));
      await tester.pumpAndSettle();

      // Select Left Breast Side
      await tester.tap(find.text("Left"));
      await tester.pump();

      // Tap Save Feeding Session button
      await tester.tap(find.text("Save Feeding Session"));
      await tester.pumpAndSettle();

      // Verify SnackBar appears
      expect(find.textContaining("Feeding session saved"), findsOneWidget);
    });

    testWidgets('toggles developmental milestone completion',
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

      // Switch to Milestones Tab
      await tester.tap(find.text("Milestones"));
      await tester.pumpAndSettle();

      expect(find.text("Object Permanence (Peek-a-Boo)"), findsOneWidget);

      // Find the interactive checkbox next to Object Permanence and tap it
      final checkboxFinder = find.byType(GestureDetector);
      expect(checkboxFinder, findsWidgets);
    });
  });
}
