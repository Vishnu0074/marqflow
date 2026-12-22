import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marqflow/marqflow.dart';

void main() {
  testWidgets('renders its child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 120,
            child: Marqflow(
              child: Text('Marqflow test'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Marqflow test'), findsOneWidget);
  });

  testWidgets('aligns non-overflowing child within finite viewport',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            child: Marqflow(
              alignment: Alignment.center,
              child: SizedBox(width: 40, height: 20),
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    final rect = tester.getRect(find.byWidgetPredicate(
      (w) => w is SizedBox && w.width == 40 && w.height == 20,
    ));
    expect(rect.center.dx, closeTo(100, 0.5));
  });

  testWidgets('does not require text as its child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 120,
            child: Marqflow(
              child: Icon(Icons.music_note),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.music_note), findsOneWidget);
  });

  testWidgets('supports controller attachment and commands', (tester) async {
    final controller = MarqflowController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 120,
            child: Marqflow(
              controller: controller,
              child: const Text('A long title that should overflow'),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(controller.isAttached, isTrue);

    controller.pause();
    controller.resume();
    controller.start();
    controller.stop();

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(controller.isAttached, isFalse);
    controller.dispose();
  });

  testWidgets('loops continuously across gap and repeated child',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: Marqflow(
              config: MarqflowConfig(
                velocity: 100,
                startDelay: Duration.zero,
                pauseAfterRound: Duration.zero,
                gap: 40,
                loop: true,
                count: 0,
              ),
              child: SizedBox(width: 200, height: 20),
            ),
          ),
        ),
      ),
    );

    // First post-frame callback detects overflow and rebuilds with repeated child.
    await tester.pump();
    // Second post-frame callback schedules startDelay timer.
    await tester.pump();
    // Advance clock slightly to fire startDelay (Duration.zero) and start ticker.
    await tester.pump(const Duration(milliseconds: 1));

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    // Total width = 200 + 40 + 200 = 440; viewport = 100; maxScrollExtent = 340.
    expect(scrollable.position.maxScrollExtent, 340);
    expect(scrollable.position.pixels, 0);

    // Cycle extent = 200 + 40 = 240. At velocity 100 px/s, 1.2s scrolls 120 px.
    // This is past the single-child maxScrollExtent (100) and into the gap!
    await tester.pump(const Duration(milliseconds: 1200));
    expect(scrollable.position.pixels, closeTo(120, 5));

    // At 2.4s, the first cycle (240 px) finishes and seamlessly resets to 0.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 50));
    expect(scrollable.position.pixels, lessThan(20));

    // Continues scrolling into the next cycle.
    await tester.pump(const Duration(milliseconds: 600));
    expect(scrollable.position.pixels, greaterThan(40));
  });

  testWidgets('non-looping marquee renders single child and stops at end',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: Marqflow(
              config: MarqflowConfig(
                velocity: 100,
                startDelay: Duration.zero,
                pauseAfterRound: Duration.zero,
                gap: 40,
                loop: false,
              ),
              child: SizedBox(width: 200, height: 20),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, 100);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(scrollable.position.pixels, 100);
  });

  testWidgets('finite count marquee stops after configured passes',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: Marqflow(
              config: MarqflowConfig(
                velocity: 100,
                startDelay: Duration.zero,
                pauseAfterRound: Duration.zero,
                gap: 40,
                loop: true,
                count: 2,
              ),
              child: SizedBox(width: 200, height: 20),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    // Pass 1: 240 px at 100 px/s = 2.4s
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 1));
    // Pass 2: another 2.4s
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 1));

    expect(scrollable.position.pixels, 240);

    // Should remain stopped after 2 passes.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(scrollable.position.pixels, 240);
  });

  testWidgets('loops continuously when scrolling right', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            child: Marqflow(
              config: MarqflowConfig(
                velocity: 100,
                direction: MarqflowDirection.right,
                startDelay: Duration.zero,
                pauseAfterRound: Duration.zero,
                gap: 40,
                loop: true,
                count: 0,
              ),
              child: SizedBox(width: 200, height: 20),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    // Starts at maxScrollExtent (340), scrolls down by cycleExtent (240) to 100.
    expect(scrollable.position.pixels, 340);

    await tester.pump(const Duration(milliseconds: 1200));
    expect(scrollable.position.pixels, closeTo(220, 5));

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 50));
    expect(scrollable.position.pixels, greaterThan(320));
  });
}
