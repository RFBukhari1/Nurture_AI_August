import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/screens/companion_screen.dart';
import 'package:splash_app/widgets/fluid_aura_painter.dart';

void main() {
  testWidgets('FluidAuraBackground renders with child and updates animation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FluidAuraBackground(
            palette: AuraColorPalette.sunsetGold,
            child: Text('Aura Content'),
          ),
        ),
      ),
    );

    expect(find.text('Aura Content'), findsOneWidget);
    expect(find.byType(FluidAuraBackground), findsOneWidget);

    // Pump frames to verify seamless continuous loop without error
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1000));
  });

  testWidgets('FluidAuraBackground handles interactive pan touch',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FluidAuraBackground(
            palette: AuraColorPalette.sunsetGold,
            enableInteractiveTouch: true,
          ),
        ),
      ),
    );

    // Pan across the screen
    final gesture = await tester.startGesture(const Offset(100, 100));
    await tester.pump();
    await gesture.moveTo(const Offset(200, 200));
    await tester.pump();
    await gesture.up();
    await tester.pump();
  });

  testWidgets(
      'CompanionScreen renders speech bubbles, mic button, and disabled send button',
      (WidgetTester tester) async {
    // Configure desktop viewport to verify it remains bounded to mobile container
    tester.view.physicalSize = const Size(1200 * 2.0, 900 * 2.0);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: CompanionScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify fluid aura background and back button
    expect(find.byType(FluidAuraBackground), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);

    // Verify speech bubbles exist
    expect(find.text('Hi Aisha, how are you feeling today?'), findsOneWidget);
    expect(find.text("I feel a bit\noverwhelmed..."), findsOneWidget);
    expect(find.text("I'm here for you.\nWant to talk about it?"), findsOneWidget);

    // Verify mic audio input button exists on the left
    expect(find.byKey(const ValueKey('chat_mic_button')), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);

    // Verify text input bar exists
    expect(find.byKey(const ValueKey('chat_input_field')), findsOneWidget);
    expect(find.text('Write something...'), findsOneWidget);

    // Verify send button exists
    expect(find.byKey(const ValueKey('chat_send_button')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);

    // Verify tapping disabled send button does nothing
    await tester.tap(find.byKey(const ValueKey('chat_send_button')));
    await tester.pump();
    // Message count unchanged
    expect(find.text('I feel a bit\noverwhelmed...'), findsOneWidget);

    // Verify it is centered and bounded (not expanding to full 1200 width)
    final containerFinder = find.byType(Container).first;
    final containerSize = tester.getSize(containerFinder);
    expect(containerSize.width, lessThanOrEqualTo(500));
  });

  testWidgets(
      'CompanionScreen enables send button on typing, sends message, and resets',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(500 * 2.0, 900 * 2.0);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: CompanionScreen(),
      ),
    );
    await tester.pump();

    // Type a message into the text input bar
    await tester.enterText(
        find.byKey(const ValueKey('chat_input_field')), 'I need some gentle support');
    await tester.pump();

    // Tap send button (now enabled)
    await tester.tap(find.byKey(const ValueKey('chat_send_button')));
    await tester.pump();

    // Verify user bubble appears
    expect(find.text('I need some gentle support'), findsOneWidget);

    // Advance time for simulated companion response (1000ms delay)
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.textContaining('mama'), findsOneWidget);
  });

  testWidgets('CompanionScreen toggles microphone recording on audio button tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(500 * 2.0, 900 * 2.0);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: CompanionScreen(),
      ),
    );
    await tester.pump();

    // Tap mic button to start recording
    await tester.tap(find.byKey(const ValueKey('chat_mic_button')));
    await tester.pump();

    // Verify active mic icon is now displayed
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);

    // Tap again to stop recording
    await tester.tap(find.byKey(const ValueKey('chat_mic_button')));
    await tester.pump();

    // Verify mic icon toggles back
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
  });
}
