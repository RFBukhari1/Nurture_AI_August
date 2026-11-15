import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:splash_app/models/baby_tracking_models.dart';
import 'package:splash_app/screens/baby_growth_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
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

  group('Routine Tracking Widget Tests (Reference Images 1, 2, 3, 4)', () {
    testWidgets('renders Routine screen with Donut Ring, Hydration, Sleep, and Medication tracker',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(initialSegment: TrackingSegment.routine),
        ),
      );
      await tester.pump();

      // 1. Verify Top Header & Segmented Pill
      expect(find.text("Tracking"), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      expect(find.text("Routine"), findsOneWidget);
      expect(find.text("Infant"), findsOneWidget);

      // 2. Verify Overview Card: Donut Ring, Meds, Hydration, Sleep
      expect(find.text("Meds"), findsOneWidget);
      expect(find.text("Medication"), findsOneWidget);
      expect(find.text("Hydration"), findsOneWidget);
      expect(find.text("Sleep"), findsWidgets);

      // 3. Verify Health Diary
      expect(find.text("Health Diary"), findsOneWidget);
      expect(find.text("May 2026"), findsOneWidget);
      expect(find.text("Full"), findsOneWidget);
      expect(find.text("Partial"), findsOneWidget);

      // 4. Verify Sleep Duration Stepper
      expect(find.text("Sleep Duration"), findsOneWidget);
      expect(find.text("Asleep"), findsOneWidget);

      // Scroll to Medication Tracker
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();

      // 5. Verify Medication Tracker
      expect(find.text("Medication Tracker"), findsOneWidget);
      expect(find.text("panadol"), findsOneWidget);
      expect(find.text("Ibuprofen"), findsOneWidget);
      expect(find.text("Add New Medication"), findsOneWidget);
    });

    testWidgets('interactively adjusts hydration and sleep hours',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(initialSegment: TrackingSegment.routine),
        ),
      );
      await tester.pump();

      // Initial hydration: 4/11
      expect(find.text("4/11"), findsOneWidget);

      // Tap on [+] button next to hydration
      await tester.tap(find.byKey(const ValueKey('hydration_increment_button')));
      await tester.pump();

      // Expect hydration updated to 5/11
      expect(find.text("5/11"), findsOneWidget);

      // Scroll to Sleep Duration section
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();

      // Initial sleep hours 7.5h
      expect(find.text("7.5h"), findsWidgets);

      // Tap on sleep increment [+] button
      await tester.tap(find.byKey(const ValueKey('sleep_increment_button')));
      await tester.pump();

      // Expect sleep updated to 8.0h
      expect(find.text("8.0h"), findsWidgets);
    });

    testWidgets('interactively toggles medication taken checkmark',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(initialSegment: TrackingSegment.routine),
        ),
      );
      await tester.pump();

      // Initial meds taken: 0/2 (0% Meds)
      expect(find.text("0%"), findsOneWidget);
      expect(find.text("0/2"), findsWidgets);

      // Scroll to Medication Tracker section
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();

      // Tap on checkmark [ ✓ ] for panadol
      final checkFinder = find.byIcon(Icons.check).first;
      await tester.tap(checkFinder);
      await tester.pumpAndSettle();

      // Scroll back up to Overview Card
      await tester.drag(find.byType(ListView).first, const Offset(0, 500));
      await tester.pumpAndSettle();

      // Meds taken updated to 1/2 (50% Meds)!
      expect(find.text("50%"), findsOneWidget);
      expect(find.text("1/2"), findsWidgets);
    });

    testWidgets(
        'interactively cycles and switches focus on Routine donut circle graph',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(initialSegment: TrackingSegment.routine),
        ),
      );
      await tester.pump();

      // 1. Initial focus: Medication ("0% Meds")
      expect(find.text("Meds"), findsOneWidget);
      expect(find.text("0%"), findsOneWidget);

      // 2. Tap circle ring: cycles to Hydration ("36% Water")
      final ringFinder =
          find.byKey(const ValueKey('routine_donut_interactive_ring'));
      expect(ringFinder, findsOneWidget);
      await tester.tap(ringFinder);
      await tester.pump();

      expect(find.text("Water"), findsOneWidget);
      expect(find.text("36%"), findsOneWidget);

      // 3. Tap circle ring again: cycles to Sleep ("94% Sleep")
      await tester.tap(ringFinder);
      await tester.pump();

      expect(find.text("Sleep"), findsWidgets);
      expect(find.text("94%"), findsOneWidget);

      // 4. Tap stat row directly: tap Medication stat row to switch back to Meds
      await tester.tap(find.byKey(const ValueKey('routine_stat_medication')));
      await tester.pump();

      expect(find.text("Meds"), findsOneWidget);
      expect(find.text("0%"), findsOneWidget);
    });
  });

  group('Infant Tracking Widget Tests (Interactive Graphs & Vitals)', () {
    testWidgets('switches to Infant tab and renders interactive chart and sections',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(initialSegment: TrackingSegment.routine),
        ),
      );
      await tester.pump();

      // Switch to Infant tab
      await tester.tap(find.text("Infant"));
      await tester.pumpAndSettle();

      // 1. Verify Hero Card
      expect(find.text("Weight Percentile"), findsOneWidget);
      expect(find.text("Log Growth"), findsOneWidget);
      expect(find.text("Wt"), findsOneWidget);
      expect(find.text("Len"), findsOneWidget);
      expect(find.text("HC"), findsOneWidget);

      // 2. Interactively switch metric from Weight to Length
      await tester.tap(find.text("Len"));
      await tester.pump();
      expect(find.text("Length Percentile"), findsOneWidget);

      // 3. Switch to Head Circumference
      await tester.tap(find.text("HC"));
      await tester.pump();
      expect(find.text("Head Circ. Percentile"), findsOneWidget);

      // 4. Verify Growth History
      expect(find.text("Growth History"), findsOneWidget);
      expect(find.text("Weight Update"), findsWidgets);

      // Scroll down to make Recent Feedings visible
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

      // 5. Verify Recent Feedings
      expect(find.text("Recent Feedings"), findsOneWidget);
      expect(find.text("No feeding logs yet"), findsOneWidget);
      expect(find.text("Log New Feeding"), findsOneWidget);

      // Scroll down further to make Developmental Milestones visible
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

      // 6. Verify Developmental Milestones
      expect(find.text("Developmental Milestones"), findsOneWidget);
      expect(find.text("Social Smile"), findsOneWidget);
      expect(find.text("Head Control"), findsOneWidget);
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
          home: BabyGrowthScreen(initialSegment: TrackingSegment.infant),
        ),
      );
      await tester.pump();

      // Drag list up to make milestone visible
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(find.text("Social Smile"), findsOneWidget);

      // Tap on Social Smile milestone card
      await tester.tap(find.text("Social Smile"));
      await tester.pumpAndSettle();

      // Checkmark icon appears
      expect(find.byIcon(Icons.check_rounded), findsWidgets);
    });

    testWidgets('opens Log Growth dialog and saves new measurement updating graph data',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500 * 2.0, 950 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BabyGrowthScreen(initialSegment: TrackingSegment.infant),
        ),
      );
      await tester.pump();

      // Tap "+ Log Growth" button inside Hero Card
      await tester.tap(find.text("Log Growth"));
      await tester.pumpAndSettle();

      // Verify modal sheet
      expect(find.text("Log Growth Update"), findsOneWidget);
      expect(find.text("Infant Weight"), findsOneWidget);
      expect(find.text("Save Measurement"), findsOneWidget);

      // Tap Save Measurement
      await tester.tap(find.text("Save Measurement"));
      await tester.pumpAndSettle();

      // Dialog dismissed, new entry added to Growth History
      expect(find.text("Weight Update"), findsWidgets);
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
          home: BabyGrowthScreen(initialSegment: TrackingSegment.infant),
        ),
      );
      await tester.pump();

      // Drag list up so Recent Feedings is fully visible and not blocked by bottom bar
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();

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
