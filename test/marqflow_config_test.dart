import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marqflow/marqflow.dart';

void main() {
  group('MarqflowConfig defaults', () {
    const config = MarqflowConfig();

    test('preserves the original CharacterBasedMarquee defaults', () {
      expect(config.velocity, 10);
      expect(config.loop, isTrue);
      expect(config.count, 0);
      expect(config.repeat, isTrue);
      expect(config.startDelay, const Duration(milliseconds: 700));
      expect(config.pauseAfterRound, const Duration(milliseconds: 900));
      expect(config.curve, Curves.linear);
      expect(config.direction, MarqflowDirection.left);
      expect(config.textWidthInCharacters, isNull);
    });
  });

  group('MarqflowConfig loop count', () {
    test('supports finite pass counts', () {
      const config = MarqflowConfig(loop: true, count: 3);
      expect(config.loop, isTrue);
      expect(config.count, 3);
    });

    test('supports infinite passes with count zero', () {
      const config = MarqflowConfig(loop: true, count: 0);
      expect(config.count, 0);
    });

    test('supports disabling looping', () {
      const config = MarqflowConfig(loop: false, count: 4);
      expect(config.loop, isFalse);
      expect(config.count, 4);
    });
  });

  test('Marqflow defaults to centered alignment', () {
    const widget = Marqflow(child: SizedBox());
    expect(widget.alignment, Alignment.center);
  });
}
