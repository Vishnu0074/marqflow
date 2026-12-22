# Marqflow

A lightweight Flutter text marquee for automatically scrolling overflowing text.

Marqflow detects overflow from the rendered layout and scrolls only when needed. It supports localized strings, composed widgets, configurable motion, finite or infinite looping, and imperative playback controls.

[![Pub](https://img.shields.io/pub/v/marqflow.svg)](https://pub.dev/packages/marqflow)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Features

- Automatically detects overflowing content.
- Scrolls only when content exceeds the available width.
- Works with text and composed widgets.
- Designed for localized and multilingual text.
- Configurable scrolling speed, direction, delay, and pause.
- Finite and infinite loop counts.
- Optional locale-based language filtering.
- Controller support for start, pause, resume, and stop.
- Optional pause-on-hover support for desktop and web.
- No third-party runtime dependencies.

## Installation

```yaml
dependencies:
  marqflow: ^0.1.6
```

Then run `flutter pub get`.

## Basic Usage

```dart
import 'package:flutter/material.dart';
import 'package:marqflow/marqflow.dart';

SizedBox(
  width: 220,
  child: Marqflow(
    child: const Text(
      'A long text that may exceed the available width',
      maxLines: 1,
      softWrap: false,
    ),
  ),
)
```

Marqflow automatically detects whether the child exceeds its viewport. Short content remains stationary (aligned using `alignment`, which defaults to `Alignment.center`); overflowing content scrolls. Give the widget a bounded width using `SizedBox`, `Expanded`, or another suitable constraint.

## Looping and Count

Use `loop` to decide whether the marquee should start another pass after reaching its end. Use `count` to limit the number of complete passes:

```dart
// Loop forever (count: 0 means infinite).
Marqflow(
  config: const MarqflowConfig(
    loop: true,
    count: 0,
  ),
  child: const Text('This marquee repeats indefinitely'),
)

// Run exactly three complete passes, then remain at the end.
Marqflow(
  config: const MarqflowConfig(
    loop: true,
    count: 3,
  ),
  child: const Text('This marquee runs three times'),
)

// Run once and do not restart.
Marqflow(
  config: const MarqflowConfig(loop: false),
  child: const Text('This marquee runs once'),
)
```

A positive `count` is the total number of complete end-to-end passes, including the first pass. A count of `1` therefore runs once. `count: 0` means there is no pass limit. When `loop: false`, the marquee runs once regardless of `count`.

The existing `repeat` property remains available for backwards compatibility. Setting `repeat: false` also prevents another pass; new code should prefer `loop` and `count`.

## Configuration

```dart
Marqflow(
  config: const MarqflowConfig(
    velocity: 10,
    direction: MarqflowDirection.left,
    startDelay: Duration(milliseconds: 700),
    pauseAfterRound: Duration(milliseconds: 900),
    loop: true,
    count: 0,
    autoStart: true,
    curve: Curves.linear,
  ),
  child: const Text(
    'Customize your scrolling text',
    maxLines: 1,
    softWrap: false,
  ),
)
```

| Property | Default | Description |
|---|---:|---|
| velocity | 10 | Scrolling speed in logical pixels per second |
| direction | left | Scrolling direction |
| startDelay | 700 ms | Delay before the first pass |
| pauseAfterRound | 900 ms | Pause between passes |
| loop | true | Whether to loop continuously after a pass |
| count | 0 | Total number of passes; 0 means infinite |
| repeat | true | Legacy compatibility switch; false prevents another pass |
| autoStart | true | Start automatically after layout |
| curve | Curves.linear | Animation curve |
| textWidthInCharacters | null | Optional approximate viewport width |
| gap | 32 | Spacing between repeated copies during continuous looping |

## Localization and Language Filtering

Marqflow measures rendered content instead of counting characters, which is useful when translations have different visual widths.

By default, the marquee runs for every application locale. To enable it only for non-English locales:

```dart
Marqflow(
  language: const MarqflowLanguage(
    mode: MarqflowLanguageMode.nonEnglishOnly,
  ),
  child: const Text('Localized text', maxLines: 1, softWrap: false),
)
```

To allow specific languages:

```dart
Marqflow(
  language: const MarqflowLanguage(
    mode: MarqflowLanguageMode.custom,
    allowedLanguageCodes: ['ml', 'ta', 'hi'],
  ),
  child: const Text('നിങ്ങളുടെ അക്കൗണ്ട് ക്രമീകരണങ്ങൾ'),
)
```

Language filtering uses the application's current locale. It does not automatically identify the language of the displayed text.

## Controller

Control playback programmatically:

```dart
final controller = MarqflowController();

Marqflow(
  controller: controller,
  child: const Text('A long scrolling title', maxLines: 1),
);

// Playback controls:
controller.start();
controller.pause();
controller.resume();
controller.stop();

// Dispose with the owning State:
controller.dispose();
```

A controller should be attached to only one mounted Marqflow widget at a time.

## Pause on Hover

```dart
Marqflow(
  pauseOnPointerHover: true,
  child: const Text('Hover over this text to pause'),
)
```

## Recommendations

- Prefer `maxLines: 1` and `softWrap: false` for text marquees.
- Provide a bounded viewport width.
- Avoid excessively high scrolling speeds.
- Ensure important information remains accessible without relying exclusively on animation.

## Contributing

Issues and pull requests are welcome: https://github.com/Vishnu0074/marqflow

## License

Marqflow is released under the MIT License. See [LICENSE](LICENSE).
